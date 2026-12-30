"""Impact variants. ../render143/runtime/python.exe wreck170.py
Use the 353 kit and original part dimensions, including factory and upgrade fittings.
Deformed stock meshes preserve their local sockets. Detail meshes in millimetres."""
exec(open('kit160.py').read())
rng=random.Random(170)
def split_core(p,n):
    # The 1.6.0 core has horizontal sheet fins and separate vertical
    # tubes. Give the long strips enough sections to bend together.
    parts=[]
    for tri in np.concatenate([p,n],axis=2):
        if np.max(np.abs(tri[:,2]))>161:
            parts.append(tri)
            continue
        if np.ptp(tri[:,0])>400:
            axis,cuts=0,(-105,-25,13,51,78,100,122,148,186,227,280)
        elif np.ptp(tri[:,2])>285 and -225<tri[0,0]<325:
            axis,cuts=2,(-130,-90,-60,-30,0,30,60,90,130)
        else:
            parts.append(tri)
            continue
        poly=list(tri)
        def append(face):
            for k in range(1,len(face)-1):
                parts.append(np.stack([face[0],face[k],face[k+1]]))
        for cut in cuts:
            a=[];b=[]
            for k,v in enumerate(poly):
                u=poly[k-1]
                if (u[axis]-cut)*(v[axis]-cut)<0:
                    mid=u+(v-u)*((cut-u[axis])/(v[axis]-u[axis]))
                    a.append(mid);b.append(mid)
                if v[axis]<=cut:a.append(v)
                if v[axis]>=cut:b.append(v)
            append(a);poly=b
        append(poly)
    return np.split(np.stack(parts),2,axis=2)
def bent(key,warp):
    parts=[]
    for mat,p,n in read(key):
        if key.startswith("m4radiator"):p,n=split_core(p,n)
        x,y,z=np.moveaxis(p,-1,0)
        u,v,w=warp(x,y,z)
        pts=np.stack((u,v,w),axis=-1)
        # inverse transpose of local deformation gradient for split normals
        eps=.01
        J=np.stack([(np.stack(warp(x+a,y+b,z+c),axis=-1)-pts)/eps for a,b,c in np.eye(3)*eps],axis=-1)
        N=(np.linalg.inv(J).swapaxes(-1,-2)@n[...,None])[...,0]
        N/=np.maximum(1e-9,np.linalg.norm(N,axis=-1,keepdims=True))
        parts.append((mat,pts,N))
    return parts

# Contact patch with folded, rubbed tubes and torn zig-zag fin material.
# Form the substrate and fins together. Preserve tanks, mounting tabs and cap.
for kind in [1,2,4]:
    def fold(x,y,z):
        g=np.exp(-((x-101)/103)**2-(z/115)**4)*np.clip((160-np.abs(z))/30,0,1)
        return x+g*2.9*np.cos(x*.049),y-g*(21+2*np.sin(x*.045)),z-g*5
    # Short bright kinks on the road-facing side, opposing the bowed tank.
    # Return the ends of the torn strips to the original fin plane.
    for i in range(22):
        x0=i*6+38
        h=93-(x0-104)**2/139+rng.uniform(-9,8)
        rib=[]
        for j in range(19):
            t=j/18;z=h-133*t
            x=x0+sin(t*pi)*(12*sin(t*4)+rng.uniform(-3,3))
            y=24+sin(t*pi)*(4.2+(j%2)*4.5)
            rib.append(tuple(float(a) for a in fold(x,y,z)))
        tube("scuff" if i%4==0 else "steel807" if i%3 else "phosphate",rib,1.12,5,1)
    for i in range(5):
        x0=53+i*18
        rib=[tuple(float(a) for a in fold(x0+2*j,26+(j%2)*4,46-j*13)) for j in range(11)]
        tube("scale160",rib,1.49,6,1)
    for i in range(18):
        x0=28+i*9
        z0=86-(x0-105)**2/168+rng.uniform(-6,6)
        rib=[]
        for j in range(13):
            t=j/12;z=z0-112*t;x=x0+7*sin(t*5)+rng.uniform(-1,1)
            rib.append(tuple(float(a) for a in fold(x,-24-sin(t*pi)*(3+j%2*3),z)))
        tube("scuff" if i%3 else "steel807",rib,1.42,5,1)
    for i in range(8):
        x=54+13*i
        tube("scale160",[tuple(float(a) for a in fold(x+6*j,-25-(j%2)*5,z)) for j,z in enumerate([50,11,-5-i*5])],1.7,6,1)
    export("crush170Rad"+str(kind),road=False,join=keep(bent("m4radiator"+str(kind),fold)))
for key in ["auxFan","auxClutch"]:
    def fan(x,y,z):
        k=np.clip((x-79)/110,0,1)**2
        return x-13*k,y-40*k,z-9*k
    # Follow the exposed leading face of blade zero on both fan variants.
    edge=[]
    for r,w,pitch,camber,j in [(130,70,.42,7,-.375),(160,74,.37,7,-.375),(186,74,.33,6,-.375),(199,66,.31,5,-.25),(203,50,.30,4,-.125)]:
        y=j*w*sin(pitch)+camber*(1-4*j*j)+7
        edge.append(tuple(float(x) for x in fan(r,y,w*j)))
    tube('scuff',edge,1.15,6)
    export("crush170"+key,road=False,join=keep(bent(key,fan)))
def alternator(x,y,z):
    a=np.clip((y+19)/31,0,1)
    return x-4*a,y+x*.12*a,z-4*a
tube("scuff",[(-21,21,14),(-11,22,23),(8,24,24)],1.2,6)
export("crush170Alt",road=False,join=keep(bent('auxAlternator',alternator)))
# Split rubber isolator. A torn lower lip and a narrow exposed metal edge.
for side in (-1,1):
    for j in range(7):
        points=[]
        for i in range(11):
            a=(i-5)*.3;r=40+(i%3)*1.5+(j%3)
            points.append((side*(390+r*cos(a)),60+r*sin(a),-264+j*1.65+sin(i*2.4)*3))
        tube("epdm" if j!=2 else "dark",points,1.25,6,1)
    tube("steel807",[(side*425,39,-265),(side*434,58,-269),(side*425,83,-262)],1.3,7,1)
export('crush170Mount',road=False)
# Fractured red PVC sleeve and exposed strands at the terminal crimp.
for i in range(7):
    x=584+1.5*i
    tube("brass" if i%2 else "lead111_2",[(x,540,62),(x+1,554,67+sin(i)),(x-2,565,62),(x,573,59)],.73,6,1)
tube('oxblood',[(581,540,61),(584,544,67),(594,545,65),(599,546,56)],2.15,7,1)
export('crush170Cable',road=False)


