// The developer overlay owns a separate shadow tree. No laptop styles or global hotkeys.
export function dev151(root,scope){
 const host=document.createElement('stg-developer-panel')
 host.id='dev151';host.style.cssText='display:none;position:fixed;inset:0;pointer-events:none;z-index:20000;background:transparent;padding:0;border:0';root.appendChild(host)
 const ui=host.attachShadow({mode:'open'})
 ui.innerHTML=`<style>
 :host{--teal:#6ce4c9;--a:#ffb566;--line:#2b4149;--mute:#9bb3bb;--bg:#0c171d;color:#edf4f4;font:clamp(12px,min(1.14vw,1.94vh),22px)/1.42 'Segoe UI',Arial,sans-serif;letter-spacing:0}
 *{box-sizing:border-box}#shade:empty,#pins:empty{display:none}
 #shade{position:fixed;inset:0;background:radial-gradient(ellipse at 50% 40%,#14252c55,#050d12bf);display:grid;place-items:center;pointer-events:auto;user-select:none}
 #box{width:min(94vw,162vh);height:90vh;border:1px solid #4d6369;border-radius:1em;display:grid;grid-template-rows:4.45em 1fr 3.3em;background:var(--bg);overflow:hidden;box-shadow:0 2em 7em #000a}
 header,footer,.line,.tools,.row,button,.choice{display:flex;align-items:center;gap:.7em}header,footer,.line,.row{justify-content:space-between}
 header{background:linear-gradient(105deg,#1f333b,#122229);border-bottom:1px solid #3b5056;padding:0 1.45em}
 footer{padding:0 1.5em;border-top:1px solid var(--line);background:#14252b;color:#c3d7dc;font-size:.91em}
 #logo{font:italic 1000 1.5em/1 'Arial Black',Arial;color:var(--a);letter-spacing:-.06em;transform:skewX(-5deg)}#logo:before{content:"";display:inline-block;width:1.14em;height:.7em;margin-right:.26em;transform:skewX(-16deg);background:repeating-linear-gradient(90deg,var(--a) 0 22%,transparent 22% 35%)}
 .divider{height:1.5em;border-right:1px solid #4c666e;margin:0 .35em}
 .mono,small,.badge,output,em{font:600 .86em/1.35 Consolas,monospace;letter-spacing:.065em;text-transform:uppercase;color:var(--mute)}
 .badge{display:inline-flex;align-items:center;white-space:nowrap;border:1px solid #41625f;padding:.35em .62em;border-radius:.35em;background:#183333;color:var(--teal)}
 .badge.lock{background:#202f36;color:#c4d6da;border-color:#40565e}
 .dot{display:inline-block;background:currentColor;border-radius:50%;width:.55em;height:.55em;margin-right:.5em;box-shadow:0 0 .7em #62ffd36b}
 main{min-height:0;display:grid;grid-template-columns:14.6em minmax(0,1fr)}
 nav{display:flex;flex-direction:column;gap:.16em;padding:.8em .74em;background:#101f26;border-right:1px solid var(--line);overflow:auto}
 nav small{display:block;padding:.82em .9em .33em;font-size:.75em;color:#829fa9;letter-spacing:.13em}
 button,input,select{color:inherit;font:inherit;border-radius:.38em;background:#1e343d;border:1px solid #38505a;padding:.57em .85em;min-width:0;max-width:100%;outline:0}
 button{font-weight:600;cursor:pointer;justify-content:center;transition:background .12s}button:hover{background:#34505a;border-color:#587681}
 button:focus-visible,input:focus,select:focus{outline:2px solid var(--teal);outline-offset:1px}
 button:disabled{opacity:.44;cursor:default}button.hot,.active.hot{background:var(--a);color:#152128;border-color:transparent}button.hot:hover{background:#ffcb8c}
 button.flat{background:transparent;border-color:transparent}button.flat:hover{background:#253c46}
 nav button{justify-content:start;padding:.39em .8em;gap:.78em;color:#ccdee2;font-size:.98em;border:0;background:none;text-align:left}
 svg{width:1.27em;height:1.27em;flex-shrink:0;fill:none;stroke:currentColor;stroke-width:1.7;stroke-linecap:round;stroke-linejoin:round}
 nav button svg{color:#8eaeb8}nav .active,nav .active:hover{background:#2c4145;color:#ffc17a;box-shadow:inset .21em 0 var(--a)}
 nav .active svg{color:inherit}
 .pane{display:flex;flex-direction:column;min-width:0;min-height:0;padding:1.35em 1.55em;gap:1.08em}
 h1,h2,h3,p{margin:0}h1{font-size:1.86em;letter-spacing:-.04em;line-height:1.15}h2{font-size:1.24em;line-height:1.3;letter-spacing:-.018em}h3{font-size:1.02em}p,.sub{color:#adc4ca;font-size:.93em}
 h1+p,h2+p,h3+p{margin-top:.32em}
 .card output{text-transform:none}.zone{display:grid;align-items:center;grid-template-columns:minmax(8em,1.45fr) minmax(7em,1fr) 5em 5em 7em;gap:1em;padding:.58em 0;border-bottom:1px solid var(--line)}
 .zone:last-child{border-bottom:0}.zone output{text-align:right}.zone button{padding:.36em .64em;justify-content:center}
 .zone small:last-child{text-align:center}.zone small:nth-child(n+3){text-align:right}
 .zone .bar{height:.5em;margin-top:.25em}.zone b{font-family:Consolas,monospace}
 .flow{overflow:auto;min-height:0;flex:1;padding:.12em .28em .7em .08em}
 .cards{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:.86em;align-content:start}
 .card{border:1px solid var(--line);border-radius:.65em;background:linear-gradient(130deg,#192c34,#13242c);padding:1.08em;min-width:0}
 .card>div+.tools,.card>p+.tools,.card>p+.line,.card>h2+.line,.card>.choice,.card>div+.line{margin-top:.84em}
 .card h2{color:#f2f7f7}.span{grid-column:1/-1}.tools{flex-wrap:wrap;gap:.58em}
 .tools>input[type=search]{flex:1;min-width:8em}.tools>input[type=text]{flex:1}
 input,select{background:#0f1e24;color:#f5f7f6;border:1px solid #405862;max-width:100%}input[type=number]{width:6.4em;font:600 1em Consolas,monospace}
 input[type=range]{accent-color:var(--a);padding:0;width:100%;flex:1;cursor:pointer}
 input::placeholder{color:#89a6b0}option{background:#102127}
 .cyan,.active,output{color:var(--teal)}.amber{color:var(--a)}.red{color:#ff8a75}.active:not(nav button){border-color:#4b897e;background:#1b3f40}
 .stats{display:grid;grid-template-columns:repeat(4,1fr);gap:.72em}
 .stats>div{padding:.78em 1em;border:1px solid var(--line);border-radius:.55em;background:linear-gradient(115deg,#1b3139,#13242c)}
 strong{font-weight:650} .big{font:650 1.63em/1.3 'Segoe UI',Arial;font-variant-numeric:tabular-nums;letter-spacing:-.04em}
 .stats small{display:block;margin-bottom:.26em}
 .split{display:grid;grid-template-columns:minmax(0,1.62fr) minmax(17em,1fr);gap:1em;flex:1;min-height:0}
 .list{display:flex;flex-direction:column;min-height:0;overflow:hidden;border:1px solid var(--line);border-radius:.6em;background:#12232b}
 .list>.tools{padding:.78em;border-bottom:1px solid var(--line)}
 .list .tools>*{padding:.49em .65em;font-size:.94em}
 #rows{overflow:auto;min-height:0;flex:1}
 .list button.part,.cols{display:grid;grid-template-columns:minmax(0,1.25fr) minmax(7em,.94fr) minmax(6em,.66fr);width:100%;gap:.8em;text-align:left;align-items:center;padding:.73em 1em;border-radius:0}
 .cols{background:#1a2e36;border-bottom:1px solid var(--line)}
 .cols small:last-child,.part .end{text-align:right}
 .part{background:transparent;border:0;border-bottom:1px solid #253942}.part:hover{background:#203941}
 .part.sel{background:#29434a;box-shadow:inset .2em 0 var(--a)}.part.sel strong{color:#ffc381}
 .part strong{display:block;overflow-wrap:anywhere}.part .sub{font-weight:400;font-size:.84em}
 .part .end{color:var(--mute);font-size:.86em;font-weight:500}
 .bar{height:.4em;border-radius:.2em;background:#0a181e;flex:1;overflow:hidden}.bar i{display:block;height:100%;background:currentColor}
 .bar+span{min-width:4em;text-align:right;font:600 .92em Consolas,monospace}.bar+span em{font-size:.85em}
 #detail{overflow:auto;display:flex;flex-direction:column;gap:.8em}
 .hero{background:radial-gradient(ellipse at top right,#25444c,transparent 68%),#172930;border-radius:.6em;border:1px solid #344c54;padding:1.1em}
 .hero button{font-size:.83em;padding:.28em .64em;float:right}.hero h2{font-size:1.42em;margin:.22em 0}
 .hero .big{font-size:2.15em;margin:.06em 0}.hero p:empty{display:none}#detail .card{padding:.86em 1em}#detail .line{margin-top:.45em}.hero .line{margin-top:0!important}
 .gauge{height:.55em;background:repeating-linear-gradient(90deg,transparent 0 4.5%,#12242b 4.5% 5%),linear-gradient(90deg,var(--teal),var(--teal) 35%,var(--a) 65%,#ff785c);position:relative;margin:.62em 0 .43em;border-radius:.08em}
 .gauge:after{content:"";position:absolute;right:0;height:100%;width:var(--left);background:#0d1b20cc}
 .choice{justify-content:space-between}.choice .pick{width:58%}
 .pick{justify-content:space-between;background:#0f1e24;border-color:#405862;font-weight:500;text-align:left}
 .pick span{overflow:hidden;white-space:nowrap;text-overflow:ellipsis}
 .pick:after{content:"";width:.45em;height:.45em;flex:none;border:solid var(--teal);border-width:0 2px 2px 0;transform:translateY(-.12em) rotate(45deg);margin-left:.45em}
 .pick[aria-expanded=true]{border-color:var(--teal)}
 .pick:disabled{opacity:.62;cursor:default}
 #choices{position:fixed;z-index:5;display:flex;flex-direction:column;gap:.4em;padding:.38em;background:#10232b;border:1px solid #547581;border-radius:.56em;box-shadow:0 .65em 2em #0009}
 #choices input{width:100%}
 #choices [role=listbox]{overflow:auto;overscroll-behavior:contain}
 #choices [hidden]{display:none}
 #choices button{justify-content:flex-start;width:100%;text-align:left;overflow-wrap:anywhere;background:transparent;font-weight:500;border:0}
 #choices [aria-selected=true]{color:var(--teal);font-weight:650}
 #choices button:hover,#choices button:focus-visible{background:#2e4b54;outline:none}
 #choices button[aria-selected=true]:after{content:"✓";margin-left:auto}
 .row{border-bottom:1px solid #2b4047;padding:.65em .15em}.row:last-child{border:0}.row span{overflow-wrap:anywhere}
 .grid{display:grid;gap:.62em;grid-template-columns:repeat(3,minmax(0,1fr))}
 .meter{background:#162a32;padding:.96em;border-color:var(--line);display:block;text-align:left}.meter small{display:block;margin-bottom:.34em}
 .meter sup{font-size:.82em;color:var(--mute);float:right}
 .curve{display:block;width:100%;height:10em;margin-top:1em;stroke-width:2}
 #pins{position:fixed;right:1.5vw;top:14vh;min-width:14em;max-width:25em;padding:.75em 1.1em;border-radius:.5em;background:#0c1b22ed;border:1px solid #36545e;border-top:3px solid var(--a);pointer-events:none}
 .empty{padding:1.5em;text-align:center;color:var(--mute)}
 .dialog{position:absolute;inset:0;background:#050d12c7;display:grid;place-items:center}
 .dialog>.card{width:28em;box-shadow:0 1em 6em black;padding:1.6em}.dialog .tools{justify-content:end}
 ::-webkit-scrollbar{width:.43em}::-webkit-scrollbar-thumb{background:#425e69;border-radius:1em}
 @media(max-aspect-ratio: 3/2){main{grid-template-columns:11.7em minmax(0,1fr)}.pane{padding:1em}.split{grid-template-columns:1.45fr 1fr}.list button.part,.cols{grid-template-columns:1.2fr 1fr}.end,.cols small:last-child{display:none}.stats>div{padding:.5em}.divider,header .mono{display:none}}
 </style><div id="pins"></div><div id="shade"></div>`
 const $=s=>ui.querySelector(s),el=id=>ui.getElementById(id)
 const tabs=[
 ['inspect','Parts inspector','M4 10a6 6 0 1 0 12 0 6 6 0 0 0-12 0M15 15l6 6M7 10h6M10 7v6'],
 ['damage','Collision report','M13 2L5 14h6l-1 8 9-13h-7z'],
 ['fault','Fault simulator','M12 3L2 20h20L12 3M12 9v4m0 3v.5'],
 ['data','Live telemetry','M2 13h5l3-8 4 14 3-8 2 2h3'],
 ['events','Event history','M3 11a9 9 0 1 1 2 7M3 5v6h6M12 7v5l4 2'],
 ['build','Build editor','M3 6h18M3 12h18M3 18h18M8 4v4M16 10v4M10 16v4'],
 ['race','Track testing','M4 21V3l16 1v11L4 14M4 9l16 1M9 4v10M15 4v10'],
 ['parts','Parts & engines','M3 7l9-5 9 5v10l-9 5-9-5zM3 7l9 5 9-5M12 12v10M8 4l9 5'],
 ['career','Career','M3 7h18v13H3zM8 7V4h8v3M3 11l9 3 9-3M12 13v3'],
 ['world','Time & weather','M7 12a5 5 0 1 0 10 0 5 5 0 0 0-10 0M12 2v2m0 16v2M2 12h2m16 0h2M5 5l1 1m12 12 1 1M5 19l1-1M18 6l1-1'],
 ['sim','Simulation','M3 18a10 10 0 1 1 18 0H3M12 15l5-6M6 12l1 1M12 6v2'],
 ['debug','Workshop debug','M3 8V3h5M16 3h5v5M21 16v5h-5M8 21H3v-5M7 12h10M12 7v10'],
 ['save','Snapshots','M4 3h13l4 4v14H4zM8 3v6h8V3M8 21v-7h9v7']]
 const metrics={rpm:['Engine speed','rpm'],hp:['Crank power¹','hp'],torque:['Combustion','Nm'],mph:['Road speed','mph'],psi:['Oil pressure','psi'],oilTemp:['Oil temp','°F'],coolantTemp:['Coolant temp','°F'],volts:['Voltage','V'],charge:['Battery','%'],fuelPsi:['Fuel pressure','psi'],fuel:['Tank','L'],oil:['Oil','qt'],coolant:['Coolant','%'],oilPct:['BeamNG oil','%'],coolantPct:['BeamNG coolant','%'],oilLoss:['Oil loss','%/s'],coolantLoss:['Coolant loss','%/s'],lambda:['Lambda¹',''],afr:['AFR¹',':1'],throttle:['Throttle','%'],spark:['Base timing','°'],pump:['Pump belt slip','%'],alt:['Alternator slip','%'],wheel:['Wheel speed','mph'],slip:['Speed delta¹','%'],gear:['Gear ratio',':1'],wheelTorque:['Axle torque¹','Nm'],mass:['Last weigh-in','kg'],objects:['Shop objects','']}
 let p={},idx='',query='',group='',sort='high',selection='',notice='',pending=null,typing=false,build=[1,1,1,0,0,1,283,1,1,1]
 const esc=v=>String(v??'').replace(/[&<>"']/g,k=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[k]))
 const arr=v=>Array.isArray(v)?v:[]
 const num=(v,n=1)=>Number.isFinite(v)?v.toFixed(n):'—'
 const safe=v=>String(v??'').replace(/[^a-zA-Z0-9 _.,:-]/g,'').slice(0,90)
 function send(a,k='',n=0,t=''){
  if(n===''||!Number.isFinite(+n)){value('message','Enter a number first.');return}
  window.bngApi.engineLua("if shadetree_dev151 then shadetree_dev151.cmd('"+safe(a)+"','"+safe(k)+"',"+Number(n)+",'"+safe(t).slice(0,48)+"') end")
 }
 const button=(a,label,k='',n=0,c='')=>`<button class="${c}" data-a="${a}" data-k="${esc(k)}" data-n="${n}">${esc(label)}</button>`
 // Beam's embedded browser may not draw a native select popup. Keep the
 // list inside this overlay and outside the scrolling cards.
 const menus=new Map()
 const select=(id,a,current)=>{
  const pairs=a.map(x=>(Array.isArray(x)?x:[x,x]).map(String))
  menus.set(id,pairs)
  const [k,v]=pairs.find(x=>x[0]===String(current))||pairs[0]||['','None available']
  return `<button class="pick" id="${id}" value="${esc(k)}" aria-expanded="false" aria-haspopup="listbox" ${pairs.length?'':'disabled'}><span>${esc(v)}</span></button>`
 }
 function setChoice(b,v){
  const pair=menus.get(b.id)?.find(x=>x[0]===String(v))
  if(pair){b.value=pair[0];b.firstChild.textContent=pair[1]}
 }
 const choice=(title,id,a,current)=>`<div class="choice"><span>${title}</span>${select(id,a,current)}</div>`
 const card=(heading,desc,body,span='')=>`<section class="card ${span}"><h2>${heading}</h2>${desc?'<p>'+desc+'</p>':''}${body}</section>`
 const tools=b=>'<div class="tools">'+b+'</div>'
 const stat=(k,label,v,c='')=>`<div><small>${label}</small><div class="big ${c}" id="${k}">${esc(v)}</div></div>`
 const input=(id,n,max=100,step=1)=>`<input id="${id}" type="number" min="0" max="${max}" step="${step}" value="${n}">`
 const text=(id,hint)=>`<input type="text" id="${id}" maxlength="40" placeholder="${esc(hint)}">`
 const row=(name,v)=>`<div class="row"><span>${esc(name)}</span><output>${esc(v)}</output></div>`
 const level=w=>w>70?'red':w>43?'amber':'cyan'
 const value=(id,v)=>{const x=el(id);if(x)x.textContent=v}
 const toggle=(key,name)=>button('option',name+(p.opts?.[key]?' · On':' · Off'),key,0,p.opts?.[key]?'active':'')
 const hint=()=>p.armed?'Edits apply to this garage.':'Read only   /   Unlock edits to change this garage.'
 function shell(){
  const nav=tabs.map(([k,label,d],i)=>([0,5,8].includes(i)?'<small>'+({0:'Diagnostics',5:'Garage',8:'Session'})[i]+'</small>':'')+`<button data-a="tab" data-k="${k}" class="${k===p.tab?'active':''}"><svg viewBox="0 0 24 24"><path d="${d}"/></svg>${label}</button>`).join('')
  el('shade').innerHTML=`<div id="box"><header><div class="tools"><div id="logo">REDLINE</div><div class="divider"></div><span class="mono">Developer tools</span><span class="badge"><i class="dot"></i>Live</span></div><div class="tools"><span id="clock" class="mono"></span>${button(p.armed?'lock':'unlock',p.armed?'Lock edits':'Unlock edits','',0,p.armed?'active':'')}${button('close','Close  ×','','0','flat')}</div></header><main><nav>${nav}</nav><div class="pane"><div class="line"><div><h1>${tabs.find(x=>x[0]===p.tab)?.[1]}</h1><p>${esc(p.name)} &nbsp; / &nbsp; Garage ${esc(p.slot)} &nbsp; / &nbsp; ${esc(p.stage)}</p></div>${['inspect','fault'].includes(p.tab)?select('engine',arr(p.engines).map(e=>[e.id,e.name]),p.target):'<span class="badge lock">'+(p.armed?'Editing enabled':'Read only')+'</span>'}</div><div id="contents" style="display:contents"></div></div></main><footer><span id="message"></span><small>Esc &nbsp; Close</small></footer></div>`
 }
 function list(parts=false){
  const data=arr(parts?p.catalog:p.rows)
  const sets=[...new Set(data.map(r=>parts?r.type:r.g))].sort()
  if(!sets.includes(group))group=''
  const a=arr(p.rows).filter(r=>!r.off)
  const stats=parts?'':`<div class="stats">${stat('total','Tracked',a.length)}${stat('worn','Over 43%',a.filter(r=>r.v>43).length,'amber')}${stat('severe','Over 70%',a.filter(r=>r.v>70).length,'red')}${stat('rate','Peak wear / s',num(p.t.rate,3)+'%','cyan')}</div>`
  return stats+`<div class="split"><div class="list"><div class="tools"><input id="query" type="search" value="${esc(query)}" placeholder="Search parts…">${select('group',[['',parts?'All sources':'All systems'],...sets],group)}${parts?'':select('sort',[['high','Most wear'],['name','A to Z'],['live','Changing'],['worn','Over 43%']],sort)}</div><div class="cols"><small>Component</small><small>${parts?'Source':'Wear'}</small><small> ${parts?'Select':'Condition'}</small></div><div id="rows"></div></div><div id="detail"></div></div>`
 }
 function showList(force=false){
  const parts=p.tab==='parts',items=arr(parts?p.catalog:p.rows)
  const visible=items.filter(r=>(!group||group===(parts?r.type:r.g))&&[r.name,r.tag,r.info,r.status,r.id].join(' ').toLowerCase().includes(query.toLowerCase())&&(parts||sort==='live'?(parts||r.rate>0):sort!=='worn'||r.v>43))
  if(!parts)visible.sort((a,b)=>sort==='name'?a.name.localeCompare(b.name):Number(!!a.off)-Number(!!b.off)||b.v-a.v||a.name.localeCompare(b.name))
  const r=visible.find(x=>x.id===idx)||visible[0];idx=r?.id||''
  const rows=el('rows'),y=rows.scrollTop
  const html=visible.map(x=>`<button class="part ${x.id===idx?'sel':''}" data-a="select" data-k="${esc(x.id)}"><div><strong>${esc(x.name)}</strong><div class="sub">${esc(x.g||x.id)}</div></div>${parts?'<span class="sub">'+esc(x.type)+'</span><span class="end">›</span>':`<div class="line ${level(x.v)}"><div class="bar"><i style="width:${x.v}%"></i></div><span>${num(x.v)}%${x.rate?' ↑':''}</span></div><span class="end">${esc(x.off?'Vacant':x.status)}</span>`}</button>`).join('')||'<div class="empty">No matching parts</div>'
  if(rows._last!==html){rows.innerHTML=html;rows._last=html;rows.scrollTop=y}
  const detail=el('detail')
  if(!r){detail.innerHTML='';selection='';return}
  if(force||selection!==idx||!detail.firstChild){
   selection=idx
   if(parts){
    const adjustable=['Engine','Service','Rack'].includes(r.type)&&r.id!=='e6'
    detail.innerHTML=card(esc(r.name),r.type==='Rack'?'Adds a separate engine to the rack.':'Issues physical parts through the parcel system.',(adjustable?'<div class="line">Starting wear % '+input('spawnwear',0)+'</div>':'')+tools(button('spawn',r.type==='Rack'?'Add to rack':'Send to pallet',idx,0,'hot')))+card('Deliveries','Keeps pickup holds at Alder.',tools(button('ship','Release pending deliveries')))+card('Equipment','Grant the lift and diagnostic tools.',tools(button('kits','Unlock shop equipment')))
    return
   }
   detail.innerHTML=`<div class="hero">${r.off?'':button('watch',p.watch?.key===r.id&&p.watch.serial===p.target?'Unpin':'Pin to HUD',r.id)}<small>${esc(r.g)} · #${p.target}</small><h2>${esc(r.name)}</h2><p>${esc(r.tag||r.id)} &nbsp; · &nbsp; <span id="condition"></span></p><div class="big" id="reading"></div><div class="gauge" id="gauge"></div><div class="line"><small>Fresh</small><small>Limit</small></div><p style="margin-top:.7em">${esc(r.info||'')}</p></div>`+
    (r.off?card('Empty seat','This reading belongs to an unoccupied slot. Select the loose unit to edit it.',''):card('Set wear','',`<div class="line"><input type="range" id="slider" min="0" max="100" value="${Math.round(r.v)}">${input('wear',num(r.v,2),100,.01)}</div>`+tools((p.armed?button('wear','Apply wear',idx,0,'hot')+button('repair','Restore',idx):button('unlock','Unlock to edit')))))+
    card('Batch edits','Applies to the selected engine and its tracked systems.',tools(button('batch','Repair '+r.g,r.g)+button('batch','Repair all','all'))+tools(input('low',10)+' to '+input('high',65)+button('random','Randomize')))
  }
  if(!parts){
   const a=items.filter(x=>!x.off)
   value('total',a.length);value('worn',a.filter(x=>x.v>43).length);value('severe',a.filter(x=>x.v>70).length);value('rate',num(p.t.rate,3)+'%')
   value('condition',r.off?'Vacant':r.status);value('reading',num(r.v,2)+'%');el('reading').className='big '+level(r.v)
   el('gauge').style.setProperty('--left',(100-r.v)+'%')
  }
 }
 function graph(t,base){
  const curves=[arr(base?.points),arr(t?.points)]
  if(!curves[1].length)return '<p>'+esc(t?.why||'A complete engine is required for a calculated sweep.')+'</p>'
  const all=curves.flat(),max=Math.max(1,...all.map(x=>x.hp)),maxR=Math.max(...all.map(x=>x.rpm))
  const lines=curves.map((a,i)=>'<polyline stroke="'+(i?'#6ce4c9':'#ffb566')+'" points="'+a.map(x=>[x.rpm*500/maxR,137-x.hp*126/max].join(',')).join(' ')+'"/>').join('')
  return `<svg class="curve" viewBox="0 0 500 145" preserveAspectRatio="none"><path stroke="#35515b" stroke-width="1" d="M0 12H500M0 54H500M0 96H500M0 138H500M100 12V138M200 12V138M300 12V138M400 12V138"/>${lines}</svg><div class="line"><small class="cyan">Peak ${num(Math.max(...curves[1].map(x=>x.hp)),0)} hp</small><small class="amber">${curves[0].length?'Baseline '+num(Math.max(...curves[0].map(x=>x.hp)),0)+' hp':''}</small><small>${maxR} rpm</small></div>`
 }
 const read=(k,d=0)=>el(k)?.value??d
 const mult=(k,label,a)=>choice(label,k,a.map(x=>[x,x+'×']),p.opts[k])
 const menu=(k,label,a,offset=1)=>choice(label,'b'+k,a.map((x,i)=>[i+offset,x]),build[k])
 function fluidRows(k){
  const x=p.damage,n=x.native||{},off=n[k+'Pct']==null
  const show=(v,u,d=2)=>Number.isFinite(v)?num(v,d)+u:'—'
  const drift=off?null:n[k+'Pct']-x[k]
  return row('Shadetree',show(x[k],'%')+(k==='oil'?'   /   '+show(p.t.oil,' qt'):''))+
   row('BeamNG',off?'No sample':show(n[k+'Pct'],'%')+'   /   '+show(n[k+'Kg'],' kg'))+
   row('Difference',show(drift,' pts'))+
   row('Impact leak',show(x[k+'Leak'],' %/s',3))+
   row('Total loss',show(n[k+'Loss'],' %/s',3))+
   row(k==='oil'?'Pan leak':'Radiator leak',show(n[k==='oil'?'panRate':'radRate'],' kg/s',4))
 }
 function damageBody(){
  const x=p.damage
  if(!x||x.unavailable)return card('Project car',esc(x?.unavailable||'Waiting for the collision report.'),'','span')
  return card('Collision zones','Broken and bent counts come from BeamNG. Impact is the recorded severity for each area.',tools(toggle('impact','Show in workshop')+'<span id="impactAction"></span>')+
   '<div class="zone"><small>Area</small><small>Impact</small><small>Broken</small><small>Bent</small><small>Tools</small></div><div id="zoneRows"></div>','span')+
   card('Engine oil','','<div id="impactOil"></div>')+card('Coolant','','<div id="impactCoolant"></div>')+
   card('Native engine','Temperatures and damage from the project car.','<div id="impactNative"></div>')+
   card('Installed parts','Wear, fasteners and open connections.','<div id="impactParts"></div>')
 }
 function showDamage(){
  const x=p.damage,n=x?.native||{},zones=el('zoneRows')
  if(!zones||!x||x.unavailable)return
  const changed=(el,html)=>{if(el._last!==html){el.innerHTML=html;el._last=html}}
  const rows=arr(x.zones),damaged=z=>z.severity>0||z.bent>0||z.broken>0
  const repair=(label,key)=>button('collision',label,key,x.revision)
  const active=rows.filter(damaged)
  changed(el('impactAction'),!x.shop?'<small>Repairs available at the workshop</small>':active.length?repair('Repair all collision damage','all'):'<small>No damage recorded</small>')
  const order=[...active,...rows.filter(z=>!damaged(z))]
  changed(zones,order.map(z=>'<div class="zone"><span>'+esc(z.name)+'</span><div class="'+level(z.severity)+'"><b>'+num(z.severity,0)+'%</b><div class="bar"><i style="width:'+num(z.severity,0)+'%"></i></div></div><output>'+num(z.broken,0)+'</output><output>'+num(z.bent,0)+'</output>'+(x.shop&&damaged(z)?repair('Repair',z.key):'<small>—</small>')+'</div>').join('')||'<p>No damaged areas reported.</p>')
  changed(el('impactOil'),fluidRows('oil'))
  changed(el('impactCoolant'),fluidRows('coolant'))
  const issues=['Head gasket','Rings','Bearings','Melted'].filter((_,i)=>n.flags&(1<<i))
  const pct=k=>Number.isFinite(n[k])?num(n[k]*100)+'%':'—'
  const temp=k=>Number.isFinite(n[k])?num(n[k])+' °C':'—'
  changed(el('impactNative'),row('Fluid sync',n.mode||'No sample')+row('Warning',n.critical?'Critical':n.critical===false?'Clear':'—')+row('Oil temperature',temp('oilTemp'))+row('Water temperature',temp('coolantTemp'))+row('Starvation',pct('starve'))+row('Heat damage',pct('heat'))+row('Damage flags',issues.join(', ')||(n.flags==null?'—':'Clear')))
  const wear=x.wear||{}
  changed(el('impactParts'),[['radiator','Radiator'],['upperHose','Upper hose'],['lowerHose','Lower hose'],['panSeal','Oil pan gasket']].map(([k,v])=>row(v,wear[k]==null?'—':num(wear[k],2)+'%')).join('')+
   row('Mount bolts',arr(x.mounts).map(v=>v+'/3').join('  ·  ')||'—')+row('Open connections',arr(x.links).join(', ')||'None'))
 }
 function body(){
  const a=p.opts,t=p.track||{},z=p.preview||t
  switch(p.tab){
   case 'damage':return damageBody()
   case 'fault':{
    if(p.hidden)return card('Blind test in progress','Use your tools to investigate. The inspector, event log, debug view and live telemetry will stay hidden until you reveal the faults.',tools(button('close','Back to the garage','','','hot')+button('reveal','Reveal faults')),'span')
    const frequent=[['l1','Collapsed lifter'],['h57','Fouled spark plug'],['p1','Bent pushrod'],['h33','Leaking intake valve'],['h1','Worn rings'],['h25','Rod bearing'],['h78','Head gasket'],['pump','Leaking pump'],['thermostat','Worn thermostat'],['belt','Pump belt slip'],['auxBelt','Charging belt slip'],['battery','Low battery'],['clog','Restricted fuel filter'],['ground','Corroded ground']]
    const rows=arr(p.rows).filter(r=>!r.off)
    return card('Blind diagnosis','Choose the system and difficulty. The console closes as soon as the faults are applied.',choice('System','area',['Any','Engine','Cooling','Electrical','Fuel','Chassis'])+choice('Difficulty','difficulty',['Easy','Normal','Hard','Nightmare'],'Normal')+choice('Faults','count',[1,2,3,4,5])+tools(button('blind','Start blind test','','','hot')))+
     card('Inject a fault','Sets the actual wear record. Use the inspector to compare neighboring parts.',choice('Component','faultid',rows.map(r=>[r.id,r.name]))+tools(input('faultsev',92)+button('inject','Set wear %'))+tools(button('batch','Repair all tracked wear','all')))+
     (arr(p.revealed).length?card('Test findings','',arr(p.revealed).map((v,i)=>row('Fault '+(i+1),v)).join(''),'span'):'')+
     card('Quick faults','Cylinder-specific presets use cylinder 1. Change the target above for another cylinder.',tools(frequent.filter(([k])=>rows.some(r=>r.id===k)).map(([k,v])=>button('preset',v,k,k==='battery'?98:92)).join('')),'span')
   }
   case 'data':return card('Pin live readings','Click a reading to keep it on screen after closing the console. Dashes mean unavailable.',tools(button('unpin','Clear pins')+button('scale','Weigh project')),'span')+
    '<div class="grid span">'+Object.entries(metrics).map(([k,[name,u]])=>`<button class="meter ${p.pins?.[k]?'active':''}" data-a="pin" data-k="${k}"><sup>${p.pins?.[k]?'Pinned':'+'}</sup><small>${name}</small><div id="t${k}" class="big">—</div></button>`).join('')+'</div>'+
    card('Cylinder readings','Simulated cold compression and leak-down results.', '<div id="cyl"></div>','span')+'<p class="span">¹ Calculated readings. Crank power uses combustion torque and rpm. Axle torque excludes losses. Speed delta compares wheel and road speed. Mixture uses the current model.</p>'
   case 'events':return card('This session','Threshold crossings, developer actions and temperature or pressure warnings. Newest first.',tools(button('export','Export report')+button('clear','Clear history')),'span')+'<div id="log" class="card span"></div>'
   case 'world':return card('Daylight override','Lock the sun without advancing your orders, deadlines or calendar.',tools([['Sunrise',390],['Noon',720],['Sunset',1110],['Night',1320]].map(([k,n])=>button('day',k,'',n)).join(''))+tools('<input type="time" id="time" value="12:00">'+button('time','Set time')+button('day','Follow clock','',1440))+tools('<span class="badge">'+(p.sky!=null?'Sun locked at '+Math.floor(p.sky/60)+':'+String(p.sky%60).padStart(2,'0'):'Following clock')+'</span>'))+
    card('Career clock','Skipping advances the actual workshop calendar.',tools(['Paused','15×','60×'].map((x,i)=>button('pace',x,'',i,i===p.clock?'active':'')).join(''))+tools([1,4,12,24,168].map(x=>button('skip','+'+x+' h','',x)).join(''))+tools(input('hours',2,168,.25)+button('hours','Skip hours')))+
    card('Visibility','Fog depends on map support. Use the headlamp on foot.',tools(button('weather','Light haze','',.08)+button('weather','Fog','',.45)+button('weather','Original fog','',0)+button('lamp','Toggle headlamp')),'span')
   case 'sim':return card('Mechanical rates','Applies to the project engine. Set wear to zero to suspend modeled engine wear.',mult('wear','Engine wear',[0,.25,.5,1,2,5,10,25,50,100])+mult('cool','Extra heat loss',[0,.5,1,2,3,5])+mult('drain','Battery load',[0,.5,1,2,5,10])+mult('fuel','Fuel use',[0,.25,.5,1,2,5,10]))+
    card('Career tuning','New estimates and laptop store orders. Signed work retains its agreed price.',mult('payout','Job quotes',[.5,1,1.25,1.5,2,3,5])+mult('price','Parts prices',[0,.25,.5,1,1.5,2,3])+tools(toggle('cash','Free store')+toggle('instant','Instant dispatch')))+
    card('Workshop shortcuts','Quick turn skips intermediate wrench stops on supported fasteners. Assembly checks protect the garage file.',tools(toggle('fast','Quick turn')+button('reset','Reset all modifiers')),'span')+
    card('Fluid levels','Edit the current engine.',tools(input('oil',p.t.oil||0,5,.1)+button('fluid','Set oil · qt','oil')+input('coolant',p.t.coolant||0)+button('fluid','Set coolant %','coolant')),'span')
   case 'career':return card('Ledger','Use a cloned garage for balance experiments.',tools(input('cash',p.cash,99999999)+button('balance','Set cash','cash'))+tools(input('rep500',p.rep,99999999)+button('balance','Set reputation','rep500'))+tools(button('kits','Grant equipment')+button('milestones','Reset service claims')))+
    card('Refresh listings','Change the available work or browse different vehicles.',tools(button('roll','Engine jobs','roll')+button('roll','Service bay','service')+button('roll','MotorMart','market')+button('roll','Salvage yard','yard')))+
    card('Customer complaint','Request a specific fault on the engine job board.',tools(select('complaint',[['plug','Spark plug'],['lifter','Lifter'],['spring','Valve spring'],['invalve','Intake valve'],['gasket','Head gasket']])+button('complaint','Generate job')))+
    card('Whole customer car','Preview of the next service bay. The car waits outside. Drive yours out and theirs in.',tools(toggle('visit','Preview')+button('visit','Bring one in','arrive')+button('visit','Send it home','depart')))+
    card('Work orders','Uses normal job checks. Returning unfinished work can cost reputation.',tools(select('job',[[0,'Service bay'],...arr(p.jobs).map(id=>[id,'Engine #'+id])]))+tools(button('job','Hand back','finish')+button('job','Return unfinished','cancel')))
   case 'debug':return card('Target diagnostics','Overlays appear in the workshop after closing this panel. Spheres show nearby aim tolerances.',tools(toggle('aim','Inspect target')+toggle('ray','Aim ray')+toggle('volume','Target radii')+button('export','Export report')+button('unstick','Unstuck')),'span')+
    card('Recover an item','Moves a loose part to a clear back shelf or the adjacent floor.',tools(select('looseid',arr(p.debug?.loose).map(x=>[x.id,x.name+' · '+x.id]))+button('recover','Recover')))+
    card('Loose fastener','Back off one seated fastener to test a symptom.',tools(select('boltid',arr(p.debug?.hardware).filter(x=>x.key&&x.step===3).map(x=>[x.key,x.name]))+button('bolt','Loosen')))+
    card('Under the crosshair','', '<div id="target"></div>')+card('Loose items','Positions in garage coordinates.','<div id="loose" style="max-height:17em;overflow:auto"></div>')+
    card('Fasteners','Seating steps and calibrated torque stops.','<div id="bolts"></div>','span')
   case 'build':{
    const o=p.options||{},tyres=['Whitewalls','Rally street','Five spoke sport','Drag radials','Slicks','Track']
    return card('Engine','Compression follows piston crown, stroke and chamber volume.',menu(0,'Short block',['353 dish','383 dish','383 flat top'])+menu(1,'Cam',['Stock','Mild','Street','Strip','Race'])+menu(2,'Heads',['76 cc','64 cc','60 cc'])+menu(3,'Intake',['Factory 2V',...arr(o.intakes)],0)+menu(4,'Carburetor',['Factory 2V',...arr(o.carbs)],0))+
     card('Driveline','The final drive changes wheel torque and road speed.',menu(5,'Gearbox',['4-speed','5-speed','Race 6-speed','3-speed auto','Drag 4-speed auto','Shift kit 3-speed'])+choice('Final drive','b6',arr(o.ratios).map(r=>[r,num(r/100,2)]),build[6])+menu(7,'Carrier',['Open','Limited slip','Locked','Welded'])+menu(8,'Front tires',tyres.map((x,i)=>i===3?'Front runners':x))+menu(9,'Rear tires',tyres))+
     card('Test garage','Preview a sweep or create a separate sandbox and open it from Load Garage.',tools(button('preview','Preview build')+text('buildname','New garage name')+button('build','Create sandbox','','','hot')),'span')+
     card(p.preview?'Calculated preview':'Current project',num(z.ci,0)+' ci  ·  '+num(z.cr,2)+':1 compression',graph(z,p.base),'span')
   }
   case 'race':return card('Alder Dragway','With the car stopped outside the garage, choose a staging lane. The rolling timer starts at 1 mph.',tools(button('stage','Lane 1','',1)+button('stage','Lane 2','',2)+button('timer',t.armed?'Cancel timer':'Arm timer','','','hot')))+
    card('Current combination','',row('Displacement',num(t.ci,0)+' ci')+row('Compression',num(t.cr,2)+':1')+row('Final drive',num(t.ratio/100,2))+row('Reported gears',arr(t.drive?.gears).map(n=>num(n,2)).join('  ')||'Waiting for car'))+
    card('Calculated crank output','Pin a baseline before making a change.',graph(t,p.base)+tools(button('baseline','Save baseline')),'span')+
    card('Latest rolling pass','Times in seconds. Baseline in amber.',[['mph60','1–60 mph'],['feet60','60 feet'],['eighth','⅛ mile'],['quarter','¼ mile'],['quarterSpeed','Trap mph']].map(([k,label])=>'<div class="row"><span>'+label+'</span><div class="tools"><output class="amber">'+num(p.base?.run?.[k],3)+'</output><output>'+num(t.run?.[k],3)+'</output></div></div>').join(''),'span')
   case 'save':return card('Create a snapshot','A verified copy of your Shadetree garage. Native physics and transient effects are outside the save.',tools(text('snapname','Snapshot name')+button('snap','Save snapshot','','','hot')))+
    card('Duplicate garage','Make a separate playable copy. It retains the same career rules and has independent saves.',tools(text('forkname','Copy name')+button('fork','Duplicate')))+
    card('Restore into a new slot','Choose the new garage in Load Garage. Your current save stays in place.',arr(p.snaps).map(x=>'<div class="row"><div><h3>'+esc(x.name)+'</h3><small>'+esc(x.date)+'</small></div>'+button('restore','Restore copy','',x.id)+'</div>').join('')||'<div class="empty">No snapshots yet</div>','span')
  }
  return ''
 }
 function update(){
  value('clock',p.time)
  if(p.tab==='inspect')showList()
  if(p.tab==='damage')showDamage()
  if(p.tab==='data'){
   for(const [k,[name,u]] of Object.entries(metrics))value('t'+k,p.t[k]==null?'—':num(p.t[k],['rpm','objects'].includes(k)?0:2)+' '+u)
   el('cyl').innerHTML=arr(p.cyl).map((c,i)=>row('Cylinder '+(i+1),num(c.psi,0)+' psi   /   '+num(c.percent,0)+'% leak')).join('')
  }
  if(p.tab==='events')el('log').innerHTML=arr(p.history).map(x=>row(x.msg,x.at)).join('')||'<p>No events recorded.</p>'
  if(p.tab==='debug'){
   const d=p.debug||{}
   el('target').innerHTML='<p>'+esc(d.target||'No direct target')+'</p><p class="amber">'+esc(d.reason||'')+'</p>'+arr(d.targets).slice(0,6).map(x=>row(x.name,num(x.range,2)+' m · '+num(x.offset*1000,0)+' mm off')).join('')
   el('loose').innerHTML=arr(d.loose).map(x=>row(x.name,[x.x,x.y,x.z].map(n=>num(n,1)).join(' / '))).join('')
   el('bolts').innerHTML=arr(d.hardware).map(x=>row(x.name,x.step+'/3'+(x.torque?' · '+x.torque+' ft-lb':''))).join('')
  }
 }
 function typingMode(on){
  if(typing===on)return
  typing=on;window.bngApi.engineLua('setCEFTyping('+on+')')
 }
 const shade=el('shade')
 let picker=null
 function dismiss(refocus=false){
  if(!picker)return
  const b=picker;picker=null
  b.setAttribute('aria-expanded','false')
  el('choices')?.remove()
  typingMode(false)
  if(refocus)b.focus({preventScroll:true})
 }
 function openChoices(b){
  const r=b.getBoundingClientRect(),options=menus.get(b.id)
  const above=r.top>innerHeight-r.bottom&&innerHeight-r.bottom<innerHeight*.36
  const width=Math.min(innerWidth-24,Math.max(r.width,Math.min(340,innerWidth*.22)))
  const menu=document.createElement('div')
  menu.id='choices'
  menu.style.width=width+'px'
  menu.style.left=Math.max(12,Math.min(r.left,innerWidth-width-12))+'px'
  menu.style[above?'bottom':'top']=(above?innerHeight-r.top:r.bottom)+5+'px'
  menu.style.maxHeight=Math.min(innerHeight*.46,(above?r.top:innerHeight-r.bottom)-18)+'px'
  menu.innerHTML=(options.length>12?'<input type="search" aria-label="Filter options" placeholder="Filter options…">':'')+
   '<div role="listbox">'+options.map(([v,name])=>`<button role="option" value="${esc(v)}" aria-selected="${v===b.value}">${esc(name)}</button>`).join('')+'</div><p hidden>No matches</p>'
  picker=b;b.setAttribute('aria-expanded','true')
  shade.appendChild(menu)
  const filter=menu.querySelector('input'),list=menu.querySelector('[role=listbox]')
  if(filter)filter.oninput=()=>{
   let count=0
   for(const opt of list.children){
    opt.hidden=!opt.textContent.toLowerCase().includes(filter.value.trim().toLowerCase())
    if(!opt.hidden)count++
   }
   menu.lastChild.hidden=!!count;list.scrollTop=0
  }
  const active=list.querySelector('[aria-selected=true]')||list.firstChild
  active.scrollIntoView({block:'nearest'})
  const focus=filter||active
  focus.focus({preventScroll:true})
  typingMode(true)
 }
 shade.addEventListener('scroll',e=>{if(picker&&!el('choices').contains(e.target))dismiss()},true)
 window.addEventListener('resize',()=>dismiss())
 shade.addEventListener('pointerdown',e=>{if(picker&&!e.target.closest('#choices,.pick'))dismiss()},true)
 shade.addEventListener('focusin',e=>{if(e.target.matches('input:not([type=range])'))typingMode(true)})
 shade.addEventListener('focusout',()=>{if(!picker)typingMode(false)})
 window.addEventListener('blur',()=>{dismiss();typingMode(false)})
 window.addEventListener('keydown',e=>{
  if(!p.show)return
  if(picker){
   if(e.key==='Tab'){dismiss(true);return}
   if(e.key==='Escape'){e.preventDefault();e.stopImmediatePropagation();dismiss(true);return}
   if(['ArrowUp','ArrowDown','Enter'].includes(e.key)){
    e.preventDefault();e.stopImmediatePropagation()
    const choices=[...el('choices').querySelectorAll('[role=option]:not([hidden])')]
    const i=choices.indexOf(ui.activeElement)
    if(e.key==='Enter'){if(!e.repeat)choices[Math.max(0,i)]?.click()}
    else choices[i<0?0:(i+(e.key==='ArrowUp'?-1:1)+choices.length)%choices.length]?.focus()
    return
   }
  }
  if(e.repeat)return
  if(e.key==='Escape'||(typing&&e.ctrlKey&&e.shiftKey&&e.key==='F10')){
   e.preventDefault();e.stopImmediatePropagation()
   if(pending){$('.dialog')?.remove();pending=null}else send('close')
  }
 },true)
 function ask(title,description,fn){
  pending=fn
  shade.insertAdjacentHTML('beforeend','<div class="dialog"><div class="card"><h2>'+esc(title)+'</h2><p>'+esc(description)+'</p>'+tools(button('no','Cancel')+button('yes','Continue','',0,'hot'))+'</div></div>')
 }
 shade.addEventListener('input',e=>{
  if(e.target.id==='query'){query=e.target.value;showList()}
  if(e.target.id==='slider')el('wear').value=e.target.value
  if(e.target.id==='wear')el('slider').value=e.target.value
 })
 shade.addEventListener('change',e=>{
  const {id,value:v}=e.target
  if(id==='group'||id==='sort'){if(id==='group')group=v;else sort=v;showList();el('rows').scrollTop=0}
  if(id==='engine')send('engine','',v)
  if(/^b\d$/.test(id)){
   build[+id[1]]=+v
   if(id==='b3'||id==='b4'){const other=id==='b3'?4:3;build[other]=+v?build[other]||1:0;setChoice(el('b'+other),build[other])}
  }
  if(p.tab==='sim'&&e.target.matches('.pick')){if(!p.armed){setChoice(e.target,p.opts[id]);value('message','Unlock edits at the top right first.')}else send('option',id,v)}
 })
 shade.addEventListener('click',e=>{
  const b=e.target.closest('button');if(!b)return
  if(b.matches('.pick')){
   const same=b===picker
   dismiss()
   if(!same)openChoices(b)
   return
  }
  if(b.matches('[role=option]')&&picker){
   const trigger=picker
   dismiss(true)
   if(trigger.value!==b.value){
    setChoice(trigger,b.value)
    trigger.dispatchEvent(new Event('change',{bubbles:true}))
   }
   return
  }
  const {a,k='',n=0}=b.dataset
  if(a==='yes'||a==='no'){const f=pending;pending=null;$('.dialog')?.remove();if(a==='yes')f?.();return}
  if(a==='select'){idx=k;showList(true);el('detail').scrollTop=0;return}
  if(a==='tab'){if(k!==p.tab){group=query=idx='';sort='high';notice=''}send(a,k);return}
  if(a==='unlock'){ask('Enable live edits?','A verified snapshot will be saved first. Changes apply to this garage and persist when you leave. For a separate copy, use Snapshots instead.',()=>send(a));return}
  if(a==='snap'||a==='fork'){send(a,'',0,read(a+'name'));return}
  if(a==='restore'){ask('Create a restored garage?','This uses an empty save slot. Load the copy from the garage list.',()=>send(a,'',n));return}
  if(a==='build'||a==='preview'){send(a,build.join(','),0,read('buildname'));return}
  if(a==='time'){const [h,m]=read('time').split(':').map(Number);send('day','',h*60+m);return}
  if(a==='hours'&&!p.armed){value('message','Unlock edits first.');return}
  if(a==='hours'){send('skip','',read('hours'));return}
  const writes=['collision','bolt','recover','milestones','wear','repair','preset','inject','blind','batch','random','spawn','ship','kits','complaint','job','roll','pace','skip','balance','fluid','stage']
  if(!p.armed&&(writes.includes(a)||a==='option'&&!['ray','aim','volume','impact'].includes(k))){value('message','Unlock edits at the top right first.');return}
  if(a==='collision'){
   const name=k==='all'?'all collision zones':arr(p.damage?.zones).find(z=>z.key===k)?.name
   if(name)ask('Repair '+name+'?', 'This clears recorded collision damage. Ordinary wear, missing parts and fluid levels stay as they are. Close the workshop to refresh the car.',()=>send(a,k,n))
   return
  }
  if(a==='wear'||a==='repair'||a==='preset'){send('wear',k,a==='wear'?read('wear'):n);return}
  if(a==='recover'||a==='bolt'){send(a,read(a==='bolt'?'boltid':'looseid'));return}
  if(a==='milestones'){ask('Reset service claims?','Claimed service milestones can be paid out again. Progress is retained.',()=>send(a));return}
  if(a==='inject'){send('wear',read('faultid'),read('faultsev'));return}
  if(a==='blind'){send(a,read('area'),read('count'),read('difficulty'));return}
  if(a==='batch'||a==='random'){ask('Apply batch edit?',a==='random'?'Randomize tracked wear on this engine and its fitted systems?':'Restore tracked wear in '+(k==='all'?'all fitted systems':k)+'?',()=>a==='random'?send('batch','random',read('low'),read('high')):send(a,k));return}
  if(a==='balance'||a==='fluid'){send(a,k,read(k));return}
  if(a==='spawn'){send(a,k,read('spawnwear'));return}
  if(a==='complaint'){send('roll',read('complaint'));return}
  if(a==='job'){ask('Return this job?','Normal completion, collection and reputation rules apply.',()=>send(a,k,read('job')));return}
  send(a,k,n)
 })
 scope.$on('ShadetreeLab151',(_,v)=>{
  if(!v||!v.show){
   if(shade.firstChild){dismiss();menus.clear();typingMode(false);shade.innerHTML='';pending=null;notice=idx=query=group=selection='';p={}}
   el('pins').innerHTML=v&&!v.hidden?(v.watch?row(v.watch.name+' · #'+v.watch.serial,num(v.watch.v,2)+'%'):'')+Object.keys(v.pins||{}).filter(k=>metrics[k]).map(k=>row(metrics[k][0],num(v.t?.[k],2)+' '+metrics[k][1])).join('')+(v.aim?'<p class="cyan">'+esc(v.aim.target||'No direct target')+'</p>'+arr(v.aim.targets).slice(0,3).map(x=>row(x.name,num(x.range,2)+' m')).join(''):''):''
   host.style.display=el('pins').childElementCount?'block':'none'
   return
  }
  host.style.display='block'
  const same=p.tab===v.tab&&p.target===v.target&&p.slot===v.slot
  const y=same?$('.flow')?.scrollTop||0:0
  const ry=same?el('rows')?.scrollTop||0:0
  p=v.full?v:{...p,...v}
  if(v.full||!same||!el('box')){
   el('pins').innerHTML='';typingMode(false);pending=null
   const keep=same?['area','difficulty','count','faultid','job','complaint','looseid','boltid']
    .map(id=>[id,el(id)?.value]).filter(([,v])=>v!=null):[]
   dismiss();menus.clear();shell()
   if(['parts','inspect'].includes(p.tab)){
    el('contents').innerHTML=list(p.tab==='parts');showList(true);el('rows').scrollTop=ry
   }else{
    el('contents').innerHTML='<div class="flow"><div class="cards">'+body()+'</div></div>'
    $('.flow').scrollTop=y
   }
   for(const [id,v] of keep)if(el(id))setChoice(el(id),v)
   notice=v.msg||hint()
   value('message',notice);el('message').className=v.ok===false?'red':v.msg?'cyan':''
  }
  update()
 })
}
