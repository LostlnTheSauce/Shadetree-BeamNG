import {models185} from './models185.js'

// The paint on parts the shop hasn't hung yet follows the car.
export function paint184(rgb){
 if(colors.paint.join()===rgb.join())return
 colors.paint=rgb
}
const gel=[205,203,192]
// Draw the real part on the laptop itself, under its own lights. It looks the
// same day or night and never asks the game to render a second view.
const colors={paint:[88,128,176],trim:[96,100,104],vinyl:[92,88,86],cloth:[104,108,114],rubber:[62,65,68],steel:[150,156,162],
 glass:[126,170,182],lamp:[214,212,200],amber:[222,140,44],red:[176,44,38],blue:[52,86,168],green:[48,122,72],
 tool160:[158,164,170],paint_red:[176,44,38],yellow:[226,178,44],black:[52,55,58],white:[226,226,220]}
const numbers=text=>text.trim().split(/\s+/).map(Number)
const rims={Black:'black',Bronze:'bronze',Gold:'brass',Gray:'slate',White:'white',Fluro:'yellow',Orange:'amber',Fuchsia:'red'}
Object.assign(colors,{gelcoat:gel,bronze:[128,92,56],slate:[104,108,112]})
function finish(p,mat){
 if(p.kind)return p.kind==='tire'?'rubber':/black/i.test(p.skin||'')?'black':rims[p.finish]||(p.finish==='Chrome'?'chrome':p.finish==='Body-Colored'?'paint':'alloy')
 // The shop's own shapes name their finish directly.
 if(/^stg_/.test(p.name))return mat.replace(/^stg_/,'').replace(/-material$/,'')
 if(/^racingseat/.test(mat)){const c=/red|blue|green/.exec(p.skin||'');return c?c[0]:'cloth'}
 if(/^tire_/.test(mat))return 'rubber'
 if(/signal/.test(mat))return 'amber'
 if(/reverselight|beam|search_light/.test(mat))return 'lamp'
 if(/brakelight|taillight|beacon_glass/.test(mat))return 'red'
 if(/glass|mirror|screen/.test(mat))return 'glass'
 if(/seats|stitch/.test(mat))return 'vinyl'
 if(/lettering/.test(mat))return 'chrome'
 if(/interior|gauge|steer|gps|suction|shiftlight/.test(mat))return 'trim'
 if(/rollcage|frontguard|grille|tow_hitch|policeparts|offroad|drag|disc_brake|classic|beacon|license/.test(mat))return 'steel'
 if(/bumper_[FR]$|barstow_grille/.test(p.name))return 'chrome'
 return /^barstow_(hood|trunk|fender|door_|body|mirror|spoiler|bumper_[FR]_alt)/.test(p.name)?'paint':/taillight/.test(p.name)?'trim':'steel'
}
function mesh(parts){
 const v=[],f={},n={},normals=[]
 for(const p of parts){
  const root=new DOMParser().parseFromString(p.geometry,'application/xml')
  const m=numbers(p.matrix),base=v.length,nbase=normals.length
  const read=id=>numbers(root.querySelector('[id="'+id.slice(1)+'"] float_array').textContent)
  const xyz=numbers(root.querySelector('source float_array').textContent)
  for(let i=0;i<xyz.length;i+=3){
   const row=k=>xyz[i]*m[k]+xyz[i+1]*m[k+1]+xyz[i+2]*m[k+2]+m[k+3]
   v.push([-row(0),-row(4),row(8)])
  }
  const blocks=Array.from(root.querySelectorAll('triangles,polylist'))
  const input=(b,s)=>Array.from(b.querySelectorAll('input')).find(x=>x.getAttribute('semantic')===s)
  const source=blocks.map(b=>input(b,'NORMAL')?.getAttribute('source')).find(Boolean)
  const list=source?read(source):[]
  for(let i=0;i<list.length;i+=3){
   const row=k=>list[i]*m[k]+list[i+1]*m[k+1]+list[i+2]*m[k+2]
   const x=-row(0),y=-row(4),z=row(8),l=Math.hypot(x,y,z)||1
   normals.push([x/l,y/l,z/l])
  }
  if(!list.length)normals.push([0,0,1])
  for(const block of blocks){
   if(p.skip?.test(block.getAttribute('material')||''))continue
   const stride=1+Math.max(...Array.from(block.querySelectorAll('input')).map(x=>+x.getAttribute('offset')))
   const at0=+input(block,'VERTEX').getAttribute('offset'),nin=input(block,'NORMAL')
   const text=block.querySelector('p')?.textContent.trim()
   if(!text)continue
   const q=numbers(text),sizes=block.querySelector('vcount')
   const kind=finish(p,block.getAttribute('material')||''),key=p.gel&&kind==='paint'?'gelcoat':kind
   const out=f[key]||(f[key]=[]),no=n[key]||(n[key]=[])
   const add=i=>{out.push(base+q[i+at0]);no.push(nbase+(nin&&nin.getAttribute('source')===source?q[i+ +nin.getAttribute('offset')]:0))}
   if(sizes){
    let at=0
    for(const k of numbers(sizes.textContent)){
     for(let j=2;j<k;j++){add(at);add(at+(j-1)*stride);add(at+j*stride)}
     at+=stride*k
    }
   }else for(let j=0;j<q.length;j+=stride)add(j)
  }
 }
 if(!v.length||!Object.keys(f).length)throw Error('No geometry')
 if(parts.some(p=>p.skip)){
  const at=new Map(),used=[]
  for(const k in f)f[k]=f[k].map(i=>{if(!at.has(i)){at.set(i,used.length);used.push(v[i])}return at.get(i)})
  return {v:used,f,n,normals,rgb:colors}
 }
 return {v,f,n,normals,rgb:colors}
}
// Stand wheels in the wheel wells of a body. The left side is the same mesh
// turned half way round.
function dress(shell,wheels){
 const v=shell.v.slice(),normals=shell.normals.slice(),f={},n={}
 for(const k in shell.f){f[k]=shell.f[k].slice();n[k]=shell.n[k].slice()}
 for(const {model,side,front} of wheels){
  const lo=[1e9,1e9,1e9],hi=[-1e9,-1e9,-1e9]
  for(const p of model.v)for(let i=0;i<3;i++){lo[i]=Math.min(lo[i],p[i]);hi[i]=Math.max(hi[i],p[i])}
  const mid=lo.map((x,i)=>(x+hi[i])/2),base=v.length,nb=normals.length,t=-side
  const x=side*(.785-mid[0]),y=front?1.385:-1.415
  for(const p of model.v)v.push([x+t*(p[0]-mid[0]),y+t*(p[1]-mid[1]),.304+p[2]-mid[2]])
  for(const p of model.normals)normals.push([t*p[0],t*p[1],p[2]])
  for(const k in model.f){
   f[k]=(f[k]||[]).concat(model.f[k].map(i=>i+base))
   n[k]=(n[k]||[]).concat(model.n[k].map(i=>i+nb))
  }
 }
 return {v,f,n,normals,rgb:shell.rgb}
}
const lua=(code,done)=>{const f=window.bngApi?.engineLua;f?f.call(window.bngApi,code,done):done()}
function keep(map,key,value,max){if(map.size>=max)map.delete(map.keys().next().value);map.set(key,value);return value}
const cache=new Map(),raw=new Map(),stored=new Map()
// Shapes the game holds, by the key a store row carries.
function source(key,done){
 if(!key||!/^\w+$/.test(key))return done()
 if(raw.has(key))return done(raw.get(key))
 lua("shadetree_workshop.preview440('"+key+"')",parts=>done(Array.isArray(parts)&&parts.length?keep(raw,key,parts,3):undefined))
}
export function model440(key,done,rim){
 const id=key+(rim||'')
 if(cache.has(id))return done(cache.get(id))
 source(key,parts=>{
  let m
  // Tools are pictured without the hand that holds them.
  if(parts&&/^held106/.test(key))parts=parts.map(p=>({...p,skip:/glove|cuff|sleeve|stitch|grip|ember/}))
  try{if(parts)m=keep(cache,id,mesh(parts.map(p=>({...p,finish:rim}))),8)}catch(e){}
  done(m)
 })
}
// Shapes the mod ships for the store.
export function model140(key,done){
 const m=stored.get(key)
 if(m)return done(m)
 if(!models185.has(key))return done()
 fetch('/ui/modModules/shadetree12/store140/'+key+'.json').then(r=>{if(!r.ok)throw 0;return r.json()}).then(m=>done(keep(stored,key,m,5))).catch(()=>done())
}
export const model185=key=>models185.has(key)
// The panels a new part takes the place of. Parts inside the cabin can't be
// seen from out here, so they have no car view.
export function panels184(key){
 key=String(key||'')
 return /hood/.test(key)?['hood']:/fender_L/.test(key)?['fender_L']:/fender_R/.test(key)?['fender_R']:/fender/.test(key)?['fender_L','fender_R']:
  /bumper_F/.test(key)?['bumper_F']:/bumper_R/.test(key)?['bumper_R']:/grille/.test(key)?['grille']:/barstow_trunk/.test(key)?['trunk']:/spoiler|wheelie|louver/.test(key)?[]:null
}
// A whole Barstow on its wheels, wearing the part on sale.
export function car184({wheel,both,part,paint,rim,gelcoat},done){
 lua("shadetree_workshop.fit500('"+(wheel||'own')+"',"+(both===true)+")",list=>{
  if(!Array.isArray(list)||!list.length)return done()
  source('fit500',parts=>{
   if(!parts)return done()
   source(part||'fit500',extra=>{
    if(!extra)return done()
    let shell
    try{
     const off=part?panels184(part)||[]:[]
     shell=mesh(parts.filter(p=>!off.includes(p.name.replace('barstow_',''))).concat(part?extra.map(p=>({...p,gel:gelcoat})):[]))
     shell.rgb={...colors,paint:paint||colors.paint,glass:[70,86,94]}
    }catch(e){return done()}
    const next=i=>{
     if(i===list.length)return done(dress(shell,list))
     model440(list[i].key,m=>{if(!m)return done();list[i].model=m;next(i+1)},list[i].sale?rim:undefined)
    }
    next(0)
   })
  })
 })
}
// The first look at a part shows the side people know it by.
export function look184(key){
 key=String(key||'')
 return /bumper_F|grille|tubular/.test(key)?[-.35,.25]:/bumper_R|trunk|spoiler|wheelie|louver|taillight/.test(key)?[Math.PI-.5,.35]:/hood|glass_F/.test(key)?[-.65,.55]:
  /seat/.test(key)?[-.7,.25]:/steer/.test(key)?[Math.PI-.35,.35]:/fender_L/.test(key)?[1.2,.2]:/fender_R/.test(key)?[-1.2,.2]:/mount/.test(key)?[-.95,.24]:[-1.08,.43]
}
export const carLook184=key=>/fender_L/.test(key)?[1,.2]:/fender_R/.test(key)?[-1,.2]:/_R\b|_R$|bumper_R|trunk|spoiler|wheelie|louver/.test(key||'')?[Math.PI-.62,.28]:[-.62,.22]
