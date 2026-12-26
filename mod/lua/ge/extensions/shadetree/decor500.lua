-- Permanent shop upgrades follow the home garage and survive engine swaps.
local M={}
local trim={"Racing blue","Burnt orange","Graphite","Warm white"}
local work={"Off","Engine bay","Rear axle","Gearbox"}
-- Appended options keep existing item IDs and older saves intact.
local modes={
 dim160={{"Factory",1},{"Night shift",.38},{"Everyday",.74},{"Detail",1.22}},
 stereo160={{"Normal",1},{"Background",.35},{"Low",.65},{"Loud",1.4}},
 spares160={{"Stowed",0},{"Left rack",1},{"Right rack",2},{"Both racks",3}}
}
local list={
 {"paint",160,"Workshop trim","Color the workbench rails in the freight shed or the cabinets in a custom garage. Choose blue, orange, graphite, white or the original finish."},
 {"lane",95,"Floor markings","Add tire alignment lines and corner stripes beside the service bay. Follows your trim color."},
 {"lights",290,"Inspection lighting","Add a pair of overhead LED strips above the car. Switch off to keep the original shop lighting."},
 {"lamp",80,"Rechargeable task light","Move the inspection bar between engine, rear axle and transmission. Raise the car for easier access."},
 {"air",335,"Air station","Hose reel, gauge and regulator. At a valve stem press E to match the other tire on that axle to this pressure."},
 {"impact",240,"Air impact wrench","Requires the air station. Scroll over a wheel center to remove or seat all five nuts."},
 {"display",125,"Trophy shelf","Lighted shelf by the laptop. Claim your trophies below after a valid pass, clean road lap or race win."},
 {"pass",0,"First pass","Complete a valid drag run. Claim while it is still in your race history."},
 {"lap",0,"Clean lap","Finish a clean lap. Claim while it is still in your race history."},
 {"win",0,"Race winner","Win a drag race against a rival. Claim while it is still in your race history."},
 {"dim160",0,"Shop dimmer","Cycle night shift, everyday, detail and factory levels. Use the wall switch for power. The rechargeable light stays independent."},
 {"stereo160",0,"Radio volume","Set the volume of Blues and Surf. Choose the station on the radio beside the laptop. The next phrase uses the new level."},
 {"spares160",95,"Small parts shelves","Split a low shelf for extra loose parts. Choose left, right, both or stowed. Clear the divider before moving it."}
}
local keys={}
for i,row in ipairs(list) do keys[row[1]]=i end
local function state(d) return d.business and d.business.decor500 or {} end
local function mode(d,k) return modes[k][state(d)[k] or 1] end
function M.dimmer(d) return mode(d,"dim160")[2] end
function M.volume(d) return mode(d,"stereo160")[2] end
local function shelfAt(d,i)
 local n=mode(d,"spares160")[2]
 return n==3 or n==i
end
function M.supports(d,box)
 for i,x in ipairs({-1.85,3.73}) do
  if shelfAt(d,i) then box(x,6.97,.405,2.25,.58,.03,"metal") end
 end
end
local function blocked(d,n)
 for i,x in ipairs({-1.85,3.73}) do
  if shelfAt(d,i)~=(n==4 or n==i+1) then
   for _,v in pairs(d.bay1000 and d.bay1000.items or {}) do
    local r=.5*math.sqrt(v.w*v.w+v.l*v.l)
    if math.abs(v.x-x)<1.125+r and math.abs(v.y-6.97)<.30+r and v.z<.46 and v.z+v.h>.395 then
     return (i==1 and "Left" or "Right").." rack   /   Clear "..(v.label or "the low shelf")
    end
   end
  end
 end
end
local function award(d,k)
 local runs=d.business and d.business.racing500 and d.business.racing500.runs or {}
 for _,run in ipairs(runs) do
  if run.valid and (k=="pass" and run.kind=="drag" or k=="lap" and run.kind=="lap" or k=="win" and run.kind=="drag" and run.win) then return true end
 end
 return false
end
function M.valid(d)
 local t=d and d.business and d.business.decor500
 if t==nil then return true end
 if type(t)~="table" then return false end
 for k,v in pairs(t) do
  if not keys[k] then return false end
  if modes[k] then
   if type(v)~="number" or not modes[k][v] then return false end
  elseif k=="paint" or k=="lamp" then
   if type(v)~="number" or v%1~=0 or v<0 or v>(k=="paint" and 4 or 3) then return false end
  elseif k=="lane" or k=="lights" then
   if type(v)~="boolean" then return false end
  elseif v~=true then return false end
 end
 if t.impact and not t.air or (t.pass or t.lap or t.win) and not t.display then return false end
 return true
end
local function action(d,k)
 local t=state(d)
 local v=t[k]
 if k=="impact" and not t.air then return "Air station needed","Locked" end
 if k=="pass" or k=="lap" or k=="win" then
  if v then return "On display","Claimed" end
  if not t.display then return "Trophy shelf needed","Locked" end
  if not award(d,k) then return "No qualifying result","Locked" end
  return "Earned","Claim"
 end
 if k=="spares160" and v==nil then return "Two rack inserts","Install" end
 if modes[k] then return mode(d,k)[1],"Next" end
 if v==nil then return "Garage equipment","Install" end
 if k=="paint" then return trim[v] or "Original finish","Change color" end
 if k=="lamp" then return work[v+1],"Move lamp" end
 if k=="lane" or k=="lights" then return v and "On" or "Off",v and "Switch off" or "Switch on" end
 return "Installed","Owned"
end
function M.rows(d)
 local out={}
 local icons={dim160="d5lights"}
 for i,r in ipairs(list) do
  local spec,a=action(d,r[1])
  out[i]={name=r[3],spec=spec,tip=r[4],price=state(d)[r[1]]==nil and r[2] or 0,action=a,mesh=icons[r[1]] or "d5"..r[1]..((r[1]=="lane" or r[1]=="paint") and "1" or "")}
 end
 return out
end
function M.buy(d,i)
 local row=list[i]
 if not row then return false,"Select an upgrade" end
 local k=row[1]
 local spec,a=action(d,k)
 if a=="Owned" or a=="Locked" or a=="Claimed" then return false,spec end
 local t=state(d)
 local nextMode=modes[k] and ((t[k] or 1)%#modes[k]+1)
 if k=="spares160" then
  local why=blocked(d,nextMode)
  if why then return false,why end
 end
 local price=t[k]==nil and row[2] or 0
 local b=shadetree_business.ensure(d)
 if b.economy and b.cash<price then return false,"Not enough cash" end
 if price>0 then
  if b.economy then b.cash=b.cash-price end
  table.insert(b.journal,1,{name=row[3],spec=os.date("%b %d   %H:%M").."    /    "..(b.economy and "-"..price.." USD" or "Sandbox"),tip="Garage equipment   /   $"..b.cash.." remaining"})
  if #b.journal>40 then table.remove(b.journal) end
 end
 if modes[k] then t[k]=nextMode elseif k=="paint" or k=="lamp" then t[k]=((t[k] or 0)+1)%(k=="paint" and 5 or 4) else t[k]=not t[k] end
 b.decor500=t
 local status=action(d,k)
 return true,row[3].."   /   "..status
end
local function bulb(S,lamp,key,p,radius,intensity,color)
 if not S.objects[key] then
  if p and lamp then lamp(key,p,radius,intensity,color) end
  return
 end
 local light=scenetree.findObjectById(S.objects[key])
 if light then
  if p then light:setPosition(p) end
  light:setField("brightness",0,tostring(p and intensity or 0))
 end
end
-- Physical slip on the pegboard. Only build digits when the saved slip changes.
local function timecard(S,spawn,move)
 local d=S.data
 local R=shadetree_racing
 local pin=R and R.pinned130 and d.business and d.business.racing500 and R.pinned130(d)
 local function place(key,model,x,z)
  if not S.objects[key] then spawn(key,model) end
  move(key,S.centre+S.rot*vec3(.878+x,7.129,1.562+z),S.rot)
 end
 local seen={}
 if pin then
  place("alderSlip130","ticket130",0,0)
  seen.alderSlip130=true
  local function line(i,z,n,format)
   local label=type(n)=="number" and string.format(format,n) or "-"
   for j=1,#label do
    local char=label:sub(j,j)
    local model="time130"..(char=="." and "dot" or char=="-" and "dash" or char)
    local key="pass"..i.."_"..j.."_"..model
    if not S.objects[key] then spawn(key,model) end
    move(key,S.centre+S.rot*vec3(1.04-(#label-j)*.028,7.082,1.562+z),S.rot)
    seen[key]=true
   end
  end
  line(1,.117,pin.rt,"%.3f")
  line(2,.066,pin.feet60,"%.3f")
  line(3,.015,pin.ft330,"%.3f")
  line(4,-.036,pin.eighth,"%.3f")
  line(5,-.119,pin.elapsed,"%.3f")
  line(6,-.194,pin.quarterSpeed or pin.mph,"%.1f")
 end
 for key in pairs(S.timecard130 or {}) do
  if not seen[key] then
   local obj=S.objects[key] and scenetree.findObjectById(S.objects[key])
   if obj then obj:delete() end
   S.objects[key]=nil
   if S.pose805 then S.pose805[key]=nil end
  end
 end
 S.timecard130=seen
end
function M.position(S,spawn,move,lamp)
 if not S.centre or not S.data then return end
 local t=state(S.data)
 local dark=S.data.business and S.data.business.dark900
 local signature=dark and "off" or "on"
 for _,r in ipairs(list) do signature=signature.."/"..tostring(t[r[1]]) end
 local h=S.raise or 0
 if t.lamp and t.lamp>0 then signature=signature.."/"..math.floor(h*32) end
 if S.decor500Signature==signature then return end
 S.decor500Signature=signature
 timecard(S,spawn,move)
 local seen={}
 local function at(x,y,z) return S.centre+S.rot*vec3(x,y,z) end
 local function put(m,p,r)
  local key="decor_"..m
  if not S.objects[key] then spawn(key,"d5"..m) end
  move(key,p or S.centre,r or S.rot);seen[key]=true
 end
 if t.paint and t.paint>0 then
  if S.loft130 then
   put("shopSkin160_"..t.paint)
  else put("paint"..t.paint) end
 end
 for i,x in ipairs({-1.85,3.73}) do
  if shelfAt(S.data,i) then
   local key="decor_insert160_"..i
   if not S.objects[key] then spawn(key,"d5spares160") end
   move(key,at(x,6.97,0),S.rot);seen[key]=true
  end
 end
 local dim=M.dimmer(S.data)
 for k,intensity in pairs(S.switched900 or {}) do
  local obj=S.objects[k] and scenetree.findObjectById(S.objects[k])
  if obj then obj:setField("brightness",0,tostring(dark and 0 or dim*intensity)) end
 end
 if t.lane then put("lane"..(t.paint or 0)) end
 if t.lights and not dark then put("lights") end
 for i=-1,1,2 do
  bulb(S,lamp,i==-1 and "decorLeft" or "decorRight",t.lights and not dark and at(i*.83,.18,2.81),3.7,.95*dim,".85 .94 1 1")
 end
 local where=({{.37,1.55,1.15+h},{.15,-1.72,.09},{-.16,.24,.09}})[t.lamp]
 local task=where and at(unpack(where))
 if task then put("lamp",task);put(t.lamp==1 and "lampMount" or "lampFeet",task) end
 bulb(S,lamp,"decorTask",task and task+S.rot*vec3(0,0,t.lamp==1 and -.12 or .09),1.65,1.23,".96 .98 1 1")
 if t.air then
  if S.loft130 then
   put("air",at(-3.92,-3.15,1.60))
   put("reelStand160",at(-3.92,-3.15,1.60))
  else put("air",at(-2.991,-.106,1.41)) end
 end
 if t.impact then put("impact",S.loft130 and at(-3.884,-3.55,1.545) or at(-2.955,-.506,1.355)) end
 local tx,ty,tz=.18,4.26,1.79
 if S.loft130 then tx,ty,tz=.89,7.08,1.55 end
 if t.display then
  put("display",at(tx,ty,tz))
  for i,k in ipairs({"pass","win","lap"}) do if t[k] then put(k,at(tx+(i-2)*.423,ty-.005,tz+.042)) end end
 end
 bulb(S,lamp,"decorSpot",t.display and at(tx,ty-.239,tz+.495),1.36,.64,"1 .86 .65 1")
 for key in pairs(S.decor500Models or {}) do if not seen[key] then move(key,at(0,0,-30),S.rot) end end
 S.decor500Models=seen
end
return M

