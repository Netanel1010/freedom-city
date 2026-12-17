"""Ship the corresponding project source alongside both official game builds."""
from pathlib import Path
import re
import subprocess
from zipfile import ZIP_DEFLATED, ZipFile

ROOT = Path(__file__).resolve().parents[1]
SOURCE = "Freedom-City-Source.zip"


def source_files():
    names = set("""
        LICENSE README.md .gitignore .gitattributes CHANGELOG.md CONTRIBUTING.md
        docs/ASSET_LICENSES.md Play-Web.cmd Benchmark.cmd licenses/GODOT_NOTICES.txt
        docs/ECHO.md docs/SETTINGS-EN.md docs/SETTINGS-HE.md docs/QA05.md docs/WEB.md docs/QA04.md docs/START_HERE.txt
        .github/workflows/pages.yml .github/workflows/windows-release.yml
        game/project.godot game/export_presets.cfg game/main.tscn game/main.gd
        game/ui/Heebo-OFL.txt game/ui/Heebo.ttf game/freedom-city.svg
        web/index.html web/launch.js web/coast.css web/coast.jpg
        web/manifest.webmanifest web/sw.js
    """.split())
    names.add("web/Freedom City.ico")
    for path in (ROOT / "game").rglob("*"):
        if ".godot" not in path.relative_to(ROOT).parts and path.suffix in {
            ".gd", ".gdshader", ".uid", ".tscn", ".import"
        }:
            names.add(path.relative_to(ROOT).as_posix())
    names.update(p.relative_to(ROOT).as_posix() for p in (ROOT / "tools").glob("*.py"))
    names.update(p.relative_to(ROOT).as_posix() for p in (ROOT / "docs/media").glob("*")
                 if p.suffix in {".jpg", ".svg"})
    names.update(f"docs/measurements/{key}.json" for key in (
        "intel-before", "intel-after", "chrome-before", "chrome-after", "rtx-high"
    ))
    if (ROOT / ".git").exists():
        tracked = subprocess.check_output(["git", "ls-files", "-z"], cwd=ROOT).decode().split("\0")
        if names.difference(tracked):
            raise ValueError(f"Review untracked source files before packaging: {names.difference(tracked)}")
    for name in sorted(names):
        path = ROOT / name
        if not path.resolve().is_relative_to(ROOT) or not path.is_file() or path.is_symlink():
            raise ValueError(f"Invalid source path: {name}")
        yield path


def source_bytes(path, version=None):
    data = path.read_bytes()
    if version:
        if path.name == "project.godot":
            data = re.sub(rb'(?m)^config/version="[^"]+"', b'config/version="' + version.encode("ascii") + b'"', data)
        elif path.name == "ASSET_LICENSES.md":
            data = re.sub(rb"(?m)^Release [^\s]+", b"Release " + version.encode("ascii"), data, count=1)
        elif path.name == "START_HERE.txt":
            data = re.sub(rb"[0-9]+\.[0-9]+\.[0-9]+[^\s]*", version.encode("ascii"), data, count=1)
    return data


def write_source(folder, version=None):
    paths = list(source_files())
    with ZipFile(folder / SOURCE, "w", ZIP_DEFLATED, compresslevel=7) as z:
        for path in paths:
            z.writestr(path.relative_to(ROOT).as_posix(), source_bytes(path, version))


def verify_source(folder, version=None):
    paths = {p.relative_to(ROOT).as_posix(): p for p in source_files()}
    with ZipFile(folder / SOURCE) as z:
        if z.namelist() != list(paths):
            raise ValueError("Unexpected files in corresponding source archive")
        for name, path in paths.items():
            if z.read(name) != source_bytes(path, version):
                raise ValueError(f"Source mismatch: {name}")
