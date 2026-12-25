"""Park the existing hand tool on the crank without a floating glove."""
from pathlib import Path
src=Path("hand106.py").read_text().split("for name in ('phillips'")[0]
src=src.replace("    glove(r)","    pass").replace("held106","park060").replace('("ratchet","torque","cordless")','("ratchet",)')
exec(src)
