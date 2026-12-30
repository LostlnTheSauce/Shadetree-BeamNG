// The view is right handed, so lettering reads the right way round.
// Rasterize local COLLADA triangles without depending on CEF GPU acceleration.
export function mountViewer(canvas,m,mini=false,wear=0){
 const ctx=canvas.getContext('2d'),view=canvas.dataset?.view?.split(',').map(Number)||[]
 let W=canvas.width=view[2]||(mini?144:1000),H=canvas.height=view[3]||(mini?96:520)
 const rgb={oxide:[185,52,29],epdm:[29,34,36],steel807:[133,147,156],phosphate:[63,68,71],nickel:[187,191,198],dichromate:[190,175,120],zinc:[174,178,172],plated:[205,161,81],teal807:[34,109,112],agedIron:[84,82,79],ash:[119,115,104],walnut:[126,70,42],slate:[72,81,85],wood:[147,89,53],glow:[255,244,190],paper:[232,220,182],glass:[101,157,181],concrete:[133,141,145],alloy:[175,185,185],chrome:[201,213,224],ember:[218,66,41],red:[227,65,38],dark:[72,85,97],rubber:[34,41,42],blue:[63,98,154],brass:[208,149,78],ivory:[232,228,203]}
 const min=[Infinity,Infinity,Infinity],max=min.map(x=>-x)
 m.v.forEach(v=>v.forEach((x,i)=>{min[i]=Math.min(min[i],x);max[i]=Math.max(max[i],x)}))
 const v=m.v.map(p=>p.map((x,i)=>x-(min[i]+max[i])*.5))
 const vtx=v
 const front=(max[1]-min[1])<(max[2]-min[2])*.3
 // Leave the drum's friction surface visible on first opening.
 const drum=/^r6drum/.test(canvas.dataset?.part||'')
 // A page can ask for its own first look: angle, height, width, height.
 const startAz=view[0]??(drum?1.01:front?-.31:-1.08),startEl=view[1]??(front ? .19 : .43)
 let az=startAz,el=startEl,zoom=1,scheduled=false,fit=0
 const FW=W,FH=H
 let frame,pix,depth,rest
 function size(k){
   const w=Math.round(FW*k),h=Math.round(FH*k)
   if(frame&&w===W)return
   if(fit)fit*=w/W
   W=w;H=h;if(!mini){canvas.width=W;canvas.height=H}
   frame=ctx.createImageData(W,H);pix=frame.data;depth=new Float32Array(W*H)
 }
 function draw(){
   scheduled=false
   const c=Math.cos(az),s=Math.sin(az),a=Math.sin(el),b=Math.cos(el)
   let rx=0,ry=0
   const p=v.map(([x,y,z])=>{const u=y*s-x*c,h=x*s+y*c,r=-z*b+h*a;rx=Math.max(rx,Math.abs(u));ry=Math.max(ry,Math.abs(r));return [u,r,h*b+z*a]})
   if(!fit)fit=(mini ? .46 : .418)*Math.min(W/rx,H/ry)
   const k=zoom*fit
   for(const xy of p){xy[0]=W/2+k*xy[0];xy[1]=H/2+k*xy[1];xy[2]*=k}
   depth.fill(-Infinity);pix.fill(0)
   // Stock meshes bring their own normals. Light each one once from above
   // the camera and blend across the triangle, so sheet metal looks curved.
   const lamp=m.normals&&m.normals.map(([x,y,z])=>{
     let u=y*s-x*c,h=x*s+y*c,r=-z*b+h*a,q=h*b+z*a
     if(q<0){u=-u;r=-r;q=-q}
     const key=Math.max(0,-.38*u-.70*r+.60*q),fill=Math.max(0,.80*u+.10*r+.59*q)
     return [.30+.74*key+.22*fill,Math.max(0,-.21*u-.40*r+.89*q)**22]
   })
   for(const [key,ids] of Object.entries(m.f)){
     const col=m.rgb?.[key]||rgb[key]||rgb.alloy,ns=lamp&&m.n[key],shine=/chrome|alloy|glass/.test(key)?95:key==='paint'?48:16
     for(let n=0;n<ids.length;n+=3){
       const [x,y,z]=p[ids[n]], [u,v,h]=p[ids[n+1]], [r,t,w]=p[ids[n+2]]
       const X=u-x,Y=v-y,Z=h-z,R=r-x,T=t-y,Q=w-z,D=X*T-Y*R
       if(Math.abs(D)<.0001)continue
       const nx=(Y*Q-Z*T)/D,ny=(Z*R-X*Q)/D,l=Math.sqrt(nx*nx+ny*ny+1)
       // Warm softbox, a cool edge strip and a reflected floor.
       const keyLight=Math.max(0,(-.45*nx-.78*ny+.44)/l)
       const rim=Math.max(0,(.87*nx-.45*ny+.19)/l)
       const lit=.39+.71*keyLight+.19*Math.max(0,ny/l)
       const metal=key==='chrome'||key==='alloy'||key==='brass'
       const gloss=(metal?138:42)*Math.pow(Math.max(0,(-.24*nx-.47*ny+.85)/l),24)
       const edge=104*rim**6
       const red=col[0]*lit+gloss+edge*.68
       const green=col[1]*lit+gloss*.98+edge*.89
       const blue=col[2]*lit+gloss*.94+edge
       const n0=ns&&lamp[ns[n]],n1=ns&&lamp[ns[n+1]],n2=ns&&lamp[ns[n+2]]
       const x0=Math.max(0,Math.floor(Math.min(x,u,r))),x1=Math.min(W-1,Math.ceil(Math.max(x,u,r)))
       for(let j=Math.max(0,Math.floor(Math.min(y,v,t))),end=Math.min(H-1,Math.ceil(Math.max(y,v,t)));j<=end;j++)
        for(let i=x0;i<=x1;i++){
          const g=((i-x)*T-(j-y)*R)/D,f=((j-y)*X-(i-x)*Y)/D
          if(g<0||f<0||g+f>1)continue
          const at=j*W+i,q=z+g*Z+f*Q
          if(q<=depth[at])continue
          depth[at]=q;const o=at*4
          if(ns){
            const e=1-g-f,lit=e*n0[0]+g*n1[0]+f*n2[0],gl=shine*(e*n0[1]+g*n1[1]+f*n2[1])
            pix[o]=col[0]*lit+gl;pix[o+1]=col[1]*lit+gl;pix[o+2]=col[2]*lit+gl
          }else if(wear>0){
            // Local coordinates keep heat tint and scored bands fixed during rotation.
            const a=vtx[ids[n]],b=vtx[ids[n+1]],c=vtx[ids[n+2]]
            const axis=k=>a[k]+g*(b[k]-a[k])+f*(c[k]-a[k])
            const X1=axis(0),Y1=axis(1),Z1=axis(2)
            const patina=.48+.20*Math.sin(X1*.00042+Y1*.00018)+.16*Math.sin(Z1*.00035+X1*.00025)
            const score=Math.sin((Z1+X1*.02)*.0035)>.91?.46:0
            const dirt=Math.min(.93,(patina+score)*wear*.012)
            pix[o]=red*(1-dirt)+95*dirt;pix[o+1]=green*(1-dirt)+49*dirt;pix[o+2]=blue*(1-dirt)+20*dirt
          }else{pix[o]=red;pix[o+1]=green;pix[o+2]=blue}
          pix[o+3]=255
        }
     }
   }
   ctx.putImageData(frame,0,0)
 }
 // Turning draws at under half size, then once more sharp when the hand stops.
 function paint(){
   if(!scheduled){scheduled=true;requestAnimationFrame(()=>{size(.42);draw()})}
   clearTimeout(rest);rest=setTimeout(()=>{if(canvas.isConnected!==false){size(1);draw()}},160)
 }
 size(1);draw()
 if(mini)return
 function move(dx,dy,ratio=1){
   az-=dx
   el=Math.min(1.55,Math.max(-1.55,el+dy))
   zoom=Math.max(.45,Math.min(3,zoom*ratio))
   paint()
 }
 canvas.onpointerdown=e=>{canvas.setPointerCapture(e.pointerId)}
 canvas.onpointermove=e=>{if(canvas.hasPointerCapture(e.pointerId))move(e.movementX*.01,e.movementY*.01)}
 canvas.onwheel=e=>{e.preventDefault();e.stopPropagation();move(0,0,Math.exp(-e.deltaY*.001))}
 canvas.ondblclick=()=>{zoom=1;az=startAz;el=startEl;paint()}
 canvas.onkeydown=e=>{
   const change={ArrowLeft:[-.25,0],ArrowRight:[.25,0],ArrowUp:[0,-.2],ArrowDown:[0,.2],'+':[0,0,1.12],'-':[0,0,.88]}[e.key]
   if(e.key==='Home')canvas.ondblclick()
   else if(change)move(...change)
   else return
   e.preventDefault();e.stopPropagation()
 }
 return move
}
