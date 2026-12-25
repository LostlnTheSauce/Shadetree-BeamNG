"""Original Shadetree test geometry. Dimensions in metres, Z up."""
from pathlib import Path
from math import sin,cos,pi
import json
import numpy as np
out=Path(__file__).parent/'mod/art/shapes/shadetree_grant'
palette={'chrome':(.63,.68,.71,.77,.25),'ember':(.63,.068,.013,.33,.3),'rubber':(.019,.022,.024,.04,.65),'paper':(.77,.46,.15,.04,.7),'brass':(.56,.31,.072,.68,.33),'alloy':(.33,.34,.32,.52,.45)}
palette.update(concrete=(.25,.27,.27,.03,.82),ivory=(.80,.76,.63,.05,.68),
 dark=(.046,.062,.069,.38,.4),red=(.63,.041,.015,.38,.28),blue=(.035,.18,.35,.37,.35),
 wood=(.45,.21,.087,.04,.57),glow=(.95,.99,1,.01,.31),glass=(.27,.53,.62,.26,.19))
palette.update(stone=(.163,.18,.181,.08,.65),ash=(.151,.163,.167,.07,.63),slate=(.161,.174,.18,.05,.71),walnut=(.268,.098,.035,.05,.46),oak=(.378,.16,.063,.045,.51))
palette.update(faded=(.52,.45,.30,.04,.78),scuff=(.111,.123,.126,.035,.78),oil=(.044,.039,.032,.19,.32),
 nickel=(.49,.53,.56,.64,.19),denim=(.118,.268,.374,.025,.82),oxblood=(.30,.036,.018,.14,.46),
 grain=(.32,.142,.056,.04,.53),kraft=(.401,.247,.109,.015,.85))
materials={}
for key,(r,g,b,m,h) in palette.items():
    name='stg_'+key
    materials[name]={'name':name,'mapTo':name,'class':'Material','version':1.5,'Stages':[{'baseColorFactor':[r,g,b,1],'metallicFactor':m,'roughnessFactor':h},{},{},{}]}
materials['stg_glow']['Stages'][0].update(emissive=True,emissiveFactor=[1.8,1.9,2.0])
(out/'main.materials.json').write_text(json.dumps(materials,indent=2))
verts=[]; normals=[]; faces={}
def tri(k,a,b,c):
    n=np.cross(np.subtract(b,a),np.subtract(c,a))
    if np.linalg.norm(n)<1e-12:return
    n=n/np.linalg.norm(n)
    for v in [a,b,c]:
        faces.setdefault('stg_'+k,[]).append(len(verts))
        verts.append(v);normals.append(n)
def lathe(k,profile,x=0,y=0,count=64,pleat=0):
    def pt(i,r,z):
        a=i*2*pi/count
        if r:r+=pleat*(i%2)
        return x+r*cos(a),y+r*sin(a),z
    for i in range(count):
        for p,q in zip(profile,profile[1:]):
            a,b,c,d=pt(i,*p),pt(i+1,*p),pt(i+1,*q),pt(i,*q)
            tri(k,a,b,c);tri(k,a,c,d)
def cyl(k,r,z,t,x=0,y=0,count=48):
    lathe(k,[(0,z),(r,z),(r,t),(0,t)],x,y,count)
def box(k,x,y,z,w,d,h):
    p=[(x+i*w/2,y+j*d/2,z+t*h) for t in (0,1) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    for a,b,c,e in [(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]:
        tri(k,p[a],p[b],p[c]);tri(k,p[a],p[c],p[e])
def save(label):
    assert np.isfinite(verts).all() and np.isfinite(normals).all() and faces.keys() <= materials.keys(), label
    name='stg_'+label
    s='<?xml version="1.0" encoding="utf-8"?><COLLADA xmlns="http://www.collada.org/2005/11/COLLADASchema" version="1.4.1"><asset><created>2026-12-18T00:00:00Z</created><modified>2026-12-18T00:00:00Z</modified><unit meter="1" name="meter"/><up_axis>Z_UP</up_axis></asset>'
    s+='<library_effects>'+''.join(f'<effect id="{k}_fx"><profile_COMMON><technique sid="common"><lambert><diffuse><color>0.5 0.5 0.5 1</color></diffuse></lambert></technique></profile_COMMON></effect>' for k in faces)+'</library_effects>'
    s+='<library_materials>'+''.join(f'<material id="{k}_mat" name="{k}"><instance_effect url="#{k}_fx"/></material>' for k in faces)+'</library_materials>'
    s+=f'<library_geometries><geometry id="{name}_mesh" name="{name}"><mesh>'
    for k,arr in [('pos',verts),('norm',normals)]:
        vals=' '.join(f'{v:.7g}' for row in arr for v in row)
        s+=f'<source id="{k}"><float_array id="{k}_arr" count="{3*len(arr)}">{vals}</float_array><technique_common><accessor source="#{k}_arr" count="{len(arr)}" stride="3"><param name="X" type="float"/><param name="Y" type="float"/><param name="Z" type="float"/></accessor></technique_common></source>'
    s+='<vertices id="v"><input semantic="POSITION" source="#pos"/></vertices>'
    for k,ids in faces.items():
        s+=f'<triangles material="{k}" count="{len(ids)//3}"><input semantic="VERTEX" source="#v" offset="0"/><input semantic="NORMAL" source="#norm" offset="1"/><p>'+ ' '.join(f'{i} {i}' for i in ids)+'</p></triangles>'
    s+=f'</mesh></geometry></library_geometries><library_visual_scenes><visual_scene id="Scene"><node id="{name}" name="{name}" type="NODE"><instance_geometry url="#{name}_mesh"><bind_material><technique_common>'
    s+=''.join(f'<instance_material symbol="{k}" target="#{k}_mat"/>' for k in faces)
    s+='</technique_common></bind_material></instance_geometry></node></visual_scene></library_visual_scenes><scene><instance_visual_scene url="#Scene"/></scene></COLLADA>'
    (out/(name+'.dae')).write_text(s)
    print(label,len(verts)//3,'triangles')
    verts.clear();normals.clear();faces.clear()

def ring(k,ri,ro,z,t,n=64):
    lathe(k,[(ri,z),(ro,z),(ro,t),(ri,t),(ri,z)],count=n)
box('alloy',0,0,0,.205,.218,.012)
box('brass',0,0,.012,.125,.144,.069)
for x in [-.078,.078]:
    box('brass',x,0,.03,.029,.109,.043)
    for dy in [-.046,.046]:cyl('chrome',.005,.073,.078,x,dy,6)
for y in [-.074,.074]:box('chrome',0,y,.032,.088,.009,.006)
cyl('alloy',.069,.081,.12)
for x in [-.029,.029]:
    cyl('rubber',.023,.12,.122,x)
    box('brass',x,0,.122,.043,.005,.004)
cyl('chrome',.003,.12,.209)
save('carb')
cyl('rubber',.014,0,.002)
cyl('chrome',.011,.002,.014,count=6)
cyl('rubber',.005,.014,.015)
save('hex')
ring('alloy',.064,.174,0,.009)
ring('rubber',.162,.17,.009,.013)
save('base')
lathe('paper',[(.161,.005),(.161,.052)],count=224,pleat=.007)
lathe('paper',[(.143,.052),(.143,.005)],count=224,pleat=.007)
for z in [0,.052]:ring('rubber',.14,.17,z,z+.005)
save('filter')
lathe('ember',[(0,0),(.173,0),(.174,.005),(.166,.014),(.12,.018),(.09,.015),(0,.017)])
for r in [.102,.14,.158]:ring('chrome',r-.003,r,.014,.019)
cyl('chrome',.018,.017,.02)
save('lid')
cyl('chrome',.009,0,.013,count=6)
for x in [-.014,.014]:box('chrome',x,0,.005,.016,.005,.011)
save('nut')
box('chrome',0,.006,.029,.024,.226,.012)
box('rubber',0,.074,.024,.034,.115,.022)
box('ember',0,.074,.046,.022,.092,.002)
cyl('chrome',.023,.024,.046,0,-.106)
cyl('rubber',.013,.046,.05,0,-.106)
cyl('chrome',.011,0,.024,0,-.106)
save('ratchet')
box('alloy',0,0,-.055,.92,1.41,.045)
box('rubber',0,0,-.028,.895,1.38,.023)
for x in [-.409,.409]:
    for y in [-.66,.66]:
        box('ember',x,y,-.89,.065,.065,.835)
        box('rubber',x,y,-.90,.075,.075,.024)
box('alloy',0,0,-.73,.84,1.34,.028)
for x in [-.418,.418]:box('ember',x,0,-.14,.04,1.33,.085)
for x in [-.223,.223]:
    for y in [-.45,0,.45]:
        box('alloy',x,y,-.027,.42,.42,.017)
        box('rubber',x,y,-.003,.427,.426,.003)
        for a in [-.19,.19]:
            for b in [-.19,.19]:
                box('brass',x+a,y+b,0,.025,.004,.001)
                box('brass',x+a,y+b,0,.004,.025,.001)
save('bench')




# Street 2V. Mount centres and cleaner register shared with the factory unit.
box('alloy',0,0,0,.205,.218,.012)
box('rubber',0,0,.012,.141,.141,.004)
box('alloy',0,0,.016,.137,.137,.047)
for x in [-.084,.084]:
    box('ember',x,0,.024,.031,.118,.053)
    box('chrome',x,0,.077,.033,.12,.004)
    for y in [-.048,.048]:
        cyl('brass',.005,.081,.086,x,y,6)
    for y in [-.027,-.009,.009,.027]:
        box('alloy',x*1.2,y,.03,.005,.005,.037)
for y in [-.076,.076]:
    box('brass',0,y,.031,.116,.015,.012)
    for x in [-.045,.045]:
        cyl('chrome',.009,.043,.053,x,y,6)
ring('chrome',.064,.069,.065,.12)
ring('ember',.068,.071,.109,.115)
for x in [-.031,.031]:
    lathe('alloy',[(.019,.063),(.026,.063),(.031,.114),(.028,.114),(.021,.094),(.019,.063)],x)
    cyl('rubber',.02,.063,.067,x)
    box('brass',x,0,.091,.042,.004,.004)
    lathe('brass',[(.005,.084),(.008,.084),(.008,.099),(.005,.099),(.005,.084)],x,count=24)
    cyl('brass',.004,.066,.126,x,.043,16)
cyl('chrome',.003,.063,.209)
save('sport')
box('alloy',.223,.902,-.054,.458,.424,.047)
box('ember',.223,.902,-.012,.453,.422,.010)
box('rubber',.223,.902,-.004,.415,.386,.004)
for x in [.045,.40]:
    box('chrome',x,.70,-.085,.025,.54,.032)
save('tray')

def pipe(mat, points, radius, sides=12):
    # A mitered ring at every bend keeps the tube continuous.
    p=np.array(points,dtype=float)
    def unit(a):
        return a/np.linalg.norm(a)
    last=None
    for i,center in enumerate(p):
        a=unit(p[max(1,i)]-p[max(0,i-1)])
        b=unit(p[min(len(p)-1,i+1)]-p[min(len(p)-2,i)])
        direction=unit(a+b)
        if last is None or abs(np.dot(axis,direction))>.9999:
            axis=np.eye(3)[np.argmin(abs(direction))]
        u=unit(np.cross(direction,axis))
        axis=unit(np.cross(u,direction))
        new=[center+radius*(cos(2*pi*j/sides)*u+sin(2*pi*j/sides)*axis) for j in range(sides)]
        if last is not None:
            for j in range(sides):
                tri(mat,last[j-1],new[j],last[j])
                tri(mat,last[j-1],new[j-1],new[j])
        last=new
def coupling(mat):
    cyl('rubber',.017,-.011,.012,count=20)
    cyl(mat,.015,-.008,.015,count=6)
    cyl('chrome',.008,.015,.017,count=16)
# Local origin is the fitting that the player touches.
coupling('brass')
pipe('chrome',[(0,0,0),(.036,.026,0),(.050,.054,-.002),(.050,.164,-.02),(.068,.228,-.042)],.006)
pipe('brass',[(.050,.085,-.007),(.050,.133,-.015)],.012)
save('fuel')
coupling('brass')
save('pump')
coupling('ember')
pipe('chrome',[(0,0,0),(.039,0,0),(.064,-.044,-.02),(.066,-.228,-.064)],.004)
pipe('brass',[(.026+.007*cos(i*pi/4),-.002-i*.0016,.007*sin(i*pi/4)) for i in range(81)],.0014,6)
box('alloy',.023,0,-.009,.055,.012,.008)
save('throttle')
coupling('blue')
pipe('rubber',[(0,0,0),(.035,-.012,.002),(.05,-.045,.003),(.045,-.084,-.006),(.026,-.134,-.022),(-.022,-.157,-.049),(-.09,-.169,-.061)],.0065)
save('vacuum')
# Carb-side nipples.
for x,y,z,mat in [(.132,.134,.072,'brass'),(.166,0,.047,'ember'),(.125,-.143,.052,'blue')]:
    pipe(mat,[(.062,y*.48,.058),(.10,y*.79,z),(x,y,z)],.006)
save('ports')
box('dark',-.22,.90,-.045,.42,.41,.035)
box('wood',-.22,.90,-.010,.41,.406,.012)
for y in [.77,1.03]:
    box('chrome',-.22,y,.003,.18,.018,.023)
save('hooks')

# The bay snaps to the player's chosen parking position. Grid remains the collision floor.
for i in range(4):
    for j in range(5):
        box('concrete',-2.25+2.035*i,-3.5+1.8*j,-.009,2.03,1.795,.015)
for x in [-1.34,1.34]:
    box('brass',x,0,.007,.05,6.32,.002)
for x in [-1.07,1.07]:
    for y in [-3.15,3.15]:
        box('brass',x,y,.007,.56,.05,.003)
for i in range(23):
    box('dark',-2.3+i*.21,-4.26,.007,.105,.17,.002)
box('dark',2.71,1.35,.007,1.30,2.40,.005)
for i in range(26):
    box('rubber',2.71,.25+i*.087,.012,1.23,.021,.002)
from garage import build_shop, exterior
exterior(box,cyl)
build_shop(box,cyl)
import finish13
finish13.trim(box,cyl,pipe)
save('garage')

def build_intakes(box, cyl, pipe, save):
    def gaps(c, L, s):  # solid spans along one axis between square bore openings
        e = [-L / 2] + [v for p in sorted(c) for v in (p - s / 2, p + s / 2)] + [L / 2]
        return [(e[i], e[i + 1]) for i in range(0, len(e), 2)]
    def flange(m, xs, ys, s):  # exact .205 x .218 carb pad, open bores, top at z=.108
        for a, b in gaps(xs, .205, s): box(m, (a + b) / 2, 0, .096, b - a, .218, .012)
        for x in xs:
            for a, b in gaps(ys, .218, s): box(m, x, (a + b) / 2, .096, s, b - a, .012)
    ports = (-.171, -.103, .103, .171)  # pairs between bolt sites y -.205,-.069 / .069,.205
    for name in ('iron', 'dual'):
        dual = name == 'dual'
        m, top, bore = ('alloy', 'chrome', 'dark') if dual else ('dark', 'dark', 'rubber')
        xs, ys, s = ((-.026, .026), (-.028, .028), .042) if dual else ((-.024, .024), (0,), .044)
        flange(top, xs, ys, s)
        pipe(m, [(-.096, -.103, .094), (.096, -.103, .094), (.096, .103, .094),
                 (-.096, .103, .094), (-.096, -.103, .094)], .006, 10)  # cast lip under pad
        for x in xs:
            for y in ys: cyl(bore, s * .42, .085, .1, x, y, 20)  # throats below openings
        if dual:  # split lower and upper decks with centre divider blade
            box(m, 0, 0, .035, .17, .2, .03)
            box(m, 0, 0, .065, .12, .16, .031)
            box(m, 0, 0, .04, .17, .006, .056)
        else:  # single rounded plenum
            box(m, 0, 0, .04, .15, .17, .056)
            for sx in (-1, 1): pipe(m, [(sx * .075, -.08, .068), (sx * .075, .08, .068)], .028, 16)
            for sy in (-1, 1): pipe(m, [(-.07, sy * .085, .068), (.07, sy * .085, .068)], .026, 16)
        pipe(m, [(-.14, 0, .012), (-.07, 0, .026), (.07, 0, .026), (.14, 0, .012)], .012, 12)  # heat crossover
        box(m, 0, -.11, .039, .036, .064, .037)
        cyl(m, .022, .03, .08, 0, -.14, 20)  # water outlet boss
        cyl('brass', .011, .08, .098, 0, -.14, 16)
        for sy in (-1, 1):
            for x in (-.05, .05): box(m, x, sy * .1, .02, .006, .04, .05)  # end ribs
        for sx in (-1, 1):
            box(m, sx * .15, 0, 0, .05, .472, .024)  # head rail
            box(m, sx * .1, 0, .024, .05, .008, .03)  # centre gusset clear of bolts
            for i, py in enumerate(ports):
                if dual and (i + (sx > 0)) % 2:  # upper plane runner crosses the divider
                    path = [(-sx * .03, py * .3, .08), (sx * .05, py * .55, .086), (sx * .1, py * .85, .068),
                            (sx * .135, py, .034), (sx * .15, py, .014)]
                elif dual:  # lower plane runner
                    path = [(sx * .04, py * .3, .058), (sx * .09, py * .7, .05), (sx * .125, py * .95, .034),
                            (sx * .15, py, .014)]
                else:
                    path = [(sx * .05, py * .35, .072), (sx * .085, py * .6, .07), (sx * .115, py * .92, .05),
                            (sx * .138, py, .028), (sx * .15, py, .014)]
                pipe(m, path, .015, 14)
                box(m, sx * .115, py * .9, .024, .04, .005, .02)  # web rib under runner
        save(name)

def build_quad(box,cyl,lathe,pipe,save):
    box('alloy',0,0,0,.205,.218,.012)                       # throttle base plate
    box('dark',0,0,.012,.15,.122,.003)                      # base gasket
    box('alloy',0,0,.015,.15,.12,.093)                      # main barrel body to z=.108
    box('alloy',0,0,.03,.158,.08,.06)                       # side metering block bulge
    lathe('alloy',[(0,.108),(.069,.108),(.069,.1185),(.0645,.1185),(.0645,.112),(0,.112)])  # air horn neck
    lathe('chrome',[(.0645,.1185),(.069,.1185),(.069,.12),(.0645,.12)])               # polished lip
    for sx in (-1,1):
        for sy in (-1,1):
            x,y=sx*.027,sy*.027
            lathe('dark',[(.0165,.112),(.019,.112),(.019,.1175),(.0165,.1175)],x,y,48)  # bore wall
            lathe('chrome',[(.019,.1155),(.0205,.1155),(.0205,.118),(.019,.118)],x,y,48)  # venturi rim
            cyl('dark',.0166,.1121,.1123,x,y,32)                                      # dark throat
            cyl('brass',.0042,.1123,.1182,x,y,16)                                     # booster
            lathe('brass',[(.0025,.1182),(.0045,.1182),(.0045,.1192),(.0025,.1192)],x,y,16)
            pipe('brass',[(x,y,.1165),(x+sx*.0165,y,.1165)],.0014,8)                  # booster arm
    cyl('alloy',.0085,.112,.1175,0,0,6)                     # stud boss
    cyl('chrome',.003,.112,.209,0,0,12)                     # threaded center stud
    for i in range(30): cyl('chrome',.0033,.17+i*.0013,.1706+i*.0013,0,0,12)  # thread crests
    for sy in (-1,1):
        yc=sy*.0805
        box('dark',0,sy*.0605,.02,.11,.001,.088)            # bowl gasket
        box('blue',0,yc,.022,.11,.038,.082)                 # anodized fuel bowl
        box('blue',0,yc,.104,.098,.032,.006)                # bowl cap
        for i in range(5): box('blue',-.04+i*.02,sy*.1015,.03,.006,.004,.066)  # ribs
        for x in (-.045,.045): cyl('chrome',.0045,.11,.1135,x,yc,6)            # bowl screws
        cyl('chrome',.007,.11,.117,0,yc,6)                  # needle seat nut
        cyl('chrome',.0035,.117,.1195,0,yc,12)              # adjust screw
        pipe('chrome',[(-.03,sy*.1015,.075),(-.03,sy*.1075,.075)],.005,6)      # sight plug
        pipe('brass',[(-.055,yc,.09),(-.061,yc,.09)],.0045,6)                  # inlet fitting
        for x in (-.065,.065): pipe('brass',[(x,sy*.06,.03),(x,sy*.069,.03)],.002,8)  # mixture screws
    pipe('chrome',[(-.061,-.0805,.09),(-.067,-.0805,.09),(-.067,.0805,.09),(-.061,.0805,.09)],.003)  # fuel crossover
    pipe('brass',[(-.067,0,.09),(-.074,0,.09)],.004,6)      # fuel tee
    cyl('blue',.012,.002,.022,-.03,-.08)                    # accelerator pump housing
    pipe('chrome',[(-.03,-.08,.01),(.03,-.08,.01),(.0754,-.06,.01)],.0015,8)  # pump arm rod
    for y in (.027,-.027): pipe('chrome',[(.075,y,.006),(.11,y,.006)],.0025,10)  # throttle shafts
    box('chrome',.1115,.027,.001,.003,.014,.046)            # primary lever
    box('chrome',.1115,-.027,.001,.003,.012,.03)            # secondary lever
    pipe('chrome',[(.114,.025,.036),(.114,-.025,.024)],.0015,8)  # mechanical secondary rod
    cyl('chrome',.0025,.036,.04,.114,.03,8)                 # ball stud
    box('alloy',.093,.07,.03,.046,.004,.016)                 # spring bracket
    pipe('chrome',[(.116+.003*((-1)**i),.027+i*.0018,.042+.003*((i%4)//2*2-1)) for i in range(24)],.0008,6)  # return spring
    pipe('brass',[(.1025,.012,.03),(.112,.012,.03)],.002,8)  # idle speed screw
    save('quad')

build_intakes(box,cyl,pipe,save)
build_quad(box,cyl,lathe,pipe,save)

# Paired intake ports and captive fastener holes on the bank seal.
# 0.17.0: ports follow the intake1100 castings, built on its own.
import seal170; seal170.build()

# Eight longer bays behind the main table share its bench reference.
box('wood',0,-1.895,-.057,.92,2.30,.051)
box('dark',0,-1.895,-.79,.86,2.24,.035)
for x in (-.404,.404):
    for y in (-2.99,-.80):
        box('blue',x,y,-.895,.065,.065,.838)
        box('rubber',x,y,-.9,.08,.08,.018)
    box('blue',x,-1.895,-.123,.065,2.23,.066)
for x in (-.223,.223):
    for y in (-1.04,-1.61,-2.18,-2.75):
        box('rubber',x,y,-.006,.422,.54,.006)
        for a in (-.19,.19):
            for b in (-.25,.25):
                box('brass',x+a,y+b,0,.025,.004,.001)
                box('brass',x+a,y+b,0,.004,.025,.001)
save('annex')

import rackart, sparkart, garage9, stand9
def centered(k,x,y,z,w,d,h):
    box(k,x,y,z-h*.5,w,d,h)
rackart.build(centered,cyl,save)
sparkart.build(centered,cyl,save)
garage9.build(box,cyl,save)
stand9.build(box,cyl,save,pipe,tri)
pipe('blue',[(0,0,0),(0,1,0)],.005,10)
save("lead")
cyl("rubber",.014,0,.038,count=16)
cyl("brass",.0145,.026,.031,count=16)
save("boot")

# Automatic deep plug socket. Model axis passes through contact point.
cyl('chrome',.017,0,.075,count=12)
cyl('dark',.0172,.05,.056,count=24)
cyl('chrome',.009,.075,.159,count=16)
cyl('alloy',.018,.153,.18,count=24)
box('chrome',0,.067,.159,.012,.12,.014)
box('rubber',0,.146,.155,.024,.096,.022)
box('red',0,.105,.154,.025,.008,.024)
save("deepSocket")

import train10, tray10, covers10
for module in (train10,tray10,covers10):
    module.build(box,cyl,save,pipe)

import cam13
cam13.build(tri,save)
import heads11,drive11,retail11
for module in (heads11,drive11,retail11):
    module.build(box,cyl,save,pipe)
box('wood',0,0,.871,1.32,.63,.058)
for x in (-.58,.58):
    for y in (-.24,.24):box('blue',x,y,0,.064,.064,.871)
    box('dark',x,0,.1,.068,.5,.04)
box('blue',0,.23,.38,1.18,.03,.13)
finish13.desk(centered,cyl)
save('desk')
import laptop12
laptop12.build(tri,box,cyl,pipe,save)

import crank12,piston12,sump12
crank12.build(centered,cyl,save,pipe,tri)
piston12.rods(centered,cyl,save,tri)
for module in (piston12,sump12):
    module.build(centered,cyl,save,pipe)

import tools13,lamp13,bench13
for module in (tools13,lamp13,bench13):
    module.build(centered,cyl,save,pipe)
finish13.extras(centered,cyl,save,pipe)

import cell100
cell100.build(centered,cyl,pipe,tri,save)

# Build complete display engines from the same local meshes used during assembly.
from xml.etree import ElementTree as ET
def join_part(part,x=0,y=0,z=0,sign=1,aged=False,reflect=False):
    root=ET.parse(out/f'stg_{part}.dae')
    pos,nrm=[np.fromstring(a.text,sep=" ").reshape(-1,3) for a in root.findall('.//{*}float_array')]
    start=len(verts)
    scale=np.array([sign,1 if reflect else sign,1])
    verts.extend(pos*scale+[x,y,z])
    normals.extend(nrm*scale)
    for group in root.findall('.//{*}triangles'):
        k=group.get('material')
        if aged:k={'stg_ember':'stg_walnut','stg_chrome':'stg_alloy','stg_alloy':'stg_ash','stg_red':'stg_dark'}.get(k,k)
        ids=np.fromstring(group.find('{*}p').text,dtype=int,sep=" ")[::2]
        if reflect and sign<0:ids=ids.reshape(-1,3)[:,::-1].reshape(-1)
        faces.setdefault(k,[]).extend((ids+start).tolist())
import casting035
casting035.build(verts,normals,box,cyl,pipe,tri,lathe,save)
import engine300
engine300.build(join_part,save,box,cyl,lathe,pipe,tri)
join_part('longblock',aged=True)
save('yardBlock')
for used in (False,True):
    def fit(*a):join_part(*a,aged=used)
    fit('longblock');fit('sump',0,0,-.49)
    fit('dual',0,0,-.108);fit('quad')
    fit('cap',0,-.315,-.013);fit('dist',0,-.315,-.118)
    for k,y,z in [('timingCover',.314,-.21),('waterPump',.36,-.21),('balancer',.36,-.379),('belt',.36,-.21)]:
        fit(k,0,y,z)
    # Close the display pulley faces, with belt on the shared groove.
    for z,r in [(-.21,.057),(-.379,.064)]:
        for j in range(36):
            def rim(i):return r*cos(i*pi/18),.411,z+r*sin(i*pi/18)
            tri('dark',(0,.411,z),rim(j+1),rim(j))
    for side in (-1,1):
        start=len(verts)
        fit('head2',0,0,.004,side)
        fit('cover',0,0,.097,side)
        for j in range(4):fit('hex',side*.055,(j-1.5)*.16,.199)
        casting035.tilt(verts,normals,start,side)
        join_part('header',side*.238,0,-.237,side,aged=used,reflect=True)
        for j in range(4):
            y=(j-1.5)*.137
            pipe('rubber' if used else 'red',[(side*.04,-.31,.047),(side*(.115+j*.024),-.318,.071),(side*(.25+j*.012),y-.049,.033),(side*.321,y,-.029),(side*.321,y,-.16)],.006,8)
    save('donorV8' if used else 'crateV8')

import garage200
garage200.build(centered,cyl,pipe,save,ring,lathe,tri)

import cart035
cart035.build(save,box,cyl,pipe)

import maintenance400
maintenance400.build(save,box,cyl,pipe)
# Follow with dress400.py and native400.py to bake finish and vehicle variants.
