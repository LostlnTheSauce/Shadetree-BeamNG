const assert=require('node:assert/strict')
const vm=require('node:vm')
const fs=require('node:fs')
const scripts=fs.readFileSync('mod/ui/modModules/shadetree12/race500.js','utf8')
const root={appendChild(c){if(c.id)this[c.id]=c},getElementById(key){return this[key]}}
const c={document:{createElement(){return {}}}}
vm.runInNewContext(scripts.replace('export function race500','function race500'),c)
function show(data) {
 c.race500(root,data)
 const out=root.race500.innerHTML
 assert(!out.includes('undefined')&&!out.includes('NaN')&&!out.includes('<script>'),out)
 return out
}
assert.equal(show(false),'')
assert.match(show({kind:'drag',name:'Test & tune',burn:true,slip:35}),/35 mph slip/)
const pass={kind:'drag',name:'Local bracket',result:'Win',payout:180,entry:60,other:'Mara',dial:16.8,otherDial:16.1,otherET:16.24,otherRT:.231,margin:.119}
assert.match(show(pass),/\+\$180/)
assert.match(show({...pass,kind:'slip',opponent:'Mara',lane:'Left',build:'<script>',quarter:16.85,quarterSpeed:88}),/16.850 s/)
const lap={kind:'lap',name:'WCU',laps:2,t:86.425,label:'GATE 8',range:155,bearing:25,started:true,splits:[26.25,36.11],live:{oilTemp:227,psi:32,coolantTemp:219,brake:487,fade:19,rpm:3100}}
assert.match(show(lap),/1:26.425/)
assert.match(show({...lap,invalid:'Wrong direction'}),/Wrong direction/)
assert.equal(show(false),'')
console.log('PASS race HUD, lap clock / invalidation, payout, time slip, escaped build, cleanup')
const chart={points:"12,12 29,72 82,12",x:29,y:72,gx:82,gy:12}
assert.match(show({...lap,t:59.9998,map:chart}),/1:00.000/)
assert.match(show({...lap,map:chart}),/polygon points="12,12 29,72 82,12"/)
assert.match(show({...lap,qual:true,target:105.4,final:{rank:3,result:"Qualified P3 of 8",elapsed:103.433,payout:190,bonus:60,sponsor:"Westline Fuel"}}),/Westline Fuel/)
assert.match(show({kind:'drag',name:'Alder exhibition',physical:true,rivalId:88,other:"Wes"}),/LIVE AI/)
assert.match(show({kind:'drag',name:'Alder exhibition',physical:true,waiting:true,rivalId:88,other:"Wes"}),/Waiting for the other lane/)
console.log('PASS live lane HUD, podium, club sponsorship, time rollover and track map')

assert.match(show({kind:'drag',phase:'approach',quote:'<script>',target:13.8,rear:74,heat:'Ready'}),/74°C/)
assert.match(show({kind:'drag',phase:'countdown',launch:3200,rpm:2800}),/2800 . 3200 rpm/)
assert.match(show({kind:'drag',phase:'running',shift:6000,rpm:6045,gear:2}),/SHIFT ↑/)
assert.doesNotMatch(show({kind:'drag',phase:'running',shift:6000,rpm:5845,gear:3}),/SHIFT ↑/)
assert.match(show({kind:'slip',lane:'Left',launch:2600,rearTemp:66,burnTime:2.7,entry:60,payout:0}),/2.7 s burnout/)
console.log('PASS tire heat, two-step, shift cue, quote escaping and tuning slip')

const launch={kind:'drag',phase:'approach',name:'Test & tune',align:{x:.56,y:-.2,yaw:.4,pre:true,staged:false}}
assert.match(show(launch),/Move left/)
assert.match(show({...launch,align:{...launch.align,x:0,staged:true}}),/Staged/)
assert.match(show({...launch,pit:{last:13.9,tip:'<script>',goal:'Beat two rivals',reward:225}}),/Beat two rivals/)
assert.match(show({...launch,phase:'running',align:null,sixty:1.82,eighth:7.92}),/1.820   \/   7.920/)
assert.match(show({...pass,personalBest:true,milestones:['On street tires','First fifteen'],award130:275}),/275 included/)
assert.match(show({...pass,kind:'slip',personalBest:true,rivalRecord:'You 2 – 1 Dale'}),/You 2 – 1 Dale/)
console.log('PASS Alder pit, alignment, live splits, rematch record and sponsor receipt')
