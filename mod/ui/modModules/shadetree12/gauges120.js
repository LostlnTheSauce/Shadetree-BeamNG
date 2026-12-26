// The driving gauges (Ctrl Shift X). Lay them out as a box, a row or a column,
// pick which ones show and in what order, drag them anywhere, and they stay put.
const KEY='shadetree.gauges120'
const NAMES={rpm:'Engine',psi:'Oil pressure',coolant:'Coolant',oilTemp:'Oil temp',oil:'Oil level',fill:'Coolant fill',volts:'Voltage',fuel:'Fuel pressure',boost:'Boost',iat:'Charge air',duty:'Injector duty',lambda:'Lambda'}
const SHORT={rpm:'RPM',psi:'Oil',coolant:'Water',oilTemp:'Oil temp',oil:'Oil lvl',fill:'Water lvl',volts:'Volts',fuel:'Fuel',boost:'Boost',iat:'Air',duty:'Inj',lambda:'Lambda'}
const IDS=Object.keys(NAMES)
const FRESH=()=>({layout:'box',style:'bars',back:'solid',metric:false,size:1,x:.98,y:.95,order:IDS.slice(),off:[],alert:true,notes:true})
const pick=(v,list,other)=>list.includes(v)?v:other
const between=(v,a,b,other)=>Number.isFinite(v)?Math.min(b,Math.max(a,v)):other
// Whatever was saved, always come back with settings that can be drawn.
export function tidy(raw){
 const d=FRESH(),r=raw&&typeof raw==='object'?raw:{}
 const known=Array.isArray(r.order)?[...new Set(r.order.filter(k=>IDS.includes(k)))]:[]
 return {layout:pick(r.layout,['box','row','column'],d.layout),style:pick(r.style,['bars','dials','numbers'],d.style),back:pick(r.back,['solid','glass','none'],d.back),
  metric:r.metric===true,size:between(r.size,.5,2,1),x:between(r.x,0,1,d.x),y:between(r.y,0,1,d.y),order:[...known,...IDS.filter(k=>!known.includes(k))],
  off:Array.isArray(r.off)?[...new Set(r.off.filter(k=>IDS.includes(k)))]:[],alert:r.alert!==false,notes:r.notes!==false}
}
// Every reading the engine has right now: value, unit, full scale, warning.
export function readings(v,metric){
 const temp=x=>metric?(x-32)*5/9:x,press=x=>metric?x*6.895:x,deg=metric?'°C':'°F',p=metric?'kPa':'psi'
 const ecu=v.efi130,turbo=v.turbo130,charge=turbo||(v.kit?.roots?v.kit:null),out={}
 const add=(k,x,u,m,warn,digits=0)=>{x=Number(x);if(Number.isFinite(x))out[k]={x,u,m,warn:!!warn,text:x.toFixed(digits)}}
 add('rpm',v.rpm,'rpm',6500,v.rpm>5800)
 add('psi',press(v.psi),p,metric?550:80,v.rpm>400&&v.psi<10)
 add('coolant',temp(v.coolantTemp),deg,temp(275),v.coolantTemp>230)
 add('oilTemp',temp(v.oilTemp),deg,temp(310),v.oilTemp>270)
 add('oil',100*v.oil/5,'%',100,v.oil<2)
 add('fill',v.coolant,'%',100,v.coolant<50)
 if(v.volts!=null)add('volts',v.volts,'V',16,v.fire270?.cranking?(v.fire270.weak>.25||v.volts<9.6):v.volts<11.8||v.rpm>900&&v.volts<13,1)
 if(v.fuelPsi!=null)add('fuel',press(v.fuelPsi),p,press(ecu?100:10),v.rpm>400&&(ecu?v.fuelPsi<40:v.fuelPsi<3||v.fuelPsi>7.5),1)
 if(charge){add('boost',press(turbo?turbo.psi:charge.boost),p,press(20),charge.knock>.2,1);add('iat',temp(charge.iat),deg,temp(250),charge.iat>165)}
 if(ecu){add('duty',ecu.duty,'%',100,ecu.duty>95);add('lambda',ecu.lambda*100,'%',140,ecu.zone===3&&ecu.lambda>.94)}
 return out
}
// Close to an edge or the middle, line up with it.
export function snap(f,free,near=22){
 for(const at of [0,.5,1])if(Math.abs(f-at)*free<near)return at
 return Math.min(1,Math.max(0,f))
}
const CSS=`#hud.g120{right:auto;bottom:auto;width:auto;padding:.55em;border-radius:.6em;box-sizing:border-box;max-width:none}
#hud.g120.glass{background:#101b2085;border-color:#50626966;box-shadow:none}#hud.g120.none{background:transparent;border-color:transparent;box-shadow:none}
#hud.g120 .cells{display:grid;gap:.4em;grid-template-columns:repeat(2,9.3em)}
#hud.g120.row .cells{display:flex;flex-wrap:nowrap}#hud.g120.column .cells{grid-template-columns:10em}
#hud.g120 section{position:relative;box-sizing:border-box;padding:.4em .65em;border-radius:.35em;white-space:nowrap;min-width:0}
#hud.g120.row section{width:7.6em;flex:none}#hud.g120.row.dials section,#hud.g120.dials section{width:7.2em;text-align:center;padding:.3em}
#hud.g120.dials:not(.row) .cells{grid-template-columns:repeat(2,7.2em)}#hud.g120.dials.column .cells{grid-template-columns:7.2em}
#hud.g120.numbers section{padding:.22em .6em}#hud.g120.numbers.row section{width:6.5em}
#hud.g120.none section:not(.warn){background:#0b151999}#hud.g120.glass section:not(.warn){background:#1c2c3299}
#hud.g120 section>small{display:block;font-size:.76em;color:#b9cbce}#hud.g120 .value{font-size:1.5em;line-height:1.15}#hud.g120 .value i{font:600 .5em Consolas,monospace;color:#b9cbce;margin-left:.3em}
#hud.g120.dials .value{position:absolute;left:0;right:0;top:3.05em;font-size:1.1em}#hud.g120.dials .value i{display:block;margin:0}#hud.g120 svg{display:block;width:5.9em;height:5.1em;margin:.1em auto 0}
#hud.g120 .setup{position:absolute;right:.3em;top:.3em;z-index:3;width:2em;height:2em;padding:.3em;border-radius:.35em;opacity:0;background:#23363df0}#hud.g120 .setup svg{width:100%;height:100%;margin:0}
#hud.g120:hover .setup,#hud.g120.fresh .setup,#hud.g120.open .setup{opacity:1}
#hud.g120 .say{box-sizing:border-box;width:0;min-width:100%;padding:.4em .4em 0;font-size:.86em;line-height:1.3;color:#c4dfdc}#hud.g120 .say.lamp{color:#ff9772}#hud.g120 .say.crank{color:#94ead2}
#gaugeSet120{position:absolute;pointer-events:auto;box-sizing:border-box;width:25em;max-height:86vh;overflow:auto;background:#101b20f8;color:#eaf2f1;border:1px solid #6b8087;border-radius:.6em;padding:.9em;box-shadow:0 .8em 2.4em #000a;z-index:9}
#gaugeSet120[hidden]{display:none}#gaugeSet120 h3{margin:0;font-size:1.1em}#gaugeSet120 header{display:flex;justify-content:space-between;align-items:center}
#gaugeSet120 button{pointer-events:auto;cursor:pointer;color:#e6eeee;background:#23363d;border:1px solid #40565e;border-radius:.3em;padding:.42em .6em;font:inherit}#gaugeSet120 button:hover{background:#3a525b}
#gaugeSet120 button.on{background:#ffb766;border-color:#ffb766;color:#0b1d23;font-weight:700}
#gaugeSet120 .set{display:grid;grid-template-columns:5.6em 1fr;align-items:center;gap:.5em;margin-top:.55em}#gaugeSet120 .set>span{color:#b9cbce;font-size:.92em}#gaugeSet120 .opts{display:flex;gap:.3em}#gaugeSet120 .opts button{flex:1}
#gaugeSet120 .spots{display:grid;grid-template-columns:repeat(3,1fr);gap:.25em}#gaugeSet120 .spots button{padding:.25em;font-size:.86em}
#gaugeSet120 .list{margin-top:.7em;border-top:1px solid #40565e;padding-top:.5em;display:grid;gap:.22em}#gaugeSet120 .list div{display:grid;grid-template-columns:1fr 2.3em 2.3em;gap:.25em}#gaugeSet120 .list button{padding:.28em .5em;text-align:left}#gaugeSet120 .list button+button{text-align:center}
#gaugeSet120 .list .off{opacity:.48}#gaugeSet120 p{margin:.6em 0 0;font-size:.86em;color:#b9cbce}#gaugeSet120 footer{display:flex;gap:.4em;margin-top:.7em}#gaugeSet120 footer button{flex:1}`
const GEAR='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 7h9M17 7h3M4 17h3M11 17h9"/><circle cx="15" cy="7" r="2"/><circle cx="9" cy="17" r="2"/></svg>'
const arc=(r,f)=>{const a=(-225+270*f)*Math.PI/180;return (30+r*Math.cos(a)).toFixed(2)+' '+(29+r*Math.sin(a)).toFixed(2)}
function dial(g){
 const f=Math.min(1,Math.max(0,g.x/(g.m||1))),c=g.warn?'#ff7045':'#56d0ac'
 let ticks='';for(let i=0;i<=6;i++)ticks+='M'+arc(25,i/6)+'L'+arc(22,i/6)
 return '<svg viewBox="0 0 60 52"><path d="M'+arc(27,0)+'A27 27 0 1 1 '+arc(27,1)+'" fill="none" stroke="#3a514f" stroke-width="3"/>'+(f>.004?'<path d="M'+arc(27,0)+'A27 27 0 '+(f>2/3?1:0)+' 1 '+arc(27,f)+'" fill="none" stroke="'+c+'" stroke-width="3"/>':'')+
  '<path d="'+ticks+'" stroke="#89a0a3" stroke-width="1"/><path d="M'+arc(13,f)+'L'+arc(25,f)+'" stroke="#ffd29b" stroke-width="2.2" stroke-linecap="round"/></svg>'
}
export function gauges120(root,hud,safe){
 let s,last=null,open=false,drag=null
 let raw=null;try{raw=JSON.parse(localStorage.getItem(KEY)||'null')}catch{}
 s=tidy(raw);let fresh=!raw
 const save=()=>{fresh=false;try{localStorage.setItem(KEY,JSON.stringify(s))}catch{}}
 const css=document.createElement('style');css.textContent=CSS;root.appendChild(css)
 const box=document.createElement('div');box.id='gaugeSet120';box.hidden=true;root.appendChild(box)
 const body=document.createElement('div'),gear=document.createElement('button')
 gear.className='setup';gear.title='Arrange gauges';gear.innerHTML=GEAR
 function place(){
  hud.style.fontSize=s.size+'em'
  // A long row or a tall column shrinks to fit instead of running off the screen.
  const fit=Math.min((innerWidth-6)/hud.offsetWidth,(innerHeight-6)/hud.offsetHeight)
  if(fit<1)hud.style.fontSize=s.size*fit+'em'
  hud.style.left=Math.round(s.x*Math.max(0,innerWidth-hud.offsetWidth))+'px'
  hud.style.top=Math.round(s.y*Math.max(0,innerHeight-hud.offsetHeight))+'px'
  if(open){
   const h=hud.getBoundingClientRect(),w=box.offsetWidth,t=box.offsetHeight
   const above=h.top>innerHeight-h.bottom
   let x=Math.min(innerWidth-w-8,Math.max(8,h.left)),y=above?h.top-t-8:h.bottom+8
   if(y<8||y+t>innerHeight-8){y=Math.min(innerHeight-t-8,Math.max(8,h.top));x=h.left>innerWidth/2?h.left-w-8:h.right+8;x=Math.min(innerWidth-w-8,Math.max(8,x))}
   box.style.left=Math.round(x)+'px';box.style.top=Math.round(Math.max(8,y))+'px'
  }
 }
 function draw(v){
  last=v||null
  if(!v){hud.replaceChildren();hud.className='';open=false;box.hidden=true;return}
  const all=readings(v,s.metric)
  const shown=s.order.filter(k=>all[k]&&(!s.off.includes(k)||s.alert&&all[k].warn))
  hud.className=['g120',s.layout,s.style,s.back,fresh?'fresh':'',open?'open':''].filter(Boolean).join(' ')
  let html='<div class="cells">'+shown.map(k=>{const g=all[k],n=s.layout==='row'||s.style==='dials'?SHORT[k]:NAMES[k]
   return '<section class="'+(g.warn?'warn':'')+'" data-g="'+k+'"><small>'+n+'</small>'+(s.style==='dials'?dial(g):'')+'<div class="value">'+g.text+'<i>'+g.u+'</i></div>'+(s.style==='bars'?'<meter max="'+g.m+'" value="'+g.x+'"></meter>':'')+'</section>'}).join('')+'</div>'
  if(!shown.length)html+='<div class="say">No gauges chosen</div>'
  const run=v.fire270
  if(s.notes&&run&&run.cranking)html+='<div class="say crank">Cranking   ·   '+Math.round(run.rpm)+' rpm'+(run.efi?'':'   ·   Bowl '+Math.round(run.bowl)+'%')+'</div>'
  if(s.notes&&v.note155)html+='<div class="say'+(v.oilLamp155?' lamp':'')+'">'+safe(v.note155)+'</div>'
  body.innerHTML=html
  if(body.parentNode!==hud)hud.replaceChildren(body,gear)
  place()
 }
 const SPOTS=[['Top left',0,0],['Top',.5,0],['Top right',1,0],['Left',0,.5],['Middle',.5,.5],['Right',1,.5],['Bottom left',0,1],['Bottom',.5,1],['Bottom right',1,1]]
 function menu(){
  const opts=(k,list)=>'<div class="opts">'+list.map(([v,t])=>'<button data-set="'+k+'" data-v="'+v+'" class="'+(String(s[k])===String(v)?'on':'')+'">'+t+'</button>').join('')+'</div>'
  const row=(t,x)=>'<div class="set"><span>'+t+'</span>'+x+'</div>'
  box.innerHTML='<header><h3>Arrange gauges</h3><button data-do="close">Done</button></header>'+
   row('Layout',opts('layout',[['box','Box'],['row','Row'],['column','Column']]))+row('Style',opts('style',[['bars','Bars'],['dials','Dials'],['numbers','Numbers']]))+
   row('Background',opts('back',[['solid','Solid'],['glass','Glass'],['none','None']]))+row('Units',opts('metric',[['false','US'],['true','Metric']]))+
   row('Size','<div class="opts"><button data-do="smaller">−</button><button data-do="actual">'+Math.round(s.size*100)+'%</button><button data-do="bigger">+</button></div>')+
   row('Place','<div class="spots">'+SPOTS.map(([t,x,y],i)=>'<button data-spot="'+i+'" class="'+(s.x===x&&s.y===y?'on':'')+'">'+t+'</button>').join('')+'</div>')+
   row('Hidden ones',opts('alert',[['true','Show if in trouble'],['false','Stay hidden']]))+row('Messages',opts('notes',[['true','Show'],['false','Hide']]))+
   '<div class="list">'+s.order.map((k,i)=>'<div class="'+(s.off.includes(k)?'off':'')+'"><button data-gauge="'+k+'">'+(s.off.includes(k)?'○':'●')+'   '+NAMES[k]+'</button><button data-move="-1" data-k="'+k+'"'+(i?'':' disabled')+'>▲</button><button data-move="1" data-k="'+k+'"'+(i<s.order.length-1?'':' disabled')+'>▼</button></div>').join('')+'</div>'+
   '<p>Drag the gauges anywhere. They line up with the edges and the middle. Boost, injector and lambda only show on an engine that has them.</p><footer><button data-do="reset">Reset layout</button></footer>'
 }
 function refresh(keep){const top=box.scrollTop;if(open)menu();draw(last);if(keep!==false)box.scrollTop=top}
 function toggle(on){open=on&&!!last;box.hidden=!open;save();refresh()}
 box.addEventListener('click',e=>{
  const b=e.target.closest('button');if(!b)return
  const q=b.dataset
  if(q.set){const v=q.v==='true'?true:q.v==='false'?false:q.v;s[q.set]=v}
  else if(q.spot){[,s.x,s.y]=SPOTS[+q.spot]}
  else if(q.gauge)s.off=s.off.includes(q.gauge)?s.off.filter(k=>k!==q.gauge):[...s.off,q.gauge]
  else if(q.move){const i=s.order.indexOf(q.k),j=i+Number(q.move);if(i<0||j<0||j>=s.order.length)return;[s.order[i],s.order[j]]=[s.order[j],s.order[i]]}
  else if(q.do==='close')return toggle(false)
  else if(q.do==='smaller')s.size=Math.max(.5,Math.round((s.size-.1)*10)/10)
  else if(q.do==='bigger')s.size=Math.min(2,Math.round((s.size+.1)*10)/10)
  else if(q.do==='actual')s.size=1
  else if(q.do==='reset')s=FRESH()
  s=tidy(s);save();refresh()
 })
 gear.addEventListener('pointerdown',e=>e.stopPropagation())
 gear.addEventListener('click',e=>{e.stopPropagation();toggle(!open)})
 hud.onpointerdown=e=>{
  if(e.button||!last)return
  drag={x:e.clientX-hud.offsetLeft,y:e.clientY-hud.offsetTop,id:e.pointerId};hud.setPointerCapture(e.pointerId)
 }
 hud.onpointermove=e=>{
  if(!drag||drag.id!==e.pointerId)return
  const w=innerWidth-hud.offsetWidth,h=innerHeight-hud.offsetHeight
  s.x=w>0?snap((e.clientX-drag.x)/w,w):0;s.y=h>0?snap((e.clientY-drag.y)/h,h):0
  place()
 }
 hud.onpointerup=hud.onpointercancel=hud.onlostpointercapture=()=>{if(drag){drag=null;save();if(open)refresh()}}
 addEventListener('resize',()=>{if(last)place()})
 return draw
}
