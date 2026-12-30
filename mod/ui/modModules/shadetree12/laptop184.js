import {pick119} from './pick119.js'
import {mountViewer} from './viewer.js'
import {keywords,matches,name119} from './find184.js'
import {model440,model140,model185,car184,panels184,paint184,look184,carLook184} from './showroom440.js'
import {shots185} from './shots185.js'
import {tiles185,swatch185} from './kinds185.js'

// The laptop. One parts catalog and four short pages. Everything it can do is
// a click on a row Lua sent, so prices and stock are always checked in Lua.
const arr=x=>Array.isArray(x)?x:[]
const usd=n=>'$'+Math.round(n).toLocaleString('en-US')
const money=n=>n==null?'Sandbox':usd(n)
const num=(x,d)=>Number.isFinite(x)?x.toFixed(d):'—'
const TABS=[['parts','Parts'],['work','Work'],['cars','Cars'],['racing','Racing'],['tune','Tune']]
const SHELVES=[
 ['Outside',[['wheels','Wheels and tires'],['hoods','Hoods'],['fenders','Fenders'],['trunks','Trunk and spoilers'],['bumpers','Bumpers'],['lights','Grilles and lights'],['doors','Doors and glass'],['extras','Trim and extras'],['s24','Body paint']]],
 ['Cabin',[['seats','Seats'],['steer','Steering wheels'],['gauges','Cage and gauges']]],
 ['Engine',[['carb','Carburetors'],['efi','EFI'],['intake','Intakes'],['boost','Boost and nitrous'],['cams','Cams and valvetrain'],['heads','Cylinder heads'],['bottom','Bottom end'],['exhaust','Exhaust'],['cooling','Cooling and belts'],['battery','Battery and ignition'],['fuel','Fuel system'],['enginepaint','Covers, caps and paint'],['s54','Head bench'],['s55','Piston bench']]],
 ['Underneath',[['trans','Transmissions'],['clutch','Clutches'],['rear','Rear end'],['susp','Springs and steering'],['brakes','Brakes'],['launch','Launch gear']]],
 ['Shop',[['hand','Hand tools'],['testers','Testers'],['equipment','Lift, dyno and stand'],['fuelcan','Fuel'],['fittings','Shelves and lights'],['s52','On your shelves'],['s38','Removed parts']]]]
const NAME=new Map(SHELVES.flatMap(s=>s[1]))
const FRONT={wheels:'w_wheel_14a_15x8_Chrome',carb:'quad',cams:'camshaft3',heads:'head3',exhaust:'auxLong',boost:'r6Case1Kit140',rear:'u5diff2',brakes:'r6disc2'}
const UI='/ui/modModules/shadetree12/'
const SWATCH=['#667684','#d44a18','#245fac','#146c4d','#858e94','#efe6ce','#22232a','#951c28','#f1b465','#55aca2']
const STATUS=/^(locked|overview|active|needs\b.*|in progress|unavailable|installed|fitted|filed|sold|selected|done|claimed|open|free|assembled|open now|closed|fully checked|no more checks|in your .*|on your .*|on the (car|engine)|ready|complete)$/i
const hex=c=>[1,3,5].map(i=>parseInt(c.slice(i,i+2),16))
// Lua takes plain table literals. Text goes through the same escapes as JSON.
const lit=v=>Array.isArray(v)?'{'+v.map(lit).join(',')+'}':v===true||v===false?String(v):typeof v==='number'?String(v):typeof v==='string'?JSON.stringify(v.replace(/[\u0000-\u001f]/g,' ')):'{'+Object.entries(v).map(([k,x])=>k+'='+lit(x)).join(',')+'}'
const CSS=`:host{all:initial}.pick119{background:#fff!important;color:#111!important;border:2px solid #111!important;border-radius:0!important}.pick119 div{border-radius:0!important}.pick119 div.on{background:#ffd21a!important}.pick119 div.now{color:#111!important}*{box-sizing:border-box}h1,h2,h3,h4,p{margin:0}ul{list-style:none;margin:0;padding:0}img{display:block;max-width:100%}
button,input,select{font:inherit;color:inherit}button{cursor:pointer;border:0;background:none;padding:0;text-align:left}button:disabled{cursor:default;opacity:.45}button:focus-visible,input:focus-visible,select:focus-visible,canvas:focus-visible{outline:3px solid #1673ff;outline-offset:2px}
.back{position:absolute;inset:0;background:#0b0b0acc;pointer-events:auto;overflow:hidden}.stage{position:absolute;left:0;top:0;width:1600px;height:900px;transform-origin:0 0;overflow:hidden;border-radius:12px;box-shadow:0 0 0 16px #1a1b1c,0 0 0 18px #3a3c3e,0 30px 80px #000c;background:#fff;color:#111;font:18px/1.3 "Segoe UI",sans-serif}
h1,h2,h3,header,b,.idx h4{font-family:"Bahnschrift Condensed","Bahnschrift","Arial Narrow",sans-serif;font-stretch:condensed}
header{background:#ffd21a;height:92px;display:flex;align-items:center;gap:28px;padding:0 34px}.logo{font-weight:700;font-size:56px;letter-spacing:-1px;transform:skewX(-9deg);color:#d3121b}nav.tabs{display:flex;height:100%;flex:1}nav.tabs button{font-size:29px;font-weight:600;padding:0 24px}nav.tabs button:hover{background:#ffe679}nav.tabs .on{background:#111;color:#ffd21a}header h1{flex:1;font-size:40px}
#q{width:270px;padding:11px 14px;border:3px solid #111;border-radius:0;background:#fff;font:18px "Segoe UI",sans-serif}#q::-webkit-search-cancel-button{cursor:pointer}.cash{font-size:32px}.shut{font-size:34px;line-height:1;padding:4px 10px 8px}.shut:hover{background:#111;color:#ffd21a}
.cols{display:grid;grid-template-columns:232px minmax(0,1fr) 330px;height:808px}.cols.two{grid-template-columns:232px minmax(0,1fr)}.cols.one,.cols.bare{grid-template-columns:1fr}.one .main{padding:32px 60px}.bare .main{padding:0}.one .idx,.bare .idx,.one .side,.bare .side,.two .side{display:none}.idx{background:#f2f2f0;padding:12px 0 12px 26px;overflow:auto}.idx h4{font-size:15px;margin:8px 0 1px;color:#d3121b}.idx button{display:block;width:100%;padding:2px 8px;margin-left:-8px;font-size:16px;line-height:1.25}.idx button:hover{text-decoration:underline}.idx .on{background:#111;color:#fff}.two .idx{padding-top:26px}.two .idx button{font-size:19px;padding:7px 10px}
.main{padding:24px 28px;overflow:auto}.main h1{font-size:46px;line-height:1}.flat .v3{display:none}.hd{display:flex;align-items:end;justify-content:space-between;gap:20px}.hd button{padding:8px 14px;font-weight:600}.hd .on{background:#111;color:#fff}.lead{margin-top:10px;font-size:19px;color:#333}
.go,.buy,.quiet{background:#111;color:#fff;padding:11px 18px;font-weight:600;white-space:nowrap}.buy:hover,.go:hover{background:#d3121b}.quiet{background:#e6e6e3;color:#111}.quiet:hover{background:#ffd21a}.in{color:#1b6b2b;font-weight:600}.own{color:#555;font-weight:600}.w{font-weight:600}.bad{color:#b3121a;font-weight:600}.used{text-decoration:underline;text-underline-offset:4px;font-weight:600}.used:hover{color:#d3121b}.pr{color:#d3121b}
.side{border-left:3px solid #111;padding:24px 22px;overflow:auto}.side h2{font-size:32px;margin-bottom:8px}.side .go{width:100%;text-align:center;margin:12px 0 26px;padding:15px}.side>p{margin-bottom:24px}.sum{display:flex;justify-content:space-between;border-top:3px solid #111;padding-top:10px;font-size:20px}.sum b{font-size:30px}small{font-size:15.5px;color:#444}
.ol{font-size:16.5px}.ol li{display:flex;align-items:center;gap:10px;padding:9px 0;border-bottom:1px solid #ddd}.ol img{width:58px;height:44px;object-fit:contain;flex:none}.ol li>div{flex:1;min-width:0}.ol small{display:block}.ol b{font-size:21px}.ol .here small{color:#1b6b2b;font-weight:600}.ol .acts{display:flex;gap:14px;flex-wrap:wrap;margin-top:3px;font-size:15.5px}.x{font-size:24px;line-height:1;padding:4px 8px}.x:hover{background:#111;color:#fff}.qty{display:flex;align-items:center;gap:4px;font-size:15.5px;margin-top:2px}.qty button{width:26px;height:24px;text-align:center;background:#e6e6e3;font-weight:700}.ship{display:flex;gap:9px;align-items:center;margin-top:10px;font-size:16px}.ship input{width:19px;height:19px;accent-color:#d3121b}
.cover{background:#d3121b;color:#fff;margin:-24px -28px 0;height:356px;padding:44px 40px;position:relative;overflow:hidden}.cover h1{font-size:82px;line-height:.92;width:470px}.cover p{margin-top:16px;width:400px;font-size:20px}.cover img{position:absolute;right:-8px;top:-18px;width:590px;height:393px}
.tiles{display:grid;grid-template-columns:repeat(4,1fr);gap:18px;margin-top:24px}.tiles button{background:#f2f2f0;padding:12px 14px 14px;font:600 25px "Bahnschrift Condensed",Bahnschrift,sans-serif}.tiles button:hover{background:#ffd21a}.tiles img{height:122px;width:100%;object-fit:contain;margin-bottom:4px}
.v3{position:relative;background:radial-gradient(ellipse at 50% 55%,#fdfdfc,#dcdcd8 85%);overflow:hidden}.v3 canvas{position:absolute;inset:0;display:block;width:100%;height:100%;cursor:grab;touch-action:none;outline-offset:-4px}.v3 canvas:active{cursor:grabbing}.v3>img{position:absolute;inset:0;width:100%;height:100%;object-fit:contain;padding:6px;user-select:none}.v3.turns>img{cursor:grab}.v3.live>img{visibility:hidden}.v3 .say{position:absolute;right:12px;top:10px;font-size:15px;color:#555}.vt{position:absolute;left:12px;bottom:12px;display:flex}.vt button{padding:9px 15px;background:#fff;font-weight:600;border:2px solid #111}.vt button+button{border-left:0}.vt .on{background:#111;color:#fff}
.plate{display:grid;grid-template-columns:590px minmax(0,1fr);gap:28px;margin-top:16px}.plate.flat{grid-template-columns:1fr}.plate .v3{height:392px}.plate h2{font-size:42px;line-height:1}.plate p{margin-top:9px;font-size:18.5px;line-height:1.35}.pay{display:flex;align-items:center;flex-wrap:wrap;gap:12px 20px;margin-top:16px}.pay .pr{font-size:48px;line-height:1}.facts{margin-top:9px;font-size:17px;color:#333}.facts li{padding:1px 0}
.grid{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:14px;margin-top:18px}.card{content-visibility:auto;contain-intrinsic-size:auto 178px;padding:8px 10px 10px;background:#f2f2f0;display:flex;flex-direction:column;min-height:96px}.card .im{height:98px;display:grid;place-items:center}.card img{height:98px;width:100%;object-fit:contain}.card h3{font-size:20px;line-height:1.1;margin-top:6px}.card small{line-height:1.2;margin:2px 0 4px}.card b{font-size:23px;color:#d3121b;margin-top:auto}.card .own{font:600 16px "Segoe UI",sans-serif;margin-top:auto;color:#555}.card:hover{background:#ffeb9c}.card.on{background:#ffd21a}.card.on b{color:#111}.card .n{font:600 15.5px "Segoe UI",sans-serif;color:#1b6b2b;margin:1px 0 0}.kinds{display:flex;flex-wrap:wrap;gap:6px;margin-top:12px}.kinds button{background:#f2f2f0;padding:6px 11px;font-size:16.5px;font-weight:600;border:2px solid transparent}.kinds button:hover{background:#ffeb9c}.kinds .on{background:#111;color:#fff}.kinds i{display:inline-block;width:18px;height:18px;margin-right:8px;vertical-align:-3px;border:1px solid #0004}.plate .has{color:#1b6b2b;font-weight:600;font-size:17px}.more{margin-top:18px}
.wfs{display:grid;grid-template-columns:150px 1.5fr 1fr 1fr 1.6fr auto;gap:10px;margin:14px 0 10px}select{height:44px;padding:0 8px;border:2px solid #111;background:#fff;border-radius:0;min-width:0;width:100%}.clr{text-decoration:underline;padding:0 8px}.ws{display:grid;grid-template-columns:392px 1fr;gap:24px}.wl{overflow:auto;height:540px}.wl button{display:grid;grid-template-columns:104px 1fr auto;gap:10px;align-items:center;width:100%;padding:6px 10px 6px 6px;border-bottom:1px solid #ccc;font-size:16px;line-height:1.3}.wl .im{width:104px;height:76px}.wl .im img{width:104px;height:76px;object-fit:contain}.wl span b{display:block;font-size:22px;line-height:1.1}.wl button:hover{background:#f2f2f0}.wl .on{background:#ffd21a!important}.wl .p{font-size:26px;color:#d3121b}.wl .on .p{color:#111}.wv .v3{height:352px}.wv h2{font-size:34px;line-height:1.05;margin-top:12px}.tp{display:flex;align-items:center;gap:12px;margin:10px 0 8px}.none{margin-top:30px;font-size:22px}.pager{display:flex;flex-wrap:wrap;white-space:nowrap;align-items:center;gap:16px;padding:8px 0 0;font-size:16px}.pager label{display:flex;gap:7px;align-items:center}.pager input{width:18px;height:18px;accent-color:#d3121b}.pager .quiet{padding:6px 12px}
.tick{margin-top:18px}.tick article{display:grid;grid-template-columns:1fr 250px;gap:30px;align-items:center;border-bottom:3px solid #111;padding:16px 14px;min-height:112px}.tick article:first-child{border-top:3px solid #111}.tick article.on{background:#fff3b8}.tick h2{font-size:33px;line-height:1.05}.tick p{font-size:19px;margin-top:4px}.tick small{display:block;margin-top:4px}.amt b{display:block;font-size:36px;color:#d3121b;margin-bottom:8px;line-height:1}.amt{display:flex;flex-direction:column;align-items:flex-start;gap:8px}.amt b{margin:0}h2.sub{font-size:32px;margin-top:30px}
.ads{display:grid;grid-template-columns:repeat(3,1fr);gap:26px;margin-top:18px}.ads article{display:flex;flex-direction:column}.ads .im{background:linear-gradient(#dfe6ea 58%,#bdbbb4 58%);height:172px;display:grid;place-items:center}.ads .im img{height:168px;width:100%;object-fit:contain}.ads h2{font-size:31px;margin-top:10px;line-height:1.05}.ads .pr{font-size:33px}.ads p{margin:6px 0 10px;line-height:1.35;font-size:17px}.ads footer{margin-top:auto;display:flex;flex-wrap:wrap;gap:8px}.ads footer button{padding:9px 14px}.minebar{display:flex;align-items:center;gap:26px;background:#ffd21a;margin-top:18px;padding:12px 26px}.minebar>div{flex:1}.minebar h2{font-size:32px}
.race{display:grid;grid-template-columns:1fr 470px;gap:44px}.ladder{width:100%;border-collapse:collapse;margin-top:14px;font-size:18px}.ladder td{border-top:2px solid #111;padding:8px 10px}.ladder b{font-size:28px;display:block;line-height:1}.ladder .et{font:700 42px "Bahnschrift Condensed",Bahnschrift,sans-serif}.ladder .next{background:#ffd21a}.ladder .done{color:#777}.ladder small{display:block}.slip{border-collapse:collapse;font-size:22px;width:100%;margin-top:14px;background:#f2f2f0}.slip td,.slip th{padding:8px 16px;text-align:right}.slip td:first-child{text-align:left}.slip .et{background:#111;color:#fff;font-weight:800}.best{font-size:22px;margin:18px 0}.best b{font-size:40px;color:#d3121b;margin-left:10px}.runs{display:flex;flex-wrap:wrap;gap:8px;margin:12px 0}.runs button{background:#f2f2f0;padding:7px 12px}.runs .on{background:#111;color:#fff}
.set{display:flex;align-items:center;gap:14px;border-top:2px solid #111;padding:10px 0;font-size:19px}.set>span{flex:1}.set b{font-size:26px;min-width:90px;text-align:center}.set button{background:#e6e6e3;padding:7px 13px;font-weight:600}.set button:hover{background:#ffd21a}
.lock{margin-top:26px;columns:2;column-gap:40px;font-size:16.5px;color:#444}.lock li{break-inside:avoid;padding:3px 0}.lock b{color:#111;font-size:19px}
.tune{display:grid;grid-template-columns:1fr 560px;gap:60px;padding:32px 48px;height:808px;overflow:auto}.tune h1{font-size:46px;margin-bottom:12px}.tr{display:grid;grid-template-columns:230px 1fr 110px;gap:20px;align-items:center;border-top:2px solid #111;padding:13px 0;font-size:20px}.tr output{font-weight:700;text-align:right}.tr input{width:100%;height:28px;accent-color:#d3121b}.tr.off{color:#888}svg text{font:15px "Segoe UI",sans-serif}.todo{margin-top:14px;font-size:20px}.todo li{padding:8px 0;border-top:1px solid #ccc}.todo .ok{color:#1b6b2b}
.toast{position:absolute;left:260px;right:260px;bottom:20px;background:#111;color:#fff;padding:14px 20px;font-size:19px;display:flex;gap:20px;align-items:center;box-shadow:0 8px 26px #0007}.toast span{flex:1}.toast button{font-size:24px;padding:0 6px}`

export function laptop184(root,safe){
 const host=document.createElement('div')
 host.id='lap184';host.style.cssText='position:absolute;inset:0;display:none'
 root.appendChild(host)
 const node=host.attachShadow({mode:'open'})
 node.innerHTML='<style>'+CSS+'</style><div class="back"><div class="stage"></div></div>'
 // The game never shows a native list, and ours has to live in this root.
 pick119(node)
 const stage=node.querySelector('.stage'),$=q=>node.querySelector(q)
 let p=null,market=[],lap={},tab='parts',at='',query='',sort='',pick=0,onCar=false,limit=60,sect={},wq='',slip=0,pickup=false,toast='',seen=null,drag=null,ordered=0,wheelAsk=false
 const cart=[]

 const lua=code=>window.bngApi.engineLua('if shadetree_workshop then shadetree_workshop.'+code+' end')
 const send=(a,n)=>lua("computer('"+a+"'"+(n===undefined?'':','+lit(n))+')')
 // The laptop sits outside BeamNG's own input fields. Tell the game while
 // someone types, or the walking keys stay live underneath.
 let typing=false
 const text=el=>el?.matches?.('input')&&['text','search'].includes(el.type)
 const type=on=>{if(typing!==on){typing=on;window.bngApi.engineLua('setCEFTyping('+on+')')}}
 node.addEventListener('focusin',e=>{if(text(e.target))type(true)})
 node.addEventListener('focusout',e=>{if(text(e.target))type(false)})
 const release=()=>type(false),resume=()=>{if(text(node.activeElement))type(true)}
 window.addEventListener('blur',release);window.addEventListener('focus',resume)
 const fit=()=>{const w=innerWidth,h=innerHeight,k=Math.min((w-40)/1600,(h-40)/900);stage.style.transform='translate('+(w-1600*k)/2+'px,'+(h-900*k)/2+'px) scale('+k+')'}
 window.addEventListener('resize',fit)

 const btn=(a,t,c='',more='')=>'<button data-a="'+a+'" class="'+c+'" '+more+'>'+t+'</button>'
 const clean=s=>String(s||'').replace(/ *\/ *(Delivery in \d+ min|In stock|New|At parts bench|Installed)\b/gi,'').replace(/^(Delivery in \d+ min|In stock|New|Installed)\b *(\/ *)?/i,'')
 // Lua still calls the part you picked for a socket "staged".
 const word=s=>String(s||'').replace(/^Stage$/,'Fit this one next').replace(/\bStaged\b(?=\s*(\/|$))/g,'Picked to fit next').replace(/\bStaged\b/g,'Picked').replace(/\bstaged\b/g,'picked')
 const say=s=>safe(word(clean(s))).replace(/\s*(?:\/|·|•)\s{2,}|\s{2,}(?:\/|·|•)\s*/g,', ')
 const nice=r=>safe(name119(r).replace(/ • |\s+\/\s+/g,', '))
 const bare=r=>r.price>0?String(r.spec||'').replace(/^\$[\d,]+(\s{2,}\/\s{2,}|$)/,''):r.spec
 const split=s=>String(s||'').split(/\s{2,}[/·]\s{2,}/)
 const id=r=>r.source*1000+r.slot
 const rowsOf=n=>arr(arr(lap.sections).find(s=>s.app===n)?.rows)
 const sectName=n=>arr(lap.sections).find(s=>s.app===n)?.title||''

 /* Pictures. Every part has a still one, made ahead of time. A shape is only
    fetched and drawn when someone turns it or looks at it on the car. */
 const shot=r=>[r.shot185,r.picture184&&r.picture184.replace(/^.*\/|\.\w+$/g,''),r.preview440&&/gelcoat/i.test(r.tip||'')&&r.preview440+'_gel',r.image140,r.source===23||r.wheel500?r.preview440:'',r.own184,r.mesh].find(k=>k&&shots185.has(k))
 const picture=r=>{const k=shot(r);return k?'<img alt="" loading="lazy" decoding="async" src="'+UI+'shots185/'+safe(k)+'.webp">':''}
 // The game's own shape, and the shop's.
 const shapeOf=r=>r.wheel500||/^barstow/.test(r.preview440||'')?r.preview440:r.own184||(r.image140?'':r.preview440)||''
 const turns=r=>!!(shapeOf(r)&&!/^stg_/.test(shapeOf(r))||[r.image140,r.mesh].some(k=>k&&model185(k)))
 const viewer=(r,car)=>{const k=shot(r),t=turns(r);return '<div class="v3'+(t?' turns':'')+'">'+(k?'<img alt="" draggable="false" src="'+UI+'shots185/'+(r.wheel500?'':'big/')+safe(k)+'.webp">':'')+'<span class="say"></span>'+
  (car||t?'<div class="vt">'+(car?btn('look:0','The part',onCar?'':'on')+btn('look:1','See on your car',onCar?'on':''):btn('turn','Turn it around'))+'</div>':'')+'</div>'}
 let shown=0
 function mount(r,held){
  const box=$('.v3'),hint=$('.v3 .say')
  if(!box||!r||box.dataset.wait)return
  let c=$('#v3')
  if(c)return
  box.dataset.wait=1
  c=document.createElement('canvas');c.id='v3';c.tabIndex=0;c.setAttribute('aria-label','3D view. Drag to turn, scroll to zoom.')
  const turn=++shown,w=box.clientWidth,h=box.clientHeight,k=1000/w
  const draw=(m,look)=>{
   if(turn!==shown||!box.isConnected)return
   delete box.dataset.wait
   if(!m){hint.textContent=onCar?'No car view for this one':box.querySelector('img')?'':'No picture';return}
   box.insertBefore(c,hint)
   c.dataset.view=[...look,1000,Math.round(h*k)];if(gelcoat&&!onCar)m={...m,rgb:{...m.rgb,paint:[205,203,192]}}
   mountViewer(c,m);hint.textContent='';box.classList.add('live')
   if(held&&held.down)try{c.setPointerCapture(held.id)}catch(e){}
  }
  hint.textContent='…'
  const key=shapeOf(r),gelcoat=/gelcoat/i.test(r.tip||'')
  const paint=hex(SWATCH[p.finish600?.paint]||SWATCH[0])
  // Let the click paint first. The shape can take a moment to arrive.
  setTimeout(()=>{
   if(turn!==shown)return
   if(onCar&&(r.wheel500||panels184(key))){
    const rear=r.wheel500?r.wheel500.side==='Rear':false
    return car184(r.wheel500?{wheel:key,both:r.wheel500.side==='Both',paint,rim:r.wheel500.finish}:{part:key,paint,gelcoat},m=>draw(m,r.wheel500?(rear?[Math.PI-.75,.14]:[-.75,.14]):carLook184(key)))
   }
   const spare=()=>{const names=[r.image140,r.mesh].filter(Boolean),next=()=>{const n=names.shift();n?model140(n,m=>m?draw(m,look184(n)):next()):draw()};next()}
   if(key)model440(key,m=>m?draw(m,look184(key)):spare(),r.wheel500?.finish)
   else spare()
  },20)
 }
 let held=null
 const onShelf=()=>at==='wheels'?wheelRow():chosen()?.r
 node.addEventListener('pointerdown',e=>{if(e.target.tagName==='IMG'&&e.target.parentNode.classList.contains('turns')){held={id:e.pointerId,down:true};mount(onShelf(),held)}})
 node.addEventListener('pointerup',()=>{if(held)held.down=false})
 // A picture that never arrives leaves no hole.
 node.addEventListener('error',e=>{const b=e.target.parentNode;if(e.target.tagName!=='IMG'||!b)return;if(b.className==='im')b.remove();else e.target.remove()},true)

 /* The order form */
 const inCart=(k,used)=>cart.find(x=>x.k===k&&(used===undefined||x.used===used))
 const total=()=>cart.reduce((s,x)=>s+x.p*x.qty,0)
 function remap(){
  const at=new Map(market.map(x=>[id(x.r),x]))
  for(const x of cart){
   if(x.wheel)continue
   const m=at.get(x.k),price=m&&(x.used?m.r.used500:m.r.price)
   x.i=m&&m.i;x.gone=!(price>0)
   if(price>0){x.changed=x.p!==price;x.p=price}
  }
 }
 function add(r,i,used){
  const k=r.key500||id(r)
  if(inCart(k)||cart.length>=32)return
  const price=used?r.used500:r.price
  if(!(price>0))return
  cart.push({k,i,wheel:!!r.key500,used:!!used,qty:1,max:used||r.key500?1:r.limit140||1,p:price,n:r.key500?r.name.replace(/\s+\/\s+/g,', '):name119(r).replace(/ • |\s+\/\s+/g,', '),alder:r.alder510&&!used,
   sub:[r.wheel500?({Front:'Front pair',Rear:'Rear pair',Both:'Set of four'}[r.wheel500.side]+', '+r.wheel500.tire):'',used?'Used':''].filter(Boolean).join(', '),pic:picture(r)})
  if(!r.alder510||used)pickup=false
  toast=''
 }
 function order(){
  if(!cart.length||cart.some(x=>x.gone))return
  ordered=p.marketVersion
  send('order184',[p.marketVersion,pickup?1:0,...cart.map(x=>[x.wheel?x.k:x.i,x.qty,x.used?1:0,x.p])])
 }
 function side(){
  const short=p.cash!=null&&total()>p.cash,gone=cart.some(x=>x.gone),canPick=cart.length&&cart.every(x=>x.alder)
  if(!canPick)pickup=false
  const lines=cart.map((x,n)=>'<li>'+(x.pic||'')+'<div>'+safe(x.n)+(x.sub?'<small>'+safe(x.sub)+'</small>':'')+
   (x.gone?'<small class="bad">No longer listed</small>':x.changed?'<small class="bad">The price changed</small>':'')+
   (x.max>1?'<div class="qty">'+btn('less:'+n,'−','',x.qty<2?'disabled':'')+x.qty+btn('plus:'+n,'+','',x.qty>=x.max?'disabled':'')+'</div>':'')+'</div><b>'+usd(x.p*x.qty)+'</b>'+btn('drop:'+n,'×','x','aria-label="Remove '+safe(x.n)+'"')+'</li>').join('')
  const coming=arr(lap.coming).map((o,n)=>'<li class="'+(o.here?'here':'')+'"><div>'+say(o.name)+'<small>'+say(String(o.when||'').replace(/^ETA /,'Arrives in '))+'</small>'+
   (o.action||o.hold?'<div class="acts">'+(o.action?btn('come:'+n,say(o.action),'used'):'')+(o.hold?btn('hold:'+n,'Pick it up at Alder','used'):'')+'</div>':'')+'</div></li>').join('')
  return '<h2>Order form</h2>'+(cart.length?'<ul class="ol">'+lines+'</ul><div class="sum"><span>Total</span><b>'+usd(total())+'</b></div>'+
   (canPick?'<label class="ship"><input type="checkbox" data-c="pickup" '+(pickup?'checked':'')+'>I’ll pick it up at Alder</label>':'')+
   btn('order',gone?'Remove what’s gone first':short?'Not enough cash':'Order'+(p.cash==null?'':' for '+usd(total())),'go',short||gone?'disabled':''):'<p>Pick something and it lands here.</p>')+
   '<h2>Coming to you</h2>'+(coming?'<ul class="ol">'+coming+'</ul>':'<p>Nothing on the way.</p>')
 }

 /* Parts */
 let shelves=new Map()
 const shelf=k=>shelves.get(k)||[]
 const tilesOf=k=>{const l=shelf(k);return l.tiles||(l.tiles=tiles185(l))}
 // The part on the plate: the one picked, or the first one for sale.
 function chosen(){const l=shelf(at);return l.find(x=>x.i===pick)||tilesOf(at).flatMap(t=>t.rows.map(v=>v.x)).find(x=>priced(x.r))||l[0]}
 const priced=r=>r.price>0,gift=r=>r.price===0&&/^order$/i.test(r.action||'')
 const weight=r=>{
  const n=parseFloat(String(r.weight183||'').match(/([\d.]+) lb/)?.[1])
  if(!n)return ''
  const d=r.mine184&&!r.on184?Math.round(r.mine184-n):0
  return say(String(r.weight183).replace(/^Weight /,''))+(d>0?', '+d+' lb lighter than yours':d<0?', '+-d+' lb heavier than yours':'')
 }
 const state=r=>{const s=String(r.spec||'')
  return r.on184||/^(fitted|installed)$/i.test(r.action)||/\bInstalled\b|^On the car$/.test(s)?'On your car':
   /^locate$/i.test(r.action)||/\b(In shop|On rack|On pallet|On ground|With the spares|On shelf|Back shelves|Shop floor|In bay|Loose in workshop|On charger|Tool chest)\b/.test(s)?'You have this':
   /^(in transit|on its way)|\b(In transit|In parcel|Coming to you)\b/i.test(s)?'On its way':STATUS.test(r.action||'')?r.action:''}
 const mineOf=v=>[v.x.r,v.also?.r].map(r=>r&&(state(r)||r.on184&&'On your car')).find(Boolean)||''
 // One tile for the part, whatever sizes and colors it comes in.
 function card(t,on,hit){
  const v=hit||t.rows.find(v=>v.x===on)||t.rows.find(v=>priced(v.x.r))||t.rows[0],r=v.x.r,im=picture(r)
  const prices=t.rows.map(v=>v.x.r).filter(priced).map(r=>r.price),low=Math.min(...prices),own=[...new Set(t.rows.map(mineOf).filter(Boolean))],free=t.rows.some(v=>gift(v.x.r))
  const note=own.find(s=>/on your/i.test(s))||own[0]||''
  return '<button class="card" data-a="pick:'+v.x.i+'">'+(im?'<div class="im">'+im+'</div>':'')+'<h3>'+(hit||t.rows.length<2&&!t.title?nice(r):safe(t.title))+'</h3>'+(t.rows.length>1&&!hit?'<small>'+t.rows.length+' choices</small>':'')+
   (hit&&priced(r)?'<b>'+usd(r.price)+'</b>':prices.length?'<b>'+(prices.some(n=>n!==low)?'from ':'')+usd(low)+'</b>':free?'<b>Free</b>':'<span class="own">'+safe(note||r.spec&&/^\$/.test(r.spec)&&r.spec||r.spec&&/^(On its way|In transit)/.test(r.spec)&&r.spec||'Yours')+'</span>')+(prices.length&&note?'<span class="n">'+safe(note)+'</span>':'')+'</button>'}
 // Which kind of it. Two questions (seat, color) get a line each.
 function kinds(t,v){
  if(t.rows.length<2)return ''
  const ax=t.rows.map(v=>v.label.split('|')),now=v.label.split('|')
  return now.map((_,n)=>{const names=[...new Set(ax.map(a=>a[n]))]
   if(names.length<2)return ''
   return '<div class="kinds">'+names.map(w=>{const to=t.rows.find((v,i)=>ax[i][n]===w&&ax[i].every((x,j)=>j===n||x===now[j]))||t.rows.find((v,i)=>ax[i][n]===w),c=swatch185(w);return btn('pick:'+to.x.i,(c?'<i style="background:'+c+'"></i>':'')+safe(w),w===now[n]?'on':'')}).join('')+'</div>'}).join('')
 }
 function plate(t,v){
  const x=v.x,r=x.r,k=id(r),mine=inCart(k),st=state(r),spec=say(bare(r)),used=/^Used • [^.]*\. */.exec(r.tip||''),other=v.also?.r
  const tip=say(used?r.tip.slice(used[0].length):r.tip),facts=arr(r.lines).concat(arr(r.detail)).map(say).filter(t=>t&&!spec.includes(t)&&!tip.includes(t)&&!t.includes(spec||'\0')).slice(0,5)
  const has=mineOf(v),full=mine&&mine.qty>=mine.max
  const act=priced(r)&&!STATUS.test(r.action||'')?(mine?'<span class="in">In your order</span>'+(full?'':btn('again:'+k,'Add another','quiet')):btn('add:'+x.i,'Add to order','buy')):
   priced(r)?'<span class="own">'+safe(r.action)+'</span>':st==='On your car'||st&&st!=='You have this'?'<span class="own">'+safe(st)+'</span>':r.action?btn('use:'+x.i,/^locate$/i.test(r.action)?'Where is it?':say(r.action),gift(r)?'buy':'quiet'):''
  const sell=[x,v.also].find(y=>y&&y.r.sell500>0)
  return '<h2>'+(t.rows.length>1?safe(t.title):nice(r))+'</h2>'+kinds(t,v)+(spec?'<p>'+spec+'</p>':'')+(tip&&tip!==spec?'<p>'+tip+'</p>':'')+
   (/^Needs /.test(r.fit140||'')&&!r.compatible140&&priced(r)?'<p class="bad">'+safe(r.fit140)+'</p>':'')+(facts.length?'<ul class="facts">'+facts.map(t=>'<li>'+t+'</li>').join('')+'</ul>':'')+(weight(r)?'<p class="w">'+weight(r)+'</p>':'')+
   '<div class="pay">'+(priced(r)?'<b class="pr">'+usd(r.price)+'</b>':gift(r)?'<b class="pr">Free</b>':'')+(priced(r)&&has?'<span class="has">'+safe(has)+'</span>':'')+act+(r.used500>0&&!mine?btn('add:'+x.i+':used','Used, '+usd(r.used500),'used'):'')+(sell?btn('sell:'+sell.i,'Sell yours for '+usd(sell.r.sell500),'used'):'')+'</div>'
 }
 const wheelRow=()=>p.app===22?arr(p.rows)[(p.i||1)-1]:null
 function wheels(){
  const f=p.filter500,d=p.page500
  if(!f||!d||p.app!==22)return {skel:'<div data-r="all"></div>',all:'<h1>Wheels and tires</h1><p class="none">Getting the wheel book…</p>'}
  const o=d.filterOptions||{},mode=f.mode||'Pair',order=(a,b)=>String(a).localeCompare(String(b),'en',{numeric:true})
  const drop=(k,all,labels)=>'<select data-f="'+k+'" aria-label="'+all+'"><option value="">'+all+'</option>'+[...new Set(arr(o[k]).concat(f[k]?[f[k]]:[]))].sort(order).map(v=>'<option value="'+safe(v)+'" '+(f[k]===v?'selected':'')+'>'+safe(labels?.[v]||v)+'</option>').join('')+'</select>'
  const any=f.rim||f.size||f.finish||f.tire||f.query
  const rows=arr(p.rows),r=wheelRow()
  const top='<div class="hd"><h1>Wheels and tires</h1><div>'+[['Pair','New wheels'],['Sell','Sell loose wheels']].map(m=>btn('wmode:'+m[0],m[1],mode===m[0]?'on':'')).join('')+'</div></div>'+
   '<div class="wfs">'+drop('side','Any axle',{Front:'Front pair',Rear:'Rear pair',Both:'Set of four'})+drop('rim','Any wheel')+drop('size','Any size')+drop('finish','Any color')+drop('tire','Any tire')+(any?btn('wclear','Clear','clr'):'')+'</div>'
  const pager='<div class="pager">'+(d.pages>1?btn('wpage:'+(d.page-1),'Back','quiet',d.page<2?'disabled':'')+d.page+' of '+d.pages+btn('wpage:'+(d.page+1),'Next','quiet',d.page>=d.pages?'disabled':''):'')+
   (mode==='Sell'?'':'<label><input type="checkbox" data-c="large" '+(f.showAll?'checked':'')+'>Show ones that may rub</label>')+(mode==='Pair'?'<label><input type="checkbox" data-c="owned" '+(f.owned?'checked':'')+'>Only ones I own</label>':'')+'</div>'
  if(!r)return {skel:'<div data-r="top"></div><div data-r="none"></div>',top,none:pager+'<p class="none">'+(mode==='Sell'?'No loose pair to sell. Take one off the car first.':'No wheel comes that way.')+'</p>'}
  const axle=x=>{const v=x.wheel500||{};return v.side==='Both'?'Set of four':v.side+(/^(single wheel|missing mate)$/i.test(x.status500)?' wheel':' pair')}
  const w=r.wheel500||{},title=axle(r)+', '+w.rim+' '+w.size+', '+String(w.finish).toLowerCase(),mine=inCart(r.key500),t=arr(r.tires500)
  return {skel:'<div data-r="top"></div><div class="ws"><div><div class="wl" data-r="wl"></div><div data-r="pager"></div></div><div class="wv"><div data-r="v3"></div><div data-r="info"></div></div></div>',top,pager,on:'wrow:'+(p.i||1),v3:viewer(r,true),
   wl:rows.map((x,i)=>{const v=x.wheel500||{};return '<button data-a="wrow:'+(i+1)+'"><div class="im">'+picture(x)+'</div><span><b>'+safe(v.rim)+'</b>'+safe(axle(x)+', '+v.size+', '+String(v.finish).toLowerCase())+'</span><b class="p">'+(x.price>0?usd(x.price):'Yours')+'</b></button>'}).join(''),
   info:'<h2>'+safe(title)+'</h2>'+(t.length>1?'<label class="tp">Tire<select data-f="pick">'+t.map((x,i)=>'<option value="'+(i+1)+'" '+(x.key===r.key500?'selected':'')+'>'+safe(x.name)+(x.price>0?', '+usd(x.price):'')+'</option>').join('')+'</select></label>':'<p>'+safe(w.tire||'')+'</p>')+
   '<p class="w">'+[weight(r),w.oversize?'May rub the fenders':''].filter(Boolean).join('. ')+'</p>'+(mode!=='Pair'||!(r.price>0)||r.trade184||/^order one$/i.test(r.action)?'<p>'+say(r.tip)+'</p>':'')+
   '<div class="pay">'+(r.price>0?'<b class="pr">'+usd(r.price)+'</b>':'')+(mine?'<span class="in">In your order</span>':mode==='Sell'?btn('wsell','Sell them','buy'):r.price>0?btn('wadd','Add to order','buy'):'<span class="own">'+safe(String(r.status500||'').replace(/Installed/g,'On your car'))+'</span>')+
   (r.used500>0&&!mine&&mode==='Pair'?btn('wadd:used','Used, '+usd(r.used500),'used'):'')+(r.sell500>0&&mode!=='Sell'?btn('wsell','Sell for '+usd(r.sell500),'used'):'')+'</div>'}
 }
 function parts(){
  const app=/^s(\d+)$/.exec(at),machine=arr(lap.sections).filter(s=>[29,44,45].includes(s.app))
  const index=SHELVES.concat(machine.length?[['Machine shop',machine.map(s=>['s'+s.app,s.title.replace(/^Machine shop,? */,'').replace(/^./,c=>c.toUpperCase())])]]:[]).map(([h,l])=>'<h4>'+h+'</h4>'+
   l.filter(([k])=>k==='wheels'||(/^s\d/.test(k)?rowsOf(+k.slice(1)).length:shelf(k).length)).map(([k,t])=>btn('cat:'+k,t)).join('')).join('')
  let body
  if(query.trim()){
   const hits=matches(words(),query),found=[],met=new Set()
   // A search for "383" opens on the 383, not on the first kit in the tile.
   for(const x of hits){const t=tilesOf(x.r.shelf184).find(t=>t.rows.some(v=>v.x===x||v.also===x));if(!t||met.has(t))continue;met.add(t);const n=hits.filter(h=>t.rows.some(v=>v.x===h)).length,v=t.rows.find(v=>v.x===x||v.also===x);found.push([t,n<t.rows.length?v:null])}
   body={skel:'<div data-r="all"></div>',all:'<h1>'+found.length+(found.length===1?' match':' matches')+'</h1><p class="lead">'+btn('wfind','Look in the wheel book for “'+safe(query.trim())+'”','used')+'</p><div class="grid findParts">'+found.slice(0,limit).map(([t,v])=>card(t,null,v)).join('')+'</div>'+(found.length>limit?btn('more','Show more','quiet more'):'')}
  }else if(at==='wheels')body=wheels()
  else if(app)body='<h1>'+safe(NAME.get(at)||sectName(+app[1]))+'</h1>'+list(+app[1])
  else if(at){
   let l=tilesOf(at)
   const x=chosen(),t=l.find(t=>t.rows.some(v=>v.x===x||v.also===x)),v=t&&t.rows.find(v=>v.x===x||v.also===x),lb=t=>parseFloat(String((t.rows.find(v=>weight(v.x.r))||t.rows[0]).x.r.weight183).match(/[\d.]+/)),low=t=>Math.min(...t.rows.map(v=>v.x.r).filter(priced).map(r=>r.price))
   const heavy=l.some(t=>t.rows.some(v=>weight(v.x.r)))
   if(sort==='light')l=l.filter(t=>t.rows.some(v=>weight(v.x.r))).sort((a,b)=>lb(a)-lb(b))
   else if(sort)l=l.filter(t=>t.rows.some(v=>priced(v.x.r))).sort((a,b)=>low(a)-low(b))
   const pic=v&&(shot(v.x.r)||turns(v.x.r))
   body={skel:'<div data-r="hd"></div><div class="plate '+(pic?'':'flat')+'"><div data-r="v3"></div><div data-r="info"></div></div><div class="grid" data-r="grid"></div>',on:v&&t,
    hd:'<div class="hd"><h1>'+safe(NAME.get(at)||'')+'</h1><div>'+btn('sort:','As listed',sort?'':'on')+btn('sort:price','Cheapest',sort==='price'?'on':'')+(heavy?btn('sort:light','Lightest',sort==='light'?'on':''):'')+'</div></div>',
    v3:v&&pic?viewer(v.x.r,panels184(v.x.r.preview440)):'',info:v?plate(t,v):'',grid:l.map(y=>card(y,x)).join('')}
  }else body='<div class="cover"><div><h1>Everything for your Barstow</h1><p>’68 to ’79. Order it here, it shows up at the garage door.</p></div><img alt="" src="'+UI+'shots185/big/crateV8.webp"></div><div class="tiles">'+
   Object.keys(FRONT).filter(k=>k==='wheels'||shelf(k).length).map(k=>btn('cat:'+k,(shots185.has(FRONT[k])?'<img alt="" src="'+UI+'shots185/'+FRONT[k]+'.webp">':'')+'<span>'+NAME.get(k)+'</span>')).join('')+'</div>'
  return {kind:'',idx:index,at:query?'':'cat:'+at,main:body,side:side()}
 }

 /* Rows Lua wrote, for the short pages */
 const plain=(app,s)=>[18,46,56].includes(app)?String(s||'').replace(/\s*\/\s*\d+%(?=\s|$)/g,''):s
 function act(app,i,r){
  const a=String(r.action||''),cost=priced(r)&&!a.includes('$')
  if(!a||/^(overview|refresh)$/i.test(a))return ''
  if(STATUS.test(a))return '<span class="own">'+safe(a)+'</span>'
  if(app===51&&/^adjust$/i.test(a))return '<div class="set" style="border:0;padding:0">'+btn('row:'+app+':'+i+':-1','−')+btn('row:'+app+':'+i+':1','+')+'</div>'
  return btn('row:'+app+':'+i,say(r.price>0?a.replace(/\s+\/\s+\$[\d,]+$/,''):a),cost||/^(buy|accept|order|hand|deliver)/i.test(a)?'buy':'quiet')
 }
 function row(app,i,r,on){
  const [name,...rest]=split(plain(app,r.name)),spec=say(plain(app,bare(r))),tip=say(plain(app,r.tip))
  const lines=arr(r.lines).map(l=>say(plain(app,l))).filter(l=>l&&!tip.includes(l.replace(/^[✗✓] */,''))&&l!==spec&&!/^Asking \$/.test(l)&&l!==say(name)).slice(0,6)
  return '<article class="'+(on?'on':'')+'"><div><h2>'+say(name)+(rest.length?'<small style="display:inline;margin-left:12px">'+rest.map(say).join(', ')+'</small>':'')+'</h2>'+(spec?'<p class="w">'+(app===24&&i<3?'<i style="display:inline-block;width:46px;height:22px;vertical-align:-4px;margin-right:10px;background:'+(SWATCH[i===1?p.finish600?.paint:p.finish600?.accent]||SWATCH[0])+'"></i>':'')+spec+'</p>':'')+(tip&&tip!==spec?'<p>'+tip+'</p>':'')+(lines.length?'<small>'+lines.join('<br>')+'</small>':'')+
   (app===47&&/^(rename|show|hide)/i.test(r.action||'')?'<p>'+btn('name:'+app+':'+i,'Rename','used')+'</p>':'')+'</div><div class="amt">'+(priced(r)?'<b>'+usd(r.price)+'</b>':'')+act(app,i,r)+'</div></article>'
 }
 function list(app,rows=rowsOf(app).map((r,i)=>[i+1,r]).filter(([,r])=>!r.hide180&&(app!==52||!/^buy spare$/i.test(r.action||'')))){
  if(!rows.length)return '<p class="none">Nothing here right now.</p>'
  const locked=rows.filter(([,r])=>/^locked$/i.test(r.action||'')),open=rows.filter(x=>!locked.includes(x))
  return '<div class="tick">'+open.map(([i,r])=>row(app,i,r)).join('')+'</div>'+(locked.length?'<h2 class="sub">Not on the car yet</h2><ul class="lock" style="margin-top:8px">'+locked.map(([,r])=>'<li><b>'+say(r.name)+'</b> '+say(r.spec||r.tip)+'</li>').join('')+'</ul>':'')
 }
 const page=(entries,body)=>({kind:'two',idx:entries.map(([k,t])=>btn('sect:'+k,safe(t))).join(''),at:'sect:'+sect[tab],main:body})

 function work(){
  const mine=[],jobs=[],other=[],pass=[]
  for(const app of [4,19])rowsOf(app).forEach((r,i)=>{
   if(i===0||/^refresh$/i.test(r.action||''))return
   if(/^accept job$/i.test(r.action||''))jobs.push([app,i+1,r])
   else if(/^pass on these$/i.test(r.action||''))pass.push([app,i+1,r])
   else if(/\bof \$?[\d,]+/.test(r.spec||'')&&/bonus/i.test(r.spec||''))other.push([app,i+1,r])
   else mine.push([app,i+1,r])
  })
  const s=lap.speed,job=s&&s.job
  const entries=[['jobs','Paid jobs']];if(s)entries.push(['order','Build a car to order']);if(rowsOf(32).length)entries.push(['32','Local work']);if(other.length)entries.push(['goals','Goals'])
  const k=entries.some(e=>e[0]===String(sect.work))?String(sect.work):'jobs';sect.work=k
  const offer=([app,i,r])=>{const [name,car]=split(r.name),pay=r.work511?.range||(r.spec||'').match(/\$[\d,]+/)?.[0]||''
   const lines=arr(r.lines).map(say).filter(l=>l!==say(r.tip)&&!/^(Main repair pays|Estimated payout)/.test(l)).slice(0,4)
   return '<article><div><h2>'+say(name)+(car?'<small style="display:inline;margin-left:12px">'+say(car)+'</small>':'')+'</h2><p>'+say(r.tip)+'</p><small>'+lines.join('<br>')+'</small></div><div class="amt"><b>'+safe(pay)+'</b>'+(p.work511?.stand&&app===4?'':btn('row:'+app+':'+i,'Take it','buy'))+'</div></article>'}
  let body
  if(k==='32')body='<h1>Local work</h1>'+list(32)
  else if(k==='goals')body='<h1>Goals</h1><div class="tick">'+other.map(([a,i,r])=>row(a,i,r)).join('')+'</div>'
  else if(k==='order')body='<h1>Build a car to order</h1><p class="lead">The buyer takes the whole car. Pick a buyer before the run that proves it.</p>'+(job?'<div class="tick"><article class="on"><div><h2>'+say(job.title)+'</h2><p>'+say(job.detail)+'</p><p class="w">'+say(job.note)+'</p><small>'+say(job.car)+'</small></div><div class="amt"><b>'+usd(job.pay)+'</b>'+(job.sell?btn('speed:9','Sell this car','buy'):'')+btn('speed:8','Call it off','quiet')+'</div></article></div>':
   (s.why?'<p class="lead w">'+say(s.why)+'</p>':'')+'<div class="tick">'+arr(s.offers).map(o=>'<article><div><h2>'+say(o.title)+'</h2><p>'+say(o.detail)+'</p></div><div class="amt"><b>'+usd(o.pay)+'</b>'+(s.why?'':btn('speed:'+o.n,'Build it','buy'))+'</div></article>').join('')+'</div>')
  else if(p.work511?.stand){
   // A customer's engine is on the stand. The other jobs wait until it's off.
   const w=p.work511,cards=[]
   if(w.engine)cards.push('<article class="on"><div><h2>'+say(w.engine.name)+'</h2><p>'+say(w.engine.say)+'</p><small>'+say(w.engine.serial===w.standSerial?'On the blue stand':w.engine.where)+(w.engine.optional?'<br>'+say(typeof w.engine.optional==='string'?w.engine.optional:'The extra repair is still open. You can hand it back without it.'):'')+'</small></div><div class="amt">'+(w.engine.due?'<b>'+usd(w.engine.due)+'</b>':'')+
    (w.engine.ready?btn('stand:deliver512:'+w.engine.serial,'Hand it back','buy'):'')+btn('stand:return512:'+w.standSerial,'Put it on the rack','quiet')+'</div></article>')
   else cards.push('<article class="on"><div><h2>Engine on the stand</h2><p>Put it on the rack to see the other jobs.</p></div><div class="amt">'+btn('stand:return512:'+w.standSerial,'Put it on the rack','quiet')+'</div></article>')
   if(w.service)cards.push('<article><div><h2>'+say(w.service.name)+'</h2><p>'+say(w.service.say)+'</p><small>In bay 2</small></div><div class="amt"></div></article>')
   body='<h1>Paid jobs</h1><div class="tick">'+cards.join('')+'</div>'
  }
  else body='<h1>Paid jobs</h1>'+(mine.length?'<div class="tick">'+mine.map(([a,i,r])=>row(a,i,r,true)).join('')+'</div><h2 class="sub">People asking</h2>':'')+(jobs.length?'<div class="tick">'+jobs.map(offer).join('')+'</div>':mine.length?'<p class="lead">Finish what you have first.</p>':'<p class="none">Nobody needs anything right now.</p>')+(pass.length?'<div class="pay">'+pass.map(([a,i])=>btn('row:'+a+':'+i,a===4?'Pass on the engine jobs':'Pass on the car jobs','quiet')).join('')+'</div>':'')
  return page(entries,body)
 }

 function cars(){
  const label={40:'For sale',18:'Your cars',5:'Used engines',41:'Truck and trailer',39:'Getting around',42:'Your garage',46:'Engine records'}
  const entries=[...(rowsOf(40).length||rowsOf(17).length?[[40,label[40]]]:[]),...[18,5,41,39,42,46].filter(n=>rowsOf(n).length).map(n=>[n,label[n]])]
  if(!entries.some(e=>String(e[0])===String(sect.cars)))sect.cars=entries[0]?.[0]
  const k=+sect.cars
  if(k!==40)return page(entries,'<h1>'+safe(label[k]||'')+'</h1>'+(k?list(k):''))
  const ads=rowsOf(17),lots=rowsOf(40),me=rowsOf(18)[0],offers=[]
  for(let i=0;i<Math.max(lots.length,(ads.length-1)/2);i++)offers.push([lots[i],ads[2*i+1],ads[2*i+2],i])
  const body='<div class="hd"><h1>Cars for sale</h1>'+(ads[0]?.action?btn('row:17:1','Other cars','quiet'):'')+'</div>'+'<div class="ads">'+offers.map(([lot,ad,look,i])=>{
   const r=ad||lot,sold=/^sold$/i.test(r.action||'')||r.spec==='Sold',bits=split(r.spec),miles=bits.find(b=>/ mi$|shell/i.test(b)),ask=(r.spec||'').match(/\$[\d,]+/)?.[0]||'',where=lot?split(lot.spec)[0]:''
   const extra=arr(r.lines).filter(l=>!/^Asking|^Visit the seller/.test(l))
   return '<article><div class="im">'+(shots185.has('lot'+i)?'<img alt="" src="'+UI+'shots185/lot'+i+'.webp">':'')+'</div><h2>'+safe(r.name)+'</h2><b class="pr">'+(sold?'Sold':usd(+ask.replace(/\D/g,'')))+'</b><p>'+say(r.tip)+'<br><small>'+[miles,where,...extra].filter(Boolean).map(say).join('. ')+'</small></p><footer>'+
    (sold?'':(lot?.action?btn('row:40:'+(i+1)+':route069','Set GPS','buy')+btn('row:40:'+(i+1),say(lot.action),'quiet'):'')+(ad?.action?btn('row:17:'+(2*i+2),ad.price>0&&ad.price!==+ask.replace(/\D/g,'')?'Buy, '+usd(ad.price)+' delivered':'Buy it','quiet'):'')+(look?.action&&!STATUS.test(look.action)?btn('row:17:'+(2*i+3),say(look.action)+(look.price?', '+usd(look.price):''),'quiet'):''))+'</footer></article>'}).join('')+'</div>'+
   (me?'<div class="minebar"><div><h2>'+say(split(me.name).pop())+'</h2>In the garage</div>'+btn('sect:18','Your cars','buy')+'</div>':'')
  return page(entries,body)
 }

 function slipTable(a,b){
  const rows=[['Reaction','rt',3],['60 ft','feet60',3],['330 ft','ft330',3],['1/8 mile','eighth',3],['mph','eighthSpeed',1],['1000 ft','ft1000',3],['1/4 mile','quarter',3],['mph','quarterSpeed',1]]
  const v=(t,k)=>t&&(k==='quarter'?t.quarter??t.elapsed:k==='quarterSpeed'?t.quarterSpeed??t.mph:t[k])
  return '<table class="slip"><tr><th></th><th>You</th>'+(b?'<th>'+(b===a?'':'Pinned')+'</th>':'')+'</tr>'+rows.filter(r=>v(a,r[1])!=null).map(r=>'<tr class="'+(r[1]==='quarter'?'et':'')+'"><td>'+r[0]+'</td><td>'+num(v(a,r[1]),r[2])+'</td>'+(b?'<td>'+num(v(b,r[1]),r[2])+'</td>':'')+'</tr>').join('')+'</table>'
 }
 function racing(){
  const r=lap.race,label={49:'Track days',48:'Club week',20:'Sponsors',51:'Pit settings',50:'Track oil',47:'Dyno pulls'}
  const entries=[...(r?[['beat','Who to beat'],['events','Race nights']]:[]),...[49,48,20,51,50,47].filter(n=>rowsOf(n).length).map(n=>[n,label[n]])]
  if(!entries.some(e=>String(e[0])===String(sect.racing)))sect.racing=entries[0]?.[0]
  const k=String(sect.racing)
  let body=''
  if(k==='beat'){
   const runs=arr(lap.runs),drags=runs.map((t,i)=>[t,i]).filter(([t])=>t.kind==='drag'),chosen=drags.find(([,i])=>i===slip)||drags[0],pin=lap.pinned&&typeof lap.pinned==='object'?lap.pinned:null
   body='<div class="race"><div><h1>Who to beat</h1><table class="ladder">'+arr(r.ladder).map(o=>'<tr class="'+(o.won?'done':o.next?'next':'')+'"><td><b>'+safe(o.name)+'</b><small>'+safe(o.car||'')+(o.w||o.l?', you '+o.w+' to '+o.l:'')+'</small></td><td><small>'+(o.next?'“'+safe(o.line)+'”':say(o.rule||''))+(o.prize?'<br>First win: '+safe(o.prize):'')+'</small></td><td class="et">'+num(o.target,1)+'</td><td>'+(o.fee?usd(o.fee)+'<small>pays '+usd(o.purse)+'</small>':'Free')+'</td><td>'+(o.won?'<span class="in">Beaten</span>':'')+(o.picked?'<span class="in">Set for next run</span>':o.ready?btn('row:3:'+o.i,o.won?'Again':'Race',o.next?'buy':'quiet'):'')+'</td></tr>').join('')+'</table></div>'+
    '<div><h1>Last slip</h1>'+(chosen?slipTable(chosen[0],pin)+(drags.length>1?'<div class="runs">'+drags.slice(0,8).map(([t,i])=>btn('slip:'+i,num(t.quarter??t.elapsed,2),chosen[1]===i?'on':'')).join('')+'</div>':'')+'<p>'+btn('row:8:'+(chosen[1]+1)+':pinSlip','Pin this slip to compare','used')+'</p>':'<p class="lead">Make a pass at Alder and your slip shows up here.</p>')+
    '<p class="best">Best ever <b>'+(r.best?num(r.best,2):'none yet')+'</b></p>'+(lap.strip?btn('row:'+lap.strip.app+':'+lap.strip.i,'Set GPS to Alder','buy'):'')+'</div></div>'
  }else if(k==='events'){
   const set=(name,v,buttons)=>'<div class="set"><span>'+name+'</span>'+buttons[0]+'<b>'+v+'</b>'+buttons[1]+'</div>',b=(i,t)=>btn('row:3:'+i,t)
   const ev=o=>'<article class="'+(/^selected$/i.test(o.action||'')?'on':'')+'"><div><h2>'+say(o.name)+'</h2><p class="w">'+say(o.spec)+'</p><p>'+say(o.tip)+'</p></div><div class="amt">'+(o.action?STATUS.test(o.action)?'<span class="in">Set for next run</span>':btn('row:3:'+o.i,/^select event$/i.test(o.action)?'Enter this':/^adjust$/i.test(o.action)?'Change':say(o.action),'quiet'):'')+'</div></article>'
   body='<h1>Race nights</h1><p class="lead">Pick one here, then stage at Alder.</p><div style="margin-top:18px">'+
    (r.dial?set('Your dial',num(r.dial,2),[b(11,'−.5')+b(12,'−.05'),b(13,'+.05')+b(14,'+.5')+b(15,'Last pass')]):'')+(r.launch?set('Launch rpm',Math.round(r.launch),[b(26,'−'),b(27,'+')]):'')+(r.shift?set('Shift light rpm',Math.round(r.shift),[b(28,'−'),b(29,'+')]):'')+'</div>'+
    '<div class="tick">'+arr(r.events).concat(arr(r.program)).map(ev).join('')+'</div>'
  }else body='<h1>'+safe(label[k]||'')+'</h1>'+(k==='47'?dyno():'')+(k?list(+k):'')
  return page(entries,body)
 }
 function dyno(){
  const c=lap.chart||{},xs=arr(c.rpm),pulls=arr(c.sheets)
  if(!xs.length||!pulls.length)return '<p class="lead">Save a pull from the rollers and its curve goes up here.</p>'
  const ink=['#d3121b','#1a5fb4','#1b6b2b','#8a5a00'],top=Math.ceil(Math.max(1,...pulls.flatMap(s=>arr(s.whp).concat(arr(s.wtq).map(v=>v*.7376))))/50)*50
  const line=(a,k,dash)=>{let pen='M',d='';arr(a).forEach((v,i)=>{if(v>0){d+=pen+(60+900*i/(xs.length-1)).toFixed(1)+' '+(300-270*v/top).toFixed(1);pen='L'}else pen='M'});return '<path d="'+d+'" fill="none" stroke="'+k+'" stroke-width="'+(dash?2.5:4)+'" '+(dash?'stroke-dasharray="7 6"':'')+'/>'}
  return '<svg viewBox="0 0 990 335" width="100%" style="margin-top:14px" role="img" aria-label="Wheel power and torque by rpm">'+[0,.25,.5,.75,1].map(f=>'<path d="M60 '+(300-270*f)+'H960" stroke="#ccc"/><text x="50" y="'+(305-270*f)+'" text-anchor="end">'+Math.round(top*f)+'</text>').join('')+xs.map((x,i)=>x%1000?'':'<text x="'+(60+900*i/(xs.length-1))+'" y="326" text-anchor="middle">'+x+'</text>').join('')+pulls.map((s,i)=>line(s.whp,ink[i%4])+line(s.wtq.map(v=>v*.7376),ink[i%4],1)).join('')+'</svg><p>'+pulls.map((s,i)=>'<b style="color:'+ink[i%4]+';font-size:22px">'+safe(s.name)+'</b> '+Math.round(Math.max(...arr(s.whp)))+' hp at the wheels').join(' &nbsp; ')+'. Solid is power, dashed is torque.</p>'
 }

 const SLIDE=[['idle','Idle',650,1200,25,'',' rpm'],['pressure','Fuel pressure',40,75,1,'',' psi'],['fuel1','Mixture at idle',.8,1.12,.005,'','',3],['fuel2','Mixture cruising',.82,1.16,.005,'','',3],['fuel3','Mixture flat out',.72,1.12,.005,'','',3],['spark1','Spark at idle',0,24,1,'t','°'],['spark2','Spark cruising',15,55,1,'t','°'],['spark3','Spark flat out',15,45,1,'t','°']]
 const value=k=>{const f=p.efi120,m=/^(fuel|spark)(\d)$/.exec(k);return m?arr(f[m[1]])[m[2]-1]:f[k]}
 const shownValue=(s,v)=>s[7]?Number(v).toFixed(s[7]):Number(v).toLocaleString('en-US')+s[6]
 function curve(){
  const s=arr(p.efi120.spark).map((v,i)=>drag&&drag[0]==='spark'+(i+1)?drag[1]:v),x=i=>90+i*200,y=v=>330-v*5
  return '<svg viewBox="0 0 560 380" width="100%" role="img" aria-label="Spark timing">'+[0,10,20,30,40,50,60].map(v=>'<path d="M50 '+y(v)+'H540" stroke="#111" stroke-opacity=".2"/><text x="42" y="'+(y(v)+5)+'" text-anchor="end">'+v+'°</text>').join('')+['Idle','Cruising','Flat out'].map((t,i)=>'<text x="'+x(i)+'" y="362" text-anchor="middle">'+t+'</text>').join('')+'<path d="M'+s.map((v,i)=>x(i)+' '+y(v)).join('L')+'" fill="none" stroke="#d3121b" stroke-width="5" stroke-linejoin="round"/>'+s.map((v,i)=>'<circle cx="'+x(i)+'" cy="'+y(v)+'" r="8" fill="#d3121b"/><text x="'+x(i)+'" y="'+(y(v)-16)+'" text-anchor="middle" style="font-weight:700">'+v+'°</text>').join('')+'</svg>'
 }
 function tune(){
  const f=p.efi120||{},checks=arr(f.check).filter(c=>!c.ok)
  if(!f.ready)return {kind:'bare',main:'<div class="tune"><div><h1>EFI settings</h1><p class="lead">The controller reads the engine and sets a starting map once everything is hooked up.</p><ul class="todo">'+arr(f.check).map(c=>'<li class="'+(c.ok?'ok':'')+'">'+(c.ok?'✓ ':'')+safe(c.label)+'</li>').join('')+'</ul><div class="pay">'+btn('setup','Run setup','buy',checks.some(c=>c.label!=='Run setup')?'disabled':'')+'</div></div><div></div></div>'}
  return {kind:'bare',main:'<div class="tune"><div><h1>EFI settings</h1>'+SLIDE.map(s=>{const v=value(s[0]),off=s[5]&&!f.timing;return '<label class="tr '+(off?'off':'')+'"><span>'+s[1]+'</span><input type="range" data-t="'+s[0]+'" min="'+s[2]+'" max="'+s[3]+'" step="'+s[4]+'" value="'+v+'" '+(off?'disabled':'')+'><output>'+shownValue(s,v)+'</output></label>'}).join('')+
   '<p class="lead">Mixture is lambda. Lower is richer.</p></div><div><h1>Spark</h1><div id="curve">'+curve()+'</div><label class="ship"><input type="checkbox" data-c="timing" '+(f.timing?'checked':'')+'>The controller sets the spark, not the distributor</label><label class="ship"><input type="checkbox" data-c="learn" '+(f.learn?'checked':'')+'>Learn while driving</label>'+
   '<p class="lead">Learned so far: '+arr(f.trims).map(v=>(v>0?'+':'')+num(v,1)+'%').join(', ')+' '+btn('fi:reset','Clear','used')+'</p><div class="pay">'+btn('setup','Start over from setup','quiet')+'</div></div></div>'}
 }
 function sheet(){
  const rows=arr(lap.sections)
  return {kind:'one',main:(rows.length?rows.map((s,i)=>(rows.length>1?'<h2 class="sub"'+(i?'':' style="margin-top:0"')+'>'+safe(s.title)+'</h2>':'')+list(s.app)).join(''):'<p class="none">Nothing here right now.</p>')}
 }

 /* Drawing. The page keeps its frame. A region is only written when its text
    changed, so adding a part touches the order form and nothing else. */
 const put=(e,html)=>{if(e.was===html)return false;e.was=html;e.innerHTML=html;return true}
 const mark=(e,a)=>{const now=[...e.querySelectorAll('.on')].filter(b=>/^(cat|sect|wrow|pick):/.test(b.dataset.a||'')),want=[...e.querySelectorAll('button')].filter(b=>b.dataset.a===a);for(const b of now)if(!want.includes(b))b.classList.remove('on');for(const b of want)b.classList.add('on');return want[0]}
 function body(main,b){
  if(typeof b==='string')b={skel:'<div data-r="all"></div>',all:b}
  put(main,b.skel)
  for(const e of main.querySelectorAll('[data-r]'))if(put(e,b[e.dataset.r]||'')&&e.dataset.r==='v3')shown++
  const g=main.querySelector('.grid[data-r]')
  if(g){const n=b.on;mark(g,n?'pick:'+(n.rows.map(v=>v.x.i).find(i=>g.querySelector('[data-a="pick:'+i+'"]'))||0):'')}
  const w=main.querySelector('.wl')
  if(w)mark(w,b.on)
 }
 function render(){
  if(!p)return
  const f=node.activeElement,focus=f&&(f.id?'#'+f.id:f.dataset.a?'[data-a="'+f.dataset.a+'"]':f.dataset.f?'[data-f="'+f.dataset.f+'"]':f.dataset.t?'[data-t="'+f.dataset.t+'"]':f.dataset.c?'[data-c="'+f.dataset.c+'"]':'')
  const isSheet=!!lap.sheet,fi=p.efi120&&(p.efi120.owned||p.efi120.installed)
  const here=isSheet?'sheet'+lap.sheet:tab+':'+(tab==='parts'?query?'?'+query:at:sect[tab])
  const tabs=TABS.filter(([k])=>p.truck700?k==='cars':k!=='tune'||fi||tab==='tune')
  const b=isSheet?sheet():({parts,work,cars,racing,tune})[tab]()
  if(!stage.firstChild)stage.innerHTML='<header><span class="hl" style="display:contents"></span><b class="cash"></b>'+btn('close','×','shut','aria-label="Close"')+'</header><div class="cols"><div class="idx"></div><div class="main"></div><div class="side"></div></div><div class="note"></div>'
  put($('.hl'),btn('home',isSheet?'':'REDLINE','logo',isSheet?'hidden':'')+(isSheet?'<h1>'+safe(lap.title||'')+'</h1>':'<nav class="tabs">'+tabs.map(t=>btn('tab:'+t[0],t[1],tab===t[0]?'on':'')).join('')+'</nav>'+(p.truck700?'':'<input id="q" type="search" placeholder="Part name" aria-label="Find a part" autocomplete="off">')))
  const q=$('#q');if(q&&q.value!==query)q.value=query
  put($('.cash'),money(p.cash))
  const cols=$('.cols'),main=$('.main'),idx=$('.idx'),kind='cols '+b.kind
  if(cols.className!==kind)cols.className=kind
  if(put(idx,b.idx||''))idx.scrollTop=idx.dataset.at===tab?idx.scrollTop:0
  idx.dataset.at=tab
  const on=mark(idx,b.at)
  if(on&&(on.offsetTop<idx.scrollTop||on.offsetTop+on.offsetHeight>idx.scrollTop+idx.clientHeight))idx.scrollTop=on.offsetTop-idx.clientHeight/2
  body(main,b.main)
  if(main.dataset.at!==here){main.scrollTop=0;main.dataset.at=here}
  const wl=$('.wl'),turn=wl&&p.page500?.page+JSON.stringify({...p.filter500,limit:0})
  if(wl&&wl.dataset.at!==turn){wl.scrollTop=0;wl.dataset.at=turn}
  put($('.side'),b.side||'')
  put($('.note'),toast?'<div class="toast" role="status"><span>'+say(toast)+'</span>'+btn('hush','×','','aria-label="Dismiss"')+'</div>':'')
  if(focus&&!f.isConnected)node.querySelector(focus)?.focus({preventScroll:true})
  if(!node.activeElement||!text(node.activeElement))release()
  if(onCar&&!isSheet&&tab==='parts'&&at&&!query)mount(onShelf())
 }
 const wheelSend=(change,reset)=>{const f={...(reset||!p.filter500?{side:'Front'}:p.filter500),page:1,...change},out={};for(const k of ['side','mode','query','rim','size','finish','tire','page','showAll','owned','used'])if(f[k]!==undefined&&f[k]!=='')out[k]=f[k];wheelAsk=true;lua('wheelFilter500('+lit(out)+')')}
 function go(k){at=k;query='';sort='';pick=0;onCar=false;limit=60;if(k==='wheels'&&(!p.page500||p.app!==22)&&!wheelAsk)wheelSend({},!p.filter500)}
 function act184(a,b){
  const [v,x,y,z]=a.split(':'),r=y==null?market.find(m=>m.i===+x)?.r:null
  if(v!=='hush'&&v!=='look'&&v!=='turn')toast=''
  if(v==='tab'){query='';if(x!==tab||lap.sheet){if(x==='parts')at='';return send('page184',x)}if(x==='parts')at=''}
  else if(v==='home'){query='';at='';if(tab!=='parts')return send('page184','parts')}
  else if(v==='close')return send('close')
  else if(v==='cat')go(x)
  else if(v==='pick'){const m=market.find(m=>m.i===+x);if(m){if(m.r.shelf184!==at||query)go(m.r.shelf184);pick=+x;onCar=false;render();const main=$('.main');if(main&&b.classList.contains('card'))main.scrollTop=0;return}}
  else if(v==='sort')sort=x
  else if(v==='look'){if(x==='0'&&!onCar)return mount(onShelf());onCar=x==='1'}
  else if(v==='turn')return mount(onShelf())
  else if(v==='again'){const c=inCart(+x);if(c&&c.qty<c.max&&cart.reduce((s,c)=>s+c.qty,0)<32)c.qty++}
  else if(v==='more')limit+=60
  else if(v==='add'){const m=market.find(m=>m.i===+x);if(m)add(m.r,m.i,y==='used')}
  else if(v==='use')return send('pick184',[p.marketVersion,+x])
  else if(v==='sell')return send('pick184',[p.marketVersion,+x,'sell'])
  else if(v==='drop')cart.splice(+x,1)
  else if(v==='less')cart[x].qty=Math.max(1,cart[x].qty-1)
  else if(v==='plus')cart[x].qty=Math.min(cart[x].max,cart[x].qty+1,32-cart.reduce((s,c)=>s+c.qty,0)+cart[x].qty)
  else if(v==='order')return order()
  else if(v==='come'){const o=lap.coming[x];return send('row184',[p.version184,o.app,o.i,...(o.method?[o.method]:[])])}
  else if(v==='hold'){const o=lap.coming[x];return send('row184',[p.version184,o.app,o.i,'hold514'])}
  else if(v==='wfind'){const words=query.trim();at='wheels';query='';return wheelSend({side:'',query:words},true)}
  else if(v==='wmode'){onCar=false;return wheelSend({side:x==='Pair'?'Front':'',mode:x},true)}
  else if(v==='wclear')return wheelSend({side:p.filter500?.side,mode:p.filter500?.mode,showAll:p.filter500?.showAll},true)
  else if(v==='wpage')return wheelSend({page:+x})
  else if(v==='wrow')return send('row',+x)
  else if(v==='wadd'){const w=wheelRow();if(w)add(w,0,x==='used')}
  else if(v==='wsell')return send('sell500',p.quote500)
  else if(v==='sect'){sect[tab]=x}
  else if(v==='slip')slip=+x
  else if(v==='speed')return send('order340',+x)
  else if(v==='row')return send('row184',[p.version184,+x,+y,...(z?[/^-?1$/.test(z)?+z:z]:[])])
  else if(v==='stand')return send(x,+y)
  else if(v==='name'){b.outerHTML='<input id="rename" type="text" maxlength="48" placeholder="Name this pull" data-row="'+x+':'+y+'">';$('#rename')?.focus();return}
  else if(v==='setup')return send('fi_setup',1)
  else if(v==='fi')return send('fi_'+x,1)
  else if(v!=='hush')return
  render()
 }
 node.addEventListener('click',e=>{const b=e.target.closest('[data-a]');if(b&&!b.disabled)act184(b.dataset.a,b)})
 node.addEventListener('input',e=>{const t=e.target
  if(t.id==='q'){query=t.value;limit=30;if(tab!=='parts'){if(query.trim()){send('page184','parts')}return}render()}
  else if(t.dataset.t){const s=SLIDE.find(s=>s[0]===t.dataset.t);drag=[s[0],+t.value];t.nextElementSibling.textContent=shownValue(s,t.value);if(/^spark/.test(s[0]))$('#curve').innerHTML=curve()}
 })
 node.addEventListener('change',e=>{const t=e.target,f=t.dataset.f,c=t.dataset.c
  if(t.dataset.t){drag=null;send('fi_set',[t.dataset.t,+t.value])}
  else if(f==='pick')send('tire500',p.quote500*1000+ +t.value)
  else if(f)wheelSend({[f]:t.value})
  else if(c==='pickup')pickup=t.checked
  else if(c==='large')wheelSend({showAll:t.checked})
  else if(c==='owned')wheelSend({owned:t.checked})
  else if(c==='timing'||c==='learn')send('fi_'+c,1)
 })
 const key=e=>{
  if(!p)return
  const field=e.composedPath?.().find(x=>x.tagName==='INPUT'||x.tagName==='SELECT')||node.activeElement
  const stop=()=>{e.stopImmediatePropagation();e.preventDefault()}
  // Search never buys. Enter moves to the first match.
  if(field?.id==='q'&&['Enter','ArrowDown'].includes(e.key)&&!e.isComposing){stop();if(!e.repeat)node.querySelector('.findParts button')?.focus();return}
  if(field?.id==='rename'&&e.key==='Enter'){stop();const [a,i]=field.dataset.row.split(':'),name=field.value.trim();if(name)send('row184',[p.version184,+a,+i,'rename',name]);else render();return}
  if(e.key==='Escape'){
   stop()
   if(field?.id==='rename')return render()
   if(query&&tab==='parts'){query='';return render()}
   if(tab==='parts'&&at&&!lap.sheet){at='';toast='';return render()}
   return send('close')
  }
  if(field?.tagName==='INPUT'||field?.tagName==='SELECT')e.stopImmediatePropagation()
 }
 window.addEventListener('keydown',key,true)

 // The search words of a row never change. Learn them a few at a time while
 // nothing else happens, or all at once when someone types first.
 const learned=new Map()
 let reading
 const key184=x=>{const r=x.r,k=r.source+'|'+r.name+'|'+r.spec+'|'+r.shelf184;let w=learned.get(k);if(!w){if(learned.size>1500)learned.clear();learned.set(k,w=keywords(r,NAME.get(r.shelf184)))}return x.key=w}
 const words=()=>{const l=market.filter(x=>!x.wheel);for(const x of l)if(!x.key)key184(x);return l}
 function study(){clearTimeout(reading);let i=0;const step=()=>{for(let n=0;i<market.length&&n<16;i++)if(!market[i].key&&!market[i].wheel){key184(market[i]);n++};if(i<market.length)reading=setTimeout(step,12)};reading=setTimeout(step,150)}
 function show(next){
  if(!next||typeof next!=='object'){p=null;host.style.display='none';stage.innerHTML='';shelves=new Map();shown++;release();seen=null;toast='';market=[];wheelAsk=false;return}
  const opened=!p
  if(next.light184)next={...p,...next,market:p?.market,lap:p?.lap}
  p=next;lap=next.lap||{};host.style.display='block'
  if(!next.light184){
   if(p.same184&&p.page184==='parts'){
    if(!market.length)return send('market184')
   }else{
    market=arr(p.market).map((r,i)=>({r,i:i+1,wheel:r.source===9&&r.shelf184==='tires'}))
    shelves=new Map()
    for(const x of market){const l=shelves.get(x.r.shelf184);if(l)l.push(x);else shelves.set(x.r.shelf184,[x])}
    if(market.length)study()
   }
   const was=tab;tab=p.page184||tab
   if(!lap.sheet&&(lap.at!=null?String(lap.at):null)!==seen||opened){
    seen=lap.at!=null?String(lap.at):null
    if(seen)if(tab==='parts')go(/^\d+$/.test(seen)?'s'+seen:seen);else sect[tab]=seen==='4'||seen==='19'?'jobs':seen==='3'?'beat':seen==='17'?'40':seen
    if(!seen&&opened&&tab==='parts')at=''
   }
   if(was!==tab&&!query)onCar=false
   if(ordered&&p.cartPaid140===ordered){cart.length=0;pickup=false}
   ordered=0
   if(tab==='parts'&&!p.same184&&p.market)remap()
   if(at==='wheels'&&tab==='parts'&&!lap.sheet&&(!p.page500||p.app!==22)&&!query)wheelSend({},!p.filter500)
  }
  if(p.page500)wheelAsk=false
  if(p.message)toast=p.message
  paint184(hex(SWATCH[p.finish600?.paint]||SWATCH[0]))
  fit();render()
 }
 show.dispose=()=>{
  release();clearTimeout(reading)
  window.removeEventListener('blur',release);window.removeEventListener('focus',resume)
  window.removeEventListener('resize',fit);window.removeEventListener('keydown',key,true)
  host.remove();p=null
 }
 return show
}
