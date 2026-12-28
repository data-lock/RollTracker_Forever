"""Check the real ZIP, XML and all paths declared by the packaged TOC."""
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import xml.etree.ElementTree as ET
from zipfile import ZipFile

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from package_addon import NAME, TOC, package

with TemporaryDirectory() as tmp:
    path = Path(tmp) / "addon.zip"
    package(path)
    with ZipFile(path) as archive:
        prefix = NAME + "/"
        toc = archive.read(prefix + TOC).decode("utf-8-sig")
        entries = [line.strip().replace("\\", "/") for line in toc.splitlines()
                   if line.strip() and not line.lstrip().startswith("#")]
        expected = [TOC, *entries, "LICENSE", "LICENSE.txt", "MIT-CurseForge.txt"]
        assert len(expected) == len(set(expected))
        assert sorted(archive.namelist()) == sorted(prefix + name for name in expected)
        assert archive.testzip() is None
        for entry in entries:
            if entry.endswith(".xml"):
                root = ET.fromstring(archive.read(prefix + entry))
                assert not root.findall(".//{*}Anchors/{*}Offset")
                for frame in root.iter():
                    assert "enableMouseWheel" not in frame.attrib
                    if frame.find("./{*}Scripts/{*}OnMouseWheel") is not None:
                        assert "EnableMouseWheel(true)" in frame.findtext("./{*}Scripts/{*}OnLoad", "")
print(f"Verified {len(expected)} packaged files and XML layout")
