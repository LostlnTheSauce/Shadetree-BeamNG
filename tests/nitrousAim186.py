"""1.8.6: every nitrous fastener, plug and switch under the real workshop aim. The heads sit
on their models, and from each natural spot where the models leave one in plain sight the
prompt names it and the right tool turns it from tight to loose and back."""
from pathlib import Path
import json
import numpy as np
from xml.etree import ElementTree as ET
n186=Path('tests/nitrous186.py').read_text(encoding='utf-8')
src=Path('tests/blower186.py').read_text(encoding='utf-8')
head=src[src.index('exec(Path('):src.index('vm.execute("""\nfor size=1,3 do')]
head=head.replace("exec(Path('tests/toolbox112.py').read_text(encoding='utf-8-sig')","exec(Path('tests/toolbox112.py').read_text(encoding='utf-8-sig').replace('function M.fixture(s)','M.aim=aim;function M.fixture(s)').replace('M.testFit=fit;','M.testFit=fit;M.testMarker=marker;')")
exec(head)
exec(n186[n186.index('vm.execute("""\n-- Real rotations'):n186.index('vm.execute("""\n-- FROM THE BOX')])
exec(src[src.index('def solid(key)'):src.index('def metal(')])
shop=Path('mod/art/shapes/shadetree_grant')
vm.execute("""
real=shadetree_workshop.aim
debugDrawer=setmetatable({},{__index=function() return function() end end})
function ColorF() return 0 end;ColorI=ColorF
function aim(e,g) return real(e,g) end
turned={}
function position()
 S.rise120=W.rise(d)
 for k,n in pairs(d.loc) do S.pos[k]=n==0 and shadetree_workshop.seat130(S,k,Q) or S.bench+vec3(0,40,0) end
 for _,k in ipairs({"fuel","pump","throttle","vacuum"}) do S.pos[k]=shadetree_workshop.fittingPose142(S,k,Q,vec3(0,0,1),S.bench) end
 for i=1,8 do S.pos["rail"..i]=S.mount+vec3(i<=4 and -.136 or .136,((i-1)%4-1.5)*.137,-.084) end
 for i=1,4 do S.pos["bolt"..i]=S.mount+vec3(i%2==0 and -.07 or .07,i>2 and -.07 or .07,.02+S.rise120) end
 assert(D.prepare(S));turned={}
 local function spawn(k,model) S.objects[k]=model or k end
 local function move(k,p,q) turned[k]={p,q or Q} end
 shadetree_service.position(S,spawn,move,Q)
 shadetree_maintenance.position(S,spawn,move,Q)
 shadetree_diagnosis.position(S,spawn,move,Q)
 shadetree_installed.work(S,spawn,move,Q)
 D.finish(S)
end
function build(n,add,roll)
 start();d.loc.quad=9;d.performance=K.new();local p=d.performance
 p.kit,p.lb=true,10;W.fresh(p)
 local order={"cradle","bottle","studs","low","plate","top","blue","red","line","feedT","switch","harness"}
 for i=1,n do local k=order[i];local ok,msg=W.set(d,k,true);assert(ok,msg) end
 if n>=9 then p.free230=nil end
 if n>=12 then p.wet186={} elseif p.bottle then p.wet186.roll=nil end
 if add then
  for i=4,9 do assert(X.buy(d,i)) end
  local n=d.performance.n120;for _,x in ipairs(X.parts) do local k=x[1];n[k]=k~="blanket" or add>1;n.loose[k]=(not n[k]) or nil end
 end
 if n>=12 then d.loc.quad=0;d.bolts={3,3,3,3};d.links.throttle,d.links.vacuum,d.links.fuel,d.links.pump=true,true,true,true end
 d.loc.ratchet=1
 assert(A.valid(d),"build");position()
end
function meshes()
 local out={}
 for k,at in pairs(turned) do local m=S.objects[k];local p=at[1]
  if m and tostring(m):match("^p%d") and p.z>-3 then
   local q=at[2];local a,b,c=q*vec3(1,0,0),q*vec3(0,1,0),q*vec3(0,0,1)
   out[#out+1]=string.format('["%s",%f,%f,%f,%f,%f,%f,%f,%f,%f,%f,%f,%f]',m,p.x,p.y,p.z,a.x,a.y,a.z,b.x,b.y,b.z,c.x,c.y,c.z)
  end
 end
 return "["..table.concat(out,",").."]"
end
local function list(t) local out={};for _,p in ipairs(t) do out[#out+1]=string.format("[%f,%f,%f]",p.x,p.y,p.z) end;return "["..table.concat(out,",").."]" end
function heads()
 local out={}
 local o=W.frames(S)
 local all={};for _,r in ipairs(W.list) do all[#all+1]=r[1] end;for k in pairs(W.addons) do all[#all+1]=k end
 for _,k in ipairs(all) do if W.on(d.performance,k) then local r={id=k,wet186=k};for i,b in ipairs(W.bolts(d.performance,k) or {}) do
  local at,q=W.anchor(o,r.wet186,b)
  local s=at+q*vec3(b[1],b[2],b[3])
  local a=q*(b.side and vec3(1,0,0) or b.left and vec3(-1,0,0) or b.forward and vec3(0,1,0) or b.back and vec3(0,-1,0) or vec3(0,0,1))
  local t=S.serviceTargets["fix"..r.id..i]
  out[#out+1]=string.format('["%s",%d,"%s",%f,%f,%f,%f,%f,%f,%f,%f,%f]',r.id,i,b.mesh or "hex105",s.x,s.y,s.z,a.x,a.y,a.z,t.x,t.y,t.z)
 end end end
 return "["..table.concat(out,",").."]"
end
function eyes(k)
 local s=spots(k)
 local n=#s
 for i=1,n do for j=i+1,n do s[#s+1]=(s[i]+s[j])*.5 end end
 return list(s),s
end
function seen(id,k,n,turnit)
 position();local _,s=eyes(k)
 at(s[n],S.serviceTargets[id])
 local h=B.testMarker(S,eye,f,aim)
 if not h or h.id~=id then local a,b=aim(eye,f);return tostring(h and h.id).."/"..tostring(a).."."..tostring(b) end
 local spec=T.spec("service",id);if spec.size=="flat" then assert(T.select(d,"screwdriver","flat")) elseif spec.size~="hand" then T.select(d,"combo",spec.size) end
 local title=B.hint(S,aim)
 if not title:find(spec.label,1,true) then return "prompt "..title end
 if turnit then for _,want in ipairs({0,3}) do
  for i=1,14 do if P.level(d,id)==want then break end
   position();at(s[n],S.serviceTargets[id])
   local ok,msg=B.act(S,"scroll",want>0 and 1 or -1,aim)
   if not ok then return "refused "..tostring(msg) end
  end
  if P.level(d,id)~=want then return "stuck at "..P.level(d,id) end
 end end
 return "ok"
end
function control(id,k,n)
 position();local _,s=eyes(k);at(s[n],S.kitTargets120[id])
 local h=B.testMarker(S,eye,f,aim)
 if not h or h.id~=id then return tostring(h and h.id) end
 local t=B.hint(S,aim);return t==W.title(id) and "ok" or "prompt "..tostring(t)
end
function controlAt() local out={};for _,k in ipairs({"valve","wireP","wireS","wireT","arm","retard","mode","n2heat","n2button","n2ramp"}) do local p=S.kitTargets120[k];if p then out[#out+1]=string.format('["%s",%f,%f,%f]',k,p.x,p.y,p.z) end end return "["..table.concat(out,",").."]" end
""")
g=vm.globals();cache={}
def world():
    tri=[]
    for r in json.loads(g.meshes()):
        k=r[0]
        if k in('p5clampScrew186','p5screw186','p5buckle186') or not (shop/f'stg_{k}.dae').exists():continue
        if k not in cache:cache[k]=solid(k)
        tri.append(cache[k]@np.array(r[4:]).reshape(3,3)+np.array(r[1:4]))
    if int(vm.eval('d.loc.quad'))==0:
        if 'r6Rear' not in cache:cache['r6Rear']=solid('r6Rear')
        m=cache['r6Rear'];m=m-np.array([(m[...,0].min()+m[...,0].max())/2,(m[...,1].min()+m[...,1].max())/2,m[...,2].min()])
        tri.append(m+np.array([0,0,1+.0157]))
    t=np.concatenate(tri).astype(np.float32);mid=t.mean(1)
    return t,mid,np.sqrt(((t-mid[:,None])**2).sum(2).max(1))
def narrow(w,e,p):
    t,mid,r=w;v=p-e;v=(v/np.linalg.norm(v)).astype(np.float32);m=mid-e.astype(np.float32);a=m@v
    return t[((m*m).sum(1)-a*a<(r+.008)**2)]
def cross(tri,e,v):
    """Distances along v at which the triangles are hit."""
    a=tri[:,0];b=tri[:,1]-a;c=tri[:,2]-a
    h=np.cross(v,c);det=(b*h).sum(1);ok=np.abs(det)>1e-14;inv=np.where(ok,1/np.where(ok,det,1),0)
    s=e-a;u=(s*h).sum(1)*inv;q=np.cross(s,b);w=(q@v)*inv;t=(c*q).sum(1)*inv
    return t[ok&(u>=-1e-6)&(w>=-1e-6)&(u+w<=1+1e-6)]
def clear(tri,e,p):
    v=p-e;L=np.linalg.norm(v);t=cross(tri,e,v/L)
    return not ((t>.03)&(t<L-.014)).any()
# 1. Every head sits on metal, its axis points out of it.
bad=[];n=0
for size,add in((12,2),):
    g.build(size,add,1);w=world()
    for id,i,mesh,x,y,z,ax,ay,az,*_ in json.loads(g.heads()):
        p=np.array([x,y,z]);a=np.array([ax,ay,az]);n+=1
        near=w[0][np.linalg.norm(w[1]-p,axis=1)<w[2]+.03].astype(float)
        u=np.cross(a,[.3,.5,.8]);u/=np.linalg.norm(u);v=np.cross(a,u);best=9
        rad={'r6Union':.0045,'p5clampScrew186':.0025,'p5screw186':.0045,'p5buckle186':.009}.get(mesh,.0085)
        for k in range(12):
            t=cross(near,p+rad*(u*np.cos(k*np.pi/6)+v*np.sin(k*np.pi/6))+a*.03,-a)
            if len(t):best=min(best,np.abs(t-.03).min())
        # The nut on the bottle bridges the gap from the valve to the line's end.
        if best>(.015 if id+str(i)=='line2' else .006):bad.append((id,i,mesh,round(float(best),4)))
assert not bad,bad
print('PASS',n,'heads sit on their models')
# 2. In plain sight means the prompt names it and the tool turns it.
total=0;count=0;few=[]
home={'line2':'bottle'}
stage=dict(cradle=1,bottle=2,blue=7,red=8,line=9,feedT=10,switch=11)
for when,add in((1,None),(2,None),(7,None),(8,None),(9,None),(10,None),(11,None),(12,None),(12,1),(12,2)):
    g.build(when,add,1);w=world()
    for row in json.loads(g.heads()):
        id,i=row[:2];p=np.array(row[-3:]);name=f'fix{id}{i}'
        new=stage.get(id,12)==when or when==12
        if not new:continue
        k=home.get(f'{id}{i}',id);s=np.array(json.loads(g.eyes(k)[0]));good=turned=0
        for m,e in enumerate(s):
            d0=e-p;L=np.linalg.norm(d0)
            if L<.12 or L>1.9:continue
            side=np.cross(d0,[0,0,1.]);side/=np.linalg.norm(side);upv=np.cross(side,d0);upv/=np.linalg.norm(upv)
            near=narrow(w,e,p)
            if not all(clear(near,e,p+o) for o in(0*side,.006*side,-.006*side,.006*upv)):continue
            r=g.seen(name,k,m+1,turned<2);total+=1
            if r=='ok':good+=1;turned+=1
            else:bad.append((when,add,name,e.round(2).tolist(),r))
        if stage.get(id)==when or add and id.startswith('n2') and not(add==2 and id=='n2heater'):
            count+=1
            # Only seen from dead ahead, between the panel's bracket and the controller.
            if good<(1 if id=='n2safety' else 2):few.append((when,name,good))
assert not bad and not few,(len(bad),bad[:14],few)
print('PASS',count,'fasteners,',total,'clear sight lines')
# 3. Valve, plugs and switches the same way.
total=0;home=dict(valve='bottle',wireS='blue',wireT='plate')
g.build(12,2,1);w=world();few=[]
for id,*p in json.loads(g.controlAt()):
    k=home.get(id,'switch');s=np.array(json.loads(g.eyes(k)[0]));good=0;p=np.array(p)
    for m,e in enumerate(s):
        L=np.linalg.norm(e-p)
        if L<.12 or L>1.9 or not clear(narrow(w,e,p),e,p+(e-p)/L*.012):continue
        r=g.control(id,k,m+1);total+=1
        if r=='ok':good+=1
        else:bad.append((id,e.round(2).tolist(),r))
    if good<2:few.append((id,good))
# A sliver past the solenoid or the bottle's shoulder may name that piece instead.
assert len(bad)<=.04*total and not few,(len(bad),total,bad[:14],few)
print('PASS valve, plugs and switches,',total,'clear sight lines')
