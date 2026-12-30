"""Body-shop props and native race blades. Original geometry in metres.
Dimensions and mount node IDs checked against Barstow. No game assets read or exported.
"""
from pathlib import Path
exec(Path('undercar500.py').read_text(encoding='utf8').split('def wheel(')[0])

def rotate(axis,angle,start=0,offset=(0,0,0)):
    mat=np.eye(3)
    i,j=(axis+1)%3,(axis+2)%3
    mat[i,i]=mat[j,j]=cos(angle)
    mat[i,j]=sin(angle)
    mat[j,i]=-sin(angle)
    verts[start:]=list(np.array(verts[start:])@mat+offset)
    normals[start:]=list(np.array(normals[start:])@mat)

def rail(mat,x0,x1,y0,y1,z0,z1,h):
    # Sloped stamped-metal section.
    p=[(x,y,z+t) for t in (0,h) for x,y,z in ((x0,y0,z0),(x1,y0,z0),(x1,y1,z1),(x0,y1,z1))]
    for i,j,k,l in [(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]:
        tri(mat,p[i],p[j],p[k]);tri(mat,p[i],p[k],p[l])

# Captive hex bolt, zinc plated flange, dark witness on top.
cyl('dark',.005,-.022,.0005,count=12)
cyl('nickel',.011,.0005,.0025,count=20)
cyl('alloy',.0085,.0025,.009,count=6)
cyl('nickel',.0076,.009,.0095,count=6)
box('dark',0,.003,.0095,.001,.004,.0004)
save('coach120fastener')
for name,length in [('hoodLeaf291',.137),('panelLeaf291',.063)]:
    box('dark',0,0,-.013,.041,length,.025)
    box('alloy',0,0,-.0015,.036,length-.003,.003)
    for side in (-1,1):
        box('dark',side*.016,0,.001,.003,length-.006,.002)
    save(name)
box('dark',0,.064,-.029,.055,.189,.028)
box('nickel',0,.091,-.021,.036,.091,.02)
box('alloy',0,.141,-.083,.049,.034,.081)
save('coach120foot')
# Body rack scale head
box('dark',0,0,0,.33,.19,.04)
box('alloy',0,0,.04,.052,.052,1.05)
box('denim',0,0,.99,.38,.112,.225)
box('nickel',0,-.059,1.009,.35,.012,.181)
box('dark',0,-.068,1.057,.316,.009,.112)
for i,col in enumerate(('ember','ivory','glow')):
    box(col,.10*(i-1),-.07,1.022,.068,.012,.022)
# Active 7-segment display, with a little lb legend at right.
for x in (-.115,-.057,0,.058):
    for j in range(3):box('rubber',x,-.073,1.074+j*.034,.038,.002,.004)
    for j in (-.021,.021):box('rubber',x+j,-.073,1.076,.004,.002,.064)
for x in [.098,.113]:
    box('ivory',x,-.074,1.082,.003,.004,.032)
box('ivory',.128,-.074,1.082,.003,.004,.016)
for z in (1.082,1.098):box('ivory',.120,-.074,z,.014,.004,.003)
save('coach120scale')
box('glow',0,0,-.0025,.038,.004,.005)
save('coach160litH')
box('glow',0,0,-.014,.005,.004,.028)
save('coach160litV')

for i in range(1,5):
    # Wide rolled edges, underbracing, cowl or twin scoops, real opening in blower hood
    for x in (-.65,.65):box('blue',x,0,0,.024,1.326,.032)
    for s in (-1,1):
        x=.44*s
        box('dark',x,0,0,.053,1.296,.023)
        box('nickel',x,-.575,0,.075,.159,.027)
        for y in (-.615,-.53):cyl('alloy',.013,-.005,.001,x,y,10)
    for j in range(10):
        y0,y1=(j-5)*.133,(j-4)*.133
        h=lambda y: .027+.039*(1-(y/.678)**2)
        for a,b in ((-.65,-.23),(-.23,.23),(.23,.65)):
            if i==3 and a==-.23 and 2<=j<7:continue
            rail('blue',a,b,y0,y1,h(y0),h(y1),.021)
    for s in (-1,1):box('nickel',s*.654,0,.032,.011,1.31,.008)
    if i==2:
        rail('blue',-.271,.271,-.64,.52,.149,.06,.029)
        for x in (-.252,.252):rail('blue',x-.018,x+.018,-.64,.52,.065,.047,.069)
        box('dark',0,-.62,.057,.478,.02,.093)
    if i==4:
        for x in (-.32,.32):
            rail('blue',x-.119,x+.119,-.26,.39,.076,.118,.016)
            box('dark',x,.38,.071,.219,.036,.048)
    save('coach120hood'+str(i))

rail('blue',-.654,.654,-.205,.205,.237,.394,.027)
box('blue',0,-.21,.008,1.30,.043,.253)
box('nickel',0,-.233,.189,1.275,.015,.017)
for x in (-.53,.53):rail('dark',x-.02,x+.02,-.202,.206,.203,.362,.038)
save('coach120deck')
for s,k in ((1,'R'),(-1,'L')):
    box('blue',0,0,0,.094,1.263,.591)
    box('denim',0,0,.591,.106,1.261,.04)
    box('nickel',s*.049,0,.613,.015,1.25,.012)
    box('dark',-s*.055,0,.063,.036,1.19,.497)
    box('ash',-s*.086,.035,.337,.044,.543,.047)
    box('chrome',s*.059,-.46,.491,.032,.18,.027)
    box('chrome',s*.05,0,.084,.011,1.248,.015)
    save('coach120door'+k)
    for j in range(32):
        y=(j-15.5)*.048
        h=.11+.326*max(0,1-((y-.144)/.428)**2)**.5 if y>-.31 else 0
        top=.652-.082*((y+.74)/1.58)**3
        box('blue',0,y,h,.053,.048,top-h)
        box('denim',-s*.068,y,top-.02,.161,.048,.021)
        box('nickel',s*.029,y,h,.014,.048,.016)
    box('paper',s*.027,.633,.278,.012,.112,.056)
    save('coach120wing'+k)
for name,w,race in [('seat',.511,False),('bucket',.478,True),('bench',1.268,False)]:
    for s in (-1,1):
        box('nickel',s*w*.385,0,0,.039,.545,.035)
        box('dark',s*w*.385,0,.034,.055,.498,.064)
    box('rubber',0,0,.092,w,.523,.119)
    box('ash',0,0,.19,w*.872,.504,.044)
    for j in range(12):
        box('dark',w*(j-5.5)/14,0,.222,w/15,.486,.021)
    pos=len(verts)
    box('rubber',0,0,0,w,.123,.541)
    box('ash',0,.072,.015,w*.83,.046,.478)
    for j in range(12):
        box('dark',w*(j-5.5)/14,.095,.028,w/15,.021,.458)
    for s in (-1,1):
        box('denim' if race else 'rubber',s*w*.44,.062,0,w*.118,.26 if race else .129,.467)
        box('nickel',s*w*.49,.011,0,.015,.05,.138)
    if race:
        box('rubber',0,0,.518,.268,.115,.193)
        for x in (-.096,.096):box('ember',x,.109,.393,.061,.015,.057)
    rotate(0,.22,pos,(0,-.245,.16))
    save('coach120'+name)

vehicle=Path('mod/vehicles/barstow')
parts={}
def blade(race):
    for j in range(24):
        x=(j-11.5)*.075
        y=-.096*(x/.9)**6
        box('dark' if race else 'chrome',x,y,.008,.075,.095,.151)
        box('ash' if race else 'nickel',x,y,.159,.075,.101,.017)
        box('denim' if race else 'rubber',x,y+.049,.067,.075,.013,.036)
        box('dark',x,y,0,.075,.112,.019)
    for x in (-.511,.511):
        box('alloy',x,-.086,.029,.08,.124,.091)
        box('nickel',x,.059,.064,.026,.008,.027)
for i in (1,2,3):
    blade(i==3)
    if i==2:
        for x in (-.408,.408):box('rubber',x,.047,.023,.068,.057,.184)
    save('coach120blade'+str(i))

# body186.py replaces the blade3 and race meshes written here. Run it afterwards.
# Lightweight non-structural competition blades. Eight 1.2 kg contact nodes on
# two triangulated rails. Stock fenders, grilles and attachment points untouched.
native_materials={}
for side,sign,z0,y0 in [('F',-1,.339,-2.185),('R',1,.355,2.623)]:
    name='coach120race'+side
    blade(True)
    rotate(2,pi if sign<0 else 0,offset=(0,y0,z0))
    save(name)
    path=out/('stg_'+name+'.dae')
    model=path.read_text().replace('stg_','stg120_')
    (vehicle/('stg120_'+name+'.dae')).write_text(model)
    for old,mat in materials.items():
        new=old.replace('stg_','stg120_')
        if new in model:native_materials[new]=dict(mat,name=new,mapTo=new)
    mesh='stg120_'+name
    group='stg120Blade'+side
    nodes=[['id','posX','posY','posZ'],dict(nodeWeight=1.2,nodeMaterial='|NM_PLASTIC',group=group,collision=True,selfCollision=False,frictionCoef=.48)]
    beams=[['id1:','id2:'],dict(beamSpring=480000,beamDamp=41,beamDeform=5500,beamStrength=14000)]
    for index,x in enumerate((-.835,-.32,.32,.835)):
        suffix='r' if x<0 else 'l'
        anchors=['s5'+suffix*i for i in (1,2,3)] if side=='F' else ['b9'+suffix*2,'tb4'+suffix,'b8'+suffix*2]
        for h in (0,1):
            node=group+str(index*2+h)
            nodes.append([node,x,round(y0+sign*(.034 if abs(x)<.6 else -.018),3),round(z0+.012+h*.142,3)])
            for idx in range(index*2+h):
                if idx>=index*2-2:beams.append([node,group+str(idx)])
            for anchor in anchors:beams.append([node,anchor])
    parts['stg120_race_'+side]=dict(slotType='barstow_bumper_'+side,information=dict(authors='Shadetree',name='Race bumper, '+('front' if side=='F' else 'rear'),value=320),flexbodies=[['mesh','[group]:','nonFlexMaterials'],[mesh,[group]]],nodes=nodes,beams=beams)
(vehicle/'stg120_blades.jbeam').write_text(json.dumps(parts,indent=2))
(vehicle/'stg120_blades.materials.json').write_text(json.dumps(native_materials,indent=2))
