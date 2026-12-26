import {meshes} from './geometry.js'
import {showroom440} from './showroom440.js'
import {geo500} from './geo500.js'
const titles=['Pit desk','Driveline','Speed shop','Races','Customer jobs','Swap meet','Inbox','Fit out','Run book','Gear calculator','Finishes','Engine parts','Engines','Tuning','Test cell','Classifieds','']
const paths=['M3 12 12 3 21 12V21H3Z','M3 5H8V19H3ZM16 5H21V19H16ZM8 12H16','M3 17A10 10 0 0 1 21 17ZM12 15 17 9','M5 22V3H19V14H5M12 3V14M5 8H19','M4 6H20V21H4ZM8 3H16V8H8ZM8 14L11 17 16 12','M3 7H20L16 3M21 17H4L8 21','M2 5H22V19H2ZM2 5L12 13 22 5','M2 21V7L12 2 22 7V21ZM6 21V11H18V21M6 16H18','M2 19H22M3 15L8 9 13 13 21 4','M4 2H20V22H4ZM8 7H16M8 12H10M14 12H16M8 17H10M14 17H16','M5 3H19V9H5ZM19 6H22V13H12V21','M2 8H6L9 5H16V8H20V17H16L14 20H9L6 17H2ZM9 2H14']
paths.push('M3 5h18v14H3ZM3 5l18 14M3 19 21 5','M3 6h18M3 12h18M3 18h18M7 4v4m9 2v4m-7 2v4','M3 18V4M3 18h18M6 14l4-5 4 2 6-7M6 21h12','M3 5h18v15H3ZM6 9h5v7H6ZM14 9h4m-4 4h4m-4 3h4','M3 8h18v12H3ZM8 8V4h8v4M3 13h18M10 12v3h4v-3')
titles.push('MotorMart','My projects','Service bay','Sponsors','Suspension','Tire shop','Body & cabin','Paint booth','Receiving','Shop clock','Field guide','Fitment map')
paths.push('M3 17V10L6 5H18L21 10V17H3M3 10H21M6 13H9M15 13H18M5 17V20M19 17V20','M2 21V8L12 3 22 8V21ZM6 21V10H18V21M6 14H18M6 18H18','M12 3V21M3 12H21M4 4H20V20H4Z','M12 3L15 9L22 10L17 15L18 21L12 18L6 21L7 15L2 10L9 9Z','M12 2V6M6 6L18 9 6 12 18 15 6 18H12V22','M12 2A10 10 0 1 0 12.1 2M12 7A5 5 0 1 0 12.1 7','M4 20V10L11 4H20V20ZM4 11H20M14 14H17','M5 3H19V11H5ZM12 11V15M10 15H14V21H10Z','M3 7L12 3 21 7V17L12 21 3 17ZM3 7L12 11 21 7M12 11V21','M12 2A10 10 0 1 0 12.1 2M12 6V12L17 15','M12 6L3 4V19L12 21 21 19V4L12 6V21','M3 3H21V21H3ZM3 12H21M12 3V21')
titles.push('Machine shop','U-Pull yard','Milestones','Difficulty','Letters','Accounts','Camshafts','Cylinder heads','Build sheets','Parts bench','County map','Local sellers','Truck & trailer','Home garage','Yard truck','Head work','Work orders')
paths.push('M3 4H21V9H3ZM9 9V14H15V9M12 14V17M3 20H21','M3 20V4H17L21 9H3M13 9V16L16 18L19 15','M6 3H18V9A6 6 0 0 1 6 9ZM6 6H2L4 11H6M18 6H22L20 11H18M12 15V20M7 20H17','M3 5H21M3 12H21M3 19H21M8 3V7M16 10V14M6 17V21','M2 5H22V19H2ZM2 5L12 14 22 5','M2 8L12 3 22 8ZM5 11V17M12 11V17M19 11V17M2 21H22','M2 10H22V14H2ZM6 10Q8 0 10 10M14 14Q16 24 18 14','M2 6H22V18H2ZM5 11H8V15H5ZM10 11H14V15H10ZM16 11H19V15H16Z','M5 4H19V21H5ZM9 2H15V6H9ZM8 12L11 15 16 10','M3 9H21V12H3ZM5 12V21M19 12V21M8 6H15','M3 5L9 3 15 6 21 4V19L15 21 9 18 3 20ZM9 3V18M15 6V21',paths[17],'M2 10H12V5H17L21 11V16H2ZM5 16V19H8V16M15 16V19H18V16',paths[0])
paths[43]=paths[41];paths[44]=paths[36];paths[45]=paths[37]
titles.push('Engine log')
paths.push('M4 2H20V22H4ZM2 6H6M2 12H6M2 18H6M8 12H10L12 7L14 17L16 12H19')
titles.push('Pull library','Owners club','Time attack','Oil control','Track setup')
paths.push('M3 3V21H21M5 17L10 8L15 13L21 4','M3 5H21V21H3ZM7 2V8M17 2V8M3 11H21','M10 2H14M12 2V6M12 14L17 9M12 6A8 8 0 1 0 12.1 6','M3 12L10 5L16 11H21L19 16H9ZM6 3H13','M3 6H21M3 12H21M3 18H21M7 3V9M15 9V15M11 15V21')
titles.push('Parts shelves','Tool chest','Head bench','Piston bench','Engine stand')
paths.push('M3 4H21V20H3ZM3 9H21M3 15H21M7 6H10M14 12H17M8 17H12','M2 9H22V20H2ZM6 9V5H18V9M2 14H22M10 13V16H14V13','M3 8H21V16H3ZM6 8V5M10 8V5M14 8V5M18 8V5M7 12H9M15 12H17','M7 3H17V13H7ZM7 7H17M10 13L12 21 14 13','M6 3H18V11H6ZM12 11V17M5 21L12 17 19 21M3 7H6M18 7H21')
titles[37]='Rotating kits'
titles.push('Carburetors','Intake manifolds')
paths[57]='M5 3H19V6H5ZM7 6V10H4V18H20V10H17V6M2 21H22M10 10V15H14V10'
paths[58]='M7 4H17V9H7ZM4 19V14Q4 9 9 9M20 19V14Q20 9 15 9M9 19V14Q9 9 12 9Q15 9 15 14V19M2 19H22'
titles[61]='EFI controller'
titles[62]='Dyno lab'
paths[62]=paths[47]
titles[170]='Deliveries'
paths[170]='M3 8L12 4 21 8V17L12 21 3 17ZM3 8L12 12 21 8M12 12V21M7 6L16 10'
titles[63]='Fuel & supply'
titles[64]='Shop manual'
paths[63]='M3 21V4H14V21M2 21H16M6 8H11M14 13H16Q17 13 17 15V17Q17 21 20 18V8L17 5'
paths[64]=paths[27]
// The legacy numeric IDs also serve physical shortcuts. Group related pages
// here without moving their commands or their persisted row identifiers.
Object.assign(titles,{12:'Used engines',21:'Suspension & brakes',22:'Wheels & tires',52:'My spares',0:'My project',4:'Engine jobs',6:'Job notices',7:'Garage upgrades',14:'Engine test',18:'My cars',19:'Service bay',25:'Body deliveries',27:'Controls',28:'Panel locator',32:'Career rules',33:'Letters',47:'Saved pulls',53:'Hand tools',62:'Dyno lab',170:'Deliveries'})
const groups7=[
 ['Build & repair',[52,29,46,12,50]],
 ['Chassis & body',[1,21,22,23,24]],
 ['Tuning & racing',[62,61,13,51,3,8,49,48]],
 ['Work & travel',[19,4,39,41,20]],
 ['Buy & sell',[17,18,30,40,5,15,170,63]],
 ['Garage & career',[53,26,7,31,42,64]]]
const marketSections={57:'carb',58:'intake',35:'cams',36:'heads',37:'bottom'}
// Keep the individual parts counters reachable if a profile has no catalog.
const legacyGroups350=groups7.concat([['Engine parts',Object.keys(marketSections).map(Number)]])
const families350=[
 [170,25],[62,47,14],[23,28,24,10],[29,44,45],[52,38,54,55,56],[3,8,9,51],[17,18],[19,4],[31,34],[41,43],[1,21,22],[12,50]]
const extraPages=[38,56,54,55,44,45,28,10,9,43,34,47,14,25,6,33,27]
const aliases112={3:'race control events dragway bracket test tune wes grudge',5:'used engines swap meet donor salvage buy sell flip pallet',63:'octane grade pump gasoline fuel gas race 100 e85 regular 87 premium 93',64:'book manual help assembly learn service',2:'jets carb tuning speed',11:'headers exhaust filter ignition parts',13:'timing tune fuel',14:'dyno',25:'delivery orders',26:'sleep skip time',27:'help controls',35:'camshaft cam',37:'stroke crank rods pistons stroker build sheets',47:'dyno pulls horsepower',53:'wrench spanner sockets',54:'valves springs quick assembly rocker roller retainers heads studs',1:'transmission clutch torque converter bellhousing gearbox rear end ratio exhaust driveshaft U joint differential lift',7:'shelves lighting stereo radio dimmer storage',8:'racing time slips weight mass 60 ft alder track history',21:'brakes shocks calipers pads spindles control arm rear springs',22:'wheels tires slicks tire mounting balancing',23:'hood body fender fiberglass deck trunk weight scales doors seats',24:'panel color primer finish spot paint',28:'remove trim accessories interior glass weight',55:'rings',57:'carb 4v 4bbl induction vacuum mechanical dp double pumper cfm',58:'4v 4bbl induction dual plane single plane tunnel ram',170:'delivery orders eta pallet freight shipping box wet kit'}
// Display order is independent of the original shops' slots.
Object.assign(aliases112,{7:'air tools impact wrench air compressor task light shelves lighting stereo radio storage',24:'paint primer colour color respray clear coat',52:'my parts shelves owned loose spare stock',29:'head work machining work orders',53:'hand tools ratchet impact socket spanner',170:'receiving delivery deliveries orders eta pallet freight shipping box wet kit body panels',62:'dyno test cell saved pulls power horsepower compare chart'})
const departments={
 efi:['EFI conversion','Injection & sensors','sniper throttle body electronic injection 4v high pressure wideband','M4 4H20V20H4ZM7 1V4M12 1V4M17 1V4M7 20V23M12 20V23M17 20V23M8 8H16V16H8Z'],
 carb:['Carburetors','Carbs, jets & rebuild parts','carb four barrel 4v 4bbl 4 barrel cfm induction','M5 3H19V6H5ZM7 6V10H4V18H20V10H17V6M2 21H22M10 10V15H14V10'],
 intake:['Intakes','Manifolds & air filters','4v 4bbl induction manifold','M7 4H17V9H7ZM4 19V14Q4 9 9 9M20 19V14Q20 9 15 9M9 19V14Q9 9 12 9Q15 9 15 14V19M2 19H22'],
 fuel:['Fuel systems','Pumps & regulators','fuel delivery gasoline gas petrol','M4 21V4H14V21M2 21H16M7 7H11V11H7ZM14 12Q17 12 17 15V17Q17 21 20 18V8L17 5M18 7V10H20'],
 exhaust:['Exhaust','Headers & collectors','exhaust pipes','M2 4H6V10Q6 14 11 14H14V20H11Q2 20 2 11ZM10 4V9Q10 12 15 12M14 4V8Q14 10 17 10H21V20H17M18 10V20'],
 boost:['Superchargers','Roots blowers & pulleys','blower roots supercharger blown boost forced induction compressor','M3 6H21M6 3H18V6M4 17H20V8H4ZM2 20H22M7 12a2 2 0 1 0 4 0a2 2 0 1 0 -4 0M13 12a2 2 0 1 0 4 0a2 2 0 1 0 -4 0'],
 turbo:['Turbos','Turbos & wastegates','turbocharger compressor boost wastegate intercooler 62 76 88','M12 2A10 10 0 1 0 22 12V3H12ZM12 7A5 5 0 1 0 12 17A5 5 0 1 0 12 7ZM12 7V17M7 12H17'],
 nitrous:['Nitrous','Wet kit & refills','nitrous n2o nos spray bottle wet shot','M10 5H14V8Q17 9 17 12V21H7V12Q7 9 10 8ZM12 5V2M9 2H15M7 13H17M7 17H17'],
 cams:['Cams & valvetrain','Springs, lifters, rockers','valvetrain valve train','M2 10H22V14H2ZM5 10V5Q6 1 9 6V10M14 14V18Q17 23 18 18V14M12 10V6M20 10V5'],
 heads:['Cylinder heads','Heads, valves & seals','cylinder head top end','M2 6H22V17H2ZM5 6V3H19V6M5 10H8V14H5ZM11 10H14V14H11ZM17 10H20V14H17ZM4 20H20'],
 bottom:['Bottom end','Kits, rods & bearings','short block internals bottom end rotating assembly','M6 3H18V13H6ZM6 6H18M6 9H18M10 13V17L8 21H16L14 17V13'],
 cooling:['Cooling & belts','Radiators, hoses, pump','cooling accessory drive','M12 9C1 -1 22 -1 15 10C27 0 26 23 15 15C25 27 3 26 9 15C-3 25 -2 4 9 10ZM9 12a3 3 0 1 0 6 0a3 3 0 1 0 -6 0'],
 electric:['Ignition & charging','Plugs, battery, alternator','electrical charging','M2 6H22V20H2ZM5 6V3H9V6M15 6V3H19V6M5 12H10M7.5 9.5V14.5M14 12H19'],
 trans:['Transmissions','Clutch & converter','driveline transmission gearbox','M4 4V20M4 12H20V4M12 4V20M2 4H6M10 4H14M18 4H22M2 20H6M10 20H14'],
 gears:['Rear end','Gears & differentials','rear end rear axle rear gears diff differential gear ratio final drive ring pinion','M2 3H5V21H2ZM19 3H22V21H19ZM5 10H8Q12 4 16 10H19M5 14H8Q12 20 16 14H19M10 12a2 2 0 1 0 4 0a2 2 0 1 0 -4 0'],
 launch:['Launch aids','Line lock & two-step','drag launch control staging race','M4 17A9 9 0 1 1 20 17M3 12H6M6 6L8 8M12 3V6M18 6L16 8M18 12H21M12 14L17 9M10 14a2 2 0 1 0 4 0a2 2 0 1 0 -4 0M8 20H16'],
 tires:['Wheels & tires','Street, strip & track','wheels tires tyres rubber','M2 12a10 10 0 1 0 20 0a10 10 0 1 0 -20 0M6 12a6 6 0 1 0 12 0a6 6 0 1 0 -12 0M12 6V18M6 12H18'],
 chassis:['Chassis','Suspension & brakes','chassis suspension steering','M12 2V5M6 5H18L6 9L18 12L6 15L18 19H6M12 19V22']
}
const deptIcon=k=>'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true"><path d="'+departments[k][3]+'"/></svg>'
const normalize=s=>String(s||'').toLowerCase().replace(/[^a-z0-9]+/g,'')
// Search works on whole word starts. Joining everything into one string made
// "oil" find coilovers and "gas" find gaskets, while "cam" found nothing.
const words119=s=>String(s||'').toLowerCase().replace(/(\d)[.](?=\d)/g,'$1').match(/[a-z]+|\d+/g)||[]
const index119=s=>{const t=words119(s);return t.flatMap((_,i)=>[t[i],t.slice(i,i+2).join(''),t.slice(i,i+4).join('')])}
const query119=q=>String(q||'').toLowerCase().trim().split(/\s+/).map(w=>w.replace(/[^a-z0-9]+/g,'')).filter(Boolean)
const stem119=w=>w.length>4&&/[^s]s$/.test(w)?w.slice(0,-1):w
const exact119=(tokens,w)=>tokens.includes(w)||tokens.includes(stem119(w))||tokens.includes(w+'s')
const has119=(tokens,w)=>w.length<3?tokens.includes(w):tokens.some(t=>t.startsWith(stem119(w)))
const find119=(text,q)=>{const t=index119(text),w=query119(q);return !!w.length&&w.every(x=>has119(t,x))}
// Bare catalog names such as "Standard" and "As supplied" say what they are.
const kind119={rocker:'rocker arms',spring:'valve springs',rod:'connecting rods',piston:'pistons',gasket:'head gaskets',runner:'intake runners',collector:'header collectors'}
const name119=r=>{
 const kind=r.source===3?'camshaft':r.source===4?'cylinder heads':r.source===5?'rotating kit':r.source===8?kind119[r.family]:''
 return kind?r.name.replace(/^(As supplied|Standard|Original (beams|pins))$/,'Stock').replace(/ runner$/,'')+' '+kind:r.name
}
const alias119={ringPack:'piston rings',crankshaft:'crankshaft crank rods pistons',chain:'timing set',valve:'heads',plug:'ignition sparkplug tune up',mainsSet:'crankshaft bearings',rodCap:'connecting rod bearings',filter:'air cleaner element',lid:'air cleaner cover',base:'air cleaner',element120:'air filter cleaner',elementRace120:'air filter cleaner',auxIron:'exhaust manifold',auxLong:'long tube headers',auxShort:'short tube headers',u5pipes1:'muffler pipes',u5pipes2:'muffler pipes',auxAlternator:'charging generator',coil120:'ignition distributor',auxFuel:'mechanical high flow gas pump fuel line',auxPump:'gas pump fuel line',m4electricPump2:'electric fuel pump',pushLoose530:'push rods pushrods',cool550CoverSeal:'valve cover gaskets',m4upperHoseFree150:'coolant hoses',m4lowerHoseFree150:'coolant hoses',cool550Wax:'thermostat',conrod:'connecting rods',conrod600:'connecting rods',r6Case1:'671 blower',r6Case2:'871 blower',p5plate:'nitrous 50 75 100 150 shot'}
const keywords=r=>{
 const [name,,tags]=departments[r.department]
 return {strong:index119([name119(r),r.spec,alias119[r.mesh],r.source===3?'cam cams':'',r.family,r.name==='Drag 4-speed auto'?'transbrake trans brake':'',r.name.includes(' DP')?'double pumper':'',r.name.includes('automatic')?'auto transmission':'',r.name.includes('Limited slip')||r.name.includes('limited slip')?'LSD posi':'',r.department==='bottom'&&r.source===5?'stroker short block':'',r.department==='trans'&&r.name.includes('converter')?'torque converter':'',r.department==='launch'&&r.name.includes('Two-step')?'2step limiter':''].join(' ')),
  weak:index119(name+' '+tags),name:index119(name119(r))}
}
const marketRows=p=>arr(p.market).map((r,i)=>({r,id:i+1,key:keywords(r)}))
const matches=(rows,q,k='')=>{
 const words=query119(q)
 const pick=test=>rows.filter(x=>(!k||x.r.department===k)&&words.every(w=>test(x.key.strong,w)||test(x.key.weak,w)))
 // A short word is usually the whole word: gas, oil, cam. Half-typed words still match.
 let result=pick((t,w)=>w.length<4?exact119(t,w):has119(t,w))
 if(!result.length)result=pick(has119)
 if(words.length){
  // Named parts first, then parts that describe themselves that way, then the rest of the department.
  const rank=x=>words.every(w=>exact119(x.key.name,w))?0:words.every(w=>has119(x.key.name,w))?1:words.every(w=>has119(x.key.strong,w))?2:3
  const order=new Map(result.map(x=>[x,rank(x)]))
  result.sort((a,b)=>order.get(a)-order.get(b))
 }
 else if(k==='carb')result.sort((a,b)=>a.r.source-b.r.source||parseInt(a.r.spec,10)-parseInt(b.r.spec,10))
 return result
}
const style7=`
#sd5 .mountCard{border:1px solid #456165;background:#122529;padding:.78em 1em;display:grid;grid-template-columns:1fr 1fr;gap:.72em;border-radius:.46em;margin:.9em 0}
#sd5 .mountCard small{display:block;font:600 .82em/1.45 Consolas,monospace;text-transform:uppercase;color:#91b5b8;letter-spacing:.04em}
#sd5 .mountCard p{grid-column:1/-1;margin:0;color:#ffcb89;font-size:.94em;line-height:1.35}
#sd5 .perfHome button[data-fit]{color:#ffcf8b;background:#493626;padding:.35em .64em;font-size:.91em}
#sd5 .partScroll .mountCard+canvas{height:min(22vh,15em)}
#sd5 .perfHome{gap:.68em;min-height:0}
#sd5 .perfHome .hero805{padding:1.15em 1.5em;background:linear-gradient(110deg,#224249,#102528)}
#sd5 .perfHome .hero805 .big{font-size:2em;margin:.15em 0 .4em}
#sd5 .perfHome #search805{width:49%;border-color:#699598}
#sd5 input[type=search]::placeholder{color:#9eb3b7}
#sd5 .perfHome .flex>button[data-dept]{color:#ffa951;padding:.28em .5em}
#sd5 .departments:not([hidden]){display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:.61em;flex:1;grid-template-rows:repeat(5,minmax(3.7em,1fr))}
#sd5 .departments button{border:1px solid #36494e;gap:.76em;background:linear-gradient(120deg,#223339,#1c292e);font-weight:700;padding:.7em .84em}
#sd5 button[data-dept] svg{color:var(--shade);width:1.84em;height:1.84em}
#sd5 .departments button:hover,#sd5 .departments button:focus-visible{border-color:var(--shade);background:#32464b}
#sd5 .departments small,#sd5 .catalogList small,#sd5 .compare small{display:block;color:#a9bec2;font:400 .84em/1.32 "Segoe UI",sans-serif;letter-spacing:0;text-transform:none;margin-top:.28em}
#sd5 .quick{flex-wrap:wrap;gap:.48em}
#sd5 .quick button,#sd5 .related button,#sd5 [data-pin],#sd5 [data-unpin]{padding:.55em .66em;font-size:.89em;color:#bbdad8;background:#23363c;gap:.4em}
#sd5 .findParts{flex:1;overflow:auto;min-height:8em}
#sd5 .findParts .quick{margin-bottom:.5em}
#sd5 .findParts .catalogList{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:.4em}
#sd5 .marketRail button{font-size:.95em;gap:.58em;padding:.43em .62em}
#sd5 .marketRail button[data-dept] svg{width:1.25em;height:1.25em}
#sd5 .marketRail em{font:500 .85em Consolas;color:#93adb1;margin-left:auto}
#sd5 .marketRail button:first-child{margin-bottom:.65em;border-bottom:1px solid #354346}
#sd5 .marketTop input{width:19em;font:inherit}
#sd5 .marketSplit{grid-template-columns:minmax(15em,38%) minmax(0,1fr);gap:1em}
#sd5 .catalogList{overflow:auto;min-height:0}
#sd5 .catalogList button{display:block;background:#1c2c31;width:100%;margin-bottom:.38em;padding:.85em .98em;line-height:1.3;border:1px solid transparent}
#sd5 .catalogList button:hover{background:#2a4149}
#sd5 .catalogList button.sel{background:#30474b;border-color:#557579}
#sd5 .catalogList em{float:right;color:#ffbd72;font:600 .9em/1.4 Consolas;margin-left:.5em}
#sd5 .partPane{min-height:0;display:flex;flex-direction:column;border:1px solid #394d51;background:linear-gradient(145deg,#23363b,#17252a);overflow:hidden;border-radius:.7em}
#sd5 .partScroll{padding:1.2em 1.45em;overflow:auto;flex:1}
#sd5 .partScroll .title{margin:.25em 0}
#sd5 .partSpec{color:#86deca;margin-bottom:1em}
#sd5 .partScroll .tag{margin:.4em 0}
#sd5 .partScroll p{color:#d9e7e6;line-height:1.52;margin:.88em 0}
#sd5 .partScroll canvas{height:min(24vh,15em);display:block}
#sd5 .partScroll .related{margin-top:.9em}
#sd5 .checkout112{padding:.9em 1.35em;background:#152126;border-top:1px solid #385057}
#sd5 .checkout112 b{font-size:1.28em}
#sd5 .checkout112 button:disabled{background:#32464b;color:#c3dad4;cursor:default}
#sd5 .compare{display:grid;grid-template-columns:1fr 1fr;gap:.78em;margin:.82em 0}
#sd5 .compare>div{background:#142429;border-top:2px solid #ffb563;padding:.85em;border-radius:.4em}
#sd5 .compare>div+div{border-color:#80d2bc}
#sd5 .partPane>p,#sd5 .partPane>button{margin:1.2em}
#sd5 .marketTop .title{font-size:1.48em}

#sd5 .rail details{border-top:1px solid #324248}
#sd5 .rail summary{cursor:pointer;color:#dae4e3;font-weight:650;padding:1em .4em}
#sd5 .rail summary::marker{color:#8da8aa}
#sd5 .rail details[open] summary,#sd5 .rail summary:hover{color:#ffbf75}
#sd5 .rail details[open]{padding-bottom:.5em}
#sd5 .rail details button{padding:.54em .65em}
#sd5 .split .detail[hidden],#sd5 .split .empty112[hidden]{display:none}
#sd5 .induction112 .items button{font-weight:650}
#sd5 .induction112 .items .tag{font-weight:500}
#sd5 .induction112 .detail{padding:1em 1.25em}
#sd5 .induction112 .detail>*+*{margin-top:.54em}
#sd5 .induction112 .checkout5{bottom:-1em}
#sd5 .induction112 canvas{height:19vh}
#sd5 .induction112 .datum7{padding:.36em 0}
#sd5 .empty112{align-self:center;text-align:center;color:#c4d4d5;padding:2em}
#sd5 .items .cost112{margin-left:.5em;float:right;color:#ffbf75;font-size:.88em}

#sd5 .launch805{display:flex;flex-direction:column;gap:1em;height:100%}
#sd5 .hero805{padding:1.4em 1.7em;background:linear-gradient(115deg,#20393e,#0a2027);border-radius:.72em;position:relative;isolation:isolate;overflow:hidden;flex:0 0 auto}
#sd5 .hero805>svg{position:absolute;right:0;bottom:0;width:50%;height:98%;z-index:-1}
#sd5 .hero805 .big{font:italic 900 2.25em/1.1 Arial;letter-spacing:-.045em;margin:.27em 0 .45em;max-width:53%;overflow:hidden;white-space:nowrap;text-overflow:ellipsis}
#sd5 .apps805,#sd5 .matches805:not([hidden]){display:grid;grid-template-columns:repeat(3,1fr);gap:.7em;flex:1}
#sd5 .matches805:not([hidden]){overflow:auto;grid-auto-rows:min-content;min-height:9em}
#sd5 .apps805[hidden]{display:none}
#sd5 .apps805 button{border:1px solid #35474b;background:linear-gradient(118deg,#26383c,#1c282d);font-size:1.12em;gap:1em;font-weight:650;padding:.91em;border-radius:.65em}
#sd5 .apps805 button svg{color:var(--tile);width:2.05em;height:2.05em;stroke-width:1.4}
#sd5 .apps805 button small{display:block;color:#aac0c5;font-size:.82em;margin-top:.22em;font-weight:400}
#sd5 .apps805 button:hover,#sd5 .apps805 button:focus-visible{border-color:var(--tile);background:#304448;color:#fff}
#sd5 #search805{width:19em;color:#e8f6f6;background:#0b161b;border:1px solid #496166;border-radius:.4em;padding:.56em 1em;font:inherit}
#sd5 button:focus-visible{outline:2px solid #ffc070;outline-offset:-2px}
#sd5 .rail button.sel{background:#324749;color:#ffbf75}

#sd5 .rail .tag{color:#89a4aa;font-size:.73em;letter-spacing:.15em;margin:1.65em 1em .65em}
#sd5 .rail .tag:first-child{margin-top:.6em}
#sd5 .rail button{font-weight:550;font-size:.96em}
#sd5 .hero{border-radius:.72em;background:linear-gradient(112deg,#49342d,#292c33 53%,#133c42);padding:1.55em;min-height:14em}
#sd5 .tiles button{border:1px solid #35484e;background:linear-gradient(125deg,#26373c,#1a282e);min-height:3.55em}
#sd5 .tiles button:hover{border-color:#e6a55a}
#sd5 .brand7{display:flex;align-items:center;justify-content:space-between;padding:1.15em 1.35em;border-radius:.6em;background:linear-gradient(115deg,var(--brand),#17282c);border-left:4px solid var(--ink);gap:1.4em}
#sd5 .brand7 strong{font:italic 900 1.65em/1 Arial;letter-spacing:-.04em}
#sd5 .brand7 .tag{color:var(--ink);font-size:.81em}
#sd5 .brand7 svg{width:5em;height:3em}
#sd5 .body .tag{letter-spacing:.1em}
#sd5 .detail{background:linear-gradient(145deg,#243439,#182529);border:1px solid #35474c}
#sd5 .paper7 .detail{background:#f1e9d5;color:#282e29;font-family:Georgia,serif}
#sd5 .paper7 .muted,#sd5 .paper7 .detail .tag{color:#54534a}
#sd5 .paper7 .checkout5{background:#f1e9d5}
#sd5 .paper7 .detail .title{border-bottom:1px solid #b7ae97;padding-bottom:.45em}
#sd5 .body input[type=search]{min-width:10em}
#sd5 .datum7{border-bottom:1px solid #7e938b44;padding:.48em 0;line-height:1.4}
`
const swatches=['#667684','#d44a18','#245fac','#146c4d','#858e94','#efe6ce','#22232a','#951c28','#f1b465','#55aca2']
function atlas7(app,i){
 const towns=[[215,205,'Alder'],[374,34,'Spearleaf'],[291,178,'Jerry’s'],[183,145,'Jefferson'],[93,96,'Belasco'],[51,46,'Rich’s'],[300,221,'Dragway'],[94,173,'Bore & Stroke']]
 if(app===40)towns[1][2]='Harbour'
 const k=app===39?i===1?0:i<=3?1:i<=5?6:7:1+((i-1)%5)
 return `<svg viewBox="0 0 460 250" style="max-height:28vh;background:#102630;border-radius:8px">
 <defs><pattern id="cross7" width="19" height="19" patternUnits="userSpaceOnUse"><path stroke="#54858d" opacity=".19" d="M19 0H0V19" fill="none"/></pattern></defs>
 <path d="M0 0H113L164 58 255 86 299 168 357 174 399 250H0Z" fill="#26434a"/>
 <path d="M0 0H460V250H0Z" fill="url(#cross7)"/>
 <path d="M334 4L403 8 419 38 387 71 344 63 322 38Z" fill="#334e51"/>
 <g stroke="#739394" fill="none" stroke-width="3" opacity=".63">
 <path d="M4 62L51 46 93 96 183 145 215 205 300 221 412 233M94 173L183 145 224 115 291 178 300 221M51 46L4 143 94 173 215 205M93 96L94 173M291 178L305 147 366 98 374 34"/>
 <path stroke-width="1" d="M8 77L130 160M5 91L110 164M72 67L42 141M88 86L58 156M102 101L73 162M18 133L154 194 181 228 213 211M374 34L333 24M374 34L390 68"/>
 </g>
 ${towns.map(([x,y,t],j)=>`<circle cx="${x}" cy="${y}" r="${k===j?8:4}" fill="${k===j?'#ffb65e':'#95c6c3'}" stroke="#112a2d" stroke-width="2"/><text x="${x}" y="${y-11}" text-anchor="middle" style="font: bold 13px Arial;fill:${k===j?'#ffd494':'#d1e4e3'};paint-order:stroke;stroke:#122629;stroke-width:3">${t}</text>`).join('')}
 <g fill="#81a0a7" font-family="Consolas" font-size="10"><text x="12" y="236">WEST COAST   /   SCHEMATIC</text><text x="436" y="34">N</text><path d="M439 9L433 24 439 20 445 24Z"/></g></svg>`
}
function livery(v={}){
 const body=swatches[v.paint]||swatches[0],accent=swatches[v.accent]||swatches[4]
 const surface=(i)=>!v.stripes&&(v.tint & (1<<i))?accent:body
 const side=(y,k)=>`<g transform="translate(0 ${y})">
 <path d="M36 49L40 30 108 20 145 1 197 1 232 19 282 26 286 50 263 54H49Z" fill="${body}"/>
 <path d="M113 21L148 4H194L220 20Z" fill="#1a292e" stroke="#c3d0cf" stroke-width="1"/>
 <path d="M169 4L172 22M158 4L152 22" stroke="${body}" stroke-width="3"/>
 <path d="M36 47L40 30 108 21 116 53H48Z" fill="${surface(2+k)}"/>
 <path d="M40 29L108 18 119 20 48 33Z" fill="${surface(0)}"/>
 <path d="M109 22L199 21 192 51 117 51Z" fill="${surface(4+k)}" stroke="#182931" stroke-width=".8"/>
 <path d="M227 17L281 23 282 30 233 21Z" fill="${surface(1)}"/>
 <path d="M39 34L279 29" stroke="#fff" opacity=".28"/>
 <path d="M108 46H192M35 47H53M278 43H287" stroke="#c1cdc9" stroke-width="2"/>
 ${v.stripes?'<path d="M38 38L284 34" stroke="'+accent+'" stroke-width="5"/>':''}
 <path d="M181 27H191" stroke="#e8edec" stroke-width="2"/>
 ${[78,235].map(x=>'<circle cx="'+x+'" cy="47" r="19" fill="#0d171a"/><circle cx="'+x+'" cy="47" r="11" fill="#83908d"/><circle cx="'+x+'" cy="47" r="7" fill="#23353c"/>').join('')}
 <text x="9" y="43" font-size="11" font-family="Consolas" fill="#b7cdcc">${k?'RH':'LH'}</text></g>`
 return `<svg viewBox="0 0 304 158" style="background:#1b3036;max-height:25vh;border-radius:7px">${side(8,0)}${side(84,1)}</svg><div style="display:flex;gap:4px">${swatches.slice(1).map((c,i)=>'<i style="flex:1;height:1.2em;background:'+c+';border-radius:3px;box-shadow:inset 0 0 0 '+(i+1===v.paint?2:0)+'px white"></i>').join('')}</div>`
}
const diagram=(app,i)=>{
 const id=app===27?i:({17:4,18:4,19:8,21:1,22:2,23:4,24:6,25:7,28:4})[app]
 if(!id)return ''
 const art=[
 '',
 'M30 12H133M72 12V26M46 26L102 34 46 42 102 50 46 58 100 66H72V88M28 90H130L164 59M124 20H154V85M168 22H182V85H168ZM175 52H223M207 36V68',
 'M35 20H78V89H35ZM96 14V96M102 14V96M125 24H139V86H125ZM144 46H190V64H144ZM210 21V89M201 25H219V86H201ZM47 20L61 34 47 49 61 63 47 77 61 89',
 'M40 24L67 14 114 63 161 14 188 24 150 79V97H76V79ZM56 23L104 77M174 23L126 77M82 15H146L130 30H98ZM108 82A8 8 0 1 0 124 82A8 8 0 1 0 108 82',
 'M15 77V51L71 44 98 23H149L184 43 217 48V77H193A18 18 0 0 0 157 77H73A18 18 0 0 0 37 77ZM79 45H157L147 71H81ZM117 26V45M81 50H93M16 35H68M184 32H216',
 'M45 38H182V78H45ZM72 18H156V36H72ZM33 80H196V92H33ZM54 57A20 20 0 1 0 94 57A20 20 0 1 0 54 57M106 57A20 20 0 1 0 146 57A20 20 0 1 0 106 57M161 48H209V69H161',
 'M38 17H90V42H38ZM55 42V51M34 56H107V68H74L68 90H48L54 68H34ZM112 58L185 29M112 63H185M112 68L185 96M191 20H216V99H191Z',
 'M46 32L111 11 179 32V80L111 101 46 80ZM46 32L111 53 179 32M111 53V101M75 22L142 43V65L154 61V39L88 19M58 52L88 61V74L58 65Z',
 'M40 20H190V90H40ZM48 28H182V82H48ZM59 56H90L102 39L116 71L129 50L140 56H172M70 91V99M156 91V99',
 'M35 87A80 80 0 0 1 195 87ZM115 77L158 36M52 64L66 69M82 29L89 42M115 21V37M178 64L165 69']
 return '<svg viewBox="0 0 320 112" style="background:#19363d;border-radius:7px;max-height:19vh"><path d="'+art[id]+'" fill="none" stroke="#a5e5da" stroke-linejoin="round" stroke-width="1.8"/><path d="M225 16V96M232 20H304M232 94H304" stroke="#668886"/><text x="243" y="51" fill="#ffbc73" font-size="23" font-family="Consolas">0'+id+'</text><text x="242" y="73" fill="#bfd7d8" font-size="11" font-family="Consolas">353 V8</text></svg>'
}
const arr=x=>Array.isArray(x)?x:[]
const fixed=(x,d=2)=>Number.isFinite(x)?x.toFixed(d):'—'
const cash=v=>v==null?'Sandbox':'$'+Number(v).toLocaleString('en-US')
paths.seat501='M6 4a2 2 0 0 1 4-1l1 8 8 1a2 2 0 0 1 0 4H9a2 2 0 0 1-2-2ZM4 8l1 9q0 2 3 2h11M9 19v2m7-2v2'
paths.lamp501='M13 6q-3 6 0 12c11 0 11-12 0-12ZM8 7 2 9m6 2-6 2m6 2-6 2'
const icon=i=>'<svg width="21" height="21" viewBox="0 0 24 24" stroke="currentColor" fill="none" stroke-width="1.65" stroke-linejoin="round" stroke-linecap="round"><path d="'+(paths[i]||paths[11])+'"/></svg>'
const css=`
#sd5 .labControls,#sd5 .labStats{display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1fr) minmax(0,.55fr);gap:.85em}
#sd5 .labControls label{display:flex;align-items:center;gap:.55em;font-weight:700;min-width:0}
#sd5 .labControls select{min-width:0;width:100%;text-overflow:ellipsis;font-size:.93em}
#sd5 .labStats>div{background:#1b2a30;padding:.64em 1em;border-top:2px solid currentColor;border-radius:.3em}
#sd5 .labStats strong{display:block;font-size:1.7em;line-height:1.1}
#sd5 .labStats small{color:#adc2c6;font:600 .86em Consolas}
#sd5 .plot130,#sd5 .labNotice{background:#0d181d;border:1px solid #2a4148;padding:.7em 1em;border-radius:.6em}
#sd5 .body:has(.plot130){gap:.72em}#sd5 .plot130 svg{fill:#a1bcc1;font:13px Consolas;cursor:crosshair;display:block}
#sd5 #read130{display:flex;justify-content:center;gap:2em;font:600 1.04em Consolas}
#sd5 #rpm130{width:100%;accent-color:#ffad57;margin:.6em 0 0;padding:0;height:.8em}
#sd5 .recap130{display:grid;grid-template-columns:minmax(12em,1fr) 1fr;gap:1.1em;align-items:start;margin:.8em auto}
#sd5 .time130{background:#f1ecd7;color:#282d28;padding:1em 1.2em;border-top:3px dashed #8d8d82;border-bottom:3px dashed #8d8d82;font:1em/1.45 Consolas,monospace}
#sd5 .time130 small{display:block;color:#993e26;border-bottom:1px dashed #808073;margin:.3em 0}
#sd5 .time130>div{display:flex;justify-content:space-between}
#sd5 .recap130 details,#sd5 .season130{background:#26383d;padding:.7em;cursor:pointer;margin-bottom:.7em}

#sd5{display:grid;place-items:center;position:absolute;inset:0;background:#03090cc9;pointer-events:auto;font:clamp(11px,min(1.14vw,1.91vh),23px)/1.38 "Segoe UI",sans-serif;color:#e1ebea}
#sd5:empty{display:none}
#sd5 .shell{width:min(95vw,162vh);height:91vh;background:#111b20;box-shadow:0 2em 6em #000b,0 0 0 .6em #31393b,0 0 0 .69em #697172;border-radius:.55em;display:grid;grid-template:4em 1fr 2.55em/14em 1fr;overflow:hidden}
#sd5 .bar,#sd5 .foot{display:flex;align-items:center;gap:1.2em;grid-column:1/3;background:#1b272c;padding:0 1.4em}
#sd5 .redlineWord{font:italic 950 1.55em Arial;letter-spacing:-.06em;color:#ffaf57}
#sd5 .grow{flex:1}
#sd5 .foot,#sd5 .tag{font:600 .84em/1.45 Consolas,monospace;text-transform:uppercase;letter-spacing:.08em;color:#a1b6bb}
#sd5 .rail{padding:.7em;overflow:auto;background:#162126}
#sd5 button{background:transparent;border:0;text-align:left;cursor:pointer;font:inherit;display:flex;align-items:center;gap:.8em;border-radius:.42em;padding:.6em .8em;line-height:1.18;color:inherit}
#sd5 button svg{width:1.48em;height:1.48em;flex:none}#sd5 .detail svg{width:100%;height:auto}#sd5 .rail button{width:100%;font-weight:600;color:#b2c4c9}
#sd5 button:hover,#sd5 button.sel{background:#30454b;color:white}
#sd5 button.sel{box-shadow:inset .2em 0 #ffaf57}
#sd5 .act{background:#ffad57;color:#181e20;font-weight:750;padding:.85em 1.2em;justify-content:center}
#sd5 .body{min-width:0;min-height:0;display:flex;flex-direction:column;gap:1em;padding:1.55em;overflow:auto}
#sd5 .hero{position:relative;background:linear-gradient(110deg,#315459,#152a30);overflow:hidden;min-height:14.5em;border-radius:.7em;padding:1.6em;isolation:isolate}
#sd5 .hero svg{position:absolute;right:-3%;bottom:0;height:100%;width:68%;z-index:-1}
#sd5 .big{font:italic 900 2.65em/1 Arial;letter-spacing:-.045em;margin:.32em 0}
#sd5 .title{font-size:1.6em;font-weight:700;line-height:1.17}
#sd5 .tiles{display:grid;grid-template-columns:repeat(4,1fr);gap:.72em}
#sd5 .tiles button{display:flex;padding:.82em .75em;background:#202f35;font-size:1.07em;font-weight:650;border:1px solid #344449}
#sd5 .tiles button:hover{background:#30484e}
#sd5 .tiles svg{display:block;color:#78d9c8;margin-bottom:0}
#sd5 .split{display:grid;grid-template-columns:minmax(16em,36%) 1fr;gap:1.25em;min-height:0;flex:1}
#sd5 .items,#sd5 .detail{overflow:auto;min-height:0}
#sd5 .items button{width:100%;display:block;margin-bottom:.36em;padding:.8em 1em;background-color:#1a292f}
#sd5 .items .sel,#sd5 .items button:hover{background-color:#33474d}
#sd5 .items .tag{margin-top:.4em;letter-spacing:.03em}
#sd5 .detail{background:#1a282e;border-radius:.6em;padding:1.35em}
#sd5 .detail>*+*{margin-top:.87em}#sd5 .checkout5{position:sticky;bottom:-1.36em;padding:.85em 0;background:#1a282e;border-top:1px solid #39505a}
#sd5 canvas{width:100%;height:min(24vh,15em);object-fit:contain;background:radial-gradient(ellipse,#42545a,#152227);border-radius:.5em;cursor:grab}
#sd5 .flex{display:flex;gap:.75em;align-items:center;flex-wrap:wrap}
#sd5 .muted{color:#b2c5c9}
#sd5 input,#sd5 select{font:inherit;color:#eef4ed;background:#0e181c;border:1px solid #455960;border-radius:.4em;padding:.48em .7em;max-width:100%}
#sd5 input[type=number]{width:6em}
#sd5 .datum{flex:1;padding:.8em;background:#111e23;border-radius:.5em;font-size:1.14em}
#sd5 .hot{color:#ffb565}#sd5 .cool{color:#81dfcb}
#sd5 ::-webkit-scrollbar{width:.42em}#sd5 ::-webkit-scrollbar-thumb{background:#50666a;border-radius:1em}
`
const car=`<svg viewBox="0 0 600 220" fill="none" stroke="#99ded5" stroke-width="2">
<defs><pattern id="grid5" width="24" height="24" patternUnits="userSpaceOnUse"><path d="M24 0H0V24" stroke-opacity=".15"/></pattern></defs>
<path fill="url(#grid5)" d="M0 0H600V220H0Z"/>
<g transform="translate(0 4) skewX(-6)"><circle cx="411" cy="95" r="82" fill="#ffae55" stroke="none"/>
<path d="M53 116L66 101 173 90 248 60Q260 53 320 55L391 92 539 103 555 116 553 150 488 159H99L57 142Z" fill="#1b343d"/>
<path d="M72 118L190 104 266 61 318 61 374 95 192 104M265 62L257 101M325 64L331 99M194 107L198 154H348L357 99M63 127L374 111 548 119M207 115H227M507 116L554 120 552 132H510Z"/>
<g fill="#0e1b20"><circle cx="141" cy="148" r="41"/><circle cx="456" cy="148" r="41"/></g>
<g stroke-width="5"><circle cx="141" cy="148" r="25"/><circle cx="456" cy="148" r="25"/></g>
<path d="M56 190H571M141 140V156M133 148H149M456 140V156M448 148H464"/>
</g></svg>`
const metrics={mph:'Speed · mph',rpm:'Engine · RPM',slip:'Wheel slip · mph',psi:'Oil pressure · psi',oilTemp:'Oil · °F',coolantTemp:'Coolant · °F',brake:'Peak brake · °C',fade:'Brake fade · %',throttle:'Throttle',gear:'Gear',fuelPsi:'Fuel pressure · psi',boost:'Boost · psi',lambda:'Mixture · λ',iat:'Intake · °F',duty:'Injector duty · %',target:'Target · λ',differential:'Rail minus boost · psi',knock:'Knock index · %',shot:'Nitrous added · hp'}
function graph(a,b,key,byFeet){
 const sets=[arr(a.samples),arr(b?.samples)]
 if(!sets[0].length)return '<div class="muted">Only the six latest runs retain traces. Splits are kept for older runs.</div>'
 const axes=byFeet&&a.kind==='drag'&&sets[0].every(s=>Number.isFinite(s.distance))
 const along=s=>axes?s.distance/.3048:s.t
 const valid=s=>Number.isFinite(s[key])&&Number.isFinite(along(s))&&along(s)>=0
 const data=sets.flat().filter(valid)
 if(!data.length)return '<div class="muted">No readings recorded for this channel.</div>'
 const xmax=Math.max(1,...data.map(along)),mix=['lambda','target'].includes(key)
 const values=data.map(s=>s[key]),lo=Math.min(...values),hi=Math.max(...values)
 const zoom=mix||['rpm','coolantTemp','oilTemp','iat','differential','fuelPsi'].includes(key)
 const unit=mix ? .02:key==='rpm'?500:2
 const min=zoom?Math.floor(lo/unit)*unit-unit:Math.min(0,lo)
 const max=zoom?Math.ceil(hi/unit)*unit+unit:Math.max(1,hi)
 // One hover cell per original sample. A lost reading breaks the line.
 const probes=sets.map((list,i)=>list.filter(valid).map(s=>{
  const dx=52+along(s)*510/xmax,dy=175-(s[key]-min)*150/(max-min)
  const label=(i?'Comparison':'Selected')+' · '+fixed(s.t,2)+' s'+(Number.isFinite(s.distance)?' · '+fixed(s.distance/.3048,0)+' ft':'')+' · '+metrics[key]+' '+fixed(s[key],mix?3:1)
  return '<circle class="probe2000" cx="'+dx+'" cy="'+dy+'" r="4" fill="'+(i?'#81dfcb':'#ffb565')+'"><title>'+label+'</title></circle>'
 }).join('')).join('')
 const marks=sets[0].map((s,i)=>{
  const g=sets[0][i-1]?.gear
  if(!g||g<1||s.gear!==g+1||!valid(s))return ''
  const x=52+along(s)*510/xmax
  return '<path d="M'+x+' 25V175" stroke="#8ca3a9" stroke-dasharray="3 5"/><text x="'+x+'" y="18" text-anchor="middle">'+g+'→'+s.gear+'</text>'
 }).join('')
 const traces=sets.map((list,i)=>{
  let pts='',out=''
  function segment(){
   if(pts)out+='<polyline fill="none" stroke="'+['#ffb565','#81dfcb'][i]+'" stroke-width="2.5" points="'+pts+'"/>'
   pts=''
  }
  for(const s of list){
   if(!valid(s)){segment();continue}
   pts+=[52+along(s)*510/xmax,175-(s[key]-min)*150/(max-min)].join(',')+' '
  }
  segment()
  return out
 }).join('')
 return '<svg viewBox="0 0 600 204" width="100%" style="background:#101c21;font:13px Consolas;fill:#acc0c4">'+[0,.25,.5,.75,1].map(f=>'<path d="M52 '+(175-150*f)+'H562" stroke="#31454b"/><text x="5" y="'+(179-150*f)+'">'+fixed(min+f*(max-min),max-min<3?2:0)+'</text><text text-anchor="middle" x="'+(52+510*f)+'" y="196">'+fixed(f*xmax,axes?0:1)+(axes?' ft':'s')+'</text>').join('')+marks+traces+probes+'</svg>'
}
const datum=(label,x)=>'<div class="datum"><div class="tag">'+label+'</div>'+x+'</div>'
export function computer500(root,safe){
 const node=document.createElement('div')
 node.id='sd5';root.appendChild(node)
 // The desk is built outside BeamNG's input directives. DOM key suppression
 // alone leaves the walking and vehicle action maps active underneath CEF.
 let typing512=false
 const textField512=el=>el?.matches?.('input,textarea')&&['text','search','number','password','textarea'].includes(el.type)
 function typingDesk512(on){
  if(typing512===on)return
  typing512=on
  window.bngApi.engineLua('setCEFTyping('+on+')')
 }
 node.addEventListener('focusin',e=>{if(textField512(e.target))typingDesk512(true)})
 node.addEventListener('focusout',e=>{if(textField512(e.target))typingDesk512(false)})
 const release512=()=>typingDesk512(false)
 const resume512=()=>{
  const field=node.getRootNode().activeElement
  if(node.contains(field)&&textField512(field))typingDesk512(true)
 }
 window.addEventListener('blur',release512)
 window.addEventListener('focus',resume512)
 let group500='',app=-1,query='',metric='mph',other=0,gear=1,speed=110,diam=0,render
 const send=(a,n=0)=>window.bngApi.engineLua("if shadetree_workshop then shadetree_workshop.computer('"+a+"',"+Number(n)+") end")
 const jump=i=>'<button data-app="'+i+'" class="'+(app===i?'sel':'')+'">'+icon(i)+titles[i]+'</button>'
 let stock=[],section='',term='',chosen=0,pin=0,desk=null
 const mapOff118=document.createElement('style')
 let view210='home',mail210=0,goal210=0,pending210=''
 const truckApps=new Set([17,26,27,31,32,33,34,39,40,41,42,64])
 const button210=(k,title,idx,desc='',active=false)=>'<button class="'+(active?'sel':'')+'" '+k+'>'+icon(idx)+'<span>'+safe(title)+(desc?'<small>'+safe(desc)+'</small>':'')+'</span></button>'
 const pick210=(k,title,idx,desc='')=>button210('data-view210="'+k+'"',title,idx,desc,app===0&&view210===k)
 const open210=(i,title=titles[i],desc='')=>button210('data-app="'+i+'"',title,i,desc,app===i)
 const roadmap210=[
  ['More horsepower','Start with the intake and carb. Look at the whole rpm range before choosing a cam.',['intake','carb','cams','exhaust'],62],
  ['Quicker acceleration','A shorter rear gear adds wheel torque. Check finish-line rpm before you order.',['gears','trans','launch'],9],
  ['More traction','Check the rear tires before adding power. Compare the first 60 feet after each change.',['tires','chassis','launch'],51],
  ['Reliability','Watch temperature and fuel delivery. Match the pump to your carb or EFI.',['cooling','fuel','electric'],46],
  ['Fix a problem','Start with the symptom. Use the manual and inspect the part before buying a replacement.',['electric','fuel','cooling'],64],
  ['Build an engine','Start with the rotating assembly. Match the heads, cam and intake to the rpm range you want.',['bottom','heads','cams','intake'],64]]
 let navState={},directoryQuery='',restoring=null
 const trail=[]
 function remember350(){
  const input=node.querySelector('#search210,#search805,#parts350')
  trail.push({app,view210,goal210,section,chosen,term,pin,query,aisle501,group500,indexQuery501,row501:desk?.i,text:input?.value||'',y:node.querySelector('.body')?.scrollTop||0})
  if(trail.length>12)trail.shift()
 }
 const nav350=(k,title,idx,ids=[])=>button210('data-view210="'+k+'"',title,idx,'',app===0?view210===k||k==='local'&&view210==='orders'||k==='racing'&&view210==='friday'||k==='parts'&&view210==='catalog':ids.includes(app))
 function rail210(p){
  const g=p.learn210||navState,truck=p.truck700
  return '<div class="nav210">'+nav350('home','My project',0)+
   (truck?open210(17):nav350('parts','Parts store',11,[1,21,22,23,24,28,10,60,63,52,12,30,50])+open210(170)+nav350('equipment','Shop equipment',53,[53,7])+nav350('local','Work',4,[4,19])+nav350('trips','Trips',39,[39,41,43,5])+nav350('racing','Racing',3,[3,8,9,51]))+
   nav350('mail','Inbox'+(g.unread?' · '+g.unread:''),6,[6,33])+
   nav350('all','Find anything',28)+
   '<div class="tail210">'+open210(64)+nav350('help','Help & controls',27,[27])+'</div></div>'
 }
 function tabs350(p){
  if(!app)return ''
  const allowed=i=>!p.truck700||truckApps.has(i)
  const ids=families350.find(a=>a.includes(app))
  const tabs=ids?ids.filter(i=>allowed(i)&&(i!==25||app===25||p.body119)).map(jump).join(''):
   app===6||app===33?mailTabs(p):app===53||app===7?equipTabs119():app===27?pick210('help','Workshop help',27)+jump(27):''
  return tabs?'<div class="tabs350">'+tabs+'</div>':''
 }
 const equipTabs119=()=>pick210('equipment','Equipment',1)+jump(53)+jump(7)
 function mailTabs(p){
  return pick210('mail','Workshop notes',6)+(p.truck700?'':jump(6))+jump(33)
 }
 function toolShelf(h){
  const tools=arr(h.tools350)
  const basket=tools.filter(t=>!t.owned)
  const inventory=tools.filter(t=>t.owned)
  const item=t=>'<div class="tool350"><div><b>'+safe(t.name)+'</b><small>'+safe(t.tip||'')+'</small></div>'+
    (t.due&&!t.owned?'<small>On its way</small>':t.owned?(t.spare?'<small>Two here</small>':t.dueSpare?'<small>Spare on its way</small>':t.again?'<button data-equip290="'+(100+Number(t.id))+'">Buy a spare · '+cash(t.again)+'</button>':'<small>'+(t.starter?'Included':'Owned')+'</small>'):'<button data-equip290="'+Number(t.id)+'">Buy · '+cash(t.price)+'</button>')+'</div>'
  return '<section><h3>Diagnostics</h3>'+
   (tools.length?'<p>Pick up instruments at the diagnostic tray. Keep them beside the car while you work.</p>'+
   '<details class="owned350"><summary>In your shop · '+inventory.length+' sets</summary>'+inventory.map(item).join('')+
   '</details>'+
   (h.moved350?'<button data-equip290="99">Return bottles and tools to the bench</button>':'')+basket.map(item).join(''):'')+'</section>'
 }
 const title210=(small,name)=>'<div class="tag">'+safe(small)+'</div><div class="heading210">'+safe(name)+'</div>'
 const box210=body=>'<div class="page210">'+body+'</div>'
 function fuelPage210(p){
  const f=p.fuel210||{}
  const fuelRows=arr(f.rows)
  const buttons=rows=>rows.map(r=>'<button data-fuel210="'+Number(r.id)+'"><span><b>'+safe(r.name)+'</b> · '+safe(r.value)+'<small>'+safe(r.tip)+'</small></span><strong>'+safe(r.action)+' ↗</strong></button>').join('')
  return box210(title210('Fuel & supply',f.grade||'Fuel')+'<div class="flex"><b>'+amount210(f.gallons)+' / '+amount210(f.capacity)+' US gal</b><div class="tank210 grow"><i style="width:'+Math.min(100,100*Number(f.gallons||0)/Math.max(1,Number(f.capacity||1)))+'%"></i></div></div>'+
   '<div class="cols210"><div><h3>Find a pump</h3><p>Park, switch off and step out. Face the pump and scroll after opening it. Buy up to 5 gal at a time.</p>'+buttons(fuelRows.slice(0,3))+'</div>'+
   '<div><h3>Take a jug</h3><p>'+(f.jug?safe(f.jug)+' · '+amount210(f.left)+' gal left. '+(f.held?'Use the rear plate to pour.':'Collect it behind the Barstow.'):'Pick up your jug behind the Barstow. Use it at the rear plate to pour.')+'</p>'+buttons(fuelRows.slice(3))+'</div></div>'+
   '<p>Changing grades discards the fuel left in your tank. You’ll get a chance to confirm before it drains.</p>')
 }
 function amount210(value){return value!=null&&Number.isFinite(Number(value))?Number(value).toFixed(1):'—'}
 // What the last pass says to try next. Racing page only.
 function lastPass220(t){
   const metric=(title,value,delta,precision,unit)=>{
    const valid=Number.isFinite(value)&&value>0
    return '<section><small>'+title+'</small><h3>'+(valid?value.toFixed(precision)+unit:'—')+'</h3>'+
     (valid&&Number.isFinite(delta)?'<b>'+(delta>0?'+':'')+delta.toFixed(precision)+unit+'</b>':'')+'</section>'
   }
   return t?'<section class="last220"><div class="label511">'+(t.et!=null?'Last clean pass, and the change from the one before':'First clean pass')+'</div><div class="timing220">'+
    metric('60 FT',t.sixty,t.launch,3,' s')+metric('QUARTER',t.elapsed,t.et,3,' s')+metric('TRAP',t.mph,t.speed,1,' mph')+'</div><h3>'+safe(t.title)+'</h3><p>'+safe(t.why)+'</p><p><b>Free test</b> &nbsp; '+safe(t.free)+'</p><p>'+safe(t.follow)+'</p>'+(t.app&&t.app!==3&&t.app!==8?'<div class="quick210">'+open210(t.app)+'</div>':'')+'</section>':''
 }
 // Work orders, GPS and race events have separate sidebar destinations.
 function activity511(p,h,friday,last){
  const work=p.work511||{},speed=h&&h.speed,job=speed&&speed.job,rival=speed&&speed.rival
  const visit=h&&h.visit
  const engine=work.engine||(visit&&visit.stage!=='offer'?{name:visit.name,ready:visit.stage==='ready'}:null)
  const offers=arr(work.offers)
  const blocked=work.stand?' disabled':''
  const paths={
   engine:'M2 9H5L8 6H16V9H19V15H16V18H9L6 15H5V9M2 7V14M10 3H15M12 3V6M22 8V16M19 12H22',
   map:'M12 22C10 19 4 13 4 9A8 8 0 0 1 20 9C20 13 14 19 12 22ZM15 9A3 3 0 1 1 9 9A3 3 0 1 1 15 9',
   car:'M3 16V11L5 9L7 5H17L19 9L21 11V16H3ZM5 9H19M6 13H8M16 13H18M5 16V19M19 16V19',
   gauge:'M3 18A10 10 0 1 1 21 18H3ZM5 11L7 12M12 6V8M19 11L17 12M12 15L16 9M11 15A1 1 0 1 0 13 15A1 1 0 1 0 11 15',
   swap:'M3 7H20L16 3M21 17H4L8 21',
   box:'M3 7L12 2L21 7V17L12 22L3 17ZM3 7L12 12L21 7M12 12V22M7.5 4.5L16.5 9.5',
   wheel:'M21 12A9 9 0 1 1 3 12A9 9 0 1 1 21 12M17 12A5 5 0 1 1 7 12A5 5 0 1 1 17 12M12 10V14M10 12H14',
   tool:'M21 5L17 9L14 6L18 2A6 6 0 0 0 10 10L3 17A2.8 2.8 0 0 0 7 21L14 14A6 6 0 0 0 21 5Z',
   flag:'M4 22V3M4 4Q8 1 12 4T20 4V14Q16 17 12 14T4 14M12 4V14M4 9Q8 6 12 9T20 9',
   star:'M12 2L15 9L22 10L17 15L18 22L12 18L6 22L7 15L2 10L9 9Z',
   go:'M9 5L16 12L9 19', gps:'M3 11L21 3L13 21L11 13Z'
  }
  const glyph=k=>'<svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round"><path d="'+paths[k]+'"/></svg>'
  const delivery=view210==='local'&&engine?.ready&&engine.serial&&(!work.stand||engine.serial===work.standSerial)
  function handback512(){
   const back=work.standSerial?'<button data-return512="'+work.standSerial+'">Switch to my car</button>':''
   if(delivery){
    const price=engine.due!=null?' · '+cash(engine.due):''
    const detail=engine.optional||(engine.due?'Repair complete. Deliver to collect payment and free the bay.':'Repair complete. Deliver to free the bay.')
    return '<div class="handoff512"><div class="rival511"><b>'+safe(engine.name)+' · Engine #'+engine.serial+'</b><span>'+safe(detail)+'</span></div>'+
     back+'<button class="pay512" data-deliver512="'+engine.serial+'">Deliver'+safe(price)+'</button></div>'
   }
   if(!work.stand)return ''
   return '<div class="handoff512"><div class="rival511"><b>On the engine stand</b><span>Switching back saves the engine on the rack. You can resume it later.</span></div>'+back+'</div>'
  }
  const page=(title,body)=>'<div class="work511"><div class="heading210">'+title+'</div>'+
   handback512()+body+'</div>'
  const entry=(attr,k,title,desc,arrow='go')=>'<button '+attr+' class="entry511">'+glyph(k)+
   '<span class="copy511">'+safe(title)+'<span>'+safe(desc)+'</span></span>'+glyph(arrow)+'</button>'
  if(view210==='trips'){
   const route=(n,k,title,detail)=>entry('data-route290="'+n+'"'+blocked,k,title,detail,'gps')
   return page('Trips','<section><div class="label511">Set GPS<button data-app="39">'+icon(39)+'County map</button></div>'+
    '<div class="split511">'+route(9,'box','Alder Auto Parts','Pick up orders or buy parts')+
    route(1,'wheel','Salvage yard','Pull parts or inspect a used V8')+route(2,'tool','Machine shop','Collect finished work')+
    route(3,'flag','Alder Dragway','Free passes and races')+'</div></section>'+
    '<section><div class="label511">Vehicles & trading</div><div class="split511">'+
    entry('data-app="41"','car','Truck & trailer','Manage your tow rig')+
    entry('data-app="5"'+blocked,'swap','Swap meet','Shop for used engines')+
    entry('data-app="17"','car','MotorMart','Compare prices and buy a project')+
    entry('data-app="40"','map','Visit sellers','Check cars in person or tow one home')+'</div></section>')
  }
  if(view210==='racing'){
   const goal=h&&h.rival098
   const next=goal?'<section><div class="label511">Next to beat</div><div class="race511">'+glyph('flag')+'<div class="rival511">'+
    (goal.done?'<b>Nobody left</b><span>You have beaten every local at Alder. Go faster than yourself.</span>':
     '<b>'+safe(goal.name)+' · '+safe(goal.car)+' · '+Number(goal.target).toFixed(1)+' s</b><span>'+
     (goal.rule?'Class rule: '+safe(goal.rule):'“'+safe(goal.line)+'”')+'</span><span>'+
     (goal.fee?'$'+Number(goal.fee)+' to enter':'Free to enter')+(goal.purse?' · $'+Number(goal.purse)+' to win':'')+
     (goal.prize?' · First win takes the '+safe(goal.prize):'')+(goal.w||goal.l?' · You '+Number(goal.w)+' – '+Number(goal.l):'')+'</span>'+
     (goal.short?'<span>You need more cash for the entry.</span>':''))+'</div></div>'+
    (goal.done?'':'<p>Stop short of the beams at Alder and pick '+safe(goal.name)+' on the card.'+(goal.fee?' A loss costs the entry.':'')+'</p>')+'</section>':''
   return page('Racing',next+'<section><div class="label511">Alder Dragway</div><div class="split511">'+
    entry('data-app="3"','flag','Races','Choose an event')+
    entry('data-app="8"','gauge','Run book','View timeslips and results')+
    (friday?entry('data-view210="friday"','star','Friday Night','View goals and rewards'):'')+
    entry('data-route290="3"'+blocked,'car','Set GPS','Alder Dragway','gps')+
    '</div><p>For a free pass or a race against Wes, stop 5–30 m before the staging beams in either lane.</p></section>'+lastPass220(last)+
    (rival?'<section><div class="label511">Weekly rival</div><div class="race511">'+glyph('flag')+
     '<div class="rival511"><b>'+safe(rival.name)+' · '+safe(rival.build)+'</b><span>Your record · '+rival.w+' W / '+rival.l+' L</span></div>'+
     '<button data-order340="3" class="challenge511"'+blocked+'>Challenge '+safe(rival.name)+' · $50</button></div>'+
     '<p>At the strip, press Ctrl Shift J twice to confirm the entry fee.</p></section>':''))
  }
  function category(attr,k,title,desc,ticket){
   const status=ticket?(ticket.ready?'Ready':'In progress'):''
   const sub=ticket?ticket.name+(ticket.count>1?' + '+(ticket.count-1)+' more':''):desc
   return {rank:ticket?(ticket.ready?2:1):0,html:'<button '+attr+' class="entry511'+(ticket?' current511':'')+'">'+
    '<span class="copy511"><b>'+glyph(k)+safe(title)+'</b><span>'+safe(sub)+'</span>'+
    (status?'<strong class="status511">'+status+'</strong>':'')+(ticket&&ticket.say?'<span class="say511">“'+safe(ticket.say)+'”</span>':'')+(ticket&&ticket.where&&!ticket.ready?'<span>'+safe(ticket.where)+'</span>':'')+'</span>'+glyph('go')+'</button>'}
  }
  const jobs=[category('data-app="4"'+blocked,'engine','Engine jobs','Work on the stand',engine),
   category('data-app="19"'+blocked,'car','Service bay','Repair cars in Bay 2',work.service)]
  if(speed)jobs.push(category('data-view210="orders"','gauge','Performance jobs','Build a car for a buyer',job&&{name:job.title,ready:job.sell}))
  const listing=(o,i)=>'<button class="offer511" data-offer511="'+(i+1)+'"'+blocked+'><span class="customer511">'+
    safe(o.name)+'<span>'+(o.app===19?'Service bay':'Engine job')+'</span></span><span class="brief511">'+safe(o.detail)+'</span>'+
    '<b>'+safe(o.range||cash(o.pay))+'</b>'+glyph('go')+'</button>'
  const empty=visit&&visit.stage==='offer'?entry('data-app="4"'+blocked,'engine',visit.name+' · '+cash(visit.quote),visit.complaint):
   '<p>No new repairs waiting. Check back later for more customers.</p>'
  return page('Work','<div class="jobs511">'+jobs.sort((a,b)=>b.rank-a.rank).map(x=>x.html).join('')+'</div>'+
   '<section><div class="label511">Available jobs</div>'+ (offers.length?offers.map(listing).join(''):empty)+'</section>')
 }
function hub210(p){
  const g=p.learn210,f=p.fuel210||{},r=p.plan210||{},msgs=arr(g.messages)
  const j=g.friday,t=g.review,h=g.garage290,v=h&&h.visit
  const visit=()=>v?'<article><small>Engine drop-off · '+safe(v.name)+' · '+cash(v.quote)+'</small><h3>'+safe(v.complaint)+'</h3><p>'+safe(v.detail)+'</p><div class="quick210">'+open210(4,v.stage==='offer'?'Review job':v.stage==='ready'?'Review hand-back':'Open work order')+'</div></article>':''
  const speed=h&&h.speed,job=speed&&speed.job
  if(speed&&!p.truck700&&view210==='orders'){
   const act=(n,label,idx)=>button210('data-order340="'+n+'"',label,idx)
   const card=o=>'<article><small>'+cash(o.pay)+' · whole car</small><h3>'+safe(o.title)+'</h3><p>'+safe(o.detail)+'</p>'+
    (speed.why?'':'<div class="quick210">'+act(o.n,'Choose '+o.title.split(' / ')[0],o.n===1?62:3)+'</div>')+'</article>'
   const active=job?'<article><small>'+safe(job.car)+' · '+cash(job.pay)+'</small><h3>'+safe(job.title)+'</h3><p>'+safe(job.detail)+'</p><p><b>'+safe(job.note)+'</b></p><div class="quick210">'+
    (job.sell?act(9,'Sell this car',18):job.n===1?pick210('equipment','Roller dyno',1):open210(3))+open210(18,'My cars')+act(8,'Cancel sale',19)+'</div></article>':''
   return box210(title210('Work','Performance jobs')+active+
    (job?'':'<p>Each buyer pays for the finished car. Choose a buyer before your qualifying run.</p><p><b>'+safe(speed.why||('Selling · '+speed.project))+'</b></p><div class="tiles210">'+arr(speed.offers).map(card).join('')+'</div>')+
    '<p>'+speed.done+' sold · '+cash(speed.earned)+' gross'+(speed.last?' · '+safe(speed.last):'')+'</p><div class="quick210">'+(job?'':open210(17,'MotorMart')+open210(18,'My cars'))+pick210('local','Work',4)+'</div>')
  }
  if(!p.truck700&&['local','trips','racing'].includes(view210))return activity511(p,h,j,t)
  if(!p.truck700&&view210==='equipment'){
   if(!h)return box210(title210('This garage','Shop equipment')+open210(53))
   const buy=(id,title,cost)=>button210('data-equip290="'+id+'"',title+' · '+cash(cost),1)
   const installment=(id,t)=>t?'<p>'+cash(t.down)+' down, then up to '+cash(t.weekly)+' each Monday for eight weeks. Includes a '+cash(t.fee)+' fee. Any shortfall comes out of later income over $50.</p>'+buy(id,'Finance',t.down):''
   const agreement=h.equipment093
   return box210(title210('This garage','Shop equipment')+'<div class="tabs350">'+equipTabs119()+'</div>'+
    (agreement?'<section class="tool350"><div><b>'+safe(agreement.name)+' financing / '+cash(agreement.left)+' left</b><small>'+cash(agreement.weekly)+' due each Monday. '+(agreement.due?'Outstanding payment '+cash(agreement.due)+'. ':'')+'Payments resume automatically above $50.</small></div>'+buy(95,'Pay off',agreement.left)+'</section>':'')+
    '<section class="tool350"><div><b>Engine run stand</b><small>Upgrades the blue stand. Connect its battery, fuel cell and radiator below the engine. Start and rev at the red panel.</small></div>'+
    (h.stand062?'<b>Installed</b>':buy(14,'Install',h.price062))+'</section>'+
    '<section class="tool350"><div><b>Tripod work light</b><small>Included with the shop. Press E on the mast to carry it. Scroll to turn and press E to set down.</small></div>'+
    button210('data-equip290="15"',h.light070?'Put away':'Set out',1)+'</section>'+
    toolShelf(h)+'<h3>Lift & dyno</h3><div class="cols210">'+
    '<div><h3>Two-post lift</h3><p>Work standing up under the car. Raise and lower it at either blue post. Priority brake and shock jobs earn $35 per corner, up to $70.</p>'+
    (h.lift?'<b>Installed</b>':h.liftPrice?buy(3,'Install lift',h.liftPrice)+installment(93,h.lift093):open210(1,'Driveline'))+'</div>'+
    '<div><h3>Roller dyno</h3><p>'+(h.owned?'Unlimited pulls.':h.credit?'One pull paid for. The ticket counts toward ownership.':'Only a saved pull uses your ticket. Short runs are free to retry.')+
    (h.owned?'':' The first four paid pulls count in full toward ownership, then $20 each. Credit earned '+cash(h.rentCredit||0)+' of $900.')+' Center the rear wheels over the drums, stop and press Alt K.</p>'+
    (h.owned?'<b>Installed</b>':(h.credit?'':buy(1,'One pull',h.fee))+buy(2,'Install dyno',h.price)+installment(94,h.dyno093))+'</div></div>'+
    '<div class="quick210">'+pick210('local','Find paying work',4)+open210(62,'Compare runs')+'</div>')
  }
  if(view210==='friday'&&j){
   return box210(title210('Project log','First Friday Night')+(j?
    '<div class="progress220">'+arr(j.goals).map(a=>'<section class="'+(a.done?'complete':'')+'"><b>'+(a.done?'✓':'○')+'</b><div><strong>'+safe(a.label)+'</strong><br>'+safe(a.detail)+'</div><b>'+(a.cash?(a.done?'Earned ':'')+cash(a.cash):'')+'</b></section>').join('')+'</div>'+
    (j.first?'<p>First slip &nbsp; '+j.first.toFixed(3)+' s &nbsp; / &nbsp; Best &nbsp; '+j.best.toFixed(3)+' s</p>':''):'')+
    '<div class="quick210">'+pick210('racing','Racing',3)+pick210('home','My project',0)+'</div>')
  }
  if(view210==='all')return box210(title210('Search & browse','Find anything')+
   '<input type="search" id="search210" placeholder="Search tasks, tools and parts…" aria-label="Find anything">'+
   '<div class="quick210 results350"></div><div class="findParts" hidden></div>'+
   '<div class="dir210">'+(stock.length||p.truck700?groups7:legacyGroups350).map(([title,ids])=>'<section><h3>'+title+'</h3>'+ids.map(i=>'<button data-app="'+i+'" '+(p.truck700&&!truckApps.has(i)?'disabled title="Choose a project on MotorMart first"':'')+'>'+icon(i)+safe(titles[i])+'</button>').join('')+'</section>').join('')+'</div><p id="empty210" hidden>No matches. Try a tool, a part name or a task.</p>'+(p.truck700?'<p>Choose a project on MotorMart to use vehicle tools.</p>':''))
  if(view210==='help')return box210(title210('This garage','Workshop help')+'<p>Change how much guidance you see at any time. The engine and parts work the same at every level.</p><div class="levels210">'+[
   ['Apprentice','Follow the current job, see the next fastener and get step-by-step help.'],
   ['Shadetree','Work at your own pace with occasional advice and help lifting the engine.'],
   ['Experienced','Keep the screen clear. Inspect on demand or open the manual.']
  ].map(([t,s],k)=>button210('data-help210="'+(k+1)+'"',t,27,s,g.level===k+1)).join('')+'</div><div class="quick210">'+open210(64)+open210(27)+'</div>')
  if(view210==='mail'){
   const m=msgs.find(t=>t.id===mail210)
   return box210(title210('Messages','Inbox')+'<div class="tabs350">'+mailTabs(p)+'</div><div class="mail210"><div>'+msgs.map(x=>button210('data-read210="'+Number(x.id)+'"',(x.read?'':'● ')+x.from,6,x.subject,mail210===x.id)).join('')+
    '</div><article>'+(m?'<small>'+safe(m.from)+'</small><h3>'+safe(m.subject)+'</h3><p>'+safe(m.body)+'</p>'+(m.app&&titles[m.app]&&(!p.truck700||truckApps.has(m.app))?open210(m.app):''):'<h3>'+(msgs.length?'Choose a note':'All caught up')+'</h3><p>Advice arrives as you build, drive and test the car.</p>')+'</article></div>')
  }
  if(view210==='parts'||view210==='catalog'){
   const goal=roadmap210[goal210],kit=arr(r.items).map(i=>stock[i-1]).filter(Boolean)
   const tile=(attr,svg,t,s)=>'<button '+attr+'>'+svg+'<span>'+t+'<small>'+s+'</small></span></button>'
   const dept=k=>tile('data-dept="'+k+'"',deptIcon(k),departments[k][0],departments[k][1])
   const page=(i,t,s)=>tile('data-app="'+i+'"',icon(i),t,s)
   const shelf=(t,body)=>'<h3>'+t+'</h3><div class="store119">'+body+'</div>'
   return box210('<div class="flex"><div class="heading210 grow">Parts store</div><div class="quick210">'+open210(52)+open210(12,'Used engines')+open210(30)+'</div></div>'+
    '<input type="search" id="parts350" placeholder="Search every part, tool and page…" aria-label="Search parts"><div class="findParts" hidden></div><div class="shop119">'+
    shelf('Engine',['carb','intake','fuel','exhaust','electric','cams','heads','bottom','cooling','efi'].map(dept).join(''))+
    shelf('Power adders and fuel',['boost','turbo','nitrous','launch'].map(dept).join('')+page(63,'Gas & race fuel','Pumps and jugs'))+
    shelf('Rest of the car',page(1,'Driveline','Transmission, clutch, gears')+page(21,titles[21],'Springs, steering, brakes')+page(22,titles[22],'Mounted sets and tires')+page(23,'Body & cabin','Panels, seats, trim, lights')+page(24,'Paint booth','Colors and finishes'))+
    (r.title?'<article class="plan210"><h3>'+safe(r.title)+'</h3><p>'+safe(r.why)+'</p><div class="quick210">'+
    (r.app?open210(r.app):kit.map(({id,r})=>button210('data-fit="'+id+'"',name119(r),11,r.price?cash(r.price):'Already owned')).join(''))+(kit.length?'<b>'+(r.cost?cash(r.cost)+' in parts':'No purchase needed')+'</b>':'')+'</div>'+(r.steps?'<p>'+safe(r.steps)+'</p>':'')+'</article>':'')+
    '<h3>Not sure what to buy?</h3><div class="quick210">'+roadmap210.map(([t],i)=>'<button data-goal210="'+i+'" class="'+(goal210===i?'sel':'')+'">'+t+'</button>').join('')+'</div><p>'+goal[1]+'</p><div class="quick210">'+goal[2].filter(k=>departments[k]).map(k=>deptButton(k,true)).join('')+(goal210===4?pick210('equipment','Diagnostic tools',53):'')+open210(goal[3])+'</div></div>')
  }
  const truck=p.truck700, bare=r.stage==='stand', label=truck?'Shop truck':(p.project||'Gavril Barstow')
  return box210('<div class="blue210">'+car+'<div class="tag">Alder Motor Works &nbsp; / &nbsp; West Coast USA</div><div class="heading210">'+safe(label)+'</div><p>'+safe(truck?'Looking for a project':(bare?'353 V8  ·  Engine stand':(r.stage==='hoist'?'On the hoist':'Barstow')+'  ·  '+(r.induction||'V8')))+'</p>'+
   (!truck?open210(63,(f.grade||g.fuel||'Fuel')+(f.gallons!=null?' · '+amount210(f.gallons)+' gal':'')+'  ↗'):'')+'</div>'+
   (g.level!==3?'<article><small>'+safe(g.chapter||'Your next job')+'</small><h3>'+safe(g.objective)+'</h3>'+(g.tip?'<p>'+safe(g.tip)+'</p>':'')+'</article>':'')+
   (h&&!truck&&h.road?(v?visit():'<div class="quick210">'+pick210('local','Find work',4)+pick210('trips','Set a destination',39)+'</div>'):'')+
   '<div class="tiles210 project350">'+(truck?open210(39,'County map','Find the yard'):open210(18,'My cars','Projects & ownership')+open210(46,'Engine log','Build & service history')+open210(64,'Shop manual','Illustrated guide'))+'</div>'+
   '<div class="quick210">'+(truck?'':arr(g.apps).filter(i=>titles[i]&&![63,64,170,47].includes(i)).map(i=>open210(i)).join(''))+(j?pick210('friday','First Friday Night',8,j.count+' / '+arr(j.goals).length+' complete'):t?pick210('racing','Review last pass',8,'See what changed'):'')+(g.best?open210(8,Number(g.best).toFixed(3)+' s · Personal best'):'')+'</div>')
 }

 const needsKit=r=>/kit required/i.test(r.spec)||r.name==='Bottle exchange'&&stock.some(x=>x.r.name==='Wet plate kit'&&x.r.price>0)
 const selected=r=>r.mounted&&r.name===r.nextPart
 const nextFits=()=>stock.filter(({r})=>selected(r)&&r.mounted==='Empty')
 const fitNotice=()=>nextFits().slice(0,2).map(({id,r})=>'<button data-fit="'+id+'">'+safe(r.name)+' · Empty mount ↗</button>').join('')
 const saleAction=r=>needsKit(r)?'Kit required':r.part120&&r.price>0?'Buy':r.part120&&['boost','nitrous'].includes(r.department)?(r.location==='Installed'?'Fitted':'Owned'):r.action==='Staged'?'Selected':selected(r)?(r.mounted===r.name?'Installed':'Selected'):(r.action||'Select').replace('Buy + stage','Buy & select').replace('Buy & stage','Buy & select').replace('Stage','Select')
 const readable=t=>String(t||'').replace(/\bK\b/g,desk.useKey||'E').replace(/U \/ O/g,'Scroll').replace(/\bstaged\b/gi,'Selected').replace(/on shelf/gi,'In inventory')
 const mountCard=r=>{
  if(r.part120||r.department==='efi'){
   const where=r.location||(r.price?'Available to order':'In the garage')
   if(r.department==='efi'&&r.efiDue!=null){
    const count=Number(r.efiMissing)
    return '<div class="mountCard"><div><small>Part location</small>'+safe(where)+'</div><div><small>EFI conversion · '+Number(r.efiOwned||0)+' / 7 owned</small>'+(count?cash(r.efiDue)+' remaining':'All seven owned')+'</div><p>On the car · '+safe(r.mounted||'Empty')+' &nbsp; / &nbsp; '+(r.alternative?'Optional upgrade. Replaces the standard part.':r.covered?'Race alternative already owned.':count?'Order each part separately.':'Fit hardware, then run setup.')+'</p></div>'
   }
   const guide=r.price?'Delivered to your garage. Fit by hand at the car.':where==='Installed'?'This is the part on your car.':'Pick up this part and bring it to its mount. Remove the old part first.'
   return '<div class="mountCard"><div><small>Location</small>'+safe(where)+'</div><div><small>On the car</small>'+safe(r.mounted|| (where==='Installed'?r.name:'—'))+'</div><p>'+guide+'</p></div>'
  }
  if(!r.mounted)return ''
  const where=r.family==='pump'?'the fuel pump mount on the side of the timing cover':r.family==='fan'?'the fan hub behind the radiator':''
  const key=safe(desk.useKey||'E')
  const guide=!selected(r)?(r.price>0?'Buying selects this part for the next install.':'Select this part to fit it next.'):(r.mounted===r.name?'This part is on the car.':where?(r.mounted==='Empty'?'':'Remove the current part first. ')+'Aim at '+where+' and press '+key+'. The part comes from inventory.':r.mounted==='Empty'?'Fit the selected part at its mount.':'Remove the current part before fitting this one.')
  return '<div class="mountCard"><div><small>On the car</small>'+safe(r.mounted)+'</div><div><small>Selected for fitting</small>'+safe(r.nextPart||'None')+'</div><p>'+guide+'</p></div>'
 }
 const money=r=>r.location&&!r.price?safe(r.location):r.price>0?cash(r.price):needsKit(r)?'Kit required':/installed|fitted/i.test(r.spec)?'Fitted':selected(r)?'Selected':r.action==='Stage'?'Owned':r.action==='Staged'?'Selected':r.action||'—'
 const deptButton=(k,compact=false)=>{
  const [title,sub]=departments[k],i=Object.keys(departments).indexOf(k)
  return '<button data-dept="'+k+'" style="--shade:'+['#ffbd72','#fa957c','#83dacc','#97bdff'][Math.floor(Math.max(0,i-1)/4)%4]+'" class="'+(compact&&section===k?'sel':'')+'">'+deptIcon(k)+'<span>'+title+(compact?'':'<small>'+sub+'</small>')+'</span>'+(compact?'<em>'+stock.filter(x=>x.r.department===k).length+'</em>':'')+'</button>'
 }
 const catalogHome=p=>`<div class="launch805 perfHome">
 <div class="hero805">${car}<div class="tag">REDLINE &nbsp; / &nbsp; ${safe(p.project||'Barstow 353')}</div><div class="big">Performance parts</div>
 <input type="search" id="search805" aria-label="Search parts and apps" placeholder="Search parts or apps · 6-71, headers, 3.73…"></div>
 <div class="flex"><div class="tag grow">Shop by system &nbsp; / &nbsp; ${stock.length} listings</div>${fitNotice()}<button data-dept="efi">Shop EFI ↗</button><button data-dept="">Browse all &nbsp; →</button></div>
 <div class="departments">${Object.keys(departments).filter(k=>k!=='efi').map(k=>deptButton(k)).join('')}${[[62,'Compare pulls'],[8,'Slips & milestones'],[51,'Launch & gearing']].map(([i,n])=>'<button data-app="'+i+'" style="--shade:#ffb565;background:#273435">'+icon(i)+'<span>'+titles[i]+'<small>'+n+'</small></span></button>').join('')}</div>
 <div class="findParts" hidden></div>
 <div class="flex quick"><div class="tag">Go to</div>${[61,13,9,47,53].map(jump).join('')}</div>
 </div>`
 const listings=(xs,active)=>xs.map(({r,id})=>'<button class="'+(active===id?'sel':'')+'" data-stock="'+id+'"><em>'+safe(money(r))+'</em><b>'+safe(name119(r))+'</b><small>'+safe(departments[r.department][0])+' &nbsp; / &nbsp; '+safe(readable(r.spec))+'</small></button>').join('')
 function findParts(q){
  const key=q.trim().toLowerCase(),grid=node.querySelector('.departments'),box=node.querySelector('.findParts')
  grid.hidden=!!key;box.hidden=!key
  if(!key){node.querySelector('.perfHome .tag.grow').textContent='Shop by system   /   '+stock.length+' listings';return}
  const xs=matches(stock,key),links=suggestions501(key)
  const apps=titles.map((t,i)=>i&&i!==16&&!marketSections[i]&&(!xs.length||!([1,2,11,16,21,22,35,36,37,57,58].includes(i)))&&(t+' '+(aliases112[i]||'')+' '+(links805.find(k=>k[0]===i)||[]).join(' ')).toLowerCase().includes(key)?jump(i):'').join('')
  node.querySelector('.perfHome .tag.grow').textContent='Search results   /   '+xs.length+' matching parts'
  box.innerHTML=links+(apps?'<div class="flex quick">'+apps+'</div>':'')+(xs.length?'<div class="catalogList">'+listings(xs,0)+'</div>':!apps&&!links?'<p>No matches. Try a part name, size or system.</p>':'')
  box.scrollTop=0
 }
 const marketBody=()=>`<div class="flex marketTop">
 <select id="section350" class="grow" aria-label="Parts department"><option value="">All parts</option>${Object.keys(departments).map(k=>'<option value="'+k+'" '+(k===section?'selected':'')+'>'+safe(departments[k][0])+'</option>').join('')}</select>
 <input type="search" id="marketSearch" placeholder="Filter these parts…" aria-label="Filter these parts"><button data-wide350 ${section?'':'hidden'}>Search all</button><span class="tag total"></span><button data-app="22">Wheels</button><button data-app="23">Body &amp; cabin</button></div>
 <div class="split marketSplit"><div class="catalogList"></div><div class="partPane"></div></div>`
 const specs=r=>arr(r.lines).filter(t=>t!==r.tip&&t!==r.spec&&t!==r.name).map(t=>'<div class="datum7">'+safe(readable(t))+'</div>').join('')
 function drawMarket(reset=false){
  const xs=matches(stock,term,section)
  const list=node.querySelector('.catalogList'),pane=node.querySelector('.partPane'),last=reset?0:list.scrollTop
  node.querySelector('.total').textContent=xs.length+(xs.length===1?' part':' parts')
  const entry=xs.find(x=>x.id===chosen)||xs[0]
  if(!entry){
   chosen=0
   list.innerHTML='<p>No matching parts.</p>'
   pane.innerHTML='<p>Try a part name, manufacturer or size.</p><button data-dept="" class="act">Show all parts</button>'
   return
  }
  const {r,id}=entry
  chosen=id
  list.innerHTML=listings(xs,id)
  list.scrollTop=last
  list.querySelector('.sel')?.scrollIntoView({block:'nearest'})
  const other=stock.find(x=>x.id===pin&&pin!==id)?.r
  const model=geo500[r.mesh]||(typeof meshes!=='undefined'&&meshes[r.mesh])
  const compare=v=>'<div><b>'+safe(name119(v))+'</b><small>'+safe(money(v))+'</small><p>'+safe(readable(v.spec))+'</p><p>'+safe(readable(v.tip))+'</p>'+specs(v)+'</div>'
  const disabled=(r.part120&&['boost','nitrous'].includes(r.department)&&!r.price)||selected(r)||needsKit(r)||['Owned','Locked','Installed','Fitted','Ready','Staged'].includes(r.action)
  const links={turbo:[61,62],efi:[61,62],fuel:[61],gears:[9],trans:[9],launch:[51],carb:[13,47],electric:[13],tires:[51],chassis:[51],bottom:[29,50],cams:[13],heads:[54,44],nitrous:[13],boost:[13]}
  pane.innerHTML=`<div class="partScroll">
   <div class="flex"><span class="tag grow">${departments[r.department][0]}</span><button data-pin>${pin===id?'Unpin':pin?'Pin instead':'Pin to compare'}</button></div>
   <div class="title">${safe(name119(r))}</div><div class="partSpec">${safe(readable(r.spec))}</div>${other?'':mountCard(r)}
   ${other?'<div class="compare">'+compare(other)+compare(r)+'</div><button data-unpin>Clear comparison ×</button>':(r.preview440||model)?'<canvas aria-label="Part preview"></canvas><div class="tag">Drag to rotate &nbsp; / &nbsp; Scroll to zoom</div>':''}
   ${other?'':'<p>'+safe(readable(r.tip))+'</p>'+specs(r)}
   ${r.stock!=null?'<p>On the rack &nbsp; '+Number(r.stock)+'</p>':''}
   ${r.spare090||r.tray090||r.element090?'':'<div class="flex related">'+(links[r.department]||[]).map(jump).join('')+'</div>'}
   </div><div class="checkout112 flex"><b class="grow">${r.price>0?cash(r.price):needsKit(r)?'Requires kit':r.part120&&r.location!=='In stock'?'Already owned':selected(r)?'Already owned':r.action==='Locate'?'Yours':'No charge'}</b>${r.department==='tires'?'<button class="act" data-app="22">Choose wheels &amp; tires →</button>':`${r.alder510?`<button class="act" data-alder510="1" data-order="${desk.marketVersion*1000+id}" ${disabled?'disabled':''}>Pick up at Alder</button>`:''}<button class="act" data-order="${desk.marketVersion*1000+id}" ${disabled?'disabled':''}>${r.repair510?'Deliver':safe(saleAction(r))}</button>`}</div>`
  const canvas=pane.querySelector('canvas')
  if(!other&&canvas){
   canvas.dataset.part=r.mesh||''
   showroom440(canvas,r.preview440,model)
  }
 }
 function openMarket(k,id=0,q=''){
  if(k==='tires'){send('app',22);return}
  section=k;chosen=id;term=q
  if(app!==60){send('app',60);return}
  node.querySelector('#section350').value=k
  node.querySelector('[data-wide350]').hidden=!k
  node.querySelector('#marketSearch').value=term
  node.querySelector('.foot .grow').textContent=desk.project||'Performance parts'
  drawMarket(true)
 }

 const links805=[
  [57,'Carburetors','4V bodies','eaad52'],[58,'Intake manifolds','Dual & single plane','72c9c5'],[11,'Engine parts','General catalog','dea789'],
  [53,'Tool chest','Shop for tools','8ab4db'],[18,'My garage','Projects','e7c573'],[47,'Pull library','Dyno results','e98a65']]
 const home=p=>`<div class="launch805">
 <div class="hero805">${car}<div class="tag">WEST COAST USA &nbsp; / &nbsp; ALDER MOTOR WORKS</div><div class="big">${safe(p.project||'Project garage')}</div><button class="act" data-app="39">County map &nbsp; ↗</button></div>
 <div class="flex"><div class="tag grow">Applications</div><input id="search805" placeholder="Search parts or apps…" aria-label="Search garage applications"></div>
 <div class="apps805">${links805.map(([i,n,s,c])=>'<button data-app="'+i+'" style="--tile:#'+c+'">'+icon(i)+'<span>'+n+'<small>'+s+'</small></span></button>').join('')}</div>
 <div class="matches805" hidden></div>
 <div class="flex"><div class="tag">Quick access</div>${[25,41,26,27].map(jump).join('')}</div>
 </div>`
 let feet130=false
 let source130='engine', channel130='hp', left130=1, right130=0, rpm130=4500
 // Pulls are stored in Nm. The laptop shows lb-ft.
 const LBFT=.7375621
 const channels130={hp:['Power','hp'],nm:['Torque','lb-ft'],cfm:['Airflow','cfm'],demand:['Air demand','cfm'],drop:['Inlet loss','inHg'],afr:['Air / fuel','AFR'],psi:['EFI pressure','psi'],duty:['Injector load','%'],boost:['Boost','psi'],iat:['Charge temp','°F']}
 function dynoLab(lab){
  const inFeet=sets=>arr(sets).map(t=>({...t,points:arr(t.points).map(q=>Number.isFinite(q.nm)?{...q,nm:q.nm*LBFT}:q)}))
  const engine=inFeet(lab.engine), wheel=inFeet(lab.wheel)
  const nav='<div class="flex"><div class="title grow">Dyno lab</div>'+['engine','wheel'].map((s,i)=>'<button data-source130="'+s+'" class="'+(s===source130?'sel':'')+'">'+(i?'Rollers':'Engine')+' · '+(i?wheel:engine).length+'</button>').join('')+'</div>'
  const sets=source130==='wheel'?wheel:engine
  if(!sets.length)return nav+'<div class="labNotice">No '+(source130==='wheel'?'wheel measurements yet. Drive onto the rollers and complete a pull.':'engine traces available. '+safe(lab.reason||'Finish the engine, then open the lab.'))+'</div>'
  if(!sets[left130])left130=0
  if(!sets[right130]||left130===right130)right130=-1
  const pair=[sets[left130],sets[right130]], active=pair.filter(Boolean)
  const valid=(point,k)=>Number.isFinite(point?.[k])
  const keys=Object.keys(channels130).filter(k=>active.some(t=>arr(t.points).some(x=>valid(x,k))))
  if(!keys.includes(channel130))channel130='hp'
  const k=channel130, unit=k==='hp'&&source130==='wheel'?'whp':channels130[k][1]
  const fig=v=>Number.isFinite(v)?v.toFixed(['drop','afr'].includes(k)?2:1):'—'
  const choose=(name,id)=>'<select aria-label="Run '+name+'" id="curve'+name+'">'+(name==='B'?'<option value="-1">Solo curve</option>':'')+sets.map((t,i)=>'<option value="'+i+'" '+(name==='B'&&i===left130?'disabled ':'')+(id===i?'selected':'')+'>'+safe(t.name)+'</option>').join('')+'</select>'
  const controls='<div class="labControls"><label class="hot">A '+choose('A',left130)+'</label><label class="cool">B '+choose('B',right130)+'</label><select aria-label="Reading" id="channel130">'+keys.map(id=>'<option value="'+id+'" '+(id===k?'selected':'')+'>'+channels130[id][0]+'</option>').join('')+'</select></div>'
  const all=active.flatMap(t=>arr(t.points)),lo=Math.min(...all.map(x=>x.rpm)),hi=Math.max(lo+1,...all.map(x=>x.rpm))
  const peak=t=>arr(t?.points).reduce((best,q)=>valid(q,k)&&(!best||q[k]>best[k])?q:best,null)
  const peaks=pair.map(peak)
  const floor=Math.min(0,...all.map(x=>x[k]||0)),span=Math.max(1,...all.map(x=>x[k]||0))-floor
  const step=10**Math.floor(Math.log10(span/4)),top=Math.ceil(span/(step*4))*step*4
  const x=r=>56+(r-lo)*692/(hi-lo),y=v=>200-176*(v-floor)/top
  const grid=[0,1,2,3,4].map(i=>'<path d="M56 '+(200-44*i)+'h692" stroke="#34464d"/><text x="47" y="'+(205-44*i)+'" text-anchor="end">'+Number((floor+i*top/4).toFixed(2))+'</text>').join('')+Array.from({length:Math.floor(hi/1000)},(_,i)=>(i+1)*1000).filter(n=>n>=lo).map(n=>'<text x="'+x(n)+'" y="223" text-anchor="middle">'+n+'</text>').join('')
  const traces=active.map((t,i)=>{
    let pen='M',s=''
    for(const q of arr(t.points)){
     if(!valid(q,k)){pen='M';continue}
     s+=pen+x(q.rpm)+','+y(q[k]);pen='L'
    }
    return '<path fill="none" stroke="'+(i?'#76dfc1':'#ffb565')+'" stroke-width="3" '+(i?'stroke-dasharray="7 4"':'')+' d="'+s+'"/>'
  }).join('')
  const card=(title,value,note,cls)=>'<div class="'+cls+'"><small>'+title+'</small><strong>'+value+'</strong><small>'+note+'</small></div>'
  const delta=peaks.every(Boolean)?peaks[1][k]-peaks[0][k]:null
  const stats=peaks.map((p,i)=>card((i?'B':'A')+' · PEAK',p?fig(p[k])+' '+unit:'—',p?p.rpm+' rpm':pair[i]?'No data':'Choose another run',i?'cool':'hot')).join('')+card('B − A',delta!=null?(delta>0?'+':'')+fig(delta)+' '+unit:'—','Peak difference','')
  const value=(t,rpm)=>{
   const rows=arr(t?.points),i=rows.findIndex(q=>q.rpm>=rpm),q=rows[i],prev=rows[i-1]
   if(!valid(q,k))return null
   if(q.rpm===rpm)return q[k]
   if(!valid(prev,k))return null
   return prev[k]+(q[k]-prev[k])*(rpm-prev.rpm)/(q.rpm-prev.rpm)
  }
  const inspect=rpm=>{
   rpm130=Math.max(lo,Math.min(hi,rpm))
   const values=pair.map(t=>value(t,rpm130))
   const delta=values.every(Number.isFinite)?values[1]-values[0]:null
   return '<strong>'+rpm130+' RPM</strong><span class="hot">A '+fig(values[0])+'</span><span class="cool">B '+fig(values[1])+'</span><span>Δ '+fig(delta)+' '+unit+'</span>'
  }
  const reading=inspect(rpm130)
  const label=source130==='wheel'?'Measured at driven wheels · latest roller pulls':'Calculated crank output · no spray · older pulls may show gross power'
  const limit=lab.strength
  const stress=source130==='engine'&&limit&&active.includes(engine[0])&&Number.isFinite(limit.peak)
    ?'<div class="labNotice">Current build · '+(limit.forged?'Balanced forged':'Standard')+' · '+fixed(limit.peak*LBFT,0)+' lb-ft peak / '+fixed(limit.stockNm*LBFT,0)+' lb-ft rated'+(limit.peak>limit.stockNm?' <span class="hot"> · Overtorque risk. Reduce load'+(limit.forged?'.':' or use a balanced forged crank.')+'</span>':'')+'</div>':''
  const fuel=lab.fuelLimit
  const warning=fuel&&source130==='engine'&&active.includes(engine[0])
    ?'<div class="labNotice"><span class="hot">'+(fuel.pump?(fuel.injectors?'Pump limit and 100% duty by ':'Pump pressure falls short by '):'Injectors at 100% by ')+''+fixed(fuel.rpm,0)+' rpm</span> · '+fixed(fuel.psi,1)+' psi fuel pressure · '+(fuel.pump&&!fuel.racePump?'Try the race EFI pump.':fuel.injectors&&!fuel.racePack?'Try the 150 lb/h injector kit.':fuel.boost>0?'Reduce boost or shift earlier.':'Check fuel pressure and shift earlier.')+'</div>':''
  const extra=lab.turbo||{}
  const turbo=Number.isFinite(extra.psi)?'<div class="labNotice">Last turbo reading &nbsp; '+fixed(extra.psi,1)+' psi · '+fixed(extra.iat,0)+' °F charge · '+fixed(extra.rpm,0)+' shaft rpm · λ '+fixed(extra.lambda,2)+'</div>':''
  move130=rpm=>{
   const read=node.querySelector('#read130')
   if(!read)return
   read.innerHTML=inspect(rpm)
   node.querySelector('#line130').setAttribute('transform','translate('+x(rpm130)+' 0)')
   node.querySelector('#rpm130').value=rpm130
  }
  return nav+controls+'<div class="labStats">'+stats+'</div><div class="plot130"><svg viewBox="0 0 786 234" width="100%" id="chart130">'+grid+traces+'<g id="line130" transform="translate('+x(rpm130)+' 0)"><path d="M0 13V201" stroke="#daeeee" stroke-dasharray="2 3"/></g></svg><div id="read130">'+reading+'</div><input type="range" aria-label="Engine speed in rpm" min="'+lo+'" max="'+hi+'" step="1" id="rpm130" value="'+rpm130+'"></div><div class="tag">'+label+'</div>'+warning+stress+turbo
 }
 let move130
 node.onpointermove=e=>{
  if(app!==62||!e.target.closest?.('#chart130'))return
  const box=node.querySelector('#chart130').getBoundingClientRect(),bar=node.querySelector('#rpm130')
  const t=((e.clientX-box.left)/box.width*786-56)/692
  move130(Math.round((Number(bar.min)+t*(bar.max-bar.min))/25)*25)
 }
 function slip130(a){
  if(a.kind!=='drag')return ''
  const timed=(key,places=3)=>Number.isFinite(a[key])?fixed(a[key],places):'—'
  const pairs=[['Reaction',timed('rt')],['60 ft',timed('feet60')],['330 ft',timed('ft330')],['⅛ mile',timed('eighth')],['⅛ mph',timed('eighthSpeed',1)],['1,000 ft',timed('ft1000')],['¼ mile',timed(a.quarter!=null?'quarter':'elapsed')],['Trap mph',timed(a.quarterSpeed!=null?'quarterSpeed':'mph',1)]]
  const notes=arr(a.advice),awards=arr(desk.awards130),pin=desk.pinned130
  const badge=a.valid?(a.personalBest?'PERSONAL BEST':'VALID PASS'):'NO TIME'
  const ticket='<div class="time130"><b>ALDER &nbsp; / &nbsp; '+safe(a.lane||'TRACK')+'</b><small>'+badge+'</small>'+pairs.map(([t,n])=>'<div><span>'+t+'</span><strong>'+n+'</strong></div>').join('')+'</div>'
  const parts=a.setup130
  const setup=parts?[parts.induction,parts.cam,parts.ratio&&parts.ratio+' axle'].filter(Boolean).map(safe).join(' · '):''
  return '<div class="recap130">'+ticket+'<div><div class="tag">Track notes</div><p>'+setup+'</p>'+arr(a.milestones).map(s=>'<p class="cool">'+safe(s)+'</p>').join('')+
   (notes.length?'<details><summary>Read pass advice</summary>'+notes.map(s=>'<p>'+safe(s)+'</p>').join('')+'</details>':'')+
   (a.valid?'<button class="act" data-slip130="'+desk.i+'">Pin to garage wall</button>':'')+
   (pin?'<button data-slip130="0">Unpin '+fixed(pin.elapsed,3)+' s</button>':'')+'</div></div>'+
   (awards.length?'<details class="season130"><summary>Alder milestones · '+awards.filter(x=>x.earned).length+' / '+awards.length+'</summary>'+awards.map(x=>'<p class="'+(x.earned?'cool':'muted')+'">'+(x.earned?'✓ ':'')+safe(x.name)+' · '+safe(x.goal)+(x.reward?' · '+cash(x.reward):'')+'</p>').join('')+'</details>':'')
 }
 function setupDiff(a,b){
  if(!a.spec2000)return ''
  const old=b?.spec2000,now=a.spec2000
  const keys=[...new Set([...Object.keys(now),...Object.keys(old||{})])].sort().filter(k=>!old||old[k]!==now[k])
  const title=old?(keys.length?keys.length+' setup changes':'Same recorded settings'):'Recorded setup'
  const value=v=>safe(String(v??'—'))
  return '<details class="logDiff" '+(old&&keys.length&&keys.length<=4?'open':'')+'><summary>'+title+'</summary>'+
   keys.map(k=>'<div class="flex"><span class="grow">'+safe(k)+'</span>'+(old?'<span class="cool">'+value(old[k])+'</span> → ':'')+'<b class="hot">'+value(now[k])+'</b></div>').join('')+'</details>'
 }
 function analysis(rows,a){
  if(!a)return 'Make a pass or complete a lap to record your first trace.'+arr(desk.awards130).map(t=>'<p class="labNotice"><strong>'+safe(t.name)+'</strong> &nbsp; '+safe(t.goal)+(t.reward?' · '+cash(t.reward):'')+'</p>').join('')
  const candidates=rows.map((r,i)=>({r,i:i+1})).filter(x=>x.r!==a&&x.r.kind===a.kind&&x.r.course===a.course)
  const b=candidates.find(x=>x.i===other)?.r || (other===-1?null:candidates[0]?.r)
  const channels=Object.keys(metrics).filter(k=>[a,b].some(t=>arr(t?.samples).some(x=>Number.isFinite(x[k]))))
  if(!channels.includes(metric))metric=channels[0]||'mph'
  const line=(r,k)=>'<div class="'+k+'">'+safe(r.build)+' &nbsp; '+(r.setup?fixed(r.setup.ratio/100)+' axle · '+r.setup.rearPsi+' psi':'')+
   (r.kg?' · '+fixed(r.kg*2.20462262,0)+' lb':'')+(r.whp?' · '+fixed(r.whp,1)+' whp'+(r.kg?' · '+fixed(r.kg*2.20462262/r.whp,2)+' lb/hp':''):'')+'</div>'
  const times=(r)=>r.kind==='lap'?arr(r.splits):[r.feet60,r.eighth,r.quarter??r.elapsed]
  const labels=a.kind==='lap'?['Sector 1','Sector 2','Sector 3']:['60 ft','⅛ mi','¼ mi']
  return `<div class="flex"><div class="title hot">${fixed(a.elapsed,3)} s</div><div class="grow">${safe(a.result)}</div><span class="cool">${b?'Δ '+fixed(a.elapsed-b.elapsed,3)+' s':''}</span></div>
  ${line(a,'hot')}${b?line(b,'cool'):''}
  <div class="flex"><select id="comparison"><option value="-1">Solo trace</option>${candidates.map(x=>'<option value="'+x.i+'" '+(x.r===b?'selected':'')+'>vs '+safe(x.r.date)+' · '+fixed(x.r.elapsed,3)+'s</option>').join('')}</select>
  <select id="metric">${channels.map(k=>'<option value="'+k+'" '+(metric===k?'selected':'')+'>'+metrics[k]+'</option>').join('')}</select></div>
  ${a.kg&&b?.kg&&Math.abs(a.kg-b.kg)>.05?'<div class="muted">Mass change &nbsp; '+(a.kg>b.kg?'+':'')+fixed((a.kg-b.kg)*2.20462262,1)+' lb &nbsp; · &nbsp; '+fixed(a.kg-b.kg,1)+' kg</div>':''}
  ${a.pullDate?'<small class="muted">Matched chassis dyno pull · '+safe(a.pullDate)+'</small>':''}
  ${a.kind==='drag'&&arr(a.samples).length&&Number.isFinite(a.samples[0].distance)?'<div class="flex"><button data-axis130="time" class="'+(feet130?'':'sel')+'">Time</button><button data-axis130="feet" class="'+(feet130?'sel':'')+'">Distance</button></div>':''}
  ${graph(a,b,metric,feet130)}
  <div class="flex"><div class="grow tag">Peak · ${[a,b].map((r,i)=>{
   const vals=arr(r?.samples).map(s=>s[metric]).filter(Number.isFinite)
   return vals.length?'<span class="'+(i?'cool':'hot')+'">'+fixed(Math.max(...vals),metric==='lambda'||metric==='target'?3:1)+'</span>':''
  }).filter(Boolean).join(' / ')}</div><button data-app="51">Track setup →</button></div>
  <div class="flex">${labels.map((l,i)=>datum(l,'<span class="hot">'+fixed(times(a)[i],3)+'</span>'+(b?' <span class="cool">'+fixed(times(b)[i],3)+'</span>'+(Number.isFinite(times(a)[i])&&Number.isFinite(times(b)[i])?'<div class="tag">'+(times(a)[i]>times(b)[i]?'+':'')+fixed(times(a)[i]-times(b)[i],3)+' s</div>':''):''))).join('')}</div>
  ${setupDiff(a,b)}
  ${slip130(a)}
  <div class="muted">${safe(a.event)} · ${safe(a.date)} · ${a.valid===false?'Invalid run':cash(a.payout||0)+' paid'}</div>`
 }
 let planDesk=null
 function planner(r){
  if(app===9&&desk!==planDesk){planDesk=desk; if(!diam){speed=r.trapMph?Math.round(r.trapMph):110;gear=r.top||1;diam=r.diameter||26}}
  const tire=diam||r.diameter||26,rpm=336.135*speed*gear/tire
  return `<div class="tag">Estimate · zero slip</div><div class="title">${r.name} &nbsp; / &nbsp; ${Math.round(rpm*r.ratio).toLocaleString()} RPM</div>
  <div class="flex">${[['speed','MPH',speed,1,300],['gear','Gear ratio',gear,.2,6],['diam','Tire Ø inches',tire,15,45]].map(([id,l,v,min,max])=>'<div><div class="tag">'+l+'</div><input id="'+id+'" type="number" step="any" min="'+min+'" max="'+max+'" value="'+v+'"></div>').join('')}</div>
  <div class="flex">${datum('Current axle',r.active?fixed(r.active)+' · '+Math.round(rpm*r.active)+' RPM':'Removed')}${datum('Cruise at 65',Math.round(rpm*r.ratio*65/speed)+' RPM')}</div>
  ${[40,60,80,100,120,140].map(m=>'<div class="flex"><span>'+m+' mph</span><div style="background:#79cfba;height:.54em;width:'+Math.min(65,65*rpm*r.ratio*m/speed/8000)+'%"></div>'+Math.round(rpm*r.ratio*m/speed)+'</div>').join('')}
  <div class="flex">${r.trapMph?datum('Last trap',fixed(r.trapMph)+' mph'):''}${r.top?datum('Native top gear',Number(r.top).toFixed(3)):''}${r.limit?datum('Limiter',Math.round(r.limit)+' rpm'):''}</div>
  ${r.limit&&rpm*r.ratio>r.limit?'<div class="hot">Above the limiter at this speed. Try a taller gear.</div>':''}
  <div class="muted">Use the transmission ratio for the gear you expect at the finish. Direct drive is 1.00. Tire diameter starts at the nominal rear size. This worksheet never changes installed parts.</div>`
 }
 // Match the workshop slot, never the translated listing title or checkout index.
 // Groups are presentation only. The server still owns row numbers and quotes.
 const menus501={
  23:[
   ['Body panels',23,[
    ['Hoods','hood','bonnet scoop cowl blower fiberglass quick pins'],
    ['Bumpers','bumper_F bumper_R','front rear guard blade chrome'],
    ['Fenders','fender_L fender_R innerfender_FL innerfender_FR brace_FL brace_FR','inner outer braces fiberglass'],
    ['Doors','door_L door_R','driver passenger'],
    ['Grilles','grille','grill headlights lamps'],
    ['Trunk & spoilers','trunk spoiler','deck lid boot wing fiberglass']]],
   ['Cabin','seat501',[
    ['Seats','seat_FL seat_FR seats_R','bucket racing driver passenger back rear bench'],
    ['Steering wheels','steer','nomi corse sport drift arnida legno'],
    ['Dash & gauges','interior shiftlight cluster gps','dashboard shift lights navigation beamnavigator carpet instrument'],
    ['Interior trim','doorpanel_L doorpanel_R sunvisors','door trim cards panels sun visors'],
    ['Glass & mirrors','glass_F glass_R doorglass_L doorglass_R quarterglass_L quarterglass_R mirror_L mirror_R','window windshield windscreen quarter glass'],
    ['Roll cages','rollcage','safety']]],
   ['Trim & accessories','lamp501',[
    ['Lights & beacons','taillight_L taillight_R flashers beacon501','tail lamp taillights police flashers light bar'],
    ['Badges & lettering','lettering_hood lettering','emblems v8 barstow sport'],
    ['License plates','licenseplate_F licenseplate_R','licence tags european'],
    ['Roof & louvers','roof_accessory louvers','roof bars rack rear window'],
    ['Tow hitches','towhitch hitch','tow trailer hitch receiver ball drop riser shackle'],
    ['Race equipment','wheeliebar subframe_brace_F cell160','wheelie bars brace trunk battery kit relocation']]]
  ],
  21:[
   ['Suspension',21,[
    ['Control arms','lower upper','lower upper wishbone'],
    ['Front springs','spring','race rally hd'],
    ['Front shocks','shock','dampers rally hd'],
    ['Rear springs & links','leaf','leaf four-link arms'],
    ['Rear shocks & coilovers','rearShock','dampers drag ladder bars race'],
    ['Sway bars','sway rearBar','front rear stabilizer anti roll']]],
   ['Steering & axles',22,[
    ['Steering boxes','box','power drift quick'],
    ['Tie rods','tie','steering'],
    ['Spindles & hubs','knuckle hub','front knuckle bearings'],
    ['Rear axle & shafts','axle rearHub','housing rear hubs']]],
   ['Brakes',2,[
    ['Rotors','disc','brake discs drilled race'],
    ['Calipers','caliper','front brake pot'],
    ['Brake pads','pad','front race'],
    ['Drums & shoes','drum shoe','rear brake'],
    ['Master & wheel cylinders','master cylinder','brake master cylinder'],
    ['Brake lines','hose rearHose','front rear hoses flex']]]
  ],
  1:[
   ['Transmission',9,[
    ['Gearboxes','gearbox','manual automatic transmission speed shift kit'],
    ['Automatic service','autoService','ATF transmission filter fluid pump valve pan clutch pack drum rebuild'],
    ['Clutches','clutch pressure bearing','clutch disc pressure plate release bearing'],
    ['Flywheels','flywheel','race lightweight billet'],
    ['Bellhousings','bell','bell housing'],
    ['Torque converters','converter','auto stall']]],
   ['Final drive',1,[
    ['Driveshafts','shaft','drive shaft chromoly alloy'],
    ['Differentials','diff','lsd carrier open welded limited slip'],
    ['Gear ratios','ratio','final drive gearing rear end']]],
   ['Related parts',7,[
    ['Exhausts','pipes','pipes race dual'],
    ['Front wheels','front','tires whitewall slicks runners'],
    ['Rear wheels','rear','tires slicks drag radials'],
    ['Shop lifts','postLift','two post lift']]]
  ]
 }
 const all501='All parts'
 const departments501=Object.fromEntries(Object.entries(menus501).map(([id,sections])=>{
  const groups=sections.flatMap(s=>s[2]).map(([name,slots,tags])=>({name,slots:slots.split(' '),keywords:(name+' '+tags).toLowerCase()}))
  return [id,groups]
 }))
 const groupFor501=(id,x)=>departments501[id]?.find(g=>g.slots.includes(x.slot501))
 const category501=x=>groupFor501(app,x)?.name||'Other parts'
 const fits501=(x,name,q)=>{
  if(name!==all501&&category501(x)!==name)return false
  if(group500==='Used offers'&&!x.used500||group500==='Sell parts'&&!x.sell500)return false
  if(!q.trim())return true
  const g=groupFor501(app,x),text=(x.name+' '+x.spec).toLowerCase()
  return find119(text+' '+(g?.keywords||''),q)
 }
 let aisle501='',pending501=null,indexQuery501=''
 function suggestions501(q){
  if(!q||desk.truck700)return ''
  const links=[]
  for(const id of [23,21,1])for(const g of departments501[id]){
   if(!g.slots.some(s=>s==='front'||s==='rear')&&find119(g.keywords,q))
    links.push('<button data-shop501="'+id+'" data-aisle501="'+safe(g.name)+'">'+safe(g.name)+' <small>› '+titles[id]+'</small></button>')
  }
  return links.length?'<div class="quick210 links501">'+links.slice(0,6).join('')+'</div>':''
 }
 function categoryIndex501(rows){
  const groups=menus501[app].map(([label,id,items])=>[label,id,items.map(x=>x[0])])
  if(rows.some(x=>!groupFor501(app,x)))groups[groups.length-1][2].push('Other parts')
  const link=name=>{
   const count=rows.filter(x=>category501(x)===name).length
   return count?'<button data-aisle501="'+safe(name)+'"><span class="grow">'+safe(name)+'</span><span class="qty501">'+count+'</span><span aria-hidden="true">›</span></button>':''
  }
  return '<div class="flex head501"><div class="title grow">'+titles[app]+'</div><input type="search" id="index501" aria-label="Search '+titles[app]+'" placeholder="Search this department…"><button data-aisle501="All parts">All parts · '+rows.length+'</button></div>'+
   '<div class="grid501">'+groups.map(([label,id,names])=>'<section><h3>'+icon(id)+label+'</h3>'+names.map(link).join('')+'</section>').join('')+'</div>'+
   '<div id="no501" hidden>No matching parts. Try a different name or clear the search.</div>'+
   '<div class="flex trade501">'+['Used offers','Sell parts'].map(k=>'<button data-offers501="'+k+'">'+k+'</button>').join('')+'</div>'
 }
 function narrow501(){
  let total=0
  node.querySelectorAll('.grid501 [data-aisle501]').forEach(b=>{
   const n=desk.rows.filter(x=>fits501(x,b.dataset.aisle501,indexQuery501)).length
   b.hidden=!n;total+=n;b.querySelector('.qty501').textContent=n
  })
  node.querySelectorAll('.grid501 section').forEach(s=>s.hidden=!s.querySelector('button:not([hidden])'))
  const all=node.querySelector('.head501 [data-aisle501]')
  all.disabled=!total;all.textContent=(indexQuery501?'All matches':'All parts')+' · '+total
  node.querySelector('#no501').hidden=!!total
 }
 function browse501(name,trade='',q=''){
  aisle501=name;query=q;group500=trade
  const index=desk.rows.findIndex(x=>fits501(x,name,q))
  if(index!==-1&&index+1!==desk.i)send('row',index+1)
  else render()
 }
 function home501(){
  const last=aisle501
  aisle501=group500=query=''
  render()
  const prior=[...node.querySelectorAll('[data-aisle501]')].find(b=>b.dataset.aisle501===last)
  prior?.focus()
 }
 function filter(){
  const key=query.trim().toLowerCase()
  let count=0,selected=false
  node.querySelectorAll('[data-row]').forEach(b=>{
   const item=desk.rows[b.dataset.row-1]
   const match=menus501[app]?fits501(item,aisle501,key):b.textContent.toLowerCase().includes(key)
   b.style.display=match?'':'none'
   if(match){count++;if(b.classList.contains('sel'))selected=true}
  })
  const detail=node.querySelector('.detail'),empty=node.querySelector('.empty112')
  if(!detail||!empty)return
  const qty=node.querySelector('#count501')
  if(qty)qty.textContent=count+(count===1?' part':' parts')
  detail.hidden=!!(key||group500||qty)&&!selected
  empty.hidden=!detail.hidden
  empty.textContent=count?'Select a matching item to see details.':!key&&group500?'No '+group500.toLowerCase()+' here. Choose All listings to see every part.':'No matches. Try a shorter search.'
 }
 let fiTab=0
 const fiPanel=(f={})=>{
  const can=f.installed&&f.docked,ready=can&&f.ready
  const button=(a,t,on=true,n=0)=>'<button data-fi="'+a+'" data-inc="'+n+'" '+(on?'':'disabled')+'>'+t+'</button>'
  const step=(a,v,on=ready)=>'<div class="fiStep">'+button(a,'−',on,-1)+'<b>'+safe(v)+'</b>'+button(a,'+',on,1)+'</div>'
  const metric=(v,t)=>'<div><small>'+t+'</small><strong>'+safe(v??'—')+'</strong></div>'
  const t=f.live||{},checks=arr(f.check)
  const detail=(l,r)=>'<div class="fiLine"><span>'+l+'</span>'+r+'</div>'
  const fmt=(v,n=0)=>v==null?'—':Number(v).toFixed(n)
  const row=a=>'<div class="fiLog">'+a.map(v=>'<span>'+safe(v)+'</span>').join('')+'</div>'
  const map=()=>'<p>Fuel targets use lambda. Lower values run richer. Enable timing control to replace the distributor curve.</p><div class="fiGrid"><b>Load</b><b>Target λ</b><b>Learned</b><b>Spark °</b>'+['Idle','Cruise','Power'].map((x,i)=>'<span>'+x+'</span>'+step('fuel'+(i+1),fmt(arr(f.fuel)[i],3))+'<span>'+fmt(arr(f.trims)[i],1)+'%</span>'+step('spark'+(i+1),arr(f.spark)[i],ready&&f.timing)).join('')+'</div>'+detail('Ignition source',button('timing',f.timing?'ECU timing':'Distributor',ready))+detail('Fuel corrections',button('reset','Clear learning',ready))
  const logs=()=>row(['RPM','PSI','Duty %','λ','Target','Trim %','Spark °'])+(arr(f.log).map(l=>row([fmt(l.rpm),fmt(l.psi,1),fmt(l.duty,1),fmt(l.lambda,3),fmt(l.target,3),fmt(l.trim,1),fmt(l.advance,1)])).join('')||'<p>No samples yet. Start the engine with the EFI system connected.</p>')
  const setup=()=>'<h3>Base tune</h3><p>Setup reads the installed displacement and cam, then sets a starting idle speed.</p>'+detail('Displacement · cu in',step('ci',f.ci))+detail('Cam profile',step('cam',['Mild','Street','Race'][f.cam-1]))+detail('Idle · rpm',step('idle',f.idle))+detail('Base pressure · psi',step('pressure',f.pressure))+detail('Self-learning',button('learn',f.learn?'Enabled':'Disabled',ready))
  return '<div class="fiPage"><div class="flex"><div class="grow"><div class="tag">'+(f.racePump?'Race pump':f.check&&f.check[1]&&f.check[1].ok?'HP pump':'No pump')+' &nbsp; / &nbsp; '+(f.racePack?'4 × 150 lb/h':f.check&&f.check[4]&&f.check[4].ok?'4 × 100 lb/h':'Harness unplugged')+'</div><div class="title">EFI controller</div></div><button data-dept="efi">Shop EFI ↗</button>'+button('refresh','Refresh')+'</div>'+
   '<div class="fiStrip">'+metric(fmt(t.rpm),'RPM')+metric(fmt(t.psi,1),'Rail PSI')+metric(fmt(t.lambda,3),'Lambda')+metric(fmt(t.duty,1),'Duty %')+metric(fmt(t.advance,1),'Spark °')+'</div>'+
   '<div class="fiMain"><div class="fiCheck"><div class="tag">'+checks.filter(x=>x.ok).length+' / '+checks.length+' &nbsp; Preflight</div>'+checks.map(x=>'<div class="'+(x.ok?'cool':'')+'">'+(x.ok?'✓':'○')+' &nbsp; '+safe(x.label)+'</div>').join('')+'<div class="fiStart">'+button('setup',f.ready?'Rebuild base tune':'Run setup',can&&(!f.issue||f.issue==='Run setup'))+'</div></div><div class="fiWork"><div class="flex">'+['Setup','Fuel & spark','Run log'].map((s,i)=>'<button class="'+(fiTab===i?'sel':'')+'" data-tab120="'+i+'">'+s+'</button>').join('')+'</div>'+(fiTab===2?logs():fiTab===1?map():setup())+'</div></div></div>'
 }

 // Native catalog keeps a single page of quotes in the Lua session.
 function wheelHeader(p){
  const f=p.filter500||{}, data=p.page500, filter=data.filterOptions||{}
  const mode=f.mode||'Pair',setup=mode==='Setup'
  const select=(k,name,values,labels={})=>'<select aria-label="'+name+'" data-wfilter="'+k+'">'+
    (name?'<option value="">'+name+'</option>':'')+
    [...new Set([...arr(values),...(f[k]?[f[k]]:[])])].map(v=>'<option value="'+safe(v)+'" '+(f[k]===v?'selected':'')+'>'+safe(labels[v]||v)+'</option>').join('')+'</select>'
  return '<div class="wheelHeader"><div class="flex">'+
    '<div class="title grow">Wheels &amp; tires</div>'+
    [['Pair','Mounted sets'],['Tires','Tire service'],['Sell','Sell pairs'],['Setup','Alignment']].map(([k,title])=>'<button data-wmode="'+k+'" class="'+(mode===k?'sel':'')+'">'+title+'</button>').join('')+'</div>'+
    (setup?'':'<div class="wheelFields">'+
    '<form data-wquery><input aria-label="Search wheels" placeholder="Search and press Enter" maxlength="80"><button>Find</button></form>'+
    select('side','All axles',filter.side,{Front:'Front pair',Rear:'Rear pair',Both:'Set of four'})+
    select('rim','All wheels',filter.rim)+select('size','All sizes',filter.size)+select('finish','Finishes',filter.finish)+select('tire','All tires',filter.tire)+'</div>'+
    '<div class="flex wheelPage"><span class="tag grow">'+data.total.toLocaleString()+(data.total===1?' option':' options')+(data.combinations>data.total?' · '+data.combinations.toLocaleString()+' combinations':'')+'</span>'+
    (mode==='Pair'?'<label><input type="checkbox" data-wfilter="owned" '+(f.owned?'checked':'')+'> Owned</label>':'')+
    (mode!=='Sell'?'<label><input type="checkbox" data-wfilter="showAll" '+(f.showAll?'checked':'')+'> Include oversize</label>':'')+
    '<button data-wmode="'+mode+'">Reset</button><button data-wpage="-1" '+(data.page<=1?'disabled':'')+'>‹ Prev</button>'+data.page+' / '+data.pages+'<button data-wpage="1" '+(data.page>=data.pages?'disabled':'')+'>Next ›</button></div>')+'</div>'
 }
 function wheelSend(changes,reset=false){
  const filter={...(reset?{}:desk.filter500),page:1,...changes}
  const payload=JSON.stringify(filter).replace(/[\\']/g,s=>'\\'+s)
  window.bngApi.engineLua("if shadetree_workshop then shadetree_workshop.wheelFilter500(jsonDecode('"+payload+"')) end")
 }
 function show(p){
  release512() // Replacing the focused input may skip blur.
  // The game's own map and gauges would draw over the laptop.
  if(!mapOff118.isConnected)document.head.appendChild(mapOff118)
  mapOff118.textContent=p?'.ui-apps-overlay,.ui-app-host,.minimap-container-wrapper{visibility:hidden!important}':''
  if(!p){pending501=null;aisle501=indexQuery501=group500=query='';navState={};directoryQuery='';trail.length=0;restoring=null;node.innerHTML='';app=-1;view210='home';pending210='';mail210=goal210=0;render=null;stock=[];desk=null;pin=chosen=0;section=term='';return}
  const changed=app!==p.app

  if(p.learn210)navState=p.learn210
  const prior=restoring?.app===p.app?restoring:null
  if(changed&&app>=0&&!pending210&&!prior)remember350()
  if(changed){aisle501=indexQuery501=query='';group500='';other=0;diam=0;source130='engine';channel130='hp';left130=1;right130=0}
  if(changed||restoring)restoring=null
  const previous512=desk
  app=p.app
  desk=p
  stock=marketRows(p)
  if(app===0&&changed){
   view210=pending210||'home';pending210='';section=term='';chosen=pin=0
   goal210=p.plan210?.stage==='stand'?5:0
  }
  if(p.workView512&&app===0&&p!==previous512){view210='local';trail.length=0}
  if(prior){
   ;({view210,goal210,section,chosen,term,pin,query,aisle501,group500,indexQuery501}=prior)
   if(view210==='all')directoryQuery=prior.text
  }
  const rows=arr(p.rows),r=rows[p.i-1],scroll=changed?0:node.querySelector('.items')?.scrollTop||0
  const wheelPage=app===22&&p.page500
  const shopping=!!menus501[app],directory=shopping&&!aisle501
  const tradeFilter=shopping?'<select id="group500" aria-label="Offers"><option value="">All listings</option><option>Used offers</option><option>Sell parts</option></select>':''
  const crumb501=shopping?'<div class="flex crumb501"><button data-categories501>‹ '+titles[app]+'</button><div class="title grow">'+safe(aisle501)+'</div>'+tradeFilter+'<input id="filter" type="search" aria-label="Filter listings" placeholder="Filter listings"><span class="tag" id="count501"></span></div>':''
  const merch=app>0&&app<8||app>=17&&rows.length>7||app===57||app===58
  const log806=()=>'<div class="tag">'+safe(r.spec)+'</div><div class="title">'+safe(r.name)+'</div><div class="muted">'+safe(r.tip)+'</div>'+arr(r.lines).map((line,i)=>{
    const [label,...bits]=line.split('   /   ')
    return '<div class="datum7" style="display:grid;grid-template-columns:minmax(6em,27%) 1fr;gap:.6em;align-items:baseline"><b style="color:#8a3929">'+safe(bits.length?label:(i===0?'Origin':'Entry'))+'</b><span>'+safe(bits.length?bits.join(' · '):line)+'</span></div>'
  }).join('')
  const sheet900=()=>{
   const c=p.chart900||{}, xs=arr(c.rpm), curves=arr(c.sheets).map(s=>({...s,wtq:arr(s.wtq).map(v=>v*LBFT),etq:arr(s.etq).map(v=>v*LBFT)})), colors=['#ffb654','#6fdec2','#ec8c92','#8cc3ff']
   const nameBox=p.i>=3&&p.i<=2+(p.count900||0)?'<div class="flex"><input id="s900name" class="grow" maxlength="48" placeholder="Name this pull"><button data-name900>Rename</button></div>':''
   if(!curves.length)return nameBox+'<div style="background:#102c30;color:#c1d5d3;padding:1.6em;border-radius:.6em;margin:.6em 0">No traces selected. Save a roller pull or show a saved sheet.</div>'
   const metric=Number(node.dataset.metric900)||0, keys=['whp','wtq','afr','timing'], key=keys[metric], ref=['ehp','etq'][metric]
   const top=Math.ceil(Math.max(1,...curves.flatMap(s=>arr(s[key]).concat(arr(s[ref]))))/(metric<2?50:5))*(metric<2?50:5)
   function line(a,color,alt){
    let pen='M',path=''
    arr(a).forEach((v,i)=>{if(v>0){path+=pen+(48+504*i/(xs.length-1))+','+(206-178*v/top);pen='L'}else pen='M'})
    return '<path d="'+path+'" stroke="'+color+'" fill="none" stroke-width="'+(alt?1.8:3)+'" '+(alt?'opacity=".62" stroke-dasharray="6 5"':'')+'/>'
   }
   let html='<div class="flex">'+['HP','lb-ft','AFR','Spark °'].map((t,i)=>'<button data-metric900="'+i+'" class="'+(metric===i?'sel':'')+'">'+t+'</button>').join('')+'</div>'
   html+='<svg viewBox="0 0 580 245" style="width:100%;background:#0a262b;border-radius:8px;margin:.6em 0;font:13px monospace" fill="#a9c8c7">'
   for(let i=0;i<=4;i++){const y=206-44.5*i;html+='<path stroke="#294349" d="M48 '+y+'h504"/><text text-anchor="end" x="41" y="'+(y+4)+'">'+Math.round(top*i/4)+'</text>'}
   xs.forEach((x,i)=>{if(x%1000===0)html+='<text x="'+(48+504*i/(xs.length-1))+'" y="228" text-anchor="middle">'+x+'</text>'})
   html+=curves.map((s,i)=>line(s[key],colors[i])+line(s[ref],colors[i],true)).join('')+'</svg><div class="tag">RPM · '+(metric<2?'Solid wheel / dashed crank estimate':'Estimated full load')+' · '+(c.sae?'Corrected':'Observed')+'</div>'
   return html+curves.map((s,i)=>'<div style="border-left:4px solid '+colors[i]+';padding-left:.6em;margin:.6em 0"><b>'+safe(s.name)+'</b> · '+Math.round(Math.max(...arr(s.whp)))+' whp<div class="muted">'+s.avg+' avg hp at '+s.lo+'–'+s.hi+' rpm · '+s.temp+' °C · '+s.baro+' kPa<br>Shifts '+arr(s.shifts).join(' / ')+' rpm</div></div>').join('')+nameBox
  }
  const toolDrawing=()=>{
   const index=rows.indexOf(r)
   const steel='url(#steel10)'
   const w=(x,y,l)=>'<g transform="translate('+x+' '+y+')"><path d="M0 0H'+l+'" stroke="#758b95" stroke-width="10"/><path d="M0 -2H'+l+'" stroke="#e6edef" stroke-width="4"/><path d="M-14 -4L-1 -2 2 4-8 10Q8 16 12 0Q11 -15 -8 -12Z" fill="'+steel+'"/><circle cx="'+l+'" cy="0" r="11" stroke="'+steel+'" stroke-width="6" fill="#19292e"/></g>'
   const driver='<path d="M58 54H226" stroke="'+steel+'" stroke-width="9"/><path d="M221 35H371Q389 54 371 73H221Z" fill="#cb402a"/><path d="M236 39V69M248 39V69M356 39V69" stroke="#721e1a" stroke-width="7"/>'
   const cordless='<path d="M152 16H271L312 34V67L259 76L283 131H197L209 75L152 68Z" fill="#cc422d"/><path d="M95 32H153V60H95ZM178 127H295V148H178Z" fill="'+steel+'"/><path d="M180 24H239V66H180ZM246 32H293M246 44H293M246 56H293" stroke="#1a2427" stroke-width="6" fill="#293a40"/>'
   const ratchet='<path d="M76 73H339" stroke="'+steel+'" stroke-width="19"/><path d="M245 73H375" stroke="#c44c32" stroke-width="29" stroke-linecap="round"/><circle cx="78" cy="73" r="32" fill="'+steel+'"/><circle cx="78" cy="73" r="22" fill="#29363a"/><rect x="68" y="63" width="20" height="20" fill="#c6d3db"/>'
   const spanners=[0,1,2,3].map(i=>w(82-9*i,25+34*i,217+i*22)).join('')
   return '<svg viewBox="0 0 440 154" style="width:100%;max-height:19vh;border-radius:8px;margin:1em 0;background:linear-gradient(145deg,#263942,#0d1b22)"><defs><linearGradient id="steel10" x2=".15" y2="1"><stop stop-color="#f7fcff"/><stop offset=".45" stop-color="#899da7"/><stop offset=".8" stop-color="#d5dfe5"/><stop offset="1" stop-color="#576c76"/></linearGradient></defs>'+(index===0?spanners:index<=2?'<g transform="translate(0 24)">'+driver+'</g>':index>=6?cordless:ratchet)+'</svg>'
  }
  const tires500=r&&arr(r.tires500).length>1?'<select id="tires500" aria-label="Choose tires">'+arr(r.tires500).map((t,i)=>'<option value="'+(i+1)+'" '+(t.key===r.key500?'selected':'')+'>'+safe(t.name)+' · '+(t.price?cash(t.price):'Owned')+(t.large?' · Oversize':'')+'</option>').join('')+'</select>':''
  const freight514=app===170&&r?.id
  // Preserve purchase and report indices while grouping them by listing.
  const market080=app===17&&r&&p.i>=2
  const report080=market080&&p.i%2===1
  const listing080=market080&&rows[p.i-1-(report080?1:0)]
  const review080=market080&&rows[p.i-(report080?1:0)]
  const sold080=market080&&r.action==='Sold'
  const switch080=market080&&!sold080&&review080?
    '<button data-market080="'+(p.i+(report080?-1:1))+'">'+(report080?'Back to price':review080.action==='Inspect'?'Inspection '+cash(review080.price):review080.action==='Negotiate'?'Discuss price':'Report')+'</button>':''
  const count514=app===52?rows.filter(x=>x.id).length:app===170&&!rows[0]?.id?0:app===17?Math.floor(rows.length/2):rows.length
  const detail=app===46&&r?log806():r?`<div class="tag">${safe(r.spec)}</div><div class="title">${safe(r.name)}</div>
   ${app===17?"":app===47?sheet900():app===48?arr(p.goals900).map(g=>'<div class="datum7"><b>'+safe(g.title)+'</b> '+safe(g.detail)+'</div>').join(''):app===53?toolDrawing():app>=49?"":app===39||app===40?atlas7(app,p.i):app===24?livery(p.finish600):r.preview440||geo500[r.mesh]&&(app===21||app===22)?"":diagram(app,p.i)}
   ${r.preview440||geo500[r.mesh]&&(app<=2||app===21||app===22||app>=52)?'<canvas></canvas><div class="tag">Drag to rotate &nbsp; / &nbsp; Scroll to zoom</div>':''}
   ${tires500}<div class="muted">${safe(r.tip)}</div>${arr(report080?listing080?.lines:r.lines).filter(t=>t!==r.tip&&t!==r.spec).map(t=>'<div class="datum7">'+safe(t)+'</div>').join('')}
   <div class="flex checkout5" style="flex-wrap:wrap"><div class="grow title">${r.price?cash(r.price):''}</div>${r.used500?'<button data-trade="used500">Used '+cash(r.used500)+'</button>':''}${r.sell500&&r.action!=='Sell'?'<button data-trade="sell500">Sell '+cash(r.sell500)+'</button>':''}${app===51&&r.action==='Adjust'?'<button data-step900="-1">−</button><button data-step900="1">+</button>':''}${switch080}${market080&&!sold080?'<button data-app="40">Visit seller</button>':''}${app===40&&r.action?'<button data-seller069>Set GPS</button>':''}${freight514&&r.canHold514?'<button style="border:1px solid #68918f;color:#91e6d6" data-freight514="hold514" data-id="'+Number(r.id)+'">Switch to pickup at Alder</button>':''}${freight514&&r.method514?'<button class="act" data-freight514="'+safe(r.method514)+'" data-id="'+Number(r.id)+'">'+safe(r.action)+'</button>':r.action&&!sold080&&(!report080||r.action!=='Fully checked')?'<button class="act'+(/^(Selected|Equipped|Assembled|Installed|Fitted|Owned|Locked|In progress|Active|Unavailable)$/.test(r.action)?' still119':'')+'" data-use>'+safe(app===52&&r.action==='Recover'?'Move to shelf':r.action)+'</button>':''}</div>`:app===56?'<div class="title">Your rack is empty</div><p class="muted">Order a project motor in Engines to work beside the Barstow.</p><button data-app="12">Engines</button>':wheelPage?(p.filter500?.mode==='Sell'?'Store both takeoffs on the wheel rack to offer them for sale.':'No matches. Try Reset or change the selected axle.'):'Nothing here yet'
  const ordered=rows.map((x,i)=>({x,i})).filter(({x,i})=>app===52?x.id||x.none119:app===17?(!i||i%2===1):!shopping||aisle501===all501||category501(x)===aisle501)
  // Sort the shelf by airflow, retaining the purchase index in the saved catalog.
  if(app===57)ordered.sort((a,b)=>!a.i||!b.i?a.i-b.i:parseInt(a.x.spec,10)-parseInt(b.x.spec,10))
  const groups={1:'Hardware',5:'Tires & suspension',14:'Brakes & launch',19:'Manual ratios',25:'Automatic shifts',29:'Boost by gear',33:'Progressive nitrous'}
  const items=ordered.map(({x,i})=>(app===51&&groups[i+1]?'<div class="pitSection">'+groups[i+1]+'</div>':'')+'<button data-row="'+(i+1)+'" class="'+(r===x||listing080===x?'sel':'')+'">'+((app>=57||wheelPage||shopping)&&x.price?'<span class="cost112">'+cash(x.price)+'</span>':'')+safe(app===17&&x.action==='Sold'?'Sold / '+x.name:app===8?x.event+' · '+fixed(x.elapsed,3)+'s':x.name)+'<div class="tag">'+safe(app===8?x.date:x.spec)+'</div></button>').join('')
  const body=tabs350(p)+(directory?categoryIndex501(rows):app===63?fuelPage210(p):!app&&p.learn210?hub210(p):app===62?dynoLab(p.lab130||{}):app===61?fiPanel(p.efi120):app===60?marketBody():!app?(stock.length?catalogHome(p):home(p)):`${wheelPage?wheelHeader(p):shopping?crumb501:""}<div class="flex" ${wheelPage||shopping?'style="display:none"':''}><div class="title grow">${app===17?"Private listings":titles[app]}</div>${app===17?(!market080?'<button data-app="40">Visit sellers</button>':''):app===40?'<button data-app="17">MotorMart</button>':app===18?'<button data-app="17">Find a project</button>':app===51?'<button data-app="8">Run book →</button>':''}${merch&&!wheelPage&&!shopping?'<input id="filter" type="search" placeholder="Search">':''}<span class="tag">${count514} ${app===17?"listings":app===170?(count514===1?"order":"orders"):(count514===1?"item":"items")}</span></div>
   <div class="split ${app>=57?'induction112':''} ${[29,33,34,35,36,37,44,45,46].includes(app)?'paper7':''}"><div class="items">${items}</div><div class="empty112" hidden></div><div class="detail">${app===8?analysis(rows,r):app===9&&r?planner(r):detail}</div></div>`)
  node.innerHTML=`<style>${css}${style7}
#sd5 .store119{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:.5em}
#sd5 .shop119:not([hidden]){display:flex;flex-direction:column;gap:.62em}
#sd5 .shop119>h3{font-size:1em;color:#ffbf77;margin:.35em 0 0}
#sd5 .page210 .store119 button{padding:.62em .7em;gap:.6em;min-height:3.9em;line-height:1.22}
#sd5 .page210 .store119 small{font-size:.8em}
#sd5 .store119 svg{width:1.6em;height:1.6em;flex:none}
#sd5 .store119 span{min-width:0}
#sd5 .act.still119{background:#2b4147;color:#bcd3d3}
#sd5 .items .tag,#sd5 .page210 button small,#sd5 .tool350 small{font:400 .88em/1.35 "Segoe UI",sans-serif;text-transform:none;letter-spacing:0}
#sd5 .grid501{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:1em;align-items:start}
#sd5 .grid501 section{border:1px solid #364a50;background:#19292f;border-radius:.6em;padding:0 .5em .4em}
#sd5 .grid501 h3{display:flex;align-items:center;gap:.75em;color:#ffbf7a;font:650 .93em/1.4 Consolas,monospace;text-transform:uppercase;letter-spacing:.06em;padding:.9em .6em;margin:0}
#sd5 .grid501 h3 svg{width:1.62em;height:1.62em}
#sd5 .grid501 button{border-top:1px solid #31454b;border-radius:.18em;width:100%;min-height:3.24em;padding:.62em .58em;font-weight:600;gap:.45em}
#sd5 .grid501 button:hover,#sd5 .grid501 button:focus-visible{color:#ffcd93;background:#2d464d}
#sd5 .grid501 button span:last-child{font-size:1.35em;color:#83dacc}
#sd5 .qty501{font:normal .94em Consolas,monospace;color:#9fb7bf}
#sd5 .trade501 button,#sd5 .head501 button,#sd5 .crumb501 button{background:#21363d;color:#9de2d6;font-weight:600}
#sd5 .trade501 button:hover,#sd5 .head501 button:hover,#sd5 .crumb501 button:hover{background:#30454b;color:white}
#sd5 .head501 input{width:19em}
#sd5 .crumb501{flex-wrap:wrap;gap:.6em}
#sd5 .crumb501 .title{font-size:1.28em}
#sd5 .crumb501 input{width:12em}
#sd5 .links501{padding:.5em 0}
#sd5 .links501 small{color:#a3bdc2}
@media(max-aspect-ratio: 3/2){#sd5 .grid501{gap:.55em}#sd5 .grid501 button{font-size:.96em}#sd5 .head501 input{width:13em}}
@media(max-aspect-ratio: 5/4){#sd5 .grid501{grid-template-columns:repeat(2,minmax(0,1fr))}}
#sd5 #group500{background:#0d2025;border:1px solid #426165;padding:.48em;color:#eff6f7;font:inherit;border-radius:.3em}
#sd5 #tires500{background:#101e24;color:#eee;border:1px solid #426165;padding:.46em;width:100%;font-size:.96em;border-radius:.4em}
#sd5 .wheelHeader{display:grid;gap:.62em}
#sd5 .wheelHeader .title{font-size:1.3em;margin:0}
#sd5 .wheelHeader .sel{background:#ffb761;color:#13252a}
#sd5 .wheelFields{display:grid;grid-template-columns:1.65fr .86fr 1.25fr .74fr .94fr 1.28fr;gap:.35em}
#sd5 .wheelFields form{display:flex;gap:.24em;min-width:0}
#sd5 .wheelFields select,#sd5 .wheelFields input{font:inherit;font-size:.92em;min-width:0;width:100%;background:#0c191e;border:1px solid #4a686a;color:#edf2f2;border-radius:.3em;padding:.45em}
#sd5 .wheelPage{font-size:.93em;flex-wrap:wrap}
#sd5 .wheelPage label{display:flex;align-items:center;gap:.35em}
#sd5 .wheelPage input{width:1em;height:1em;accent-color:#ecb564}
#sd5 .wheelPage button:disabled{opacity:.4}
#sd5 .wheelHeader~.split .detail{padding:1em}
#sd5 .wheelHeader~.split .title{font-size:1.18em}
#sd5 .wheelHeader~.split canvas{height:min(23vh,15em);display:block}
#sd5 .wheelHeader~.split .detail{padding:.7em 1em}
#sd5 .wheelHeader~.split .detail .title{margin:.25em 0}
#sd5 .detail canvas+.tag{display:flex;gap:.75em;align-items:center;justify-content:center;margin:.3em 0}
#sd5 .detail canvas+.tag button{margin:0!important;border:1px solid #58ae9d}
#sd5 .detail .muted{margin:.4em 0;line-height:1.35}
#sd5 .wheelHeader~.split .detail .checkout5{padding-top:.5em;margin:.45em 0 0}
#sd5 .nav210{height:100%;display:flex;flex-direction:column;gap:.35em}
#sd5 .nav210>small,#sd5 .page210 article>small{color:#87decb;letter-spacing:.12em;text-transform:uppercase;font:700 .83em Consolas,monospace;margin:1.2em .7em .4em}
#sd5 .nav210 button{padding:.64em .6em}
#sd5 [hidden]{display:none!important}
#sd5 .tool350,#sd5 .owned350{background:#192a31;padding:.72em 1em;margin:.35em 0;border-radius:.45em}
#sd5 .tool350{display:flex;align-items:center;justify-content:space-between;gap:1em}
#sd5 .tool350 small{display:block;color:#b5c9d0}
#sd5 .tool350 button,#sd5 .owned350 summary{cursor:pointer;color:#ffc074;flex-shrink:0}
#sd5 .tool350 button{background:#303f42}
#sd5 .tabs350{display:flex;gap:.5em;flex-wrap:wrap}
#sd5 .tabs350 button,#sd5 .bar [data-back350]{background:#20353b;font-size:.9em}
#sd5 .tabs350 button.sel{background:#34505a}
#sd5 .tabs350 button:hover,#sd5 .tool350 button:hover,#sd5 .bar [data-back350]:hover{background:#40565b}
#sd5 .page210 .findParts{flex:none}#sd5 .page210 .findParts>*+*{margin-top:.55em}
#sd5 .page210 .findParts .catalogList{display:grid;grid-template-columns:1fr 1fr;gap:.5em}
#sd5 .marketTop select{min-width:0;font:inherit;font-weight:600;background:#20353b;color:white;padding:.52em}
#sd5 .page210 .project350{grid-template-columns:repeat(3,minmax(0,1fr))}
#sd5 .results350:empty{display:none}
#sd5 .tool350 b{font-size:1.02em}
#sd5 .page210 #parts350{width:100%}
#sd5 .tail210{margin-top:auto;padding-top:.65em;border-top:1px solid #385056}
#sd5 .work511{display:flex;flex-direction:column;gap:1.17em;min-width:0}
#sd5 .work511 .heading210{line-height:1.12}
#sd5 .handoff512{display:flex;align-items:center;gap:.75em;background:#203238;border-radius:.5em;padding:.8em 1em}
#sd5 .handoff512 .rival511{flex:1}
#sd5 .handoff512 button{border:1px solid #719094;font-weight:600;padding:.75em 1.1em}
#sd5 .handoff512 button.pay512{background:#ffb35c;color:#121b1f;border-color:#ffb35c}
#sd5 .handoff512 button.pay512:hover{background:#ffce93;color:#121b1f}
#sd5 .work511 p{color:#b6cacf;line-height:1.5;margin:.85em 0 0}
#sd5 .split511,#sd5 .jobs511{display:grid;gap:.74em;grid-template-columns:repeat(2,minmax(0,1fr))}
#sd5 .jobs511{grid-template-columns:repeat(auto-fit,minmax(16em,1fr))}
#sd5 .label511{display:flex;align-items:center;justify-content:space-between;line-height:1.4;font-size:1.24em;font-weight:650;margin-bottom:.55em}
#sd5 .label511 button{color:#8fdfcc;font-size:.8em;gap:.45em;padding:.32em .45em}
#sd5 .work511 .entry511{background:#1c2c32;border:1px solid #31454c;gap:1em;min-height:5.25em;padding:.85em 1.02em}
#sd5 .entry511 svg:first-child,#sd5 .race511>svg{width:1.7em;height:1.7em;flex:none;color:#86d8c4}
#sd5 .entry511>svg:last-child,#sd5 .offer511 svg{width:1.15em;color:#88a6ac}
#sd5 .copy511{font-size:1.1em;font-weight:620;flex:1;line-height:1.2}
#sd5 .copy511 span,#sd5 .rival511 span,#sd5 .customer511 span{display:block;color:#b0c6cb;font-weight:400;font-size:.85em;margin-top:.3em}
#sd5 .jobs511 b{display:flex;gap:.58em;align-items:center;font-weight:650}
#sd5 .jobs511 b svg:first-child{width:1.32em;height:1.32em}
#sd5 .jobs511 .entry511{align-items:flex-start;gap:.2em}
#sd5 .jobs511 .entry511>svg{align-self:center}
#sd5 .jobs511 .copy511 span{margin-top:.44em}
#sd5 .work511 .current511{background:#273638;border-color:#596058;box-shadow:inset .2em 0 #ffb661}
#sd5 .current511:disabled{opacity:.9!important}#sd5 .say511{color:#e3eae8!important;margin:.25em 0;white-space:normal}#sd5 .current511 b svg:first-child,#sd5 .status511{color:#ffbf76}
#sd5 .status511{display:block;font-size:.8em;font-weight:600;margin-top:.24em}
#sd5 .work511 .offer511{width:100%;border-radius:0;display:grid;grid-template-columns:14em 1fr auto 1.2em;gap:1em;padding:.64em .82em;border-top:1px solid #31454c;min-height:3.95em}
#sd5 .customer511{font-weight:650;font-size:1.03em}
#sd5 .offer511 b{color:#8fe0c6;white-space:nowrap;font-weight:630}
#sd5 .brief511{color:#c5d6d9;line-height:1.3;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}
#sd5 .race511{display:flex;align-items:center;gap:1em;padding:1.2em;background:#1d2e33;border-radius:.5em}
#sd5 .rival511{flex:1;line-height:1.2}
#sd5 .rival511 span{font-size:.93em}
#sd5 .race511 .challenge511{padding:.78em 1em;border:1px solid #886642;color:#ffbf76;font-weight:650}
#sd5 .work511 button:disabled{opacity:.65;cursor:default}
#sd5 .work511 button:not(:disabled):hover,#sd5 .work511 button:focus-visible{background:#30464b;border-color:#86d8c4;color:white}
#sd5 .work511 button:focus-visible{outline:2px solid #86d8c4;outline-offset:1px}
#sd5 .page210{display:flex;flex-direction:column;gap:1em;line-height:1.4}
#sd5 .page210 h3,#sd5 .page210 p{margin:.18em 0}
#sd5 .page210 h3{font-weight:640;font-size:1.32em}
#sd5 .page210 p{color:#b2c8cc;line-height:1.55}
#sd5 .page210 button{background:#203238;border:1px solid #324950;font-weight:600;padding:.84em .95em}
#sd5 .page210 button svg{color:#89dbc8}
#sd5 .page210 button small{display:block;font-weight:400;color:#b6c9cd;margin-top:.24em;font-size:.91em}
#sd5 .page210 button:hover,#sd5 .page210 button.sel{background:#2d464a;border-color:#78b2a9;color:#ffca8b}
#sd5 .page210 button:disabled{opacity:.52}
#sd5 .heading210{font-size:2em;font-weight:730;letter-spacing:-.025em}
#sd5 .blue210{background:linear-gradient(110deg,#253b42,#13272c);border:1px solid #3c5056;border-radius:.6em;position:relative;overflow:hidden;padding:1.3em 1.6em;isolation:isolate}
#sd5 .blue210>.heading210{max-width:57%;overflow-wrap:anywhere}
#sd5 .blue210>svg{position:absolute;right:1.5%;width:44%;top:50%;transform:translateY(-50%);z-index:-1}
#sd5 .blue210 button{padding:.39em .8em;margin-top:.7em;color:#ffca8b;background:#112125}
#sd5 .page210 article{padding:1.1em 1.5em;background:#1b2a30;border-radius:.4em;border-left:3px solid #efad5f}
#sd5 .page210 article>small{margin:0;color:#ffbd76}
#sd5 .tiles210,#sd5 .cols210,#sd5 .mail210{display:grid;grid-template-columns:1fr 1fr;gap:.8em}
#sd5 .tiles210 button{min-height:4.6em}
#sd5 .tiles210 svg{height:2em;width:2em}
#sd5 .quick210{display:flex;align-items:center;gap:.55em;flex-wrap:wrap}
#sd5 .quick210 button{padding:.6em .8em}
#sd5 .plan210 .quick210{margin:.75em 0}
#sd5 .quick210 .sel{box-shadow:none}
#sd5 .dir210{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:1em}
#sd5 .dir210 h3{font-size:1.02em;color:#ffbf77;margin:0 0 .52em}
#sd5 .dir210 button{padding:.49em .76em;width:100%;background:#19282e;border:0;margin:.16em 0}
#sd5 .dir210 [hidden]{display:none}
#sd5 .mail210{grid-template-columns:36% 1fr;align-items:start}
#sd5 .mail210 button,#sd5 .levels210 button,#sd5 .cols210 button{width:100%;margin:.68em 0}
#sd5 .cols210 p{min-height:3.6em}
#sd5 .cols210 button{margin:.42em 0;padding:.54em .7em}
#sd5 .cols210 button{justify-content:space-between}
#sd5 .cols210 strong{color:#ffca8b;white-space:nowrap}
#sd5 .tank210{height:.64em;background:#35494e;border-radius:.4em;overflow:hidden}
#sd5 .tank210 i{display:block;height:100%;background:#74d9c1}
#sd5 .mail210 p{white-space:pre-line}
@media(max-aspect-ratio:4/3){#sd5 .dir210{grid-template-columns:1fr 1fr}#sd5 .blue210>svg{width:35%}}

#sd5 .probe2000{opacity:0;cursor:crosshair}
#sd5 .probe2000:hover{opacity:1;stroke:#101c21;stroke-width:1px}
#sd5 .logDiff{background:#102228;border:1px solid #385158;border-radius:6px;padding:.7em 1em;margin:.65em 0}
#sd5 .logDiff summary{color:#e4ece9;cursor:pointer;font-weight:600}
#sd5 .logDiff .flex{border-top:1px solid #2c4148;margin-top:.5em;padding-top:.4em}
#sd5 .pitSection{font-size:.84em;letter-spacing:.12em;text-transform:uppercase;padding:1em .7em .45em;color:#81dfcb}
#sd5 .fiPage{display:flex;flex-direction:column;gap:1em;overflow:auto;height:100%;min-height:0}
#sd5 .fiStrip{display:grid;grid-template-columns:repeat(5,1fr);border:1px solid #475d61;border-radius:6px;padding:1.1em;background:#122428}
#sd5 .fiStrip>div{padding-left:1em;border-left:2px solid #72d3b9}
#sd5 .fiStrip strong{font:600 1.7em Consolas,monospace;display:block;color:#e4f6f5}
#sd5 .fiStrip small{font-size:.85em;text-transform:uppercase;letter-spacing:.07em;color:#a2bebb}
#sd5 .fiMain{display:grid;grid-template-columns:minmax(15em,34%) 1fr;gap:1em;flex:1;min-height:19em}
#sd5 .fiCheck,#sd5 .fiWork{border:1px solid #33454d;border-radius:6px;padding:1.1em;line-height:1.65;background:#1c292e;overflow:auto}
#sd5 .fiCheck>div{padding:.19em 0}
#sd5 .fiStart button{background:#f2b469;color:#142026;width:100%;justify-content:center;font-weight:700;margin-top:.7em}
#sd5 .fiLine,#sd5 .fiStep{display:flex;justify-content:space-between;align-items:center;gap:.55em}
#sd5 .fiLine{border-top:1px solid #405156;padding:.52em 0}
#sd5 .fiWork p{color:#b9c9ce;font-size:.95em;line-height:1.4}
#sd5 .fiStep b{min-width:3.6em;text-align:center;font:600 1.08em Consolas,monospace}
#sd5 .fiStep button{padding:.4em .62em}
#sd5 .fiGrid,#sd5 .fiLog{display:grid;grid-template-columns:1fr 2fr 1fr 2fr;align-items:center;gap:.75em;font-size:.9em;margin:1em 0}
#sd5 .fiLog{grid-template-columns:repeat(7,1fr);font-family:Consolas,monospace;border-bottom:1px solid #3c494e}
#sd5 .last220 .quick210{margin-top:.8em}#sd5 .last220 h3{margin:.6em 0 .3em}#sd5 .timing220{display:grid;grid-template-columns:repeat(3,1fr);gap:8px;margin:14px 0}#sd5 .timing220 section{border-left:3px solid #e98739;padding-left:12px}#sd5 .timing220 h3{margin:5px 0;font:700 clamp(16px,1.45vw,28px) monospace}#sd5 .timing220 b{font:600 14px monospace}#sd5 .progress220 section{display:grid;grid-template-columns:24px 1fr auto;align-items:center;gap:8px;padding:10px 12px;border-bottom:1px solid #8099a655}#sd5 .progress220 .complete>b{color:#188271}#sd5 .fiPage button:disabled{opacity:.42;cursor:default}</style><div class="shell"><div class="bar"><div class="redlineWord">REDLINE</div>${app||view210!=='home'?'<button data-back350>← Back</button>':''}<div class="tag grow">1.1.8 &nbsp; / &nbsp; ${safe(p.time||"Garage systems")}</div><div class="cool">● &nbsp; ${safe(p.rep)} REP</div><div>${cash(p.cash)}</div><button data-close>Close ×</button></div>
   <div class="rail">${rail210(p)}</div><div class="body">${body}</div>
   <div class="foot"><div class="grow ${p.message?'hot':''}">${safe(app===60&&p.message?readable(p.message):p.message||p.shop||p.project||'Project garage')}</div>Esc &nbsp; ${app||view210!=='home'?'Back':'Close'}</div></div>`
  const find=x=>node.querySelector(x)
  if(find('#search210')&&directoryQuery){
   find('#search210').value=directoryQuery
   find('#search210').dispatchEvent(new Event('input',{bubbles:true}))
  }
  if(prior){
   const box=find('#parts350,#search805')
   if(box&&prior.text){box.value=prior.text;box.dispatchEvent(new Event('input',{bubbles:true}))}
   find('.body').scrollTop=prior.y
  }
  find('.rail .sel')?.scrollIntoView({block:'nearest'})
  if(app===60){find('#marketSearch').value=term;drawMarket(changed)}
  if(wheelPage){
   const tire=find('#tires500')
   if(tire)tire.onchange=()=>send('tire500',p.quote500*1000+Number(tire.value))
   const form=find('[data-wquery]')
   if(form){
    const search=form.querySelector('input')
    search.value=p.filter500.query||''
    form.onsubmit=e=>{e.preventDefault();wheelSend({query:search.value.trim()})}
    for(const box of node.querySelectorAll('[data-wfilter]'))box.onchange=()=>wheelSend({[box.dataset.wfilter]:box.type==='checkbox'?box.checked:box.value})
   }
  }
  if(directory){
   const field=find('#index501')
   field.value=indexQuery501;narrow501()
   field.oninput=()=>{indexQuery501=field.value;narrow501()}

  }

  if(find('#group500')){
   const sel=find('#group500')
   sel.value=group500
   sel.onchange=()=>{group500=sel.value;filter()
    const first=[...node.querySelectorAll('[data-row]')].find(b=>b.style.display!=='none')
    if(first&&!first.classList.contains('sel'))send('row',first.dataset.row)
   }
  }
  if(find('#filter')){find('#filter').value=query;filter()}
  if(find('.items')){
   find('.items').scrollTop=scroll
   find('.items .sel')?.scrollIntoView({block:'nearest'})
  }
  render=()=>show(p)
  if(shopping&&changed){
   const dest=pending501
   pending501=null
   if(dest&&dest.id===app)return browse501(dest.name)
   if(prior?.row501&&aisle501&&prior.row501!==p.i&&rows[prior.row501-1])return send('row',prior.row501)
  }
  const canvas=app!==60&&find('canvas')
  if(canvas&&!find('.detail')?.hidden){
   canvas.dataset.part=r.mesh||''
   showroom440(canvas,r.preview440,geo500[r.mesh],r.wheel500)
  }
 }
 node.onclick=e=>{
  const b=e.target.closest('button')
  if(!b)return
  e.stopPropagation()
  if(app===17&&b.dataset.market080)return send('row',Number(b.dataset.market080))
  if(app===40&&b.hasAttribute('data-seller069'))return send('route069',desk.i)
  if(app===170&&['hold514','resume514','skip514'].includes(b.dataset.freight514)){
   if(!b.disabled&&!node.querySelector('.detail')?.hidden)return send(b.dataset.freight514,b.dataset.id)
   return
  }
  if(b.dataset.shop501){
   pending501={id:Number(b.dataset.shop501),name:b.dataset.aisle501}
   return send('app',pending501.id)
  }
  if(b.dataset.aisle501)return browse501(b.dataset.aisle501,'',indexQuery501)
  if(b.dataset.offers501)return browse501(all501,b.dataset.offers501)
  if(b.hasAttribute('data-categories501')||Number(b.dataset.app)===app&&menus501[app])return home501()
  if(b.dataset.wmode)return wheelSend({mode:b.dataset.wmode},true)
  if(b.dataset.wpage)return wheelSend({page:desk.page500.page+Number(b.dataset.wpage)})
  if(b.dataset.trade||b.hasAttribute('data-use')&&desk.quote500&&[1,21,22,23].includes(app)){
   if(!b.disabled&&!node.querySelector('.detail')?.hidden){
    b.disabled=true
    send(b.dataset.trade||'buy500',desk.quote500)
   }
   return
  }
  if(b.hasAttribute('data-more350'))return openMarket('',0,node.querySelector('#parts350,#search210').value)
  if(b.hasAttribute('data-back350'))return back350()
  if(b.dataset.view210){
   if(b.closest('.rail'))trail.length=0
   if(b.dataset.view210==='all')directoryQuery=''
   if(app){pending210=b.dataset.view210;send('app');return}
   view210=b.dataset.view210;show({...desk,message:null,workView512:false});return
  }
  if(b.dataset.deliver512||b.dataset.return512){
   for(const action of node.querySelectorAll('.handoff512 button'))action.disabled=true
   send(b.dataset.deliver512?'deliver512':'return512',b.dataset.deliver512||b.dataset.return512)
   return
  }
  if(b.dataset.offer511!=null){b.disabled=true;send('offer511',b.dataset.offer511);return}
  if(b.dataset.route290!=null){b.disabled=true;send('route290',b.dataset.route290);return}
  if(b.dataset.order340!=null){b.disabled=true;send('order340',b.dataset.order340);return}
  if(b.dataset.equip290!=null){b.disabled=true;send('equipment290',b.dataset.equip290);return}
  if(b.dataset.goal210!=null){goal210=Number(b.dataset.goal210);render();return}
  if(b.dataset.read210){mail210=Number(b.dataset.read210);send('read210',mail210);return}
  if(b.dataset.help210){send('help210',b.dataset.help210);return}
  if(b.dataset.fuel210){b.disabled=true;send('fuel210',b.dataset.fuel210);return}
  if(b.dataset.axis130){feet130=b.dataset.axis130==='feet';render();return}
  if(b.dataset.source130){source130=b.dataset.source130;left130=1;right130=0;render();return}
  if(b.dataset.slip130!=null){send('pinSlip',b.dataset.slip130);return}
  if(b.dataset.tab120!=null){fiTab=Number(b.dataset.tab120);render();return}
  if(b.dataset.fi){send(b.dataset.fi==='refresh'?'refresh':'fi_'+b.dataset.fi,b.dataset.inc);return}
  if(b.dataset.fit){const v=stock[Number(b.dataset.fit)-1];if(v)return openMarket(v.r.department,v.id)}
  if(b.hasAttribute('data-wide350'))return openMarket('',0,term)
  if(b.dataset.dept!=null)return openMarket(b.dataset.dept)
  if(b.dataset.stock){
   const id=Number(b.dataset.stock)
   if(app===0)return openMarket('',id,node.querySelector('#search805,#search210,#parts350')?.value||'')
   chosen=id
   node.querySelector('.foot .grow').textContent=desk.project||'Performance parts'
   drawMarket()
   return
  }
  if(b.hasAttribute('data-pin')||b.hasAttribute('data-unpin')){
   pin=b.hasAttribute('data-unpin')||pin===chosen?0:chosen
   drawMarket()
   return
  }
  if(b.dataset.order){
   if(app!==60||b.disabled||Number(b.dataset.order)!==desk.marketVersion*1000+chosen)return
   b.disabled=true
   send(b.dataset.alder510?'pickup510':'order',b.dataset.order)
   return
  }
  if(b.hasAttribute('data-close'))send('close')
  if(b.dataset.metric900!=null){node.dataset.metric900=b.dataset.metric900;send('refresh')}
  if(b.hasAttribute('data-name900')){
   const val=node.querySelector('#s900name').value.trim().replace(/[^a-zA-Z0-9 ._+-]/g,'').slice(0,48)
   if(val)window.bngApi.engineLua("if shadetree_workshop then shadetree_workshop.computer('rename','"+val+"') end")
  }
  if(b.dataset.step900)send('use',Number(b.dataset.step900))
  if(b.hasAttribute('data-use')&&!node.querySelector('.detail')?.hidden)send('use')
  if(b.dataset.app!=null){
   const id=Number(b.dataset.app)
   if(marketSections[id]&&stock.length)return openMarket(marketSections[id])
   send('app',id)
  }
  if(b.dataset.row){other=0;send('row',b.dataset.row)}
 }
 node.oninput=e=>{
  if(e.target.id==='parts350'||e.target.id==='search210'){
   const q=e.target.value.trim().toLowerCase()
   const xs=q?matches(stock,q):[]
   const results=node.querySelector('.findParts'),shop=e.target.id==='parts350'
   results.hidden=!q
   const matches501=suggestions501(q)
   const ok=i=>!desk.truck700||truckApps.has(i)
   const hit=(label,tags)=>q&&find119(label+' '+tags,q)
   const tasks=[['equipment','Shop equipment',53,'diagnostic tools probes motor oil water coolant antifreeze jugs bottles jack lift hoist charger '+arr(desk.learn210?.garage290?.tools350).map(t=>t.name).join(' ')],['local','Work',4,'performance jobs customers work orders'],['trips','Trips',39,'map directions gps destinations pickup swap meet'],['racing','Racing',3,'dragway race rival friday night timeslips'],['mail','Inbox',6,'letters job notices'],['help','Help & controls',27,'apprentice guidance field guide']]
   const links=tasks.filter(([k,label,i,tags])=>(!desk.truck700||['mail','help'].includes(k))&&hit(label,tags)).map(([k,label,i])=>pick210(k,label,i))
   const listed=new Set(groups7.flatMap(g=>g[1]))
   const deep=[...new Set(shop?[...listed,...extraPages]:extraPages)].filter(i=>ok(i)&&hit(titles[i],aliases112[i]||'')).map(jump)
   const limit=shop?14:6
   results.innerHTML=(shop&&links.concat(deep).length?'<div class="quick210">'+links.concat(deep).join('')+'</div>':'')+matches501+(xs.length?'<div class="catalogList">'+listings(xs.slice(0,limit),0)+'</div>'+
    (xs.length>limit?'<button data-more350>See all '+xs.length+' matching parts →</button>':''):
    shop&&!matches501&&!links.length&&!deep.length?'<p>No matching parts. Try a shorter or more general name.</p>':'')
   if(shop){const rest=node.querySelector('.shop119');if(rest)rest.hidden=!!q;return}
   directoryQuery=e.target.value
   let n=0
   node.querySelectorAll('.dir210 section').forEach(group=>{
    let count=0
    group.querySelectorAll('button').forEach(b=>{
     b.hidden=!!q&&!hit(b.textContent+' '+group.querySelector('h3').textContent,aliases112[b.dataset.app]||'')
     if(!b.hidden)count++
    })
    group.hidden=!count;n+=count
   })
   node.querySelector('.results350').innerHTML=links.concat(deep).join('')
   node.querySelector('#empty210').hidden=!!(n+xs.length+links.length+deep.length+matches501.length)
   return
  }
  if(e.target.id==='rpm130'){move130(+e.target.value);return}
  if(e.target.id==='marketSearch'){
   term=e.target.value
   node.querySelector('.foot .grow').textContent=desk.project||'Performance parts'
   chosen=0;drawMarket(true)
   return
  }
  if(e.target.id==='search805'){
   if(stock.length)return findParts(e.target.value)
   const key=e.target.value.toLowerCase().trim(),grid=node.querySelector('.apps805'),more=node.querySelector('.matches805')
   grid.hidden=!!key;more.hidden=!key
   more.innerHTML=titles.map((t,i)=>i&&(t+' '+(aliases112[i]||'')+' '+(links805.find(k=>k[0]===i)||[]).join(' ')).toLowerCase().includes(key)?jump(i):'').join('')||'No matches. Try parts, paint or race.'
   return
  }
  if(e.target.id==='filter'){
   query=e.target.value
   filter()
  }
 }
 node.onchange=e=>{
  const t=e.target
  if(t.id==='filter'||t.id==='marketSearch'||t.id==='search805'||t.id==='search210')return
  if(t.id==='parts350'||t.id==='index501')return
  if(t.id==='section350')return openMarket(t.value,0,term)
  if(t.id==='rpm130')return
  if(t.id==='curveA'){if(right130===+t.value)right130=left130;left130=+t.value}
  if(t.id==='curveB')right130=+t.value
  if(t.id==='channel130')channel130=t.value
  if(t.id==='comparison')other=Number(t.value)
  if(t.id==='metric')metric=t.value
  if(t.type==='number'){
   const x=Math.max(+t.min,Math.min(+t.max,Number(t.value)||+t.min))
   if(t.id==='gear')gear=x
   if(t.id==='speed')speed=x
   if(t.id==='diam')diam=x
  }
  render?.()
 }
 function back350(){
  if(menus501[app]&&aisle501)return home501()
  if(app){
   restoring=trail.pop()||null
   if(restoring?.app){send('app',restoring.app);return}
   pending210=restoring?.view210||([6,33].includes(app)?'mail':app===53?'equipment':'home')
   send('app');return
  }
  if(view210==='home'){send('close');return}
  view210=({catalog:'parts',orders:'local',friday:'racing'})[view210]||'home'
  show({...desk,message:null,workView512:false})
 }
 const keyDesk=e=>{
  if(!render)return
  const field=e.composedPath?.().find(x=>x.tagName==='INPUT'||x.tagName==='SELECT')||root.activeElement||document.activeElement
  if(field?.id==='index501'&&e.key==='Enter'){
   e.stopImmediatePropagation();e.preventDefault()
   node.querySelector('.head501 [data-aisle501]')?.click()
   return
  }
  if(e.key==='Escape'){
   e.stopImmediatePropagation();e.preventDefault()
   if(field?.type==='search'&&field.value){
    field.value=''
    field.dispatchEvent(new Event('input',{bubbles:true}))
   }else back350()
  }else if(field?.tagName==='INPUT'||field?.tagName==='SELECT')e.stopImmediatePropagation()
 }
 window.addEventListener("keydown",keyDesk,true)
 show.dispose=()=>{
  release512()
  window.removeEventListener('blur',release512)
  window.removeEventListener('focus',resume512)
  window.removeEventListener("keydown",keyDesk,true)
  node.remove();render=null
 }
 return show
}


