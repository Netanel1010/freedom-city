"""Reject missing or altered project and third-party notices before publishing."""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]


def verify(folder):
    notices = {
        "LICENSE.txt" if (folder / "index.html").is_file() else "LICENSE": "LICENSE",
        "GODOT_NOTICES.txt": "licenses/GODOT_NOTICES.txt",
        "Heebo-OFL.txt": "game/ui/Heebo-OFL.txt",
        "ASSET_LICENSES.md": "ASSET_LICENSES.md",
    }
    for name, source in notices.items():
        expected = (ROOT / source).read_bytes()
        if not expected.strip() or (folder / name).read_bytes() != expected:
            raise ValueError(f"Licence check failed for {folder / name}")
    print(f"Verified all four notices in {folder.name}")


if __name__ == "__main__":
    for target in sys.argv[1:] or ["release/site"]:
        verify(Path(target))
