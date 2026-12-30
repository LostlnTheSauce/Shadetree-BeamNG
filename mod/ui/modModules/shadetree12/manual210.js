
 // Original workshop drawings for the 353. The illustrations explain locations
 // and relationships. The in-game tool catalog supplies the fastener figures.
 const repeat=(n,draw)=>Array.from({length:n},(_,i)=>draw(i)).join('')
 const circle=(x,y,r,fill='none')=>`<circle cx="${x}" cy="${y}" r="${r}" fill="${fill}"/>`
 const line=(d,fill='none')=>`<path d="${d}" fill="${fill}"/>`
 const group=(trans,shape)=>`<g transform="${trans}">${shape}</g>`
 const label=(x,y,v,sz=14,anchor='middle')=>`<text x="${x}" y="${y}" font-size="${sz}" fill="currentColor" text-anchor="${anchor}" stroke="none">${v}</text>`
 const ink='#143646',rust='#ad3526',cream='#f6ecd1',gray='#c9cabe'
 const hot=g=>`<g stroke="${rust}" color="${rust}">${g}</g>`
 const dashed=d=>`<path d="${d}" stroke-width="1.4" stroke-dasharray="6 4"/>`
 const plate=(kind,name)=>{
  let title,shape
  const hex=(x,y,r)=>group(`translate(${x} ${y}) scale(${r/12})`,line('M-12 0L-6 -10H6L12 0L6 10H-6Z',cream))
  const v8=(x,y,k)=>group(`translate(${x} ${y}) scale(${k})`,
    line('M-102 -48H102V40H-102ZM-114 40H114V48H-114ZM-96 48L-86 82H64L88 48Z',gray)+
    repeat(2,i=>group(`rotate(${i?45:-45})`,line('M-50 -145H50V-40Q0 8 -50 -40ZM-59 -145H59V-168H-59ZM-50 -169L-44 -188H44L50 -169Z',cream)+
    line('M-35 -44V-143H35V-44M-31 -96V-137H31V-96ZM-32 -129H32M-32 -121H32M-31 -115H31')+
    hot(line('M-7 -108H7L11 0H-11Z',gray)+circle(0,-105,11,cream)+circle(0,-105,5))))+
    circle(0,0,35,cream)+circle(0,0,27)+hex(0,0,15)+line('M-21 -98H21L42 -73H-42Z',cream))
  if(kind==='stand'){
   title='Turn the block on the stand'
   shape=group('translate(16 68)',line('M46 151V32H68V151M14 151H117L142 165H19ZM73 151H284V164H137M30 23H98V41H30Z',gray)+circle(40,175,10)+circle(121,175,10)+circle(267,175,10)+
    line('M91 13H109V53H91ZM108 -7H143V14H108ZM108 49H143V70H108Z',cream)+
    hot(line('M38 0H45V70H38ZM35 -20H48V0H35ZM35 70H48V90H35Z',rust)+line('M40 -20L52 -40H102')+label(54,-44,'GRIP',13,'start'))+
    line('M133 0H302V67H133ZM127 -13H308V0H127ZM145 67V74H294V67M136 10H299M135 56H299',cream)+repeat(4,i=>line(`M${147+i*41} 54l10 -42M${151+i*41} 54l10 -42`)+circle(164+i*41,33,8))+
    hot(line('M310 -20C372 -18 360 81 315 78M330 63L315 78L334 90'))+label(328,32,'180°')+label(215,104,'FIVE MAIN SADDLES',13)+repeat(5,i=>line(`M${148+i*28} 118v8q9 15 18 0v-8`)))
  }else if(kind==='piston'){
   title='Piston assembly • side view'
   shape=line('M132 20H238V96H217L202 81H167L152 96H132ZM132 32H238M132 39H238M132 47H238',gray)+
    line('M168 64L174 158L153 188H217L197 158L203 64Z',cream)+circle(185,65,17,cream)+circle(185,65,8)+
    line('M142 190H228V207H142Z',gray)+circle(185,202,39,cream)+circle(185,202,26)+
    hot(line('M144 202H159A26 26 0 0 0 211 202H226V216H222A39 39 0 0 1 148 216H144Z',gray)+line('M144 218H156V230H144ZM213 218H225V230H213Z',cream))+
    line('M132 33H38M206 65H332M172 134H32M226 200H344M140 224H36')+
    label(40,25,'RINGS',14,'start')+label(330,57,'PIN',14,'end')+label(34,126,'ROD',14,'start')+
    label(344,190,'JOURNAL',14,'end')+hot(label(36,216,'CAP',14,'start'))
  }else if(kind==='bolt'){
   title='Read the size across the flats'
   shape=circle(109,106,71)+circle(109,106,65)+hex(109,106,58)+circle(109,106,21)+circle(109,106,15)+
    hot(line('M142 58H217M142 154H217M207 58V154M201 68L207 58L213 68M201 144L207 154L213 144')+label(224,110,'SIZE',16,'start'))+
    repeat(3,i=>group(`translate(${64+i*87} 214)`,line('M0 0H68V9H0Z',i<2?ink:rust)+label(34,31,['1','2','CLICK'][i])))+
    line('M277 63H311V168H277ZM263 41H325V63H263ZM279 168L294 180L311 168',gray)+repeat(10,i=>line(`M275 ${82+i*8}l38 -8`))
  }else if(kind==='battery130'){
   title='Both posts and the center strap'
   shape=line('M52 80H324V211H52ZM42 66H334V80H42ZM72 45H102V66H72ZM273 45H303V66H273Z',cream)+
    line('M168 66H204V211H168Z',gray)+hex(186,178,12)+line('M71 29H103M80 137H135')+
    hot(line('M272 29H304M288 14V44M238 138H292M265 111V165'))+label(86,236,'BLACK')+hot(label(284,236,'RED'))
  }else if(kind==='stick130'||kind==='oil'){
   title='Dipstick • marked range'
   shape=circle(96,46,32)+circle(96,46,20)+line('M86 76H106V239L96 249L86 239Z',cream)+
    hot(line('M85 130H107M85 204H107')+repeat(8,i=>line(`M86 ${146+8*i}l20 -12`)))+
    line('M118 130H214M118 204H214M134 46H214')+label(226,51,'PULL',16,'start')+
    label(226,135,'FULL',16,'start')+label(226,209,'LOW',16,'start')
  }else if(kind==='firing'){
   title='Firing sequence • one cycle'
   shape=circle(187,131,86)+repeat(8,i=>{
    const a=(i-2)*Math.PI/4,x=187+86*Math.cos(a),y=131+86*Math.sin(a)
    return circle(x,y,21,cream)+label(x,y+7,'15426378'[i],22)
   })+hot(line('M156 163A45 45 0 1 1 225 152M224 137L225 152L240 148'))+label(188,136,'353',18)
  }else if(kind==='grade'||kind==='pump'){
   title='Gas pump and portable jug'
   shape=line('M69 215H206V42Q206 25 189 25H86Q69 25 69 42ZM54 215H221V231H54Z',gray)+
    line('M83 42H192V113H83Z',cream)+label(138,88,'GAS',30)+
    hot(line('M204 65Q257 59 241 184T299 196M248 89L237 81V55L218 35M241 88L255 115'))+
    line('M83 135h109v28h-109Z',cream)+label(138,154,'12.4 GAL',14)+
    line('M264 155L282 131H346L355 155V231H264ZM296 131V112H338V131M270 145L260 132L272 120L283 133',cream)+
    hot(line('M271 164H348V213H271Z')+label(310,197,'GAS',22))
  }else if(kind==='slip'){
   title='Alder • stock 353 sample run'
   shape=line('M78 11H298V250L286 245L274 250L262 245L250 250L238 245L226 250L214 245L202 250L190 245L178 250L166 245L154 250L142 245L130 250L118 245L106 250L94 245L78 250Z',cream)+
    label(188,44,'ALDER',22)+dashed('M92 57H283M92 164H283')+
    [['60 FT','2.326'],['1/8 ET','9.934'],['1/8 MPH','71.8'],['1/4 ET','15.433'],['1/4 MPH','90.64']].map(([a,b],i)=>{
     const y=85+i*29+(i>=3?22:0)
     const row=label(96,y,a,16,'start')+label(280,y,b,17,'end')
     return i===3?hot(row):row
    }).join('')
  }else if(kind==='duty'){
   title='Injector open time • example'
   shape=label(188,24,'ONE CYCLE')+line('M38 40H338M38 35V45M338 35V45')+
    repeat(3,i=>{
     const pct=[40,70,95][i],y=67+i*66
     return label(38,y,pct+'% OPEN',14,'start')+line('M38 '+(y+7)+'h300v20H38Z',cream)+
      line('M38 '+(y+7)+'h'+3*pct+'v20H38Z',i===2?rust:ink)
    })
  }else if(kind==='dyno'){
   title='Wheel power • example only'
   shape=repeat(4,i=>dashed(`M46 ${45+i*42}H347`))+line('M46 20V215H348')+
    line('M46 199C102 180 134 120 181 85S267 75 338 146')+
    hot(line('M46 205C137 194 186 115 233 67S304 29 338 94'))+
    label(52,20,'HP',15,'start')+label(344,244,'RPM',15,'end')+label(144,59,'STOCK')+hot(label(305,19,'CAM'))+
    line('M145 67L164 91')
  }else if(kind==='stack'||kind==='fuel'){
   title='Air cleaner to intake • exploded'
   shape=dashed('M187 2V247')+
   repeat(4,i=>{
    const w=[114,109,57,124][i],h=[8,28,55,16][i]
    return group('translate(187 '+[24,75,136,211][i]+')',
     line(`M-${w} 0V${h}a${w} 14 0 0 0 ${2*w} 0V0Z`,gray)+`<ellipse rx="${w}" ry="14" fill="${cream}"/>`+
     (i===1?repeat(25,j=>line('M'+(8*j-96)+' '+(14*Math.sqrt(1-((8*j-96)/109)**2))+'v28')):i===2?circle(-21,0,11)+circle(21,0,11)+hot(line('M-57 24H-99V47H-141')):line('M-13 0H13')))
   })
  }else if(kind==='torque'){
   // Both heads from above, pulleys to the left. Numbers match the bolt you aim at.
   title='Head bolts • tighten 1 to 8'
   const bolts=(y,row)=>row.map((n,i)=>circle(98+i*77,y,15,n<3?rust:cream)+`<text x="${98+i*77}" y="${y+6}" text-anchor="middle" font-size="18" stroke="none" fill="${n<3?cream:ink}">${n}</text>`).join('')
   const head=y=>line('M66 '+y+'H362V'+(y+96)+'H66Z',gray)+repeat(4,i=>circle(98+i*77,y+48,9,cream))
   shape=head(18)+bolts(38,[6,2,3,7])+bolts(94,[8,4,1,5])+head(150)+bolts(170,[8,4,1,5])+bolts(226,[6,2,3,7])+
    label(214,137,'INTAKE',14)+label(214,12,'EXHAUST',13)+label(214,261,'EXHAUST',13)+
    group('translate(46 132) rotate(-90)',label(0,5,'PULLEY END',14))
  }else if(kind==='timing'&&name==='Set the cam'){
   title='Crank and cam • aligned marks'
   shape=circle(188,81,62)+circle(188,81,48)+hex(188,81,17)+circle(188,211,32)+hex(188,211,12)+
    line('M122 95L154 222A35 35 0 0 0 222 222L254 95A67 67 0 1 0 122 95')+
    hot(circle(188,137,4,rust)+circle(188,184,4,rust)+dashed('M188 140V180')+line('M196 161H269')+label(275,165,'MARKS',14,'start'))+
    label(86,86,'CAM')+label(93,217,'CRANK')
  }else if(kind==='gauge'||kind==='timing'){
   title=kind==='gauge'?'Compression gauge':'Spark advance'
   shape=circle(187,124,105)+circle(187,124,100)+repeat(31,i=>group('rotate('+(i*8-120)+' 187 124)',line('M187 29v'+(i%5?8:17))))+
    hot(line('M179 120L243 68L193 132Z',rust)+circle(187,124,12,cream))+label(187,184,kind==='gauge'?'CYLINDER':'BTDC',16)
  }else if(kind==='cam'){
   title='From cam lobe to valve'
   shape=group('translate(112 196)',line('M-19 4Q-38 -68 0 -36Q18 -10 19 3A19 19 0 0 1 -19 4Z',gray)+circle(0,0,9))+
    line('M83 119H117V155H83ZM95 49H105V119H95Z',cream)+hot(line('M89 50L182 20L271 49L265 60L182 38L95 62Z',rust))+
    circle(182,32,12,cream)+line('M256 60V198L236 213H285L268 198V60ZM235 76H290V84H235Z',gray)+repeat(7,i=>line(`M236 ${85+i*13}l52 8`))+
    label(90,239,'CAM')+label(260,239,'VALVE')+label(34,142,'LIFTER')+label(167,93,'PUSHROD')
  }else if(kind==='hose'){
   title='Hose ends • clamp at the neck'
   shape=line('M25 37H129V218H25ZM25 68H129M25 188H129M52 37V23H97V37M129 54H178V88H129Z',gray)+
    repeat(8,i=>line(`M${35+i*12} 70v115`))+line('M322 208V130Q322 55 259 55H209V87H259Q290 87 290 130V208Z',cream)+
    hot(line('M225 50H235V92H225ZM220 41H240V50H220ZM220 66H185M196 58L185 66L196 74')+label(263,29,'CLAMP'))+label(78,239,'RADIATOR')
  }else{
   title='Cylinder banks • cross section'
   shape=v8(188,177,.87)
  }
  return `<svg role="img" aria-label="${title}" viewBox="0 0 376 264" color="${ink}" stroke="${ink}" font-family="Consolas,monospace" font-weight="700" fill="none" stroke-width="2.2" stroke-linejoin="round" stroke-linecap="round">${shape}</svg><div class="fig210">${title}</div>`
 }

export function manual210(p,safe){
 const idx=p.i-1,row=p.rows[idx],chapter=row.art805||{},art=chapter.art||'block'
 const num=i=>String(i).padStart(2,'0')
 const key=(k,fallback)=>safe(p.keys?.[k]||fallback)
 const button=(action,n,html,cls='')=>`<button type="button" data-a="${action}" data-n="${n}" class="${cls}">${html}</button>`
 const groups=[]
 p.rows.forEach((r,i)=>{
  const title=r.section210||(r.art805?'Workshop':'Bench notes')
  if(groups[groups.length-1]?.title!==title)groups.push({title,items:[]})
  groups[groups.length-1].items.push(i)
 })
 const toc=groups.map(g=>{
  const active=g.items.includes(idx)
  return `<details${active?' open':''}><summary>${g.title}</summary>${g.items.map(i=>{
   return button('row',i+1,`<span>${num(i+1)}</span>${safe(p.rows[i].name)}`,i===idx?'on':'')
  }).join('')}</details>`
 }).join('')
 const folio=idx+1
 const links=(idx===0?['Build order','Torque wrench jobs','Tools & sizes']:art==='bolt'?['Torque wrench jobs','Seat the heads','Into the car']:
    art==='slip'||art==='dyno'||art==='duty'?['Read a timeslip','Read a dyno pull','Fuel under load']:
    art==='grade'||art==='pump'?['Pinging','Fill the tank','Fuel under load']:
    ['Build order','Torque wrench jobs','Bolt sizes'])
  .map(name=>p.rows.findIndex(r=>r.name===name)).filter(i=>i>=0&&i!==idx)
  .map(i=>button('row',i+1,`<span>${num(i+1)}</span>${safe(p.rows[i].name)} <b>↗</b>`)).join('')
 const entries=(Array.isArray(chapter.rows)?chapter.rows:Array.isArray(row.lines)?row.lines.map((v,i)=>[num(i+1),p.named?v:v.replace(/\bK\b/g,'E')]):[])
 const lines=entries.map(([k,v,to])=>{
  const at=to?p.rows.findIndex(r=>r.name===to):-1
  return at<0?`<div class="entry210"><b>${safe(k)}</b><span>${safe(v)}</span></div>`:button('row',at+1,`<b>${safe(k)}</b><span>${safe(v)}</span><i>→</i>`,'entry210 go196')
 }).join('')
 const paper=art==='note'?`<div class="note210">Kid,<br><br>She ran when I parked her. That was nine years ago, so take it for what it’s worth.<br><br>Start with the simple stuff. Check what’s missing under the hood before you start spending money. I left my 353 book here and the parts desk is on the laptop.<br><br>Save me a seat for that first trip down the strip.<br><br>— Vic</div>`:
  `<div class="h210">${safe(row.name)}</div>${chapter.intro?`<p>${safe(chapter.intro)}</p>`:''}${lines}${chapter.tip?`<div class="tip210">${safe(chapter.tip)}</div>`:''}`
 return `<style>
 #book805{font:clamp(11px,min(1.19vw,2.05vh),28px)/1.38 "Segoe UI",Arial,sans-serif;color:#153746;position:relative;display:grid;grid-template-columns:22% 35% 43%;grid-template-rows:minmax(0,1fr) auto;overflow:hidden;width:min(95vw,155vh);height:89vh;background:#193945;border:.54em solid #193945;border-radius:.58em;box-shadow:0 2em 6em #000c}
 #book805 button{position:static;display:flex;align-items:center;background:none;border:none;color:inherit;min-width:0;text-align:left;font:inherit;cursor:pointer;box-shadow:none;padding:.53em .65em;gap:.78em;line-height:1.18;letter-spacing:normal;text-transform:none;white-space:normal}
 #book805 button:hover,#book805 button:focus-visible{filter:none;background:#de813234}
 #book805 .toc,#book805 .art210,#book805 .leaf210{overflow-y:auto;overflow-x:hidden;scrollbar-width:thin}
 #book805 .toc{padding:1.2em .65em 1.2em .4em;color:#fff7e4;font-size:.94em}
 #book805 .toc details{border-top:1px solid #e8dcb944}
 #book805 .toc summary{cursor:pointer;font-weight:700;padding:.82em .32em;color:#f3ebd7}
 #book805 .toc summary:hover,#book805 .toc details[open] summary{color:#ffca7d}
 #book805 .toc button,.links210 button{width:100%;font-weight:600;font-size:.93em}
 #book805 .toc button span,#book805 .links210 button span{font:700 1em Consolas;opacity:.76}
 #book805 .toc .on{color:#163747;background:#ffd185}
 #book805 .toc details[open]{padding-bottom:.8em}
 #book805 .art210{padding:1.65em 1.95em;background:linear-gradient(90deg,#ebe0c2,#f9f3de 22%,#f8f0d8 93%,#c7b999);display:flex;flex-direction:column;justify-content:space-between;gap:1em;border-radius:.25em 0 0 .25em}
 #book805 .leaf210{padding:1.65em 2em 1em;background:linear-gradient(90deg,#cfc3a6,#fbf5e2 7%,#f5edd7 98%,#dbcdaa);border-radius:0 .25em .25em 0;animation:turn210 .16s ease-out}
 @keyframes turn210{from{opacity:.80}}
 #book805 .rule210,#book805 .fig210{font:700 .85em/1.3 Consolas,monospace;letter-spacing:.1em;text-transform:uppercase;display:flex;align-items:center;justify-content:space-between}
 #book805 .rule210{border-bottom:2px solid currentColor;padding:.2em 0 .76em;margin-bottom:.9em}
 #book805 .rule210 span{color:#ad3526}
 #book805 .toc .rule210{margin:0 .35em 1em;padding-bottom:.5em;border:none;opacity:.8}
 #book805 .logo210{font:italic 1000 3.17em/.94 Arial,sans-serif;letter-spacing:-.06em;color:#ad3526}
 #book805 .small210{font-size:.9em;font-weight:800;letter-spacing:.08em;text-transform:uppercase}
 #book805 .fig210{letter-spacing:.045em;justify-content:center;text-align:center;margin-top:.7em}
 #book805 .drawing210 svg{width:100%;height:auto;max-height:29vh;display:block;background:linear-gradient(#16333b0b 1px,transparent 1px),linear-gradient(90deg,#16333b0b 1px,transparent 1px);background-size:1em 1em}
 #book805 .links210{font-size:.93em}
 #book805 .links210 button{width:100%;border-top:1px solid #15384745;padding:.5em .25em;font-weight:600}
 #book805 .links210 button b{margin-left:auto;color:#ad3526}
 #book805 .h210{font:900 2.15em/1.09 Georgia,serif;letter-spacing:-.04em;margin:.4em 0 .3em}
 #book805 .leaf210 p{margin:0 0 .8em}
 #book805 .entry210{display:grid;grid-template-columns:30% 1fr;gap:.88em;border-top:1px solid #1139434a;padding:.44em 0}
 #book805 .dense196 .entry210{padding:.16em 0}
 #book805 .dense196 .h210{margin:.2em 0}
 #book805 .dense196 p{margin-bottom:.5em}
 #book805 .dense196 .tip210{margin-top:.4em;padding:.5em 1em}
 #book805 .entry210 b{color:#972f23}
 #book805 .go196{display:grid;grid-template-columns:30% 1fr auto;width:100%;border-top:1px solid #1139434a;padding:.64em 0;gap:.88em;line-height:1.38}
 #book805 .go196 i{color:#ad3526;font:700 1.1em Consolas}
 #book805 .short196 .entry210{grid-template-columns:2em 1fr auto;padding:.42em 0}
 #book805 .tip210{padding:.7em 1em;background:#e7dcc0;border-left:.24em solid #ae3723;margin-top:.85em;font-weight:600}
 #book805 .note210{font:italic 1.34em/1.5 Georgia;color:#234664;background:repeating-linear-gradient(transparent 0 calc(1.5em - 1px),#16324422 calc(1.5em - 1px) 1.5em)}
 #book805 .foot210{grid-column:1/-1;display:flex;align-items:center;gap:.7em;color:#fff2d8;padding:.62em .3em .12em;font-size:.94em}
 #book805 .foot210 button{font-weight:700;padding:.62em 1.12em}
 #book805 .foot210 .next210{color:#153746;background:#ffd185}
 #book805 .foot210 .next210:hover{background:#ffe5a4}
 #book805 .foot210 span{flex:1;text-align:center;font-size:.9em}
 #book805 .foot210 .close210{border-left:1px solid #fbdfab66}
 @media(max-aspect-ratio:5/4){#book805{grid-template-columns:26% 31% 43%}#book805 .leaf210,#book805 .art210{padding:1.5em}#book805 .foot210 span{font-size:.8em}}
 </style><div id="book805">
 <div class="toc"><div class="rule210">Contents</div>${toc}</div>
 <div class="art210"><div><div class="rule210">Alder Motor Works</div><div class="logo210">353 V8</div><div class="small210">Workshop manual</div></div>
 <div class="drawing210">${plate(art,row.name)}</div><div class="links210">${links}</div></div>
 <div class="leaf210${/^\d+$/.test(entries[0]?.[0]||'')&&entries[0]?.[2]&&entries.length>8?' short196':entries.length>8?' dense196':''}"><div class="rule210">${safe(chapter.kicker||'Bench notes')} <span>${num(folio)} / ${num(p.rows.length)}</span></div>${paper}</div>
 <div class="foot210">${button('next',-1,'← Previous')}${button('next',1,'Next page →','next210')}
 <span>Shadetree game reference &nbsp; · &nbsp; ${key('use','E')} use &nbsp; · &nbsp; ${key('wheel','Tab')} tools &nbsp; · &nbsp; Scroll down loosens, up tightens</span>
 ${button('close',0,key('pause','Esc')+' &nbsp; Close ×','close210')}</div></div>`
}
