"""Exercise both counter and home delivery using real app payloads and Chrome.
Lupa Lua51, Node Playwright and Chrome required. No game profile or live game involved.
"""
from pathlib import Path
import json, subprocess
for release in ["0900","5104"]:
    Path("../../outputs/Shadetree-"+release).mkdir(exist_ok=True,parents=True)

exec(Path('tests/performanceDesk.py').read_text().split('vm.execute("""\nshadetree_scenarios=nil')[0])
vm.execute('package.path="mod/lua/common/?.lua;mod/lua/ge/extensions/shadetree/?.lua;"..package.path')
for name in ('learning210 racing fuel210 garage290 speedshop340 bracket900 friday220 clock600 stand1000 career500 spark parts120 efi120 delivery170 street120 '
             'coach600 diagnosis metering900 phase260 firstfire270 surface280 probe270 instruments700 '
             'handling story800 lab130 finder130 catalog900').split():
    if vm.globals()['shadetree_'+name] is None:
        vm.globals()['shadetree_'+name]=vm.execute((d/(name+'.lua')).read_text(encoding='utf-8-sig'))
vm.execute("""
shadetree_systems.sound=function()end
log=print
guihooks={trigger=function()end}
gameplay_walk={isWalking=function()return true end}
local level="west_coast_usa"
function getCurrentLevelIdentifier() return level end
local W,D,B,H=shadetree_workshop,shadetree_delivery170,shadetree_bay1000,shadetree_stand1000
local A,C=shadetree_assembly,shadetree_career500
local d=A.new()
local b=shadetree_business.ensure(d)
b.careerSlot,b.economy,b.cash=10,true,0
d.meters806=100
assert(C.visit290(d) and C.buy(d,1,4))
local x=assert(H.project(d))
B.prepare(x)
local s={data=x,primary1000=d,id=1,centre=vec3(0,0,0),rot=Q,rear1000=true,pos={},mount=vec3(0,0,0)}
W.fixture(s)
states={}
local function capture(name,cmd,id)
 assert(W.computer(cmd,id),cmd)
 states[name]=reload_save(s.computer)
end
local function find(name)
 for i,r in ipairs(s.computer.market) do
  if r.name==name and (r.repair510 or r.spare090) then return s.computer.marketVersion*1000+i,r end
 end
 error("Missing "..name)
end
capture('home','open')
capture('sponsor','app',60)
local repairs=0
for i,r in ipairs(s.computer.market) do
 if r.repair510 then
  assert(r.alder510,r.name)
  repairs=repairs+1
 elseif r.spare090 or r.tray090 or r.element090 or r.part120 and r.part120:match("^p9") and r.price then
  assert(r.alder510 and r.price>0,r.name)
 else
  assert(not r.alder510,r.name)
 end
end
assert(repairs==shadetree_parts.productCount and repairs>=25)
local blocked
for i,r in ipairs(s.computer.market) do if not r.repair510 then blocked=i;break end end
assert(blocked and not W.computer('pickup510',s.computer.marketVersion*1000+blocked))
local free,part=find('Spark plug')
assert(part.price==0 and part.alder510 and C.sponsor510(x))
assert(not W.computer('pickup510',s.computer.marketVersion*1000+999))
capture('paid','pickup510',free)
assert(not W.computer('order',free))
assert(not C.sponsor510(x) and b.cash==0 and select(2,find('Spark plug')).price==6)
local o=assert(D.counter510(x))
assert(o.hold510 and o.pieces[1].item.repair510.sku==6 and D.valid(x))
local seq=x.delivery170.seq
local fail=find('Intake valve')
assert(W.computer('pickup510',fail))
assert(x.delivery170.seq==seq and b.cash==0)
b.cash=120
capture('active','app',60)
local valve,p=find('Intake valve')
assert(p.price==26 and p.alder510)
capture('shipped','order',valve)
assert(not W.computer('pickup510',valve))
assert(b.cash==94 and x.delivery170.seq==seq+1)
local delivery=D.order(x,seq+1)
assert(not delivery.hold510 and delivery.pieces[1].item.repair510.sku==3)
local lifter=find('Hydraulic lifters  /  pair')
capture('held','pickup510',lifter)
local pair=D.order(x,seq+2)
assert(not W.computer('pickup510',lifter))
assert(pair.hold510 and #pair.pieces==2 and b.cash==52)
capture('eta','app',170)
assert(H.commit(d,x))
d=reload_save(d)
assert(A.valid(d) and C.valid(d) and b.cash==52 and D.valid(d))
s.data=d;s.primary1000=nil
capture('project','app',0)
capture('shipments','app',170)
local idx
assert(#s.computer.rows==#d.delivery170.orders)
for i,r in ipairs(s.computer.rows) do if r.canHold514 and r.id==delivery.id then idx=i end end
assert(idx)
capture('shipRow','row',idx)
assert(not W.computer('hold514',pair.id))
local paid,seq0=d.business.cash,d.delivery170.seq
capture('reserved','hold514',delivery.id)
assert(D.order(d,delivery.id).hold510 and #s.computer.rows==#d.delivery170.orders)
capture('restore','row',idx)
capture('resumed','resume514',delivery.id)
assert(not D.order(d,delivery.id).hold510 and s.computer.rows[idx].canHold514)
assert(d.business.cash==paid and d.delivery170.seq==seq0)
assert(W.computer('row',idx))
assert(shadetree_clock600.skip(d,1))
assert(W.computer('hold514',delivery.id) and s.computer.message:find('Delivery changed') and not D.order(d,delivery.id).hold510)
assert(D.order(d,pair.id).hold510)
-- Single paid pair on a fresh delivery manifest. Use the actual repair listing.
local one=A.new()
shadetree_business.ensure(one)
one.business.cash,one.business.economy=300,true
B.prepare(one)
s.data=one
capture("pairCatalog","app",60)
local lifterTicket=find('Hydraulic lifters  /  pair')
capture("pairPaid","order",lifterTicket)
local id=one.delivery170.orders[1].id
local paid=one.business.cash
assert(paid==258)
s.data=one
capture('pairOnly','app',170)
assert(#s.computer.rows==1 and s.computer.rows[1].canHold514)
local time=shadetree_clock600.minutes(one)
capture('pairHeld','hold514',id)
assert(time==shadetree_clock600.minutes(one))
assert(#s.computer.rows==1 and s.computer.i==1 and D.order(one,id).hold510)
assert(W.computer('hold514',id) and D.order(one,id).hold510)
s.data=reload_save(one)
capture('pairReload','app',170)
capture('pairRestored','resume514',id)
assert(time==shadetree_clock600.minutes(s.data))
assert(#s.computer.rows==1 and #D.order(s.data,id).pieces==2 and s.data.business.cash==paid and not D.order(s.data,id).hold510)
assert(W.computer('resume514',id) and not D.order(s.data,id).box and s.computer.message:find('Delivery changed'))
capture('arrived','skip514',id)
assert(not D.hold514(s.data,id))
local desk=s.computer
assert(not desk.rows[desk.i].method514 and not desk.rows[desk.i].canHold514)
local emitted=0
guihooks.trigger=function(event,app)
 if event=='ShadetreeComputer' then
  assert(app==desk and app.app==170 and app.rows[app.i].id==id)
  emitted=emitted+1
 end
end
assert(D.update(s))
local box=D.order(s.data,id).box
assert(box and s.data.bay1000.items[box] and desk.rows[desk.i].spec:match('On the pallet'))
assert(not desk.rows[desk.i].action and desk.message:match('Delivery arrived') and emitted==1)
states.landed=reload_save(desk)
D.update(s)
assert(emitted==1 and D.order(s.data,id).box==box and s.data.business.cash==paid)
guihooks.trigger=function()end
capture('spares','app',60)
local drum,offer=find('Rear right brake drum')
local prior=s.data.business.cash
capture('drumHeld','pickup510',drum)
local pending=D.order(s.data,s.data.delivery170.seq)
assert(pending.hold510 and pending.pieces[1].item.part090.corner==4 and s.data.business.cash==prior-offer.price)
assert(not W.computer('order',drum))
s.data=d
level="gridmap_v2"
capture('away','app',60)
local ticket,row=find('Spark plug')
assert(not row.alder510 and not W.computer('pickup510',ticket))
print('PASS stand projection, free plug, paid deliveries, pickup, stale quotes, funds, reservation changes and off-map guard')
""")
data=plain(vm.globals().states)

script=Path('tests/desk350.cjs').read_text().split(' const snap=async')[0]+r"""
 const button='[data-order]'
 async function inspect(state,sku,which,away=false){
   await show(state)
   const i=payload[state].market.findIndex(v=>v.name===sku&&(v.repair510||v.spare090))+1
   assert(i>0)
   await click('[data-stock="'+i+'"]')
   const pane=page.locator('.checkout112')
   const buttons=pane.locator(button)
   assert.equal(await buttons.count(),away?1:2)
   assert.equal(await pane.locator('[data-alder510]').count(),away?0:1)
   assert.equal((await buttons.last().innerText()).trim(),'Deliver')
   if(!away)assert.equal((await buttons.first().innerText()).trim(),'Pick up at Alder')
   if(state==='sponsor')assert.match(await pane.innerText(),/No charge/)
   const geometry=await pane.evaluate(el=>{
      const row=el.getBoundingClientRect()
      const boxes=[...el.children].map(b=>b.getBoundingClientRect())
      return row.right<=innerWidth+1 && row.bottom<=innerHeight+1 && el.scrollWidth<=el.clientWidth+2 &&
         boxes.every(b=>b.left>=row.left-1 && b.right<=row.right+1 && b.bottom<=row.bottom+1)
   })
   assert(geometry,'checkout clipping '+state+' '+width+'x'+height)
   const target=which==='pickup510'?buttons.first():buttons.last()
   if(state==='spares'){
    assert.equal(await page.locator('.partScroll .related button').count(),0)
    assert(await page.locator('canvas[data-part^=r6drum]').first().isVisible())
    if(height===720)await page.screenshot({path:'../../outputs/Shadetree-0900/checkout-drum.png'})
   }
   assert(await target.isEnabled())
   await target.click()
   await cmd(which,payload[state].marketVersion*1000+i)
 }
 await show('home')
 await click('[data-app="170"]')
 await cmd('app',170)
 await inspect('sponsor','Spark plug','pickup510')
 await inspect('active','Intake valve','order')
 await inspect('active','Pushrod','order')
 await inspect('spares','Rear right brake drum','pickup510')
 await inspect('shipped','Hydraulic lifters  /  pair','pickup510')
 await inspect('away','Spark plug','order',true)
 await show('shipments')
 await click('[data-row="'+payload.shipRow.i+'"]')
 await cmd("row",payload.shipRow.i)
 await show('shipRow')
 const hold='[data-freight514="hold514"]',skip='[data-freight514="skip514"]',resume='[data-freight514="resume514"]'
 const order=payload.shipRow.rows[payload.shipRow.i-1].id
 await click(hold)
 await cmd('hold514',order)
 await show('restore')
 await click(resume)
 await cmd('resume514',order)
 for(const state of ['pairOnly','pairHeld','pairReload','pairRestored']){
   await show(state)
   const held=state==='pairHeld'||state==='pairReload'
   assert.equal(await page.locator('[data-row]').count(),1)
   assert.equal(await page.locator(hold).count(),held?0:1)
   assert.equal(await page.locator(skip).count(),held?0:1)
   assert.equal(await page.locator(resume).count(),held?1:0)
   assert.match(await page.locator('.detail').innerText(),/2 × Hydraulic lifter/)
   assert(await page.locator('.detail button').evaluateAll(bs=>bs.every(b=>b.getBoundingClientRect().right<=innerWidth&&b.getBoundingClientRect().bottom<=innerHeight)))
   if(width===1280&&height===720)await page.screenshot({path:'../../outputs/Shadetree-5104/'+state+'.png'})
 }
 await click(skip)
 await cmd('skip514',payload.pairRestored.rows[0].id)
 await show('landed')
 assert.equal(await page.locator(skip+','+hold+','+resume).count(),0)
 assert.match(await page.locator('.detail').innerText(),/pallet outside/i)
 await show('project')
 await click('[data-view210="trips"]')
 await click('[data-route290="9"]')
 await cmd('route290',9)
 console.log('PASS checkout layout, actions, delivery changes and route 9',width,height)
 }
 assert.deepEqual(issues,[])
 }finally{await browser.close()}
})()
"""
script=script.replace(' const meshes={},geo500={},showroom440=()=>{}', ''' const meshes={}
 ${fs.readFileSync(ui+'geo500.js','utf8').replace('export const','const')}
 ${fs.readFileSync(ui+'viewer.js','utf8').replace('export function','function')}
 function showroom440(canvas,key,model){if(model) mountViewer(canvas,model)}
 ''')
subprocess.run(['node','-e',script],input=json.dumps(data).encode(),check=True)

