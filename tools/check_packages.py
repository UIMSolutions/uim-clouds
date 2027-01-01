"""Validate the DUB layout without registry access."""
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
manifest = (root / "dub.sdl").read_text()
paths = re.findall(r'^subPackage "([^"]+)"', manifest, re.M)
expected = {"core", "testing", "http", "aws", "azure", "gcp", "sap-btp", "google-distributedcloud"}
assert set(paths) == {p.parent.name for p in root.glob("*/dub.sdl")}
names = []
for path in paths:
    package = root / path
    config = (package / "dub.sdl").read_text()
    name = re.search(r'^name "([^"]+)"', config, re.M)[1]
    names.append(name)
    sources = list((package / "source").rglob("*.d"))
    assert sources, path
    if name in {"core", "testing"}:
        assert "vibe-" not in config
        assert all("import vibe." not in p.read_text() for p in sources)
assert set(names) == expected and len(names) == len(expected), names
assert re.findall(r'^dependency "([^"]+)"', manifest, re.M) == [":core"]
print("Validated", sorted(names))
