import {mountViewer} from './viewer.js'

// Only a catalogue key crosses into Lua. Keep the original UVs and materials
// for in-world rendering. Laptop lighting is the same as our other previews.
const cache=new Map()
function numbers(text){return text.trim().split(/\s+/).map(Number)}
function mesh(parts){
 const v=[],f={}
 for(const {name,matrix,geometry} of parts){
  const root=new DOMParser().parseFromString(geometry,'application/xml')
  const m=numbers(matrix),base=v.length
  const xyz=numbers(root.querySelector('source float_array').textContent)
  const body=!/^(?:steelwheel|wheel|tire)_/.test(name)
  for(let i=0;i<xyz.length;i+=3){
   const row=k=>xyz[i]*m[k]+xyz[i+1]*m[k+1]+xyz[i+2]*m[k+2]+m[k+3]
   const x=row(0),y=row(4),z=row(8)
   v.push([-x,-y,z])
  }
  for(const block of root.querySelectorAll('triangles,polylist')){
   const inputs=Array.from(block.querySelectorAll('input'))
   const stride=1+Math.max(...inputs.map(x=>+x.getAttribute('offset')))
   const start=+inputs.find(x=>x.getAttribute('semantic')==='VERTEX').getAttribute('offset')
   const p=numbers(block.querySelector('p').textContent)
   const sizes=block.querySelector('vcount')
   const mat=block.getAttribute('material')||''
   const key=name.startsWith('tire_')?'rubber':!body?'chrome':/glass|windshield|backlight/.test(name)?'glass':
     /seat|interior|doorpanel|steer/.test(name)?'phosphate':/bumper_[FR]$/.test(name)?'chrome':'blue'
   const out=f[key]||(f[key]=[])
   if(sizes){
    let at=start
    for(const n of numbers(sizes.textContent)){
     for(let j=2;j<n;j++)out.push(base+p[at],base+p[at+(j-1)*stride],base+p[at+j*stride])
     at+=stride*n
    }
   }else for(let j=start;j<p.length;j+=stride)out.push(base+p[j])
  }
 }
 if(!v.length||!Object.keys(f).length)throw Error('No geometry')
 return {v,f}
}
function geometry440(canvas,key,fallback){
 if(!canvas)return
 const hint=canvas.nextElementSibling
 const use=model=>{
  if(!canvas.isConnected)return
  if(!model){
   canvas.hidden=true
   canvas.style.display='none'
   if(hint)hint.textContent='Preview unavailable'
   return
  }
  canvas.tabIndex=0
  mountViewer(canvas,model)
 }
 if(!key||!/^\w+$/.test(key)||!window.bngApi?.engineLua)return use(fallback)
 if(cache.has(key))return use(cache.get(key))
 window.bngApi.engineLua("shadetree_workshop.preview440('"+key+"')",parts=>{
  if(!canvas.isConnected)return
  try{
   const model=mesh(parts)
   if(cache.size>=8)cache.delete(cache.keys().next().value)
   cache.set(key,model)
   use(model)
  }catch(e){use(fallback)}
 })
}

// Render settled views in BeamNG. Only one request can be in flight, with
// the latest pointer position retained if the player keeps dragging.
export function showroom440(canvas,key,fallback,wheel){
 if(!canvas||!key||!/^\w+$/.test(key)||!window.bngApi?.engineLua)return geometry440(canvas,key,fallback)
 const api=window.bngApi,hint=canvas.nextElementSibling
 const width=canvas.width=800,height=canvas.height=420
 let az=0,el=0,zoom=1,fit=0,inflight=false,dirty=false,closed=false,tries=0
 const text=document.createElement('span')
 const btn=document.createElement('button')
 if(hint){
  hint.replaceChildren(text)
  text.textContent='Loading studio…'
  if(wheel){
   btn.textContent='See on Barstow'
   btn.style.cssText='margin-left:1em;font:inherit;padding:.45em .7em;color:#9ee6dc'
   hint.appendChild(btn)
   btn.onclick=()=>{fit=fit?0:wheel.side==='Both'?4:2;btn.textContent=fit?'View wheel':'See on Barstow';reset()}
  }
 }
 const cancel=()=>{
  closed=true
  btn.remove()
  geometry440(canvas,key,fallback)
  if(hint&&!canvas.hidden)hint.textContent='Geometry only · Drag to rotate'
 }
 const draw=(path,id)=>{
  const img=new Image()
  img.onload=()=>{
   if(!canvas.isConnected)return
   const ctx=canvas.getContext('2d')
   // BeamNG stores a lighting channel in PNG alpha. Each view is a full
   // photograph. Restore opacity so previous rotations never bleed through.
   ctx.clearRect(0,0,width,height)
   ctx.drawImage(img,0,0,width,height)
   const frame=ctx.getImageData(0,0,width,height)
   for(let i=3;i<frame.data.length;i+=4)frame.data[i]=255
   ctx.putImageData(frame,0,0)
   text.textContent=fit?'Stock body · Drag to rotate':'Drag to rotate · Scroll to zoom'
   inflight=false
   if(dirty)render()
  }
  img.onerror=cancel
  img.src=path+'?view='+id+'-'+Date.now()
 }
 function poll(id){
  if(!canvas.isConnected||closed)return
  api.engineLua('shadetree_workshop.frame500('+id+')',path=>{
   if(!canvas.isConnected)return
   if(path==='pending'&&++tries<90)setTimeout(()=>poll(id),40)
   else if(typeof path==='string'&&/^\/temp\/stg500\/laptop[01]\.png$/.test(path))draw(path,id)
   else cancel()
  })
 }
 function render(){
  if(!canvas.isConnected||closed)return
  if(inflight){dirty=true;return}
  inflight=true;dirty=false;tries=0
  api.engineLua("shadetree_workshop.studio500('"+key+"',"+[az,el,zoom,fit].join(',')+")",id=>{
   if(!canvas.isConnected)return
   if(!Number.isInteger(id)||id<1)return cancel()
   setTimeout(()=>poll(id),60)
  })
 }
 function reset(){az=el=0;zoom=1;render()}
 function move(dx,dy,scale=1){
  az=(az+dx)%(2*Math.PI)
  el=Math.max(-2,Math.min(1.5,el+dy))
  zoom=Math.max(.55,Math.min(3,zoom*scale));render()
 }
 canvas.tabIndex=0
 canvas.onpointerdown=e=>canvas.setPointerCapture(e.pointerId)
 canvas.onpointermove=e=>{if(canvas.hasPointerCapture(e.pointerId))move(-e.movementX*.012,e.movementY*.012)}
 canvas.onwheel=e=>{e.preventDefault();e.stopPropagation();move(0,0,Math.exp(-e.deltaY*.001))}
 canvas.ondblclick=reset
 canvas.onkeydown=e=>{
  const d={ArrowLeft:[-.33,0],ArrowRight:[.33,0],ArrowUp:[0,.2],ArrowDown:[0,-.2],'+':[0,0,1.15],'-':[0,0,.87]}[e.key]
  if(e.key==='Home')reset()
  else if(d)move(...d)
  else return
  e.preventDefault();e.stopPropagation()
 }
 setTimeout(render,85)
}
