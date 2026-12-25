"""Alder pop-up meet. Original geometry, one static mesh, no simulated traffic."""
from pathlib import Path
source=Path('race500.py').read_text(encoding='utf8')
exec(source[:source.index('# Alder slip')])
car=source[source.index('def quad('):source.index("save('raceGhost')")]
# A trailered show car and a local parked fastback.
for paint,x0,y0,z0 in [('denim',-.45,5.7,.42),('oxblood',-.45,-5.3,0)]:
    first=len(verts)
    exec(car.replace("'ember'",repr(paint)))
    verts[first:]=list(np.array(verts[first:])+[x0,y0,z0])
box('dark',-.45,5.7,.26,2.18,5.5,.14)
for x in (-1.42,.52):
    box('alloy',x,5.7,.4,.39,5.5,.02)
    pipe('chrome',[(x,8.4,.32),(-.45,9.76,.32)],.06,6)
    for y in (5.0,5.8):
        x1=x+.22*np.sign(x)
        pipe('rubber',[(x1-.1,y,.3),(x1+.1,y,.3)],.3,16)
        pipe('nickel',[(x1-.11,y,.3),(x1+.11,y,.3)],.18,16)
        for side in (-1,1):
            for radius,material in [(.295,'rubber'),(.18,'nickel'),(.075,'dark')]:
                for n in range(16):
                    def pt(k):
                        return (x1+side*(.13-.06*radius),y+radius*cos(k*pi/8),.3+radius*sin(k*pi/8))
                    tri(material,(x1+side*(.13-.06*radius),y,.3),pt(n),pt(n+1)) if side>0 else tri(material,(x1+side*(.13-.06*radius),y,.3),pt(n+1),pt(n))
box('alloy',-.45,9.3,0,.07,.07,.34)
# Club canopy and aluminum folding table.
corners=[(-1.85,-1.85,2.4),(1.85,-1.85,2.4),(1.85,1.85,2.4),(-1.85,1.85,2.4)]
for j,p in enumerate(corners):
    x,y,z=p
    q=corners[j-1]
    cyl('alloy',.028,-.12,z,x,y,8)
    cyl('dark',.12,-.08,.13,x,y,8)
    tri('blue',q,p,(0,0,3.2))
    tri('blue',p,q,(0,0,3.2))
    for h,th,mat in [(2.24,.16,'blue'),(2.19,.05,'paper')]:
        box(mat,(x+q[0])/2,(y+q[1])/2,h,abs(x-q[0])+.015,abs(y-q[1])+.015,th)
box('ivory',.7,0,.83,.72,2.6,.07)
for s in (-1,1):
    for x in (.48,.92):pipe('alloy',[(x,s*.75,.83),(x,s*1.06,0)],.025,6)
for y,h in [(-.65,.36),(0,.55),(.65,.36)]:
    box('dark',.7,y,.9,.23,.23,.085)
    lathe('brass',[(0,.98),(.095,.98),(.027,1.04),(.023,1+h*.37),(.101,1+h*.67),(.127,1+h),(.106,1+h),(.06,1+h*.8),(0,1+h*.8)],.7,y,14)
    for side in (-1,1):
        pipe('brass',[(.7,y+side*.12,1+h*.92),(.7,y+side*.18,1+h*.93),(.7,y+side*.165,1+h*.74),(.7,y+side*.067,1+h*.61)],.014,6)
# Crew and spectators with caps and ear defenders facing +X.
def fan(x,y,h,shirt,skin,pose):
    first=len(verts)
    for s in (-1,1):
        box('dark',x+.03,y+s*.128,0,.27,.109,.095)
        pipe('denim' if pose==1 else 'stone',[(x,y+s*.128,.065),(x+.023,y+s*.12,.48),(x,y+s*.083,.93)],.088,8)
        elbow=(x+.08,y+s*.244,1.11)
        wrist=[(x+.27,y+s*.1,1.22),(x+.17,y+s*.23,.89),(x+.05,y+s*.122,1.57)][pose]
        pipe(shirt,[(x,y+s*.135,1.36),elbow],.068,8)
        pipe(skin,[elbow,wrist],.052,7)
        cyl(skin,.055,wrist[2]-.05,wrist[2]+.06,*wrist[:2],8)
        box('rubber',x,y+s*.098,1.534,.095,.068,.122)
    lathe(shirt,[(0,.83),(.181,.83),(.157,1.07),(.212,1.345),(.175,1.414),(.073,1.44)],x,y,9)
    lathe(skin,[(.065,1.41),(.065,1.47),(.09,1.49),(.108,1.61),(.065,1.69)],x,y,9)
    cyl('dark',.111,1.565,1.609,x,y,9)
    cyl(shirt,.117,1.62,1.71,x,y,9)
    box(shirt,x+.123,y,1.62,.15,.19,.018)
    verts[first:]=list(np.array(verts[first:])*[1,1,h])
for j,y in enumerate([-8,-6.5,-5.8,-3.4,-2.6,2.9,3.6,5.9,6.65,7.6,8.8]):
    fan(2.1+.23*cos(j*4),y,1.01+.082*sin(j*1.75),['ivory','red','dark','blue','faded'][j%5],['kraft','wood','oak'][j%3],j%3)
fan(-.1,.25,1.06,'ember','kraft',0)
save('paddock700')
