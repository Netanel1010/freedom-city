"""Reject missing or altered project and third-party notices before publishing."""
from hashlib import sha256
from pathlib import Path
import sys
from source_bundle import ROOT, source_bytes, verify_source

GPL3_SHA256 = "3972dc9744f6499f0f9b2dbf76696f2ae7ad8af9b23dde66d6af86c9dfb36986"


def notice_bytes(source, version=None):
    data = source_bytes(ROOT / source, version)
    if source == "LICENSE" and sha256(data.replace(b"\r\n", b"\n")).hexdigest() != GPL3_SHA256:
        raise ValueError("Expected the unmodified GNU GPL version 3 in LICENSE")
    return data


def verify(folder, version=None):
    notices = {
        "LICENSE.txt" if (folder / "index.html").is_file() else "LICENSE": "LICENSE",
        "GODOT_NOTICES.txt": "licenses/GODOT_NOTICES.txt",
        "Heebo-OFL.txt": "game/ui/Heebo-OFL.txt",
        "ASSET_LICENSES.md": "docs/ASSET_LICENSES.md",
    }
    for name, source in notices.items():
        expected = notice_bytes(source, version)
        if not expected.strip() or (folder / name).read_bytes() != expected:
            raise ValueError(f"Licence check failed for {folder / name}")
    verify_source(folder, version)
    print(f"Verified all four notices and the matching source archive in {folder.name}")


if __name__ == "__main__":
    for target in sys.argv[1:] or ["release/site"]:
        verify(Path(target))
