"""Solid 7/16-inch hex and captive stamped washer, metres."""
from pathlib import Path
exec(Path('undercar500.py').read_text().split('def wheel(')[0])
lathe('nickel',[(0,-.008),(.0074,-.008),(.0074,0),(.009,0),(.009,.0013),(.008,.002),(0,.002)],count=24)
lathe('alloy',[(0,.002),(.0064,.002),(.0064,.006),(.0056,.0068),(0,.0068)],count=6)
save('coverBolt806')
