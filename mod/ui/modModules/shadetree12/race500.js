// The race timer shares the workshop shadow tree. No clicks are intercepted on the road.
const html = v => String(v ?? '').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]))
const n = (v,d=3) => Number.isFinite(v)?v.toFixed(d):'—'
const time = s => {
 const ms=Math.round(s*1000)
 return Number.isFinite(ms)?Math.floor(ms/60000)+':'+(ms%60000/1000).toFixed(3).padStart(6,'0'):'—'
}
const css = `
#race500{pointer-events:none;position:absolute;left:2vw;top:10vh;width:min(24em,30vw);background:linear-gradient(116deg,#12252cf7,#0a131bf7);border-radius:.45em;overflow:hidden;border:1px solid #7fbabb55;box-shadow:0 12px 36px #0005;font-variant-numeric:tabular-nums;color:#eff5ee}
#race500 .rc-ribbon{display:grid;grid-template-columns:repeat(10,1fr);gap:4px;background:#081215;border:1px solid #40535a;padding:.4em;border-radius:.4em;margin:.24em 0}
#race500 .rc-ribbon i{height:.55em;border-radius:.13em;background:#23383c}
#race500 .rc-ribbon i.on{background:#65e4bb;box-shadow:0 0 .4em #65e4bb77}
#race500 .rc-ribbon i.peak{background:#ffc17b;box-shadow:0 0 .4em #ffc17b88}
#race500 .rc-ribbon i.red{background:#ff6042;box-shadow:0 0 .6em #ff4022}
#race500 .rc-quote{padding:.45em .75em;border-left:2px solid #ffc17b;color:#ccdad5;font:italic 1em/1.35 Georgia;margin:.6em 0}
#race500:empty{display:none}
#race500 .rc-head{display:flex;justify-content:space-between;align-items:center;background:repeating-linear-gradient(130deg,#30494f66 0px,#30494f66 4px,transparent 4px,transparent 8px),#14262e;padding:.7em 1em;border-bottom:2px solid #faaf63;font:700 .9em Consolas;letter-spacing:.06em}
#race500 .rc-head span{color:#ffc17b}
#race500 .rc-body{padding:.74em 1em}
#race500 h3{font:800 1.24em/1.16 "Segoe UI",Arial;letter-spacing:-.025em;margin:0 0 .37em}
#race500 .rc-l{display:flex;align-items:center;justify-content:space-between;gap:.65em}
#race500 .rc-num{font:700 1.11em/1.5 Consolas,monospace}
#race500 .rc-line{padding-top:.55em;border-top:1px solid #94b4be44;margin-top:.56em}
#race500 .rc-clock{font:bold 2.56em/1.12 Consolas,monospace;letter-spacing:-.055em}
#race500 .rc-ok{color:#65e4bb}
#race500 .rc-hot{color:#ff926e}
#race500 .rc-arrow{display:inline-grid;place-items:center;font-size:1.7em;line-height:1;color:#ffc17b}
#race500 .rc-split{display:grid;grid-template-columns:repeat(3,1fr);gap:.38em;margin-top:.55em}
#race500 .rc-split div{background:#ffffff0a;padding:.2em .45em;border-radius:.24em;border-bottom:2px solid #608087}
#race500 .rc-split small{display:block}
#race500 .rc-keys{background:#08202a;padding:.55em 1em;color:#a8c3c8;font-size:.9em}
#race500.rc-slip{background:#f6edda;color:#2a2c2e;border-bottom:4px dashed #3b4244;left:50%;transform:translateX(-50%);width:min(28em,55vw);font-family:Consolas,monospace}
#race500.rc-slip .rc-line{border-color:#68624d99;border-top-style:dashed}
#race500.rc-slip small{color:#545045}
#race500.rc-slip{font-size:min(1em,1.72vh);top:5vh}
#race500.rc-slip .rc-ok{color:#066555}
#race500.rc-slip .rc-head,#race500.rc-pass .rc-head{background:none;border:0;color:#2a2c2e;justify-content:center;font-size:1.15em;letter-spacing:.16em;padding-bottom:.1em}
#race500.rc-pass{background:#f6edda;color:#2a2c2e;border-bottom:4px dashed #3b4244;font-family:Consolas,monospace;width:min(25em,31vw);font-size:min(1em,1.62vh)}
#race500.rc-pass small{color:#545045}
#race500.rc-slip .rc-head span,#race500.rc-pass .rc-head span{color:#2a2c2e}
#race500 .rc-who{text-align:center;color:#545045;margin-bottom:.5em}
#race500.rc-pass h3{font:800 1.7em/1.1 Consolas,monospace;text-align:center;margin:.2em 0 .1em}
#race500 .rc-times{width:100%;border-collapse:collapse;border-block:1px dashed #68624d99;font:600 1.08em/1.42 Consolas,monospace;margin:.5em 0}
#race500 .rc-times th{font-size:.92em;text-align:right;padding-top:.3em}
#race500 .rc-times td{text-align:right;width:34%}
#race500 .rc-times td:first-child{text-align:left;width:auto;white-space:pre;color:#545045}
#race500 .rc-times .rc-big td{font-weight:800;font-size:1.13em;color:#1d2021}
#race500 .rc-times .rc-big td:first-child{font-size:1em}
#race500 .rc-times tr:last-child td{padding-bottom:.3em}
#race500 .rc-mid{text-align:center;margin:.15em 0}
#race500.rc-pass .rc-ok{color:#066555}
#race500.rc-slip .rc-quote,#race500.rc-pass .rc-quote{color:#3c3a33;border-color:#b5793c;margin:.45em 0}
#race500.rc-pass .rc-line,#race500.rc-slip .rc-line{border-top:1px dashed #68624d99}
#race500.rc-pass .rc-arrow{color:#b05a1c}
#race500.rc-pass .rc-keys,#race500.rc-slip .rc-keys{background:#e6dbc2;color:#4b473c;text-align:center}
#race500 .rc-align{position:relative;height:.63em;border-radius:.22em;background:linear-gradient(90deg,#354752 44%,#285f55 44%,#285f55 56%,#354752 56%);margin:.52em 0}
#race500 .rc-align i{position:absolute;width:.86em;height:1.1em;border:1px solid #0b1b20;top:-.28em;transform:translateX(-50%);border-radius:.25em}
#race500 .rc-achieve{background:#faca82;color:#222b32;border-left:4px solid #ce7842;padding:.36em .54em;margin-top:.45em;font-size:.92em}
`
function guide(p){
 if(!p.label)return ''
 return '<div class="rc-l rc-line"><span class="rc-arrow" style="transform:rotate('+n(p.bearing,0)+'deg)">↑</span><strong style="flex:1">'+html(p.label)+'</strong><span class="rc-num">'+n(p.range,0)+' m</span></div>'
}
function line(a,b,c=''){return '<div class="rc-l"><small>'+html(a)+'</small><span class="rc-num '+c+'">'+html(b)+'</span></div>'}
function head(a,b){return '<div class="rc-head"><span>'+html(a)+'</span>'+html(b)+'</div>'}
const foot = text => '<div class="rc-keys">'+html(text)+'</div>'
function bonus(p){
 return p.bonus?line(p.sponsor,'+$'+p.bonus+' included','rc-ok'):''
}
function podium(p){
 const f=p.final
 return head('COAST CUP','SESSION COMPLETE')+'<div class="rc-body"><h3>'+html(p.name)+'</h3>'+
  '<div class="rc-clock">'+time(f.elapsed)+'</div>'+
  '<div class="rc-line"><h3>'+html(f.result)+'</h3></div>'+
  (f.payout?line('Purse + bonus','$'+f.payout,'rc-ok'):'')+bonus(f)+
  line('Podium target',time(p.target))+'</div>'+foot('Ctrl Shift J   ·   Close qualifying')
}
// Laid out like the slip from a real timing tower: one line per beam, a lane a side.
function times(p,other){
 const o=p.otherSplits||{},both=!!other&&Number.isFinite(p.otherET)
 const row=(name,a,b,d=3,big='')=>'<tr class="'+big+'"><td>'+name.padEnd(5)+'...</td><td>'+n(a,d)+'</td>'+(both?'<td>'+n(b,d)+'</td>':'')+'</tr>'
 return '<table class="rc-times">'+(both?'<tr><th></th><th>YOU</th><th>'+html(String(other).toUpperCase())+'</th></tr>':'')+
 (p.dial?row('DIAL',p.dial,p.otherDial,2):'')+
 row('R/T',p.rt,p.otherRT)+row("60'",p.feet60,o.feet60)+row('330',p.ft330,o.ft330)+row('1/8',p.eighth,o.eighth)+row('MPH',p.eighthSpeed,o.eighthSpeed,2)+
 row('1000',p.ft1000,o.ft1000)+row('1/4',p.quarter,p.otherET,3,'rc-big')+row('MPH',p.quarterSpeed,p.otherMPH,2,'rc-big')+'</table>'
}
// Who won, by how much, and why when the clock alone does not explain it.
function verdict(p,other){
 const parts=String(p.result||'').split('/').map(t=>t.trim()).filter(Boolean)
 if(!p.valid||!other)return {title:p.valid?n(p.quarter)+' s':parts[0]||'No time',why:p.valid?n(p.quarterSpeed,1)+' mph':parts.slice(1).join(' · ')||'No time for this pass'}
 const gap=n(Math.abs(p.margin))+' s'
 if(p.reason==='Dead heat')return {title:'Dead heat',why:''}
 const title=p.win?'You won':other+' won'
 if(p.reason!=='At the stripe')return {title,why:p.reason+(Number.isFinite(p.margin)?' by '+gap:'')}
 const hole=!p.dial&&(p.win?p.quarter>p.otherET:p.quarter<p.otherET)
 return {title,why:'by '+gap+(hole?p.win?' · You ran slower but left first':' · You ran quicker but left later':' at the finish')}
}
function money(p){
 if(!p.payout)return ''
 return '<div class="rc-mid"><b class="rc-ok">+$'+html(p.payout)+'</b>'+(p.bonus?p.bonus===p.payout?' from '+html(p.sponsor):', $'+html(p.bonus)+' of it from '+html(p.sponsor):'')+'</div>'
}
function rewards(p){
 const awarded=Array.isArray(p.milestones)?p.milestones:[]
 return (p.prize098?'<div class="rc-achieve"><strong>You won his part: '+html(p.prize098)+'</strong><br>Coming to the pallet outside the garage.</div>':'')+
 (awarded.length?'<div class="rc-achieve"><strong>'+html(awarded[0])+'</strong>'+(awarded.length>1?' + '+(awarded.length-1):'')+(p.award130?' · $'+html(p.award130)+' included':'')+'</div>':'')+
 (p.rivalRecord||p.nextCar?'<div class="rc-mid">'+[p.rivalRecord,p.nextCar&&'Next: '+p.nextCar].filter(Boolean).map(html).join(' · ')+'</div>':'')
}
function pass(p){
 const v=p.waiting?{title:n(p.quarter)+' s',why:'Waiting for '+(p.other||'the other lane')+' to finish'}:verdict(p,p.other)
 const top='<h3>'+html(v.title)+'</h3>'+(v.why?'<div class="rc-mid">'+html(v.why)+'</div>':'')
 if(p.waiting)return head('ALDER DRAG STRIP','')+'<div class="rc-body">'+top+'</div>'
 const best=p.personalBest?'<div class="rc-mid rc-ok"><b>Best yet with this setup</b></div>':p.valid&&p.best183?'<div class="rc-mid">Best with this setup: '+n(p.best183)+' s</div>':''
 // Rolling out at speed: the outcome and the way back. The slip can wait.
 if(!p.slow&&p.valid)return head('ALDER DRAG STRIP','')+'<div class="rc-body">'+top+(p.other?'<div class="rc-mid">'+n(p.quarter)+' s · '+n(p.quarterSpeed,1)+' mph</div>':'')+guide(p)+'</div>'+foot('Slow down for your time slip')
 return head('ALDER DRAG STRIP','')+'<div class="rc-body">'+(p.valid&&p.build?'<div class="rc-who"><small>'+html(p.build)+'</small></div>':'')+top+
 (p.valid?times(p,p.other):'')+best+money(p)+rewards(p)+
 (p.unsaved?'<div class="rc-mid"><b>Time slip not saved</b></div>':'')+
 (p.talk?'<div class="rc-quote">Wes: “'+html(p.talk)+'”</div>':'')+
 (p.gap098?'<div class="rc-mid">'+html(p.gap098)+'</div>':'')+
 (p.advice?.[0]?'<div class="rc-line"><small>'+html(p.advice[0])+'</small></div>':'')+guide(p)+'</div>'+
 (p.collect?'<button class="rc-keys" style="pointer-events:auto;width:100%;font-weight:700" data-slip="collect">Collect time slip   ·   Ctrl Shift J</button>':foot('Ctrl Shift J   ·   Close'))
}
function slip(p){
 const v=verdict(p,p.opponent)
 return head('ALDER DRAG STRIP','')+'<div class="rc-body"><div class="rc-who"><small>'+html(p.event)+(p.lane?' · '+html(p.lane)+' lane':'')+' · '+html(p.date)+'<br>'+html(p.build)+'</small></div><h3 style="text-align:center">'+html(v.title)+'</h3>'+(v.why?'<div class="rc-mid">'+html(v.why)+'</div>':'')+
 (p.valid?times(p,p.opponent):'')+
 (p.mph60!=null?line('0-60 mph',n(p.mph60)+' s'):'')+
 (p.kg?line('As staged',n(p.kg*2.20462262,0)+' lb'+(p.whp?' · '+n(p.whp,1)+' whp on file':'')):'')+
 (p.rearTemp!=null?line('Rear at launch',n(p.rearTemp,0)+'°C  ·  '+n(p.burnTime||0,1)+' s burnout'):'')+
 (p.launch?line('Two-step',p.launch+' rpm'):'')+(p.entry?line('Entry','$'+p.entry):'')+
 '<div class="rc-line">'+(p.personalBest?'<div class="rc-mid rc-ok"><b>Best yet with this setup</b></div>':'')+money(p)+rewards(p)+'</div></div>'+foot('Ctrl Shift J   ·   Put away slip')
}
function map(m){
 if(!m)return ''
 return '<svg width="140" height="106" viewBox="0 0 140 106" style="float:right;height:4.4em;width:5.9em;margin-top:-1.1em">'+
 '<polygon points="'+html(m.points)+'" fill="#23363f" stroke="#a5bac2" stroke-width="3.5" stroke-linejoin="round"/>'+
 '<circle cx="'+n(m.gx,1)+'" cy="'+n(m.gy,1)+'" r="5" fill="#ffac55"/>'+
 '<circle cx="'+n(m.x,1)+'" cy="'+n(m.y,1)+'" r="7" stroke="#12252c" stroke-width="2.5" fill="#50e8be"/></svg>'
}
function lap(p){
 if(p.final)return podium(p)
 const v=p.live||{},temp=(x,limit)=>'<span class="'+(x>limit?'rc-hot':'')+'">'+(x?n(x,0)+'°F':'—')+'</span>'
 return head(p.qual?'COAST CUP':'TRACK DAY','LAP '+String(p.laps+1).padStart(2,'0')+(p.qual?' / 02':''))+'<div class="rc-body"><h3>'+html(p.name)+'</h3>'+
 map(p.map)+'<div class="rc-clock '+(p.invalid?'rc-hot':'')+'">'+time(p.t)+'</div>'+
 (p.invalid?'<b class="rc-hot">'+html(p.invalid)+'</b>':!p.started?'<small>Cross start heading west</small>':'')+guide(p)+
 '<div class="rc-split">'+[0,1,2].map(i=>'<div><small>S'+(i+1)+'</small><span class="rc-num">'+n((p.splits||[])[i])+'</span></div>').join('')+'</div>'+
 (p.circuit&&p.circuit.delta!=null?line('PB ghost',(p.circuit.delta>0?'+':'')+Number(p.circuit.delta).toFixed(3)+' s',p.circuit.delta<=0?'rc-ok':'rc-hot'):'')+
 (p.circuit&&p.circuit.ideal&&Math.abs(p.circuit.ideal-(p.best||0))>.01?line('Best sectors',time(p.circuit.ideal),'rc-ok'):'')+
 (p.last&&(!p.qual||!p.last.pb)?line(p.last.pb?'Personal best':p.last.result,time(p.last.elapsed),p.last.valid?'rc-ok':'rc-hot'):'')+
 (p.qual?line(p.rank?'Provisional P'+p.rank:'Podium target',time(p.qualTime||p.target),'rc-ok'):'')+
 (!p.qual||p.best&&Math.abs(p.best-(p.qualTime||0))>.01?line('Build record',time(p.best)):'')+'<div class="rc-line rc-l"><small>Oil / water</small><span class="rc-num">'+temp(v.oilTemp,260)+' · '+temp(v.coolantTemp,227)+'</span></div>'+
 line('Brakes / fade',n(v.brake,0)+'°C · '+n(v.fade,0)+'%',v.fade>10?'rc-hot':'')+
 line('Oil pressure / wear',n(v.psi,0)+' psi · '+n(v.wear,1)+'%',v.rpm>1200&&v.psi<12?'rc-hot':'')+'</div>'+foot('Ctrl Shift J   ·   End session')
}
function dash(p){
 if(p.result||p.waiting)return ''
 let t=''
 if(p.phase==='running'&&p.shift>0){
  const rpm=Number(p.rpm)||0, on=rpm>=p.shift
  const bars=Array.from({length:10},(_,i)=>'<i class="'+(on?'red':rpm>=p.shift-(9-i)*250?(i>=7?'peak':'on'):'')+'"></i>').join('')
  t+=line(on?'SHIFT ↑':'GEAR '+n(p.gear,0),n(rpm,0)+' / '+n(p.shift,0)+' rpm',on?'rc-hot':'')+'<div class="rc-ribbon">'+bars+'</div>'
 }else if(p.launch){
  t+=line('Two-step',n(p.rpm,0)+' / '+n(p.launch,0)+' rpm','rc-ok')
 }
 if(p.phase!=='running'&&Number.isFinite(p.rear))t+=line('Rear tires',n(p.rear,0)+'°C   ·   '+(p.heat||''),p.heat==='Hot'?'rc-hot':p.heat==='Ready'?'rc-ok':'')
 if(p.quote&&p.phase==='approach'&&!p.burn)t+='<div class="rc-quote">“'+html(p.quote)+'”</div>'+line('Scouting target',n(p.target,1)+' s')
 return t
}
function center130(p){
 const a=p.align
 if(!a||![a.x,a.y,a.yaw].every(Number.isFinite))return ''
 const position=Math.max(4,Math.min(96,50+a.x*11.5))
 const aligned=Math.abs(a.x)<.45&&Math.abs(a.yaw)<4
 const note=a.staged?'Staged · hold still':a.y>.178?'Back up':Math.abs(a.yaw)>12?'Straighten the car':Math.abs(a.x)>.45?(a.x>0?'← Move left':'Move right →'):a.pre?'Creep into stage':'On center'
 return '<div class="rc-line">'+line(note,n(Math.abs(a.y),a.y> -1?2:1)+' m',aligned?'rc-ok':'')+
  '<div class="rc-align"><i style="left:'+position+'%;background:'+(aligned?'#65e4bb':'#ffc17b')+'"></i></div>'+
  '<div class="rc-l"><small class="'+(a.pre?'rc-ok':'')+'">◉ PRE-STAGE</small><small class="'+(a.staged?'rc-ok':'')+'">◉ STAGE</small></div></div>'
}
function pits130(p){
 const t=p.pit
 return head('ALDER   /   PITS','CREW NOTES')+'<div class="rc-body">'+
 (t.last?'<h3>'+n(t.last)+' s &nbsp; · &nbsp; '+n(t.mph,1)+' mph</h3>'+line('Last 60 ft',n(t.sixty)+' s'):'<h3>First pass</h3>')+
 (t.best?line('Build best',n(t.best)+' s','rc-ok'):'')+
 (Number.isFinite(p.rear)?line('Rear tires',n(p.rear,0)+'°C · '+(p.heat||'')):'')+
 (t.tip?'<div class="rc-quote">'+html(t.tip)+'</div>':'')+
 (t.goal?'<div class="rc-line">'+line('Next challenge',t.reward?'$'+t.reward:'Badge')+html(t.goal)+'</div>':'')+
 '</div>'+foot('Leave the canopy to resume race guidance')
}
function drag(p){
 if(p.pit)return pits130(p)
 return head('ALDER   /   RACE NIGHT',p.fee?'$'+p.fee+' ENTRY':'FREE')+'<div class="rc-body"><h3>'+html(p.name)+'</h3>'+
 (p.dial?line('Your dial / rival',n(p.dial,2)+' / '+n(p.otherDial,2)):'')+
 (p.other?line(p.other,p.phase==='running'?(p.gap>0?'+':'')+n(p.gap,1)+' m':p.physical?(p.aiET?n(p.aiET)+' s':p.rivalId?'LIVE AI':'STAGE AT ALDER'):'PACE CAR'):'')+
 dash(p)+center130(p)+
 (p.phase==='running'&&p.sixty?line('60 ft'+(p.eighth?'   /   ⅛ mi':''),n(p.sixty)+(p.eighth?'   /   '+n(p.eighth):'')+' s','rc-ok'):'')+
 (p.burn?line('Burnout zone',n(p.slip,0)+' mph slip · '+n(p.burnTime||0,1)+' s','rc-ok'):'')+guide(p)+'</div>'+
 (p.burn?foot('Optional burnout · Watch rear tire temperature'):p.physical?foot('Creep up to the beams. Leave on the green at the tree.'):p.phase==='approach'&&!p.align?foot('Pit canopy · Right of the burnout lanes'):'')
}
export function race500(root,p){
 let el=root.getElementById('race500')
 if(!el){
  const style=document.createElement('style');style.textContent=css;root.appendChild(style)
  el=document.createElement('div');el.id='race500';root.appendChild(el)
  el.onclick=e=>{
   if(e.target?.dataset?.slip==='collect')window.bngApi.engineLua('if shadetree_strip then shadetree_strip.collect290() end')
  }
 }
 // One slip after a pass. It replaces the timing panel across the screen.
 const over=!!p&&p.kind==='drag'&&!p.pit&&!!(p.result||p.waiting)
 if(el.style)el.style.top=over?'12vh':p&&p.kind!=='lap'&&p.kind!=='slip'?'22vh':''
 el.className=over?'rc-pass':p&&p.kind==='slip'?'rc-slip':''
 const tower=root.getElementById('strip')
 if(tower?.style)tower.style.visibility=over?'hidden':''
 const next=!p||p.quiet&&!p.result&&!p.waiting&&!p.pit?'':p.kind==='slip'?slip(p):p.kind==='lap'?lap(p):over?pass(p):drag(p)
 // Keep the button under the pointer between mouse-down and mouse-up.
 if(p?.collect&&el.slipCard===next)return
 el.slipCard=p?.collect?next:null
 el.innerHTML=next
}
