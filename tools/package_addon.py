"""Build the installable ZIP from the addon's manifest."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import sys

ROOT = Path(__file__).resolve().parents[1]
NAME = "RollTracker_Forever"
TOC = NAME + ".toc"


def manifest():
    yield TOC
    for line in (ROOT / TOC).read_text(encoding="utf-8-sig").splitlines():
        entry = line.strip().replace("\\", "/")
        if not entry or entry.startswith("#"):
            continue
        if entry.startswith("/") or ":" in entry or ".." in entry.split("/"):
            raise ValueError(entry)
        yield entry
    yield from ("LICENSE", "LICENSE.txt", "MIT-CurseForge.txt")


def package(destination):
    with ZipFile(destination, "x", ZIP_DEFLATED) as archive:
        for entry in manifest():
            archive.write(ROOT / entry, f"{NAME}/{entry}")


if __name__ == "__main__":
    package(sys.argv[1])
