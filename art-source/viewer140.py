"""Bake store thumbnails and only the supplemental laptop geometry.
Run python viewer140.py [waterPump ...] from the repository root after art changes.
Requires Pillow and Node. Existing resident models use the same geometry in both views.
"""
from pathlib import Path
import json, math, subprocess, sys
from PIL import Image
from viewer500 import ASSETS, TARGET, mesh

UI=TARGET.parent
OUT=UI/'store140'
OUT.mkdir(exist_ok=True)
KEYS="""
at060ATF at060Filter at060Pack at060Pan at060Pump at060Valve auxAlternator auxBelt auxClutch auxFan auxFuel
auxIron auxLong auxPulley auxPump auxRace auxShort auxStarter base belt camshaft camshaft2 camshaft3 camshaft4
camshaft5 carb cb065Float cb065Jets cb065Pump cb065Seal cb065Valve chain coil120 conrod conrod600 cool550Core
cool550CoverSeal cool550Wax crankSeal dual efiBody120 efiFilter120 efiHarness120 efiO2120 efiPump120
efiRacePack120 efiRacePump120 efiReg120 efiScreen120 element120 elementRace120 filter free130ground
free130positive head1 head2 head3 headSeal header inlet9002 inlet9003 inlet9004 inlet9005 inlet9006 iron lid
lifterPair140 m4battery1 m4battery2 m4electricFan2 m4electricPump2 m4fuelFilter1 m4fuelFilter2
m4lowerHoseFree150 m4radiator1 m4radiator2 m4radiator4 m4regulator1 m4regulator2 m4thermostat1 m4thermostat2
m4upperHoseFree150 mainsSet mountL180 mountR180 oilFilter oilPump p12blanket p12gauge p12heater p12prog p12purge p12safety
p5bottle p5switch piston pit1401 pit1402 pit1403 pit1404 plug plugs140 pushLoose530 quad r50_rearBar r6Belt
r6Case1Kit140 r6Case2Kit140 r6Case3Kit140 r6Crank1 r6Crank2 r6Snout1 r6Snout2 r6Snout3 r6Snout4 r6axle1 r6box1
r6box2 r6box3 r6caliper1 r6caliper2 r6cylinder1 r6disc1 r6disc2 r6drum1 r6drum2 r6drum3 r6hose1 r6hub1
r6knuckle1 r6leaf1 r6leaf2 r6leaf3 r6lower1 r6master1 r6pad1 r6pad2 r6pad3 r6pad4 r6rearHose1 r6rearHub1
r6rearShock1 r6rearShock2 r6rearShock3 r6rearShock4 r6rearShock5 r6rearShock6 r6rearShock7 r6rearShock8
r6shock1 r6shock2 r6shock3 r6shock4 r6shoe1 r6shoe2 r6shoe3 r6shoe4 r6spring1 r6spring2 r6spring3 r6spring4
r6sway1 r6sway2 r6sway3 r6tie1 r6tire r6upper1 r80bearing r80pivots rebuild140 ringPack rocker rodCap
rotating140 rotatingLong140 seal spacer120 sport spring springPair140 sump sumpSeal timingSeal trayBase160
turbo62130 turbo76130 turbo88130 turboCool130 turboDial130 turboDrain130 turboDump130 turboHot130
turboValve130 u5bearing1 u5bell1 u5clutch1 u5clutch2 u5clutch3 u5clutch4 u5converter1 u5converter2
u5converter3 u5diff1 u5diff2 u5diff3 u5flywheel1 u5flywheel2 u5flywheel3 u5gearbox1 u5gearbox2 u5gearbox3
u5gearbox4 u5gearbox5 u5gearbox6 u5jointKit068 u5pipes1 u5pipes2 u5pressure1 u5pressure2 u5ratio273 u5ratio283
u5ratio308 u5ratio323 u5ratio337 u5ratio355 u5ratio373 u5ratio390 u5ratio410 u5ratio430 u5ratio456 u5ratio488
u5ratio513 u5runner u5shaft1 u5shaft2 u5tube1603 u5wheel1 u5wheel2 u5wheel3 u5wheel4 u5wheel5 u5wheel6 vac900
valve waterPump wet140
""".split()
KITS={
    'rotating140':'crankshaft conrod piston',
    'rotatingLong140':'crankshaft conrod600 piston',
    'springPair140':'spring spring','lifterPair140':'lifter lifter',
    'rebuild140':'cb065Float cb065Pump cb065Valve cb065Seal cb065Seal',
    'wet140':'p5bottle p5plate p5lineLoose120 p5switch p5blue p5red p5feedT',
    'plugs140':('plug '*8).strip()
}
for i in (1,2,3):
    KITS[f'r6Case{i}Kit140']=f'r6Case{i} r6Base r6Crank1 r6Snout{3 if i==3 else 1} r6Belt1{3 if i==3 else 1} r6Idler r6Adapter r6Scoop'+(' r6Front r6Rail' if i!=3 else '')

def merge(dest,m,dx,dy,size):
    # Lay out kit contents in individual bays, scaling for readability.
    lo,hi=zip(*[(min(a),max(a)) for a in zip(*m['v'])])
    scale=size/max(b-a for a,b in zip(lo,hi))
    base=len(dest['v'])
    for p in m['v']:
        x,y,z=[(v-(a+b)/2)*scale for a,b,v in zip(lo,hi,p)]
        dest['v'].append([round(x+dx*.471-dy*.368),round(y+dx*.882+dy*.196),round(z-dy*.909)])
    for key,ids in m['f'].items():
        dest['f'].setdefault(key,[]).extend(i+base for i in ids)

def pit(name):
    # The four pit installations have no loose asset. Use catalog models
    # of the installed hardware. The native rear bar uses its profile envelope.
    v,f=[],{}
    def shape(x,y,z,r,h,mat,n=20,axis=2,depth=None):
        indices=f.setdefault(mat,[])
        base=len(v)
        for end in (-.5,.5):
            for i in range(n):
                a=2*math.pi*(i+.5)/n
                u,w=math.cos(a)*r,math.sin(a)*(depth or r)
                pos=((end*h,u,w),(u,end*h,w),(u,w,end*h))[axis]
                v.append([round((a+b)*1000) for a,b in zip((x,y,z),pos)])
        for i in range(n):
            j,k=base+i,base+(i+1)%n
            indices.extend([j,k,k+n,j,k+n,j+n])
            if 0<i<n-1:indices.extend([base,j,k,base+n,j+n,k+n])
    def box(x,y,z,w,d,h,m):
        shape(x,y,z,w/1.414,h,m,4,depth=d/1.414)
    if name=='pit1401' or name=='pit1404':
        box(0,0,0,36,50,25,'alloy')
        for side in (-1,1):
            shape(0,side*28,0,10,9,'brass',6,1)
            shape(0,side*34,0,7,7,'brass',20,1)
            shape(0,side*38,0,4,.5,'phosphate',20,1)
        if name=='pit1401':
            shape(0,0,33,19,43,'blue')
            for z in (14,53):shape(0,0,z,20,4,'chrome')
            shape(0,0,58,9,7,'brass',6)
            box(-14,0,43,17,12,12,'rubber')
        else:
            shape(0,0,19,11,14,'brass',6)
            shape(0,0,35,19,21,'phosphate')
            for i in range(16):shape(18*math.cos(i*.3927),18*math.sin(i*.3927),35,2,20,'rubber')
            shape(0,0,46,13,2,'red')
    elif name=='pit1402':
        box(0,0,0,75,135,6,'phosphate')
        box(0,0,16,65,116,30,'red')
        box(0,0,32,58,97,4,'phosphate')
        for i in range(-4,5):box(0,i*10,35,55,3,4,'steel807')
        for side in (-1,1):
            box(side*15,60,15,23,14,19,'rubber')
            for j in (-1,0,1):shape(side*15+6*j,69,15,2,7,'brass',12,1)
        box(0,0,38,33,41,3,'rubber')
        for i in (-1,1):shape(0,i*10,41,7,5,'ivory')
    elif name=='pit1403':
        for side in (-1,1):
            box(100*side,0,0,52,600,52,'blue')
            box(100*side,-210,33,95,126,14,'steel807')
            shape(100*side,255,55,26,63,'rubber')
            for a in (-1,1):shape(100*side+35*a,-210,52,9,42,'brass',6)
    else:
        shape(0,0,0,14,1044,'blue',24,0)
        for side in (-1,1):
            shape(520*side,176,0,14,380,'blue',24,1)
            shape(362*side,0,0,31,62,'rubber',20,0)
            shape(362*side,0,0,35,40,'alloy',20,0)
            shape(520*side,352,0,20,38,'chrome',20,2)
    return {'v':v,'f':f}

resident={}
for filename in ('geometry.js','geo500.js'):
    resident.update(json.loads((UI/filename).read_text().split('=',1)[1].strip().rstrip(';')))
def model(name):
    if name.startswith('pit140') or name=='r50_rearBar':return pit(name)
    if name in KITS:
        group=KITS[name].split()
        m={'v':[],'f':{}}
        cols=len(group) if len(group)<=4 else 3 if len(group)==5 else 4 if len(group)<=8 else 5
        for i,k in enumerate(group):
            merge(m,model(k),(i%cols)*105000,(i//cols)*101000,93000)
        return m
    if name in resident:return resident[name]
    return mesh(ASSETS/f'stg_{name}.dae',name)
render="""
const fs=require('fs')
const src=fs.readFileSync('mod/ui/modModules/shadetree12/viewer.js','utf8').replace('export function','function')
const draw=new Function(src+';return mountViewer')()
const ctx={createImageData:(w,h)=>({data:new Uint8ClampedArray(w*h*4)}),putImageData(frame){process.stdout.write(Buffer.from(frame.data))}}
draw({dataset:{part:process.argv[1]},getContext:()=>ctx},JSON.parse(fs.readFileSync(0,'utf8')))
"""
keys=sys.argv[1:] or KEYS
for key in keys:
    assert key.isidentifier()
    m=model(key)
    raw=json.dumps(m,separators=(',',':')).encode('ascii')
    if key not in resident:(OUT/(key+'.json')).write_bytes(raw)
    pixels=subprocess.run(['node','-e',render,key],input=raw,capture_output=True,check=True).stdout
    img=Image.frombytes('RGBA',(1000,520),pixels)
    assert img.getbbox(),key
    img=img.crop(img.getbbox())
    img.thumbnail((320,210),Image.Resampling.LANCZOS)
    img.save(OUT/(key+'.png'),optimize=True)
print('Rendered',len(keys),'catalog models')
