-- Paint is earned at the stand, one can at a time. Dress-up parts are bought
-- once per project and can be swapped back freely. Browsing never charges.
local M={}
local up=vec3(0,0,1)
M.colors={{"Red",.72,.06,.05},{"Orange",.96,.43,.05},{"Blue",.08,.23,.74},{"Black",.04,.04,.045},{"Silver",.73,.75,.77},{"Green",.06,.43,.17}}
local paint={}
for i,c in ipairs(M.colors) do paint[i]=c[1] end
M.options={
 block=paint,cover=paint,cap=paint,wire={"Red","Orange","Blue","Black","Silver","Green","Rally yellow","Ivory with red boots"},
 style={"Factory","Finned","Chrome","Tall","Black • milled fins","Alloy • copper inlay"},
 air={"Stock","Chrome","Open element","Satin black","Milled fins • blue pleats","Spun rings • cream pleats"},
 intake={"Cast","Polished"},
 header={"Painted","Ceramic"}
}
M.prices={
 style={0,95,145,120,0,0},air={0,55,70,0,0,0},intake={0,180},header={0,210},
 cap={22,22,22,22,22,22},wire={46,46,46,46,46,46,0,0}
}
M.can=14
M.defaults={block=1,cover=1,air=1,wire=3,intake=1,header=1,cap=1,style=1}
-- Row order for M.rows and M.adjust. Cans follow as rows 9 to 14.
M.keys={"block","cover","style","air","intake","header","cap","wire"}
-- Customer engines arrive dressed by their owners, in M.keys order. The look
-- follows the customer's name and the save seed, never the fault, so it
-- cannot hint at the repair. Headers stay painted: a ceramic coat could read
-- as a reason for a header temperature difference. Purely visual.
M.looks142={
 {1,1,1,1,1,1,1,3}, -- factory red
 {3,3,1,1,1,1,4,4}, -- factory blue
 {6,6,1,1,1,1,4,4}, -- fleet green
 {4,4,1,4,1,1,4,4}, -- black with satin cleaner
 {2,2,1,1,1,1,4,4}, -- factory orange
 {5,3,1,1,1,1,4,3}, -- silver block, blue covers
 {1,1,3,2,2,1,1,1}, -- chrome dress-up on red
 {4,4,2,3,2,1,1,1}, -- black finned, open element
 {2,4,4,4,1,1,4,2}, -- orange with tall black covers
 {3,5,2,2,2,1,3,3}, -- blue with silver finned covers
 {6,6,3,3,1,1,4,6}, -- green with chrome covers
 {5,1,4,2,2,1,1,1}, -- silver with tall red covers
}
-- Rows 1..6 are plain factory dress for fleet, restoration and first jobs.
M.factory142=6
local titles={block="Block paint",cover="Valve cover paint",style="Valve covers",air="Air cleaner",
 intake="Intake finish",header="Header finish",cap="Distributor cap",wire="Plug wires"}
-- Seconds of steady spray at working distance. A can holds eight seconds.
M.need={block=3.2,cover=2.2}
M.capacity=8
local rack=vec3(-3.0,-.55,0)
local browse=setmetatable({},{__mode="k"})
local function int(n,a,b) return type(n)=="number" and n%1==0 and n>=a and n<=b end

-- The shop finishes change the appearance of the existing part only.
local function fixed(style) return style==3 or style>=5 end
local function view(d)
 local f=type(d.finish)=="table" and d.finish or {}
 return setmetatable({},{__index=function(_,k)
  if f[k]~=nil then return f[k] end
  if k=="cans" then return {0,0,0,0,0,0} end
  if k=="open" or k=="paid" then return {} end
  return M.defaults[k]
 end})
end
function M.ensure(d)
 if type(d.finish)~="table" then d.finish={} end
 local f=d.finish
 for k,v in pairs(M.defaults) do if f[k]==nil then f[k]=v end end
 f.cans=f.cans or {0,0,0,0,0,0}
 f.open=f.open or {}
 f.paid=f.paid or {}
 return f
end
function M.valid(d)
 local f=d.finish
 if f==nil then return true end
 if type(f)~="table" then return false end
 for k,v in pairs(f) do
  if M.options[k] then
   if not int(v,1,#M.options[k]) then return false end
  elseif k=="cans" then
   if type(v)~="table" or #v~=6 then return false end
   for j,n in pairs(v) do if not int(j,1,6) or not int(n,0,99) then return false end end
  elseif k=="open" then
   if type(v)~="table" then return false end
   for c=1,6 do
    local key=tostring(c)
    if v[key]~=nil and v[c]==nil then v[c]=v[key];v[key]=nil end
   end
   for j,x in pairs(v) do
    if not int(j,1,6) or type(x)~="number" or not (x>0 and x<=1) or not int(f.cans and f.cans[j],1,99) then return false end
   end
  elseif k=="paid" then
   if type(v)~="table" then return false end
   for id,x in pairs(v) do
    local key,n=tostring(id):match("^(%a+)(%d+)$")
    if x~=true or not M.prices[key or ""] or not int(tonumber(n),1,#M.options[key]) then return false end
   end
  else return false end
 end
 return true
end
local function price(key,n) return M.prices[key] and M.prices[key][n] or 0 end
local function owns(f,key,n)
 return price(key,n)==0 or M.defaults[key]==n or f.paid[key..n]==true
end
local function charge(d,amount,name)
 local b=d.business
 if amount<=0 or not b or not b.economy then return true end
 if b.cash<amount then return false end
 b.cash=b.cash-amount
 table.insert(b.journal,1,{name=name,spec="Dress-up   /   -$"..amount,tip="Project #"..(d.serial or 0).."   /   $"..b.cash.." on account"})
 if #b.journal>40 then table.remove(b.journal) end
 return true
end
-- A fresh table each call. The same name and seed always give the same look.
function M.customer142(name,seed,factory)
 if type(name)~="string" or name=="" or type(seed)~="number" then return nil end
 local h=math.floor(seed)%2147483647
 for i=1,#name do h=(h*31+name:byte(i))%2147483647 end
 h=h*48271%2147483647
 local look=M.looks142[h%(factory and M.factory142 or #M.looks142)+1]
 local f={}
 for i,key in ipairs(M.keys) do f[key]=look[i] end
 return f
end
-- A customer's engine keeps the finish it arrived with. Paint cans and
-- dress-up stay with the player's own projects.
local function customer(d)
 local c=type(d.business)=="table" and d.business.career500
 if type(c)~="table" or type(c.jobs)~="table" or d.serial==nil then return false end
 for _,j in ipairs(c.jobs) do if j.serial==d.serial then return true end end
 return false
end
M.isCustomer142=customer

function M.cancel150(d)
 if d and d.finish then browse[d.finish]=nil end
end
function M.rows(d)
 local f=view(d)
 local pending=type(d.finish)=="table" and browse[d.finish] or {}
 local rows={}
 for i,key in ipairs(M.keys) do
  local list=M.options[key]
  local n=f[key]
  local value=list[n]
  local row={label=titles[key],key=key}
  if key=="block" or key=="cover" then
   value=value..(key=="cover" and fixed(f.style) and "   /   Custom finish" or "   /   Spray at the stand")
  elseif pending[key] then
   local p=pending[key]
   row.price=not owns(f,key,p) and price(key,p) or nil
   value=list[p]..(row.price and "   /   $"..row.price.."" or "   /   Owned").."   (fitted "..list[n]..")"
  else
   value=value.."   /   Fitted"
  end
  local pick=pending[key] or n
  row.sample=key..pick
  if key=="style" and (pick==1 or pick==2 or pick==4) then row.sample=row.sample.."_"..f.cover end
  row.name=list[pick]
  row.current=list[n]
  row.action=pending[key] and (row.price and "Buy finish • $"..row.price or "Apply finish") or nil
  if key=="cover" and fixed(f.style) then row.detail="Return to a paintable cover to see your saved color." end
  if key=="air" and shadetree_catalog900 and shadetree_catalog900.twin(d) then
   row.detail="The twin carburetors use their own air cleaner. This look is saved for a single carburetor."
  elseif key=="air" and shadetree_street120 and shadetree_street120.element(d) then
   row.detail="Your performance element keeps its own filter color."
  end
  row.value=value
  rows[i]=row
 end
 for c=1,6 do
  local open=f.open[c]
  rows[#rows+1]={label=paint[c].." spray can",key="can",sample="can"..c,color=c,price=M.can,
   value="× "..f.cans[c]..(open and string.format("   (one open %d%%)",math.floor(open*100+.5)) or "").."   /   $"..M.can..""}
 end
 return rows
end
function M.adjust(d,i,delta)
 if not M.valid(d) then return false,"Check engine finish record" end
 if customer(d) then return false,"Customer engine   /   Finish stays as delivered" end
 local f=M.ensure(d)
 local key=M.keys[i]
 if not key then
  local c=int(i,#M.keys+1,#M.keys+6) and i-#M.keys
  if not c then return false,"Choose a finish" end
  if delta~=0 then return false,"Select Buy for a "..paint[c].." can" end
  if f.cans[c]>=99 then return false,"Paint rack full" end
  if not charge(d,M.can,paint[c].." spray paint") then return false,"Insufficient cash" end
  f.cans[c]=f.cans[c]+1
  return true,paint[c].." spray can × "..f.cans[c].."   /   On the paint rack"
 end
 if key=="block" or key=="cover" then return false,"Take a can from the paint rack and spray at the stand" end
 local list=M.options[key]
 browse[f]=browse[f] or {}
 local pending=browse[f]
 if delta~=0 then
  local n=((pending[key] or f[key])-1+delta)%#list+1
  pending[key]=n~=f[key] and n or nil
  local cost=not owns(f,key,n) and price(key,n)
  return true,titles[key].."   "..list[n]..(n==f[key] and "   /   Fitted" or cost and "   /   $"..cost.."" or "   /   Owned")
 end
 local n=pending[key]
 if not n then return false,"Select an arrow to preview "..titles[key]:lower() end
 if not owns(f,key,n) then
  if not charge(d,price(key,n),list[n].." "..titles[key]:lower()) then return false,"Insufficient cash" end
  f.paid[key..n]=true
 end
 f[key]=n
 pending[key]=nil
 return true,titles[key].."   "..list[n].." fitted"
end

-- World. The rack sits on the free floor between the parts desk and the cart.
local function slot(S,c)
 if S.loft130 then return S.centre+S.rot*vec3(4.77,-2.46+(c-3.5)*.14,.9) end
 return S.centre+S.rot*(rack+vec3(0,(c-3.5)*.15,.929))
end
local function onStand(S) return S.transfer and S.transfer.stage=="stand" and S.data.service.stage=="stand" end
local function targets(S)
 local t={}
 if not S.centre or not S.mount or not onStand(S) then return t end
 local q=S.transfer.rot or S.rot
 for bank=1,2 do
  local sign=bank==1 and -1 or 1
  t[bank==1 and "blockL" or "blockR"]=S.mount+q*vec3(sign*.25,0,-.30)
  local p
  if S.data.service.covers[bank] then
   local axis=q*quatFromEuler(0,sign*math.pi/4,0)
   p=S.mount+q*vec3(sign*.1621,0,-.2169)+axis*vec3(0,0,.15)
  else
   p=S.centre+S.rot*vec3(-1.95+sign*.50,-.69,.95)
  end
  t["cover"..bank]=p
 end
 return t
end
M.targets=targets
M.slot=slot
local radius={blockL=.15,blockR=.15,cover1=.09,cover2=.09}
local function aim(S,eye,f,list,limit)
 local key,best,depth
 for k,p in pairs(list) do
  local v=p-eye
  local t=v:dot(f)
  if t>.05 and t<=limit then
   local r=(v-f*t):length()
   if r<math.max(radius[k] or .055,t*.03) and (not best or r/t<best or r/t==best and k<key) then key,best,depth=k,r/t,t end
  end
 end
 return key,depth
end
local function rackHit(S,eye,f)
 if not S.centre or (slot(S,3)-eye):length()>2.6 then return end
 local list={}
 for c=1,6 do list[c]=slot(S,c)+up*.10 end
 local c=aim(S,eye,f,list,math.min(2.4,castRayStatic(eye,f,3)+.07))
 return c
end
M.rackHit=rackHit
local function engineHit(S,eye,f)
 return aim(S,eye,f,targets(S),math.min(2.2,castRayStatic(eye,f,3)+.07))
end
local function part(k) return k:match("^block") and "block" or "cover" end
local function names(k) return ({blockL="Block left",blockR="Block right",cover1="Left valve cover",cover2="Right valve cover"})[k] end
-- Working distance of a rattle can: closer runs, further dries in the air.
local function rate(t)
 if t<.16 then return 0,"Too close   /   paint will run" end
 if t<=.65 then return 1 end
 if t<=1.1 then return 1-.75*(t-.65)/.45,"Move closer for a wet coat" end
 return 0,"Too far   /   dry spray"
end

function M.position(S,spawn,move)
 if not S.centre or not S.objects then return end
 S.finishMove=move
 local f=view(S.data)
 local hidden=S.centre-up*30
 if S.spray and S.spray.owner~=S.data.finish then S.spray=nil end
 local function put(k,model,p,q)
  if not S.objects[k] then spawn(k,model) end
  move(k,p,q)
 end
 if not S.loft130 then put("paintRack","desk",S.centre+S.rot*rack,S.rot*quatFromEuler(0,0,math.pi/2)) end
 for c=1,6 do
  local n=f.cans[c]-(S.spray and S.spray.color==c and 1 or 0)
  put("paintCan"..c,"spraycan",n>0 and slot(S,c) or hidden,S.rot)
 end
 put("paintHeld","spraycan",hidden,S.rot)
end

local function stop(S)
 local s=S.spray
 if not s then return end
 s.on=false
 local f=M.ensure(S.data)
 f.open[s.color]=s.fill<1 and math.max(.0001,math.floor(s.fill*10000+.5)/10000) or nil
end
function M.action(S,eye,f,delta)
 if not S.centre or not S.data or not S.data.service then return nil end
 if S.spray and S.spray.owner~=S.data.finish then S.spray=nil end
 local s=S.spray
 local c=rackHit(S,eye,f)
 if not s then
  if not c then return nil end
  if delta~=0 then return false,"K to take the "..paint[c].." can" end
  if S.hand or S.carry then return false,"Put the tool or part down first" end
  if customer(S.data) then return false,"Customer engine   /   Paint your own project" end
  if not M.valid(S.data) then return false,"Check engine finish record" end
  local d=M.ensure(S.data)
  if d.cans[c]<1 then return false,paint[c].." out of stock   /   Buy cans on the laptop" end
  S.spray={color=c,fill=d.open[c] or 1,owner=d,on=false,idle=0}
  return true,paint[c].." can in hand   /   Aim at the block or a valve cover   K spray"
 end
 if c and delta==0 then
  stop(S)
  S.spray=nil
  return true,paint[s.color].." can back on the rack"
 end
 if delta~=0 then return false,"K spray   /   K at the paint rack to put the can back" end
 if s.on then stop(S);return true,"Spraying stopped" end
 if not onStand(S) then return false,"Mount the engine on the stand to paint" end
 if customer(S.data) then return false,"Customer engine   /   Paint your own project" end
 local k=engineHit(S,eye,f)
 if not k then return false,"Aim at a block side or valve cover" end
 if part(k)=="cover" and fixed(view(S.data).style) then return false,"This finish covers the paint   /   Choose another style to paint" end
 s.on,s.idle=true,0
 return true,"Spraying "..paint[s.color].."   /   "..names(k)
end

local function coat(S,k,dt)
 local s=S.spray
 S.finishCoat=S.finishCoat or {}
 local done=S.finishCoat[k]
 if not done or done.color~=s.color then done={color=s.color,t=0};S.finishCoat[k]=done end
 local key=part(k)
 done.t=math.min(M.need[key],done.t+dt)
 local pair=key=="block" and {"blockL","blockR"} or {"cover1","cover2"}
 for _,j in ipairs(pair) do
  local v=S.finishCoat[j]
  if not v or v.color~=s.color or v.t<M.need[key] then return false,done.t/M.need[key] end
 end
 local f=M.ensure(S.data)
 f[key]=s.color
 for _,j in ipairs(pair) do S.finishCoat[j]=nil end
 return true,1
end
function M.draw(S,dt)
 if not S.centre or not S.data or not S.data.service then return false end
 if S.spray and S.spray.owner~=S.data.finish then S.spray=nil end
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 local s=S.spray
 local changed=false
 if not s then
  local c=rackHit(S,eye,f)
  if not c then return false end
  if customer(S.data) then shadetree_workshop.hint("PAINT RACK","Customer engine   /   Paint your own project");return true end
  local v=view(S.data)
  local n=v.cans[c]
  debugDrawer:drawSphere(eye+(slot(S,c)+up*.10-eye):normalized()*.48,.004,ColorF(M.colors[c][2],M.colors[c][3],M.colors[c][4],1))
  shadetree_workshop.hint("PAINT RACK",n>0 and paint[c].." spray can × "..n..(v.open[c] and string.format("   %d%% open",math.floor(v.open[c]*100+.5)) or "").."   K take"
   or paint[c].."   Out of stock   /   Buy cans on the laptop")
  return true
 end
 local q=quatFromDir(f,up)
 local nozzle=eye+q*vec3(.15,.42,-.17)
 if S.finishMove and S.objects and S.objects.paintHeld then S.finishMove("paintHeld",nozzle-q*vec3(0,0,.12),q) end
 local k,depth=engineHit(S,eye,f)
 local text=paint[s.color].."   "..math.floor(s.fill*100+.5).."% can   /   "
 if s.on then
  dt=dt or 0
  s.fill=math.max(0,s.fill-dt/M.capacity)
  local col=M.colors[s.color]
  for j=1,4 do
   local t=math.random()*.35
   debugDrawer:drawSphere(nozzle+f*(.06+t)+vec3(math.random()-.5,math.random()-.5,math.random()-.5)*(t*.18),.004+t*.02,ColorF(col[2],col[3],col[4],.35))
  end
  local r,why=0,"Overspray"
  if k then r,why=rate(depth) end
  if k and part(k)=="cover" and fixed(view(S.data).style) then r,why=0,"Custom finish" end
  s.idle=r>0 and 0 or s.idle+dt
  if r>0 then
   local finished,progress=coat(S,k,dt*r)
   text=text..names(k).."   "..math.floor(progress*100).."%"..(why and "   /   "..why or "")
   if finished then
    stop(S);changed=true
    text=(part(k)=="block" and "Block" or "Valve covers").." painted "..paint[s.color]
   end
  else
   text=text..why.."   K stop"
   if s.idle>1.5 then stop(S);changed=true;text="Spraying stopped   /   "..why end
  end
  if s.fill<=0 then
   local d=M.ensure(S.data)
   d.cans[s.color]=math.max(0,d.cans[s.color]-1)
   d.open[s.color]=nil
   S.spray=nil;changed=true
   text=paint[s.color].." can empty   /   Take another from the rack"
  end
 else
  local coats=S.finishCoat and k and S.finishCoat[k]
  if not onStand(S) then text=text.."Mount the engine on the stand to paint"
  elseif k then text=text..names(k)..(coats and coats.color==s.color and "   "..math.floor(coats.t/M.need[part(k)]*100).."%" or "").."   K spray"
  else text=text.."Aim at block or valve cover   /   K at rack to return" end
 end
 for key,p in pairs(targets(S)) do
  local v=p-eye
  if v:dot(f)>.05 and v:length()<2.6 then
   local coats=S.finishCoat and S.finishCoat[key]
   local ready=coats and coats.color==(s and s.color) and coats.t>=M.need[part(key)]
   debugDrawer:drawSphere(eye+v:normalized()*.5,key==k and .005 or .0025,key==k and ColorF(1,.92,.5,1) or ready and ColorF(.27,.94,.52,.92) or ColorF(.15,.75,1,.95))
  end
 end
 debugDrawer:drawSphere(eye+f*.48,.0016,ColorF(1,.92,.67,1))
 shadetree_workshop.hint("SPRAY PAINT",text)
 return true,changed
end
return M
