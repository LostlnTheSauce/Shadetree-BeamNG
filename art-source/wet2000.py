"""Wet kit, single 177 adapter. Keep chassis-side unions on the existing fittings."""
from pathlib import Path
exec(Path('performance500.py').read_text().split('def emit')[0])
for s,col in [(-1,'blue'),(1,'nickel')]:
    x=s*.145
    pipe(col,[(x,.056,.186),(s*.209,.057,.195),(s*.293,.042,.148),
              (s*.329,-.07,.058),(-.359,-.21,-.095),(-.439,-.39,-.29),(-.439,-.59,-.48),(-.439,-2.93,-.48),(-.5,-3.13,-.078)] if s<0 else
             [(x,.056,.186),(.207,.06,.199),(.30,.087,.141),(.347,.12,-.07),(.41,.082,-.13)],.008)
    cyl("brass",.012,.18,.194,x,.056,6)
    if s<0:
        cyl("nickel",.015,-.103,-.083,-.359,-.21,6)
        save("p5line177")
    else:
        cyl("brass",.015,-.08,-.057,.347,.12,6)
        save("p5feedT177")
