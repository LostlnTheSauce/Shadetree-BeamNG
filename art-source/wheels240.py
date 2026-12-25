"""Rebuild only removable Shadetree wheels, their floor bounds and laptop previews.
Run after undercar500.py/running600.py. No BeamNG archives or game art are read.
"""
from pathlib import Path
from math import sin, cos, pi, acos
import json
import re
import numpy as np
from lupa.lua51 import LuaRuntime
import bounds1000 as bounds
import viewer500 as viewer

# Load the original material and shape writer without reauthoring other parts.
src = Path("models.py").read_text(encoding="utf8")
exec(src[:src.index("(out/'main.materials.json')")] +
     src[src.index("verts=[]"):src.index("box('alloy',0,0,0,.205")])
lua = LuaRuntime()
profile = lua.execute(Path("mod/lua/common/shadetreeBarstow240.lua").read_text())
labels = []


def sector(m, a, section, steps=1):
    """Extrude a closed radial section with a different arc span at each radius."""
    def point(i, step):
        r, z, width = section[i]
        angle = a + width * (2*step/steps - 1)
        return (r*cos(angle), r*sin(angle), z)
    for step in range(steps):
        for i in range(len(section)):
            p, q = point(i-1, step), point(i-1, step+1)
            s, t = point(i, step), point(i, step+1)
            tri(m, p, q, t)
            tri(m, p, t, s)
    for j in range(1, len(section)-1):
        tri(m, point(0, 0), point(j, 0), point(j+1, 0))
        tri(m, point(0, steps), point(j+1, steps), point(j, steps))


def rubber(t, bead):
    r, w = t.radius, t.halfWidth
    # Both shoulders roll down into the bead. Rib crests follow the same
    # diameter as the pressure-wheel radius, including the narrow runners.
    slick = t[2] == 5
    strip = t[2] == 4
    half = w * (.80 if strip or slick else .735)
    crown = r if slick else r-.0045
    side = [(bead-.002, .89*w), (bead+.009, .94*w),
            ((bead+r)*.5, w), (r-.024, .93*w), (r-.010, .86*w), (crown, half)]
    lathe("rubber", [(x,-y) for x,y in side]+side[::-1]+[(bead-.002,-.89*w)])
    # Separate tire bead and whitewall pinstripe only on the touring tire.
    for start in (.022, .047):
        ring("dark", bead+start, bead+start+.002, .945*w, .996*w, 48)
    if t[1] == "695_14_thinww":
        ring("ivory", bead+.04, bead+.051, .946*w, w+.001)
    if slick:
        return
    lanes = 3 if strip else 5 if t[2] == 1 else 4
    step = 2*half/lanes
    for j in range(lanes):
        lo = -half+j*step+.0018
        hi = lo+step-.0036
        if not strip and j in (0, lanes-1):
            for k in range(64):
                a = 2*pi*k/64 + j*.026
                sector("rubber",a,[(r-.005,lo,.048),(r,lo+.002,.045),
                                  (r,hi-.002,.043),(r-.005,hi,.048)])
        else:
            lathe("rubber",[(r-.005,lo),(r,lo+.001),(r,hi-.001),(r-.005,hi)])


def cast_wheel(i, t, bead):
    w = t.halfWidth
    steel = i == 1
    drag = i in (2,4,7,8)
    color = "denim" if steel else "ash" if i == 5 else "nickel" if i == 3 else "dark"
    if i == 8:
        color = "alloy"
    # A rolled outer lip and deep return channel at the valve stem.
    lathe("dark",[(bead-.018,-w*.9),(bead,-w*.9),(bead,w*.9),
                  (bead-.018,w*.9),(bead-.018,-w*.9)])
    lathe("denim" if steel else "nickel",[(bead-.016,w*.68),(bead+.004,w*.865),
          (bead+.004,w*.95),(bead,w*.966),(bead-.012,w*.94),
          (bead-.021,w*.74),(bead-.016,w*.68)])
    # Bearing bore and lug pad. The movable hardware seats at z=54 mm.
    ring(color,.027,.076,.017,profile.wheelFace-.013)
    ring("chrome",.027,.034,.049,.061)
    cyl("dark",.027,.04,.059)
    cyl("nickel" if steel else "ash",.021,.059,.064,count=12)
    ring("nickel",.074,.077,.036,.049)
    if steel:
        # Pressed centre with four open arcuate windows. Do not bake on
        # the hubcap or lug nuts. Real studs appear when the nuts come off.
        lathe(color,[(.068,.028),(.095,.010),(.105,.009),(.104,.018),
                     (.096,.020),(.073,.046),(.068,.028)])
        ring(color,bead-.042,bead-.014,.001,.014)
        for j in range(4):
            sector(color,j*pi/2,[(.101,.009,.582),(.137,.003,.65),
                    (.137,.014,.65),(.101,.018,.582)],12)
    elif i == 8:
        # Dished drag wheel. Sweep the web between adjacent round openings.
        # The small chamfer catches light inside each hole, even off the car.
        lathe("alloy",[(.070,.021),(.091,.012),(.091,.038),(.075,.054),(.070,.021)])
        lathe("alloy",[(.131,.012),(.155,-.003),(bead-.015,-.008),
                       (bead-.015,.007),(.158,.012),(.131,.038),(.131,.012)])
        def arc(radius, diameter):
            offset = .111
            return pi/8 - acos(min(1, (radius**2 + offset**2 - (diameter/2)**2)/(2*offset*radius)))
        for k in range(8):
            a = (k+.5)*pi/4
            for j in range(12):
                lo = .111-.020*cos(j*pi/12)
                hi = .111-.020*cos((j+1)*pi/12)
                sector("alloy",a,[(lo,.012,arc(lo,.036)),(hi,.012,arc(hi,.036)),
                                  (hi,.035,arc(hi,.036)),(lo,.035,arc(lo,.036))],4)
                sector("nickel",a,[(lo,.035,arc(lo,.036)),(hi,.035,arc(hi,.036)),
                                   (hi,.038,arc(hi,.040)),(lo,.038,arc(lo,.040))],4)
    else:
        # Tapered forged spokes, polished edges and distinct drag hardware.
        count = 5 if drag or i==3 else 8 if i==5 else 10
        root = .29 if drag else .25 if i==3 else .135
        toe = .108 if drag else .135 if i==3 else .072
        end = w*(.37 if drag else .58)
        for j in range(count):
            a = 2*pi*(j+.5)/count
            sector(color,a,[(.067,.018,root), (bead-.015,end-.032,toe),
                           (bead-.015,end,toe),(.067,.048,root)],3)
            sector("nickel",a,[(.075,.044,root*.62),(bead-.023,end-.004,toe*.71),
                           (bead-.023,end+.003,toe*.65),(.075,.051,root*.57)],2)
        if drag or i==5:
            for j in range(20):
                a = 2*pi*j/20
                cyl("chrome",.0038,w*.925,w*.972,(bead-.005)*cos(a),(bead-.005)*sin(a),6)


def update_tables():
    # Only replace generated entries from this pass, preserving other assets.
    table = bounds.out.read_text(encoding="utf8")
    prefix = "export const geo500="
    payload = viewer.TARGET.read_text(encoding="ascii")
    assert payload.startswith(prefix)
    catalog = json.loads(payload[len(prefix):])
    for name in labels:
        path = bounds.base/("stg_"+name+".dae")
        x,y,z = zip(*bounds.positions(path))
        values = ((max(x)+min(x))/2,(max(y)+min(y))/2,min(z),
                  max(x)-min(x),max(y)-min(y),max(z)-min(z))
        line = '  ["'+name+'"]={x=%s,y=%s,z=%s,w=%s,l=%s,h=%s},'%tuple(map(bounds.num,values))
        table, count = re.subn(r'(?m)^  \["'+name+r'"\]=.*$',line,table)
        assert count == 1
        if name in catalog or name == "r6mount8_1":
            catalog[name] = viewer.mesh(path,name)
    bounds.out.write_bytes(table.encode())
    viewer.TARGET.write_bytes((prefix+json.dumps(catalog,separators=(",", ":"))+"\n").encode("ascii"))


if __name__ == "__main__":
    for i, rim in profile.rims.items():
        bead = profile.beadRadius(rim)
        for t in rim.options.values():
            rubber(t,bead)
            cast_wheel(i,t,bead)
            labels.append(t.service)
            save(t.service)
    assert len(set(labels)) == 23
    update_tables()
