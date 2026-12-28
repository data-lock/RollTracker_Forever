"""Compile the TOC in load order and run isolated WoW simulations."""
from pathlib import Path
import sys
from lupa.lua51 import LuaRuntime

TESTS = Path(__file__).resolve().parent
sys.path.insert(0, str(TESTS.parent / "tools"))
from package_addon import NAME, ROOT, manifest

sources = [(name, (ROOT / name).read_text(encoding="utf-8-sig"))
           for name in manifest() if name.endswith(".lua")]
assert sources
compiler = LuaRuntime().eval("function(s,n) return assert(loadstring(s,n)) end")
for name, source in sources:
    compiler(source, "@" + name)
print(f"Compiled {len(sources)} addon files with Lua 5.1")

for test in sorted(TESTS.glob("*_smoke.lua")):
    lua = LuaRuntime()
    lua.execute((TESTS / "wow.lua").read_text(), name="@wow.lua")
    for name, source in sources:
        lua.execute(source, NAME, lua.globals().RTC, name="@" + name)
    lua.execute(test.read_text(encoding="utf-8"), name="@" + test.name)
    print(test.name, "passed")
