// One tile per part. This table says which rows are the same part in another
// size, color, grade or side. A row that matches nothing keeps its own tile.
// Each line: source numbers, name pattern, title, what the choice is called.
// Two choices ("Driver|Red") become two lines of buttons.
const up=s=>s.replace(/^./,c=>c.toUpperCase())
const side=s=>up(s)
const RULES=[
 // Engine
 [[1],/^Tri-County (\d+) vacuum$/,'Tri-County vacuum carburetor',m=>m[1]+' cfm'],
 [[1],/^Basin Flow (\d+) (DP|HP)$/,'Basin Flow double pumper',m=>m[1]+' cfm'+(m[2]==='HP'?' HP':'')],
 [[8],/^(\d+) (vacuum|mechanical)$/,'4V main body',m=>m[1]+' cfm '+m[2]],
 [[8],/^(Long|Short) runner$/,'Intake runners',m=>m[1]],
 [[16],/^West Bay (reusable|race) element$/,'West Bay air filter',m=>up(m[1])],
 [[3],/^(.+)$/,'Camshaft',m=>m[1]],
 [[8],/^(1\.\d+) roller$/,'Roller rocker arms',m=>m[1]+' ratio'],
 [[8],/^(\d+ lb) (dual|race)$/,'Valve spring set',m=>m[1]+' '+m[2]],
 [[13],/^(Intake|Exhaust) valve$/,'Valve',m=>m[1]],
 [[8],/^(\.\d+) steel$/,'Head gasket pair',m=>m[1]+' in'],
 [[4],/^(.+) iron$/,'Iron cylinder heads',m=>m[1]],
 [[4],/^Factory iron$/,'Iron cylinder heads',()=>'Factory'],
 [[4],/^(.+) alloy$/,'Alloy cylinder heads',m=>m[1]],
 [[5],/^(\d{3}) (.+)$/,m=>m[1]+' rotating kit',m=>up(m[2])],
 [[8],/^(Forged I-beam|Light H-beam)$/,'Connecting rod set',m=>m[1]],
 [[13],/^(Factory|Long H-beam) connecting rod$/,'Connecting rod',m=>m[1]],
 [[8],/^Forged (flat|dish) \/ (.+)$/,'Forged piston set',m=>up(m[1])+' top'],
 [[13],/^(Front crank|Rear main) seal$/,'Crankshaft seal',m=>m[1].split(' ')[0]],
 [[8],/^([\d.]+ in) (merge|race)$/,'Header collectors',m=>m[1]+' '+m[2]],
 [[9],/^(Factory|Race) dual exhaust$/,'Dual exhaust',m=>m[1]],
 [[18],/^Apex (\d+) (.+) turbo$/,'Apex turbocharger',m=>m[1]+' mm '+m[2]],
 [[8,17],/^Cascade (6-71|8-71|177)( street kit)?( kit)?$/,'Cascade supercharger kit',m=>m[1]+(m[2]?' street':'')],
 [[15],/^Redline (HP electric|race EFI) pump$/,'Redline EFI pump',m=>/race/.test(m[1])?'Race':'HP'],
 // Cooling, charging and fuel
 [[7],/^High reserve battery$/,'Battery',()=>'80 Ah high reserve'],
 [[7],/^Factory battery$/,'Battery',()=>'55 Ah Group 24'],
 [[20],/^Group 24 battery$/,'Battery',()=>'55 Ah Group 24'],
 [[13],/^Spark plug$/,'Spark plugs',()=>'One'],[[20],/^Spark plugs +\/ +Set of eight$/,'Spark plugs',()=>'Set of eight'],
 [[20],/^Battery ground strap$/,'Battery cable',()=>'Ground'],
 [[20],/^Positive battery cable$/,'Battery cable',()=>'Positive'],
 [[6,20],/^Alternator$/,'Alternator',()=>'Factory'],
 [[20],/^Alternator drive belt$/,'V-belt',()=>'Alternator'],
 [[20],/^V-belt for water pump and fan$/,'V-belt',()=>'Water pump and fan'],
 [[6,20],/^Fixed fan$/,'Engine fan',()=>'Fixed'],
 [[6],/^Clutch fan$/,'Engine fan',()=>'Thermal clutch'],
 [[6],/^(Steel|Underdrive) pulley$/,'Crank pulley',m=>m[1]],
 [[7],/^(Aluminum|Competition|Factory) radiator$/,'Radiator',m=>m[1]==='Factory'?'Copper and brass':m[1]],
 [[20],/^Copper \/ brass radiator$/,'Radiator',()=>'Copper and brass'],
 [[7],/^(Street|Factory) thermostat$/,'Thermostat',m=>m[1]==='Street'?'180 F':'195 F'],
 [[13],/^(Upper|Lower) radiator hose$/,'Radiator hose',m=>m[1]],
 [[6],/^(Street fuel pump|Fuel pump)$/,'Mechanical fuel pump',m=>/^S/.test(m[1])?'High volume':'Factory'],
 [[7],/^(High flow filter|Factory fuel filter|Replacement element)$/,'Fuel filter',m=>({H:'High flow',F:'Factory',R:'Factory element only'})[m[1][0]]],
 [[7],/^(Adjustable|Factory) regulator$/,'Fuel pressure regulator',m=>m[1]],
 // Dress-up. Swatches where the choice is a color.
 [[26],/^(Valve covers|Air cleaner|Intake finish|Header finish), (.+)$/,m=>m[1],m=>up(m[2])],
 [[26],/^(Distributor cap|Plug wires), (.+)$/,m=>m[1],m=>up(m[2])],
 [[26],/^(\w+) spray can$/,'Spray can',m=>m[1]],
 [[27],/^Gas$/,'Fuel at the pump',()=>'Nearest pump'],
 [[27],/^(.+), 5 gal jug$/,'5 gallon fuel jug',m=>m[1]],
 // Driveline
 [[9],/^(4-speed|5-speed) manual$|^(Race 6-speed)$/,'Manual transmission',m=>m[1]||m[2]],
 [[9],/^(3-speed) automatic$|^(Shift-kit 3-speed) automatic$|^(Drag 4-speed) auto$/,'Automatic transmission',m=>m[1]||m[2]||m[3]],
 [[9],/^(Street|High stall) converter$|^(Low|Mid) stall \/ drag 4A$/,'Torque converter',m=>m[1]?m[1]+', 3-speed':m[2]+' stall, drag 4-speed'],
 [[9],/^(Organic|Heavy duty|Ceramic puck) disc$|^(Twin-disc) set$/,'Clutch disc',m=>m[1]||m[2]],
 [[9],/^(Stock|HD) pressure plate$/,'Pressure plate',m=>m[1]],
 [[9],/^(Iron|Light|Billet race) flywheel$/,'Flywheel',m=>m[1]],
 [[9],/^(Open|Locked) carrier$|^(Limited slip|Race limited slip|Welded) ?(differential)?$/,'Differential',m=>m[1]||m[2]],
 [[9],/^([\d.]+) final drive$/,'Ring and pinion',m=>m[1]],
 [[9],/^(Steel|Alloy|HD chromoly) driveshaft$/,'Driveshaft',m=>m[1]],
 // Chassis. One corner is a choice next to the full set.
 [[11],/^(OE|HD|Race|Rally) front springs$/,'Front springs',m=>m[1]],
 [[11],/^(OE|HD|Race|Rally) front dampers$/,'Front dampers',m=>m[1]+' pair'],
 [[20],/^Front (left|right) shock absorber$/,'Front dampers',m=>'OE '+m[1]],
 [[11],/^(OE|HD) rear dampers$/,'Rear dampers',m=>m[1]+' pair'],
 [[20],/^Rear (left|right) shock absorber$/,'Rear dampers',m=>'OE '+m[1]],
 [[11],/^(OE|Quick|Drift) (power )?steering box$/,'Steering box',m=>(m[2]?'Power':'Manual')+'|'+m[1]],
 [[11],/^(OE|HD|Race) front sway bar$/,'Front sway bar',m=>m[1]],
 [[11],/^(Street|Adjustable race) rear sway bar$/,'Rear sway bar',m=>m[1]],
 [[11],/^(OE|HD) leaf springs$/,'Leaf springs',m=>m[1]],
 [[11],/^(Street|Race|Rally|Drag) coilovers$/,'Coilovers',m=>m[1]],
 [[11],/^OE tie rods$/,'Tie rods',()=>'Pair'],[[20],/^Front (left|right) tie rod$/,'Tie rods',m=>side(m[1])],
 [[11],/^OE front hubs$/,'Front hubs',()=>'Pair'],[[20],/^Front (left|right) hub and bearing$/,'Front hubs',m=>side(m[1])],
 [[11],/^(Solid|Drilled race) rotors$/,'Front rotors',m=>m[1]+' pair'],[[20],/^Front (left|right) brake rotor$/,'Front rotors',m=>'Solid '+m[1]],
 [[11],/^(Single|Four) pot front calipers$/,'Front calipers',m=>m[1]+' pot pair'],[[20],/^Front (left|right) brake caliper with slides$/,'Front calipers',m=>'Single pot '+m[1]],
 [[11],/^(OE|Sport|Semi-race|Race) front pads$/,'Front brake pads',m=>m[1]+(m[1]==='OE'?' both sides':'')],[[20],/^Front (left|right) brake pads$/,'Front brake pads',m=>'OE '+m[1]],
 [[11],/^(OE|Sport|Semi-race|Race) rear shoes$/,'Rear brake shoes',m=>m[1]+(m[1]==='OE'?' both sides':'')],[[20],/^Rear (left|right) brake shoes$/,'Rear brake shoes',m=>'OE '+m[1]],
 [[11],/^(OE|Race|Drag) rear drums$/,'Rear drums',m=>m[1]+' pair'],[[20],/^Rear (left|right) brake drum$/,'Rear drums',m=>'OE '+m[1]],
 [[11],/^OE front flex lines$/,'Front brake hoses',()=>'Pair'],[[20],/^Front (left|right) brake hose$/,'Front brake hoses',m=>side(m[1])],
 // Body
 [[23],/^(Driver|Passenger) racing bucket • (\w+)$/,'Racing bucket seat',m=>m[1]+'|'+up(m[2])],
 [[23],/^(Driver|Passenger) seat$/,'Front seat',m=>m[1]],
 [[23],/^(Front|Body-colored front) bumper$/,'Front bumper',m=>/^B/.test(m[1])?'Body-colored':'Chrome'],
 [[23],/^(Rear|Body-colored rear) bumper$/,'Rear bumper',m=>/^B/.test(m[1])?'Body-colored':'Chrome'],
 [[23],/^Race bumper, (front|rear)$/,'Race bumper',m=>side(m[1])],
 [[23],/^(Deck lid|Fiberglass deck lid)$/,'Deck lid',m=>/^F/.test(m[1])?'Fiberglass':'Steel'],
 [[23],/^(Shift light|Sequential shift light)$/,'Shift light',m=>/^Seq/.test(m[1])?'Sequential':'Single'],
 [[23],/^(Front|European front|Rear) license plate$/,'License plate',m=>m[1]],
 [[23],/^(Hood lettering|V8 badge set|Barstow deck badge|RoadSport badge set|TrackSport badge set)$/,'Badges and lettering',m=>m[1].replace(/ (badge )?set$| badge$/,'')],
 [[23],/^(?:(.+) )?ball hitch$/,'Ball hitch',m=>m[1]||'Straight'],
 [[25],/^(Two-post lift|Roller dyno)(, in payments)?$/,m=>m[1],m=>m[2]?'In payments':'Pay now'],
 // Left and right of the same part, wherever they are sold.
 [[20,23],/^(Left|Right) (.+)$/,m=>up(m[2]),m=>m[1]]
]
const seen=new Map()
export function kind185(r){
 const id=r.source+'/'+r.name
 let k=seen.get(id)
 if(k!==undefined)return k
 k=null
 for(const [src,test,title,label] of RULES){
  if(!src.includes(r.source))continue
  const m=test.exec(r.name)
  if(!m)continue
  k={title:typeof title==='function'?title(m):title,label:label(m)}
  break
 }
 // A spare of a tool you have is the same tool.
 if(!k&&r.source===25){const m=/^Second (.+)$/i.exec(r.name);k={title:up((m?m[1]:r.name)).toLowerCase(),show:m?'':r.name,label:''}}
 seen.set(id,k)
 return k
}
const COLORS={red:'#c3161c',orange:'#e2611b',blue:'#1d4fa3',black:'#17181a',silver:'#b9bec4',green:'#1f7a45',gray:'#74797f','rally yellow':'#e8c11c','ivory with red boots':'#e9e1c8'}
export const swatch185=l=>COLORS[String(l).toLowerCase()]
// Group a shelf. Rows with the same title and the same choice are one thing:
// the one on the car and the new one you can buy.
export function tiles185(list){
 const out=[],by=new Map()
 for(const x of list){
  const k=kind185(x.r),key=k?x.r.shelf184+'/'+k.title:null
  let t=key&&by.get(key)
  if(!t){t={key:key||'#'+x.r.source+'/'+x.r.slot,title:k?k.show||k.title:null,rows:[]};out.push(t);if(key)by.set(key,t)}
  if(k?.show)t.title=k.show
  const same=k&&t.rows.find(v=>v.label===k.label)
  if(same){
   // Keep the one with a price in front. The other still says what you have.
   if(!(same.x.r.price>0)&&x.r.price>0){same.also=same.x;same.x=x}else same.also=same.also||x
  }else t.rows.push({label:k?k.label:'',x})
 }
 for(const t of out)if(t.rows.length>1&&t.rows.every(v=>/^\d/.test(v.label)))t.rows.sort((a,b)=>parseFloat(a.label)-parseFloat(b.label))
 return out
}
