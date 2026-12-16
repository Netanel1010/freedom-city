"""Reject missing or altered project and third-party notices before publishing."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]


def notice_bytes(source, version=None):
    data = (ROOT / source).read_bytes()
    if version and source == "ASSET_LICENSES.md":
        return re.sub(rb"(?m)^Release [^\s]+", b"Release " + version.encode("ascii"), data, count=1)
    return data


def verify(folder, version=None):
    notices = {
        "LICENSE.txt" if (folder / "index.html").is_file() else "LICENSE": "LICENSE",
        "GODOT_NOTICES.txt": "licenses/GODOT_NOTICES.txt",
        "Heebo-OFL.txt": "game/ui/Heebo-OFL.txt",
        "ASSET_LICENSES.md": "ASSET_LICENSES.md",
    }
    for name, source in notices.items():
        expected = notice_bytes(source, version)
        if not expected.strip() or (folder / name).read_bytes() != expected:
            raise ValueError(f"Licence check failed for {folder / name}")
    print(f"Verified all four notices in {folder.name}")


if __name__ == "__main__":
    for target in sys.argv[1:] or ["release/site"]:
        verify(Path(target))
