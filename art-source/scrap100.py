"""Scrap bin and wall clipboard. Blender 5.3, ../render143/runtime/python.exe scrap100.py
Bin: a small steel self-dumping hopper on skids, about 46 x 33 x 26 in, front is +X.
Clipboard: 9 x 12.5 in board, faces -X. Same look as the agreed picture."""
from pathlib import Path
exec(Path('instruments092.py').read_text().split('# Remote starter')[0])
W,L,H=.84,1.16,.66
g,edge,dark='paint6','phosphate','epdm'
block('satin111',0,0,.095,W-.02,L-.02,.03,.004)
for s in (-1,1):
    block(g,s*(W/2-.012),0,.38,.014,L,.56,.003)
    block(g,0,s*(L/2-.012),.38,W-.03,.014,.56,.003)
    # rolled rim, bottom rail, skids
    block(edge,s*(W/2-.014),0,.645,.036,L+.012,.03,.008)
    block(edge,0,s*(L/2-.014),.645,W+.004,.036,.03,.008)
    block(edge,s*(W/2-.004),0,.122,.012,L,.045,.003)
    block(dark,0,s*.36,.04,W+.03,.10,.08,.006)
    for x in (-.25,0,.25): block(g,x,s*(L/2+.002),.38,.035,.022,.50,.005)
    for x in (-1,1):
        rod(edge,(x*(W/2-.004),s*(L/2-.004),.105),(x*(W/2-.004),s*(L/2-.004),.655),.014,12)
    # lift lugs with holes suggested by a dark pin
    block(edge,0,s*(L/2+.017),.56,.09,.02,.07,.006)
    rod(dark,(0,s*(L/2+.006),.565),(0,s*(L/2+.03),.565),.014,16)
for y in (-.44,-.22,.22,.44): block(g,W/2+.004,y,.32,.022,.035,.36,.005)
# inner faces are scuffed bare
for s in (-1,1):
    block('satin111',s*(W/2-.0205),0,.375,.003,L-.05,.52)
    block('satin111',0,s*(L/2-.0205),.375,W-.05,.003,.52)
# name plate
block('ivory',W/2+.004,0,.47,.008,.40,.15,.003)
import bpy
bpy.ops.object.text_add(location=(W/2+.0086,0,.47),rotation=(pi/2,0,pi/2))
t=bpy.context.object;t.data.body='SCRAP';t.data.align_x='CENTER';t.data.align_y='CENTER';t.data.size=.125;t.data.extrude=.0006
t.data.resolution_u=3
bpy.ops.object.convert(target='MESH');freeze('oxblood')
for y in (-.18,.18):
    for z in (.42,.52): disc_y=rod(edge,(W/2+.007,y,z),(W/2+.011,y,z),.006,8)
for s in (-1,1): block('scuff',W/2-.0045,s*.33,.20,.002,.16,.05)
save('scrapBin100')
# Clipboard, origin at its middle, front toward -X
wood='walnut'
block(wood,.004,0,0,.006,.25,.345,.002)
block('ivory',-.0002,.001,-.018,.0016,.215,.279)
block('ivory',-.0016,0,-.018,.0012,.216,.28)
block('faded',-.0026,0,.147,.0006,1e-3,1e-3)
for i,(z,w) in enumerate([(.082,.186),(.017,.186),(-.052,.186)]): block('ash',-.0025,0,z,.0004,w,.010)
import random
random.seed(3)
for z0,n in ((.069,4),(.004,4),(-.065,4)):
    for k in range(n):
        y=.088
        for _ in range(random.randint(2,4)):
            q=random.uniform(.016,.040);block('scuff',-.0025,y-q/2,z0-k*.0115,.0003,q,.0018);y-=q+.006
block('chrome',-.0045,0,.146,.005,.15,.030,.0015)
block('chrome',-.0055,0,.128,.006,.15,.010,.002)
rod('chrome',(-.0095,-.037,.147),(-.0095,.037,.147),.0055,18)
block('chrome',-.014,0,.163,.002,.055,.028,.001)
rod('zinc',(.0,0,.172),(.03,0,.186),.0022,8)
# pencil on a string
rod('paint2',(-.004,-.143,-.10),(-.004,-.143,.03),.0036,6)
rod('zinc',(-.004,-.143,.03),(-.004,-.143,.04),.0039,10)
rod('oxblood',(-.004,-.143,.04),(-.004,-.143,.049),.0036,10)
rod('oak',(-.004,-.143,-.112),(-.004,-.143,-.10),.002,6)
pts=[(-.009,-.07,.148),(-.007,-.105,.128),(-.006,-.130,.085),(-.005,-.143,.04)]
for a,b in zip(pts,pts[1:]): rod('ash',a,b,.0007,5)
save('clipboard100')
