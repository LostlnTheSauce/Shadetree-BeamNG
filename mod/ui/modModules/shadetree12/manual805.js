// Painted diagrams use game assembly landmarks. All measurements come from the Lua handbook.
const plate=(kind)=>{
 const rep=(n,f)=>Array.from({length:n},(_,i)=>f(i)).join('')
 const path=d=>'<path d="'+d+'"/>'
 const circ=(x,y,r)=>'<circle cx="'+x+'" cy="'+y+'" r="'+r+'"/>'
 const txt=(x,y,t)=>'<text stroke="none" fill="#153844" x="'+x+'" y="'+y+'">'+t+'</text>'
 const red=s=>'<g stroke="#b33922" stroke-width="3">'+s+'</g>'
 let drawing
 if(kind==='battery130')drawing=path('M37 74H283V213H37Z M30 64H290V81H30Z M47 64V45H81V64 M239 64V45H273V64 M140 62V213 M180 62V213 M42 192H139 M182 192H277')+rep(6,i=>path('M'+(53+12*i)+' 104v64'))+red(path('M242 31H273M257 16V46 M222 133H265 M243 111V155'))+path('M48 31H80M148 99L154 90H166L172 99L166 108H154Z')+txt(68,237,'1  BLACK')+txt(249,237,'2  RED')
 else if(kind==='stick130') drawing=red(circ(98,39,28)+circ(98,39,19))+path('M91 68H105V216Q98 229 91 216Z M110 125H183 M110 190H183 M81 86H115')+rep(8,i=>path('M92 '+(137+6*i)+'l12 -6'))+txt(228,130,'FULL')+txt(226,195,'LOW')+txt(193,46,'DIPSTICK')
 else if(kind==='firing') drawing=rep(8,i=>{
   const a=(i-2)*Math.PI/4,x=160+92*Math.cos(a),y=124+92*Math.sin(a)
   return circ(x,y,23)+txt(x,y+6,'15426378'[i])+path('M160 124L'+(160+65*Math.cos(a))+' '+(124+65*Math.sin(a)))
 })+red(circ(160,124,33)+path('M151 110L160 95L169 110'))+txt(160,132,'90°')
 else if(kind==='stack'||kind==='fuel') drawing=rep(4,i=>{
  const y=27+i*54,w=[81,77,52,110][i],h=[8,25,37,18][i]
  return '<g transform="translate(160 '+y+')"><ellipse rx="'+w+'" ry="13"/><path d="M-'+w+' 0v'+h+'a'+w+' 13 0 0 0 '+(2*w)+' 0v-'+h+'"/>'+
  (i===1?rep(29,j=>path('M'+(j*5-70)+' '+(13*Math.sqrt(1-((j-14)/16)**2))+'v25')):i===2?circ(-18,0,10)+circ(18,0,10)+red(path('M-52 16H-85V65H-110')):path('M-18 0h36'))+'</g>'
 })+red(path('M160 1V240" stroke-dasharray="4 6'))
 else if(kind==='gauge'||kind==='timing')drawing=circ(160,130,112)+circ(160,130,105)+rep(31,i=>'<path transform="rotate('+(i*8-120)+' 160 130)" d="M160 30v'+(i%5?8:17)+'"/>')+red(path('M151 132L215 68L166 139Z')+circ(160,130,11))+txt(160,192,kind==='gauge'?'CYL. TEST':'BTDC')
 else if(kind==='cam'||kind==='oil')drawing=rep(7,i=>'<g transform="translate('+(47+i*38)+' 118) rotate('+(i*67)+')">'+path('M-21 0 Q-21 -70 0 -70 Q21 -70 21 0 A21 21 0 1 1 -21 0Z')+circ(0,0,12)+'</g>')+red(path('M20 118H300'))+txt(160,218,'LIFT    /    ROTATION')
 else if(kind==='torque')drawing=rep(4,i=>circ(67+i*62,124,29)+circ(67+i*62,124,26))+rep(8,i=>circ(67+i%4*62,i<4?75:173,7))+path('M18 53H302V195H18Z')+red(path('M129 75L191 173 M191 75L129 173" stroke-dasharray="4 5'))
 else drawing=path('M73 164H247V205H73Z M62 205H258V215H62Z M88 215L105 236H215L232 215')+rep(2,i=>'<g transform="translate(160 169) rotate('+(i?45:-45)+')">'+path('M-51 -122H51V-34L32 0H-32L-51 -34Z M-60 -122H60V-142H-60Z M-47 -142V-158H47V-142 M-33 -122V-61H33V-122 M-33 -98H33M-33 -91H33')+red(path('M-7 -65V-22H7V-65')+circ(0,-76,10))+'</g>')+circ(160,169,32)+circ(160,169,21)+txt(160,57,'90°')
 return '<svg viewBox="0 0 320 250" fill="none" stroke="#163a41" stroke-width="2" font-family="Consolas" font-weight="bold" font-size="17" text-anchor="middle">'+drawing+'</svg>'
}
export function manual805(p,safe){
 const i=p.i-1,r=p.rows[i],c=r.art805,note=c?.art==='note'
 const b=(a,n,label,cls='')=>'<button class="'+cls+'" data-a="'+a+'" data-n="'+n+'">'+label+'</button>'
 const pad=n=>String(n).padStart(2,'0')
 const key=(id,label)=>safe(p.keys?.[id]||label)
 const lines=(c?.rows||(Array.isArray(r.lines)?r.lines:[]).map((l,j)=>[pad(j+1),p.named?l:l.replace(/\bK\b/g,'E')])).map(([a,v])=>'<div class="entry"><b>'+safe(a)+'</b><span>'+safe(v)+'</span></div>').join('')
 return `<style>
 #book805{width:min(95vw,157vh);height:89vh;display:grid;grid-template:1fr 4.2em/24% 31% 45%;border: .68em solid #583427;border-radius:.68em;background:#ede5cf;color:#183339;box-shadow:0 2em 6em #000b;font:clamp(11px,min(1.21vw,2.06vh),28px)/1.36 "Segoe UI";overflow:hidden}
 #book805>div{min-height:0;overflow:auto;padding:1.7em}
 #book805 .toc{padding:1.3em .8em;background:#153135;color:#f5ebd4}
 #book805 button{border:none;background:none;color:inherit;box-shadow:none;display:flex;gap:1em;text-align:left;padding:.57em .74em;font:600 .95em/1.25 "Segoe UI";width:100%;align-items:center}
 #book805 button.on,#book805 button:hover,#book805 button:focus-visible{background:#ffc16f;color:#173335}
 #book805 button span{font-family:Consolas;opacity:.74}
 #book805 .plate{background:linear-gradient(90deg,#e6dbc0,#f7f1dc 88%,#c7b997);display:flex;flex-direction:column;justify-content:space-between}
 #book805 svg{width:100%;height:auto;background:repeating-linear-gradient(#23444313 0 1px,transparent 1px 14px)}
 #book805 .page{background:linear-gradient(90deg,#d9caaa,#f9f4e4 7%,#efe7d4);animation:leaf805 .2s ease-out}
 @keyframes leaf805{from{opacity:.6;transform:translateX(6px)}}
 #book805 .folio{font:700 .86em Consolas;letter-spacing:.095em;text-transform:uppercase;border-bottom:2px solid currentColor;padding-bottom:.8em;margin-bottom:1em}
 #book805 .heading{font:900 2.05em/1.05 Georgia;letter-spacing:-.04em;margin:.4em 0}
 #book805 .entry{display:grid;grid-template-columns:32% 1fr;gap:1em;border-top:1px solid #18333945;padding:.72em 0}
 #book805 .entry b{color:#913c27;font-size:1em}
 #book805 .tip{color:#19383d;margin-top:1em;background:#e7dcc2;border-left:.28em solid #a74627;padding:1em}
 #book805 .foot805{grid-column:1/-1;display:flex;align-items:center;background:#10262a;color:#fff6dc;padding:.5em;gap:1em}
 #book805 .foot805 button{width:auto}
 #book805 .letter{font:italic 1.32em/1.5 Georgia;color:#214260;background:repeating-linear-gradient(transparent 0 calc(1.5em - 1px),#16324422 calc(1.5em - 1px) 1.5em);transform:rotate(-1deg)}
 </style><div id="book805">
 <div class="toc"><div class="folio">Gavril &nbsp; / &nbsp; Contents</div>${p.rows.map((x,j)=>b('row',j+1,'<span>'+pad(j+1)+'</span>'+safe(x.name),j===i?'on':'')).join('')}</div>
 <div class="plate"><div><div class="folio">Alder Motor Works</div><div style="font:italic 900 3.2em/1 Arial;color:#a03520;letter-spacing:-.08em">353 V8</div><strong>WORKSHOP MANUAL</strong></div>${plate(c?.art)}<div style="font:700 .86em Consolas;letter-spacing:.06em">FIG. ${pad(i+1)} &nbsp; / &nbsp; ${safe(({battery130:'CLIP RELEASE ORDER',stick130:'OIL LEVEL',note:'SECTION VIEW',firing:'FIRING INTERVALS',torque:'FROM THE CENTER',stack:'INDUCTION',fuel:'FUEL INLET',cam:'CAMSHAFT',oil:'CAMSHAFT',gauge:'COMPRESSION',timing:'IGNITION'})[c?.art]||'SECTION VIEW')}<br><br>SHADETREE • GAME REFERENCE</div></div>
 <div class="page"><div class="folio">${safe(c?.kicker||'Field notes')} &nbsp; / &nbsp; ${pad(i+1)}</div>
 ${note?`<div class="letter">Kid,<br><br>She ran when I parked her. That was nine years ago, so take it for what it’s worth.<br><br>Start with the simple stuff. Check what’s missing under the hood before you start spending money. I left my 353 book here and the parts desk is on the laptop.<br><br>Save me a seat for that first trip down the strip.<br><br>— Vic</div>${b('row',p.named?1:2,'Open the service book &nbsp; →','on')}`:`<div class="heading">${safe(r.name)}</div><p>${safe(c?.intro||'')}</p>${lines}${c?.tip?'<div class="tip">'+safe(c.tip)+'</div>':''}`}
 </div><div class="foot805">${b('next',-1,'← Previous')}${b('next',1,'Next page →','on')}<span style="flex:1;text-align:center">${p.named?key('wheel','Tab')+' &nbsp; Toolbox &amp; view &nbsp; · &nbsp; '+key('use','E')+' &nbsp; Use, never equips &nbsp; · &nbsp; Wheel &nbsp; Down loosens, up tightens &nbsp; · &nbsp; '+key('pause','Esc')+' &nbsp; Back':'E &nbsp; Interact &nbsp; · &nbsp; Tab &nbsp; Tools &nbsp; · &nbsp; Shift P &nbsp; Phone'}</span>${b('close',0,'Close book ×')}</div></div>`
}
