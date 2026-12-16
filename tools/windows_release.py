"""Build a portable Windows release from local Godot files. No network or Git writes."""
import ctypes
from hashlib import sha256
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import tempfile
from zipfile import ZIP_DEFLATED, ZipFile

from verify_notices import ROOT, notice_bytes, verify


TOOLS = ROOT / ".tools/4.7.2"
EDITOR = TOOLS / "Godot_v4.7.2-stable_win64_console.exe"
TEMPLATE = TOOLS / "windows_release_x86_64.exe"
ICON = ROOT / "web/Freedom City.ico"
EXE = "Freedom City.exe"
NOTICES = ("LICENSE", "ASSET_LICENSES.md", "licenses/GODOT_NOTICES.txt", "game/ui/Heebo-OFL.txt")
FILES = (EXE, ICON.name, "START_HERE.txt", *(Path(f).name for f in NOTICES))


def version_for(tag):
    """Use a portable filename even for tags containing slashes or Unicode."""
    if not tag:
        raise ValueError("A tag name is required")
    if re.fullmatch(r"v?[0-9][A-Za-z0-9._-]{0,55}", tag):
        return tag.removeprefix("v")
    slug = re.sub(r"[^A-Za-z0-9._-]+", "-", tag)[:40].strip(".-_") or "tag"
    return f"{slug}-{sha256(tag.encode()).hexdigest()[:10]}"


def stamp_template(target):
    """Replace the built-in GODOT_ICON group on a fresh copy of the 4.7.2 template."""
    from ctypes import c_int, c_uint16, c_uint32, c_void_p, c_wchar_p

    data = ICON.read_bytes()
    reserved, kind, count = struct.unpack_from("<HHH", data)
    if (reserved, kind, count) != (0, 1, 6):
        raise ValueError("Expected the six-size Freedom City ICO")
    shutil.copyfile(TEMPLATE, target)
    api = ctypes.WinDLL("kernel32", use_last_error=True)
    begin = api.BeginUpdateResourceW
    begin.argtypes, begin.restype = [c_wchar_p, c_int], c_void_p
    update = api.UpdateResourceW
    update.argtypes = [c_void_p, c_void_p, c_void_p, c_uint16, c_void_p, c_uint32]
    finish = api.EndUpdateResourceW
    finish.argtypes = [c_void_p, c_int]
    handle = begin(str(target), False)
    if not handle:
        raise ctypes.WinError(ctypes.get_last_error())

    def write(resource, name, payload):
        if not update(handle, resource, name, 1033, payload, len(payload)):
            raise ctypes.WinError(ctypes.get_last_error())

    discard = True
    try:
        group = data[:6]
        for i in range(count):
            start = 6 + i * 16
            size, offset = struct.unpack_from("<II", data, start + 8)
            if not size or offset + size > len(data):
                raise ValueError("Invalid icon frame")
            write(3, i + 1, data[offset:offset + size])
            group += data[start:start + 12] + struct.pack("<H", i + 1)
        write(14, c_wchar_p("GODOT_ICON"), group)
        discard = False
    finally:
        if not finish(handle, discard):
            raise ctypes.WinError(ctypes.get_last_error())


def build(work, version):
    game = work / "game"
    shutil.copytree(ROOT / "game", game, ignore=shutil.ignore_patterns(".godot", ".import"))
    template = work / ".tools/4.7.2" / "freedom_city_release_x86_64.exe"
    template.parent.mkdir(parents=True)
    stamp_template(template)

    config = game / "project.godot"
    text = config.read_text(encoding="utf-8")
    current = re.search(r'^config/version="([^"]+)"$', text, re.MULTILINE)
    if not current:
        raise ValueError("Missing Godot project version")
    config.write_text(text.replace(current[0], f'config/version="{version}"'), encoding="utf-8")
    bundle = work / "bundle"
    bundle.mkdir()
    for source in NOTICES:
        (bundle / Path(source).name).write_bytes(notice_bytes(source, version))
    shutil.copyfile(ICON, bundle / ICON.name)
    guide = (ROOT / "docs/START_HERE.txt").read_text(encoding="utf-8")
    guide = re.sub(r"[0-9]+\.[0-9]+\.[0-9]+[^\s]*", version, guide, count=1)
    (bundle / "START_HERE.txt").write_text(guide, encoding="utf-8")
    verify(bundle, version)

    env = dict(os.environ, APPDATA=str(work), LOCALAPPDATA=str(work))
    cmd = [EDITOR, "--headless", "--path", game]
    subprocess.run([*cmd, "--import"], check=True, env=env, timeout=180)
    subprocess.run([*cmd, "--export-release", "Windows", bundle / EXE],
                   check=True, env=env, timeout=300)
    if not (bundle / EXE).is_file() or (bundle / EXE).stat().st_size <= template.stat().st_size:
        raise RuntimeError("Windows export is missing its embedded game pack")
    return bundle


def check_portable(folder, work):
    """Run the actual archived executable without access to the player's save path."""
    env = dict(os.environ, APPDATA=str(work), LOCALAPPDATA=str(work))
    for suite in ("base", "adventure", "festival", "evening", "roadtest"):
        log = work / f"{suite}.log"
        result = subprocess.run(
            [folder / EXE, "--headless", "--log-file", log.as_posix(), "--fixed-fps", "60",
             "--quit-after", "6000", "--", "--qa", f"--{suite}", f"--out={work.as_posix()}"],
            cwd=folder, env=env, timeout=120,
        )
        report = log.read_text(encoding="utf-8", errors="replace")
        passed = re.search(r"^RESULT [1-9][0-9]* passed / 0 failed$", report, re.MULTILINE)
        if result.returncode or not passed or "ERROR:" in report:
            print(report)
            raise RuntimeError(f"Windows QA failed in {suite}")
        print(suite, passed[0], flush=True)


def package(version, output):
    if not EDITOR.is_file() or not TEMPLATE.is_file():
        raise FileNotFoundError("Place the Godot 4.7.2 Windows editor and template in .tools/4.7.2 first")
    if output.exists():
        raise FileExistsError(f"Use a fresh output directory: {output}")
    with tempfile.TemporaryDirectory(dir=TOOLS) as tmp:
        work = Path(tmp)
        bundle = build(work, version)
        archive = work / f"Freedom-City-{version}-Windows-x64.zip"
        with ZipFile(archive, "x", ZIP_DEFLATED, compresslevel=7) as z:
            for name in FILES:
                z.write(bundle / name, name)
        portable = work / "unpacked"
        with ZipFile(archive) as z:
            if tuple(z.namelist()) != FILES or z.testzip() is not None:
                raise RuntimeError("Bad portable ZIP")
            z.extractall(portable)
        verify(portable, version)
        check_portable(portable, work)
        digest = sha256(archive.read_bytes()).hexdigest()
        output.mkdir(parents=True)
        shutil.copyfile(archive, output / archive.name)
        (output / "SHA256SUMS.txt").write_text(
            f"{digest}  {archive.name}\n", encoding="ascii", newline="\n"
        )
        print("Verified", archive.name, digest)


if __name__ == "__main__":
    package(version_for(os.environ["GITHUB_REF_NAME"]), ROOT / "release/tagged")
