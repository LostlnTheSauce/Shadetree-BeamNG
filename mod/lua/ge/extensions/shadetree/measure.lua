-- Stand-side build sheet. Reads only the active project and keeps no save state.
local M={}
local fmt=string.format
local chamber={76,64,60}
local function accessible(S)
 if not S or not S.transfer or S.transfer.stage~="stand" or not S.mount then return false,"Put the engine on the stand" end
 if not gameplay_walk.isWalking() or S.hand then return false,"Step out and free your hands" end
 if (core_camera.getPosition()-S.mount):length()>2.8 then return false,"Step closer to the engine stand" end
 return true
end
local function bearings(d,rod,plan)
 local b,a=d.bottom,d.health and d.health.damage or {}
 local index,wear
 for i,on in ipairs(rod and b.rodCap or b.main) do
  local w=a[24+i] or 0
  if on and (not index or w>wear) then index,wear=i,w end
 end
 local name=rod and ("Rod "..(index or "").." clearance") or "Main clearance"
 if not b.crank or not index then
  return {name=name,value="--",unit="in",target="Cold estimate",ok=false,
   tip="Fit the crank and a "..(rod and "rod" or "main").." cap to check clearance."}
 end
 local p=d.parts
 local used=p and p.used[p.selected[rod and "s2" or "s9"]]
 local shell=plan and (used and used.w or 0) or nil
 local gap,ok,crank=shadetree_health.clearance310(d,rod and index or nil,shell)
 local kind=plan and (used and "Staged" or "New") or "Installed"
 return {name=kind.." / "..name,value=fmt("%.4f",gap),unit="in",ok=ok,
  target=rod and "Worst fitted rod / cold estimate" or "Main set / cold estimate",
  tip=crank and "The journals measure undersize. New shells alone leave this gap." or
      not ok and (plan and "Try a fresher bearing. This one still leaves a wide gap." or "Wide clearance. Press K to compare replacement shells.") or
      plan and "Estimated fit on this crank. Press K to compare." or "Clearance looks good. Check hot oil pressure after assembly."}
end
-- A closed engine hides its bores and journals.
local function shut(d,i)
 local h=d.top and d.top.head
 if i==1 and h and h[1]~=0 and h[2]~=0 then return "Bore","Take a cylinder head off to reach the bores." end
 if (i==8 or i==9 or i==10) and d.bottom.pan then
  return i==8 and "Rod clearance" or i==9 and "Main clearance" or "Piston and rod weights","Take the oil pan off to reach the crank."
 end
end
local function read(S)
 local d,state=S.data,S.measure
 local name,why=shut(d,state.i)
 if name then return {name="Installed / "..name,value="--",unit=state.i==10 and "g" or "in",target="Out of reach",ok=false,tip=why} end
 if state.i==8 or state.i==9 then return bearings(d,state.i==8,state.plan) end
 local b=d.bottom
 if state.i==10 then
  local fitted=false
  for _,on in ipairs(b.piston) do fitted=fitted or on end
  local g=fitted and b.crank and shadetree_health.spread096(d)
  return {name="Installed / Piston and rod weights",value=g and fmt("%.1f",g) or "--",unit="g",ok=g and g<=2 or false,
   target="Spread between cylinders   /   2 g or less",
   tip=not g and "Fit the crank, pistons and rods to compare their weights." or g>2 and "These cylinders do not weigh the same. The machine shop can match and balance a set." or "All eight cylinders weigh the same."}
 end
 local plan=state.plan
 local stroke,rod,pin,dish,piston
 if plan then
  piston=b.wantPiston
  stroke=shadetree_bottom.cranks[b.wantCrank]
  rod=b.wantRod==6 and 6 or 5.7
  pin,dish=unpack(shadetree_bottom.crowns[piston],2)
 else
  if b.crank then stroke=b.stroke end
  for _,on in ipairs(b.piston) do
   if on then rod,pin,dish,piston=b.rod,b.pin,b.dish,b.pistonId;break end
  end
 end
 local wanted=piston and shadetree_bottom.crowns[piston][1]
 local boreOK=not wanted or b.bore==wanted
 local crankOK=not stroke or stroke<=3.51 or b.clearanced
 local spec
 local left,right=chamber[d.top.head[1]],chamber[d.top.head[2]]
 if left and right and shadetree_engineering then left=shadetree_engineering.chamber(d);right=left end
 if stroke and rod and pin then
  local model={stroke=stroke,bore=b.bore,rod=rod,pin=pin,deck=b.deck,dish=dish}
  spec=shadetree_bottom.spec(model,left and right and (left+right)*.5 or 76)
 end
 local reason
 if not boreOK then
  reason=b.bore==4 and "Bore to 4.030 or select standard pistons." or "Choose oversize pistons for this block."
 elseif not crankOK then reason="Request stroker clearance at the machine shop."
 elseif not spec then reason="Press K to preview selected parts before assembly."
 elseif spec.clearance<=0 then reason="Crown hits the head. Use a shorter rod or lower pin height."
 elseif spec.deckGap>.1 then reason="Crown sits too low. Match the piston to the stroke and rod."
 end
 local function page(name,val,target,tip,ok,unit)
  return {name=(plan and "Selected" or "Installed").." / "..name,
   value=val and fmt(unit and "%.2f" or "%.3f",val) or "--",unit=unit or "in",
   target=target,tip=tip,ok=not not ok}
 end
 local i=state.i
 if i==1 then
  return page("Bore",b.bore,wanted and fmt("Piston size   %.3f in",wanted) or "Block diameter",
   not boreOK and reason or not wanted and "No piston installed. Press K to check a build." or "The piston size matches this bore.",boreOK)
 elseif i==2 then
  return page("Crank stroke",stroke,"3.250 / 3.510 / 3.750 / 4.000",
   not stroke and "No crank installed. Press K to preview one." or not crankOK and "Request stroker clearance before fitting this crank." or
   stroke>3.51 and "This block has room for the longer throw." or "This stroke needs no stroker clearancing.",stroke and crankOK)
 elseif i==3 then
  return page("Rod length",rod,"5.700 stock   /   6.000 long",
   not rod and reason or "Match pin height to stroke. See the next reading.",rod and spec and spec.clearance>0 and spec.deckGap<=.1)
 elseif i==4 then
  local height=stroke and rod and (9.005-stroke/2-rod)
  return page("Pin height",pin,height and fmt("Nominal   %.3f in",height) or "Pin center to crown",
   not pin and reason or fmt("Stroke %.3f and rod %.3f set the space left for the piston.",stroke,rod),height and pin and math.abs(height-pin)<.001)
 elseif i==5 then
  return page("Deck gap",spec and spec.deckGap,fmt("Deck   %.3f in",b.deck),
   reason or "At the top of its travel the crown sits this far below the deck.",not reason)
 elseif i==6 then
  return page("Head clearance",spec and spec.clearance,"Deck gap + 0.039 in gasket",
   reason or "The crown clears the head in this game build.",not reason)
 end
 local complete=not reason and left and right
 return page("Compression",complete and spec.cr,"Static ratio   /   both banks",
  reason or not complete and "Fit both heads to estimate compression." or
  fmt("Mean chamber %.1f cc and %.0f cc dish. Smaller volumes raise compression.",(left+right)*.5,dish),complete,":1")
end
function M.stop(S)
 if S and S.measure then
  S.measure=nil
  guihooks.trigger("ShadetreeMeasure",false)
 end
end
function M.toggle(S)
 if S and S.measure then M.stop(S);return true end
 local ok,msg=accessible(S)
 if not ok then return false,msg end
 S.hold=nil
 S.measure={plan=false,i=1}
 guihooks.trigger("ShadetreeMeasure",read(S))
 return true
end
function M.action(S,delta)
 if not S or not S.measure then return false end
 local ok,msg=accessible(S)
 if not ok then M.stop(S);return false,msg end
 local m=S.measure
 if delta==0 then m.plan=not m.plan
 elseif delta==1 or delta==-1 then m.i=(m.i-1+delta)%10+1
 else return false end
 guihooks.trigger("ShadetreeMeasure",read(S))
 return true
end
function M.tick(S)
 if S and S.measure and not accessible(S) then M.stop(S) end
end
return M
