"""Plug projection across the customer stand, physical bench and diagnostic tray."""
from pathlib import Path

# Reuse the stock Lua 5.1 customer sandbox, with the normal game rendering hook enabled.
exec(Path("tests/ana510.py").read_text().split('vm.execute(Path("tests/ana510.lua")')[0])
vm.execute("extensions={}")
vm.globals().shadetree_bay1000 = vm.execute((src/"bay1000.lua").read_text(encoding="utf8"), name="bay1000")
vm.globals().orderPlug510 = vm.execute(Path("tests/plug510.lua").read_text(encoding="utf8"), name="plug510")
vm.execute(Path("tests/plug512.lua").read_text(encoding="utf8"), name="plug512")
