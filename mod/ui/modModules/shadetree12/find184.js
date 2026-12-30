// Words a customer might type, matched against the store's own names.
const DEPT={
 efi:'EFI conversion sniper throttle body electronic injection 4v high pressure wideband',
 carb:'Carburetors carb four barrel 4v 4bbl 4 barrel cfm induction',
 intake:'Intakes 4v 4bbl induction manifold',
 fuel:'Fuel systems fuel delivery gasoline gas petrol',
 exhaust:'Exhaust exhaust pipes',
 boost:'Superchargers blower roots supercharger blown boost forced induction compressor',
 turbo:'Turbos turbocharger compressor boost wastegate intercooler 62 76 88',
 nitrous:'Nitrous nitrous n2o nos spray bottle wet shot',
 cams:'Cams & valvetrain valvetrain valve train',
 heads:'Cylinder heads cylinder head top end',
 bottom:'Bottom end short block internals bottom end rotating assembly',
 cooling:'Cooling & belts cooling accessory drive',
 electric:'Ignition & charging electrical charging',
 trans:'Transmissions driveline transmission gearbox',
 gears:'Rear end rear end rear axle rear gears diff differential gear ratio final drive ring pinion',
 launch:'Launch aids drag launch control staging race',
 tires:'Wheels & tires wheels tires tyres rubber',
 chassis:'Chassis chassis suspension steering'
}
// Search works on whole word starts. Joining everything into one string made
// "oil" find coilovers and "gas" find gaskets, while "cam" found nothing.
const words119=s=>String(s||'').toLowerCase().replace(/(\d)[.](?=\d)/g,'$1').match(/[a-z]+|\d+/g)||[]
const index119=s=>{const t=words119(s);return t.flatMap((_,i)=>[t[i],t.slice(i,i+2).join(''),t.slice(i,i+4).join('')])}
const query119=q=>String(q||'').toLowerCase().trim().split(/\s+/).map(w=>w.replace(/[^a-z0-9]+/g,'')).filter(Boolean)
const stem119=w=>w.length>4&&/[^s]s$/.test(w)?w.slice(0,-1):w
const exact119=(tokens,w)=>tokens.includes(w)||tokens.includes(stem119(w))||tokens.includes(w+'s')
const has119=(tokens,w)=>w.length<3?tokens.includes(w):tokens.some(t=>t.startsWith(stem119(w)))
// Bare catalog names such as "Standard" and "As supplied" say what they are.
const kind119={carb:'4V main body',rocker:'rocker arms',spring:'valve springs',rod:'connecting rods',piston:'pistons',gasket:'head gaskets',runner:'intake runners',collector:'header collectors'}
export const name119=r=>{
 const kind=r.source===3?'camshaft':r.source===4?'cylinder heads':r.source===5?'rotating kit':r.source===8?kind119[r.family]:''
 return kind?r.name.replace(/^(As supplied|Standard|Original (beams|pins))$/,'Stock').replace(/ runner$/,'')+' '+kind:r.name
}
const alias119={ringPack:'piston rings',crankshaft:'crankshaft crank rods pistons',chain:'timing set',valve:'heads',plug:'ignition sparkplug tune up',mainsSet:'crankshaft bearings',rodCap:'connecting rod bearings',filter:'air cleaner element',lid:'air cleaner cover',base:'air cleaner',element120:'air filter cleaner',elementRace120:'air filter cleaner',auxIron:'exhaust manifold',auxLong:'long tube headers',auxShort:'short tube headers',u5pipes1:'muffler pipes',u5pipes2:'muffler pipes',auxAlternator:'charging generator',coil120:'ignition distributor',auxFuel:'mechanical high flow gas pump fuel line',auxPump:'gas pump fuel line',m4electricPump2:'electric fuel pump',pushLoose530:'push rods pushrods',cool550CoverSeal:'valve cover gaskets',m4upperHoseFree150:'coolant hoses',m4lowerHoseFree150:'coolant hoses',cool550Wax:'thermostat',conrod:'connecting rods',conrod600:'connecting rods',r6Case1:'671 blower',r6Case2:'871 blower',p5plate:'nitrous 50 75 100 150 shot'}
// Customer vocabulary and parts-counter names. Keep distinct belt drives separate.
Object.assign(alias119,{
 belt:'fanbelt fan belt fan drive waterpump coolant pump v belt vbelt mechanical fan pulley inner rubber drivebelt',
 auxBelt:'generator belt charging belt alternator v belt vbelt outer drivebelt',
 free130ground:'battery cable negative wire terminal ground earth strap battery leads',
 free130positive:'battery positive terminal power starter cable wire battery leads',
 auxAlternator:'charging generator alternator battery charge',
 waterPump:'coolant pump circulation waterpump h2o impeller',m4upperHoseFree150:'upper coolant hose top radiator pipe',
 m4lowerHoseFree150:'lower coolant hose bottom radiator pipe',
 spring:'valve springs valvespring seat pressure',lifter:'tappet tappets lifters hydraulic lifter',
 crankSeal:'crankshaft oil seal',oilPump:'sump lubrication pump',oilFilter:'oilfilter spin on oil canister',
 ringPack:'piston rings compression ring scraper oil control',auxStarter:'starter motor solenoid',
 cb065Seal:'float bowl carb gasket',cb065Jets:'main carburetor jets jetting',
 headSeal:'cylinder head gasket headgasket',sumpSeal:'sump oil pan seal',
 timingSeal:'timing chain cover seal',seal:'intake manifold gasket',
 plug:'sparkplug sparkplugs ignition tune up',u5bearing1:'clutch throw out bearing throwout',
 r80bearing:'hub wheel bearing seal',cool550CoverSeal:'rocker cover gasket valve cover seal',
 cool550Wax:'thermostat thermostat insert stat',auxPump:'gas pump fuel line mechanical fuel pump'
})
export const keywords=(r,shelf)=>{
 const tags=(DEPT[r.department]||'')+' '+(shelf||'')
 return {strong:index119([name119(r),r.spec,alias119[r.mesh],r.source===19?'carb carburetor rebuild':'',r.mesh==='crankSeal'&&r.slot===14?'rms rear main seal':'',r.mesh==='free130ground'?'groundstrap earthlead':'',r.mesh==='r6pad1'?'brakepad':'',r.source===5?r.rod140:'',r.source===3?'cam cams':'',r.family,r.name==='Drag 4-speed auto'?'transbrake trans brake':'',r.name.includes(' DP')?'double pumper':'',r.name.includes('automatic')?'auto transmission':'',r.name.includes('Limited slip')||r.name.includes('limited slip')?'LSD posi':'',r.department==='bottom'&&r.source===5?'stroker short block':'',r.department==='trans'&&r.name.includes('converter')?'torque converter':'',r.department==='launch'&&r.name.includes('Two-step')?'2step limiter':''].join(' ')),
  weak:index119(tags),name:index119(name119(r))}
}
// Keep the original Lua row numbers for quotes, kit links and cart checkout.
export const matches=(rows,q)=>{
 const words=query119(q)
 const pick=test=>rows.filter(x=>words.every(w=>test(x.key.strong,w)||test(x.key.weak,w)))
 // A short word is usually the whole word: gas, oil, cam. Half-typed words still match.
 let result=pick((t,w)=>w.length<4?exact119(t,w):has119(t,w))
 if(!result.length)result=pick(has119)
 if(words.length){
  // Named parts first, then parts that describe themselves that way, then the rest of the department.
  const rank=x=>words.every(w=>exact119(x.key.name,w))?(x.r.repair510?-1:0):words.every(w=>has119(x.key.name,w))?1:words.every(w=>has119(x.key.strong,w))?2:3
  const order=new Map(result.map(x=>[x,rank(x)]))
  result.sort((a,b)=>order.get(a)-order.get(b))
 }
 return result
}
