"""Link Shadetree 0.10.0 laptop pages 52-56 into workshop.lua.

[52]=bay1000 [53]=tools1000 [54]=heads1000 [55]=pistons1000 [56]=stand1000
Each anchor must match exactly once. Nothing is written unless every check
passes. Running again after a successful patch changes nothing.
"""
import sys
from pathlib import Path

root = Path(__file__).resolve().parent
ext = root / "mod/lua/ge/extensions/shadetree"
target = ext / "workshop.lua"
MARK = "shadetree_bay1000,shadetree_tools1000"


def fail(msg):
    print("linkshop1000: " + msg)
    sys.exit(1)


raw = target.read_bytes().decode("utf-8")
nl = "\r\n" if "\r\n" in raw else "\n"
text = raw.replace("\r\n", "\n")
if MARK in text:
    print("linkshop1000: already patched")
    sys.exit(0)

# Module signatures the provider dispatch relies on.
for stem in ["bay1000", "tools1000", "heads1000", "pistons1000", "stand1000"]:
    src = (ext / (stem + ".lua")).read_text(encoding="utf-8")
    for sig in ["function M.rows(d)", "function M.buy(d,i)"]:
        if src.count(sig) != 1:
            fail(stem + ".lua: expected one '" + sig + "'")

# Workshop call sites the new pages pass through unchanged.
for sig in [
    "function M.computer(action,n)",
    "  if provider then return provider.rows(d,page) end\n",
    "  local ok,msg,swapped=provider.buy(d,a.i,page)\n",
]:
    if text.count(sig) != 1:
        fail("workshop.lua: expected one '" + sig.strip() + "'")
if "function M.secondary1000" not in text and "M.secondary1000=" not in text:
    print("linkshop1000: note, M.secondary1000 is not defined yet; the call is guarded")

patches = [
    (
        "  if type(n)~=\"number\" or n%1~=0 or n<0 or n>51 then return false end\n",
        "  if type(n)~=\"number\" or n%1~=0 or n<0 or n>56 then return false end\n",
    ),
    (
        " if page>=47 then\n",
        " if page>=52 then\n"
        "   provider=({shadetree_bay1000,shadetree_tools1000,shadetree_heads1000,shadetree_pistons1000,shadetree_stand1000})[page-51]\n"
        "   page=1\n"
        " elseif page>=47 then\n",
    ),
    (
        " if action==\"use\" and provider and a.rows[a.i] then\n",
        " local unsafe1000=action==\"use\" and a.app>=52 and (S.parent10 or S.hand or S.carry or S.under and S.under.hand)\n"
        " if unsafe1000 then a.message=\"Put down what you hold and leave the stand project first\" end\n"
        " if action==\"use\" and provider and a.rows[a.i] and not unsafe1000 then\n",
    ),
    (
        "    S.bayScan=0;position(vehicle());shadetree_systems.sound(\"switch\")\n",
        "    if a.app==56 and M.secondary1000 then M.secondary1000() end\n"
        "    S.bayScan=0;position(vehicle());shadetree_systems.sound(\"switch\")\n",
    ),
]
for old, new in patches:
    if text.count(old) != 1:
        fail("workshop.lua: anchor not found exactly once: " + old.strip())
for old, new in patches:
    text = text.replace(old, new, 1)

target.write_bytes(text.replace("\n", nl).encode("utf-8"))
print("linkshop1000: workshop.lua patched, pages 52-56 linked")
