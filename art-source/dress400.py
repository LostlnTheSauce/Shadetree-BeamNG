"""Workshop finish swatches and 353 dress-up meshes. Run after models.py."""
from pathlib import Path
from math import pi,cos,sin
import numpy as np, json,re
out=Path('mod/art/shapes/shadetree_grant')
src=Path('models.py').read_text(encoding='utf8')
exec(src[src.index('verts=[]'):src.index("box('alloy',0,0,0,.205")])
exec(src[src.index("def pipe(mat"):src.index('last=new',src.index("def pipe(mat"))+8])
materials=json.loads((out/'main.materials.json').read_text())
for i,(r,g,b) in enumerate([(.46,.052,.028),(.79,.31,.028),(.018,.128,.48),(.018,.022,.025),(.57,.57,.56),(.05,.38,.205)],1):
    k='stg_paint'+str(i)
    materials[k]=dict(name=k,mapTo=k,version=1.5,Stages=[dict(baseColorFactor=[r,g,b,1],metallicFactor=.42,roughnessFactor=.26),{},{},{}])
    materials[k]['class']='Material'
(out/'main.materials.json').write_text(json.dumps(materials,indent=2))
def variant(old,new,changes,transform=None):
    s=(out/f'stg_{old}.dae').read_text().replace('stg_'+old+'"','stg_'+new+'"').replace('stg_'+old+'_mesh','stg_'+new+'_mesh')
    for a,b in changes.items():
        s=s.replace('material="stg_'+a+'"','material="stg_'+b+'"')
    if transform:
        def edit(m):
            v=np.fromstring(m.group(2),sep=' ').reshape(-1,3);transform(v)
            return m.group(1)+' '.join('%.7g'%n for n in v.flatten())+m.group(3)
        s=re.sub('(<float_array [^>]*>)([^<]*)(</float_array>)',edit,s,count=1)
    # Include bindings for any additional materials in the remapped mesh.
    for k in set(changes.values()):
        if 'symbol="stg_'+k+'"' in s:continue
        for tag,newtag in [('library_effects','effect'),('library_materials','material'),('technique_common></bind_material','instance_material')]:
            if newtag=='effect':a=f'<effect id="stg_{k}_fx"><profile_COMMON><technique sid="common"><lambert><diffuse><color>0.6 0.6 0.6 1</color></diffuse></lambert></technique></profile_COMMON></effect>'
            elif newtag=='material':a=f'<material id="stg_{k}_mat" name="stg_{k}"><instance_effect url="#stg_{k}_fx"/></material>'
            else:a=f'<instance_material symbol="stg_{k}" target="#stg_{k}_mat"/>'
            s=s.replace('</'+tag+'>',a+'</'+tag+'>')
    (out/f'stg_{new}.dae').write_text(s)
def valve_shell(c,h):
    prev=None
    for x,y,r,z in [(.071,.297,.022,0),(.071,.297,.022,.008),(.066,.29,.024,.012),(.064,.288,.024,h-.021),(.062,.286,.024,h-.011),(.056,.28,.021,h-.004),(.047,.271,.019,h)]:
        ring=[]
        for i,(sx,sy) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]):
            for j in range(7):
                a=pi*(i+j/6)/2
                ring.append((sx*(x-r)+r*cos(a),sy*(y-r)+r*sin(a),z))
        for j,b in enumerate(ring):
            if prev:
                tri(c,prev[j-1],prev[j],b)
                tri(c,prev[j-1],b,ring[j-1])
        prev=ring
    for j,b in enumerate(ring):tri(c,ring[j-1],b,(0,0,h))
    for j in range(-2,3):box(c,.017*j,0,h,.006,.49,.003)
    cyl('rubber',.03,h+.001,h+.008,0,.14,24)
    lathe('chrome',[(.025,h+.008),(.032,h+.015),(.032,h+.042),(.029,h+.045),(0,h+.045)],0,.14,32)
    cyl('dark',.029,h+.012,h+.016,0,.14,32)
    for j in range(6):
        a=j*pi/3
        cyl('nickel',.005,h+.044,h+.046,.024*cos(a),.14+.024*sin(a),10)

for i in range(1,7):
    c='paint'+str(i)
    for m,old in [('longblock',['ember']),('cap',['red']),('lead',['blue']),('boot',['blue']),('cover',['ember','oxblood'])]:
        variant(m,m+'P'+str(i),{k:c for k in old})
    cyl(c,.033,.009,.149,count=24);cyl('nickel',.034,0,.01,count=24)
    cyl('ivory',.0335,.041,.093,count=24);cyl('dark',.034,.076,.088,count=24)
    lathe('nickel',[(.033,.148),(.033,.155),(.017,.166),(.008,.166),(0,.167)],count=24)
    cyl('dark',.008,.165,.177,count=12)
    save('spraycanP'+str(i))
    for style in (1,4):
        h=.097 if style==1 else .124
        box('rubber',0,0,-.006,.139,.593,.008)
        box('nickel',0,0,.001,.141,.597,.006)
        if style==1:valve_shell(c,h)
        else:
            box(c,0,0,.006,.126,.581,h-.02)
            box(c,0,0,h-.014,.111,.566,.014)
        for j in [-1,1]:
            if style==1:box(c,.036*j,0,h,.007,.49,.004)
            else:box('alloy',.05*j,0,h-.004,.009,.56,.006)
        for j in range(4):cyl('nickel',.008,h,h+.003,.052,(j-1.5)*.16,6)
        cyl('nickel',.022,h,h+.022,0,-.22,18);cyl('dark',.019,h+.022,h+.024,0,-.22,18)
        box('dark',0,0,h,.045,.126,.002)
        for j in range(3):box('ivory',0,.032*(j-1),h+.002,.023,.012,.002)
        save('coverS'+str(style)+'P'+str(i))
    for s in (-1,1):
        for j in range(4):
            y=(j-1.5)*.137
            points=[(.026*s,-.315,.046),(.102*s,-.315,.051),((.275+j*.012)*s,-.328,.019+j*.009),((.33+j*.011)*s,-.278,-.019+j*.008),((.356+j*.011)*s,y-.045,-.061+j*.008),(.385*s,y,-.172),(.255*s,y,-.209)]
            pipe(c,points,.0047,8);pipe('rubber',points[-2:],.009,8)
    save('loomP'+str(i))
variant('cover','coverChrome',{'oxblood':'chrome','ember':'chrome'})
variant('lid','lidChrome',{'ember':'chrome'})
variant('filter','filterOpen',{'paper':'oxblood'})
for k in ['iron','dual']:variant(k,k+'Bright',{'dark':'chrome','alloy':'chrome'})
for k in ['auxIron','auxShort','auxLong']:
    for end in ['','Left']:variant(k+end,k+end+'Ceramic',{'ash':'ivory','nickel':'ivory','chrome':'ivory'})
# Air cleaner, breather, two hose clamps and formed steel fuel feed.
lathe('chrome',[(0,0),(.164,0),(.164,.004),(.15,.009),(.051,.012),(0,.012)],count=40)
for i in range(12):
    a=i*pi/6
    cyl('dark',.006,.009,.011,.123*cos(a),.123*sin(a),10)
save('lidOpen')
# Fuel is modeled by the dedicated feed and pump. Keep the breather separate.
pipe('rubber',[(-.255,-.163,-.05),(-.239,-.168,-.006),(-.19,-.151,.014),(-.126,-.13,.012),(-.078,-.094,-.015)],.008,10)
for j in range(1):
    cyl('nickel',.018,-.074,-.039,-.255,-.163,24)
    cyl('dark',.019,-.048,-.045,-.255,-.163,24)
save('pcv400')


variant('lid','lidBlack',{'ember':'dark','nickel':'dark'})

# Wide detachable funnel for filling an open engine on the stand.
lathe('ember',[(.012,-.18),(.017,-.07),(.077,-.015),(.077,.004),(.072,.004),(.072,-.012),(.013,-.066),(.009,-.18),(.012,-.18)],count=32)
lathe('dark',[(.077,-.009),(.079,-.009),(.079,-.005),(.077,-.005)],count=32)
save('m4funnel')
