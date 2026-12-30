-- Game-only powertrain catalog. Published dimensions use crank degrees,
-- thousandths of an inch, cc, lb on seat and one-port cfm at 28 in H2O.
local M={}
local fmt=string.format
-- name, price, duration at .050, valve lift at 1.50, separation, centerline, band
local cams={
 {"Factory 248",132,194,202,410,410,114,110,"Idle–4,300  /  Quiet idle and a 2V carb."},
 {"Street 256",219,206,212,440,450,112,108,"1,100–4,900  /  Pulls early with tall road gearing."},
 {"Street 268",279,218,224,475,485,110,106,"1,600–5,500  /  Mild lope. Try a 4V and a dual plane."},
 {"Hot Street 280",356,230,236,510,525,108,104,"2,400–6,100  /  Rough idle. Use close gearing and good heads."},
 {"Strip 292",465,242,250,565,580,106,103,"3,200–6,900  /  Heavy lope. Check springs, piston clearance and launch rpm."},
 {"Blower 276",419,226,238,520,545,115,111,"2,000–6,000  /  Wide separation limits overlap with a Roots drive."}
}
-- name, price per pair, chamber, port flow, seat load, runner cc, inlet, exhaust, alloy
local heads={
 {"Factory iron",369,76,180,105,158,1940,1500,false,"Small ports give a strong signal at low rpm."},
 {"Rebuilt iron",449,74,190,110,161,1940,1500,false,"Fresh guides, a light cleanup and a mild compression bump."},
 {"Pocket port iron",698,68,220,120,170,1940,1600,false,"Bowl work and larger exhaust valves suit a street 353."},
 {"Street alloy",1050,64,245,130,180,2020,1600,true,"Small chambers. Check dynamic compression before choosing fuel."},
 {"High flow alloy",1370,64,280,145,200,2050,1600,true,"A good fit for a long stroke or a fast street motor."},
 {"Race alloy",1690,60,315,165,225,2080,1600,true,"Large runners need rpm. Short gears help keep them flowing."},
 {"Boost alloy",1570,76,290,155,210,2050,1625,true,"Larger chambers leave room for boost. Check charge temperature."}
}
-- Matching examples sell only the rotating hardware, leaving every choice open.
local recipes={
 {"353 factory",1,1,3,5,7,775,"Stock 2V, regular fuel and a quiet exhaust."},
 {"353 boulevard",3,4,3,5,7,775,"Try a 650 vacuum carb and long runners."},
 {"353 high squeeze",4,4,3,5,17,875,"Flat crowns raise compression. Verify fuel grade and spark."},
 {"383 street stroker",3,5,4,5,8,1590,"Bore and clearance first. Pulls from low down."},
 {"408 street stroker",4,5,13,6,15,2150,"Bore and clearance first. Watch piston speed and pinging."},
 {"327 short stroke",4,4,12,6,14,1750,"Stock bore and 6 inch rods. Try short gears and a 4V."},
 {"408 blown",6,7,13,6,16,2210,"Bore and clearance first. Add a blower, twin carbs and fuel supply."},
 {"383 strip",5,6,4,5,9,1640,"Bore and clearance first. Try forged beams, race fuel and a high launch."}
}
-- Original brands for cards and flow sheets, by row.
local camBrand={"Barstow OE","Mojave Grind","Mojave Grind","Mojave Grind","Mojave Grind Pro","Mojave Grind Boost"}
local headBrand={"Barstow casting","Barstow reman","Desert Port Co.","Ridgeback","Ridgeback","Ridgeback Pro","Ridgeback Boost"}
local function event(x,a,b) return fmt("%d° %s",math.abs(x),x>=0 and a or b) end
local function camCard(i,c)
 local ivo,ecl=c[3]/2-c[8],2*c[7]-c[8]
 local evc=c[4]/2-ecl
 return {camBrand[i].."   /   "..c[1].."   /   hydraulic flat tappet",
  fmt("Duration at .050   %d° int   /   %d° exh",c[3],c[4]),
  fmt("Advertised   %d° / %d°",c[3]+54,c[4]+54),
  fmt("Valve lift at 1.50   .%03d / .%03d in",c[5],c[6]),
  fmt("%d° LSA   /   %d° ICL   /   %d° ECL",c[7],c[8],ecl),
  "IVO "..event(ivo,"BTDC","ATDC").."   IVC "..event(c[3]/2+c[8]-180,"ABDC","BBDC"),
  "EVO "..event(c[4]/2+ecl-180,"BBDC","ABDC").."   EVC "..event(evc,"ATDC","BTDC"),
  fmt("Overlap at .050   %d°",ivo+evc)}
end
local lifts={{".200",.5},{".300",.69},{".400",.85},{".500",.95},{".600",1}}
local function headSheet(i,h)
 local function curve(peak)
  local t={}
  for j,l in ipairs(lifts) do t[j]=l[1].." "..math.floor(peak*l[2]+.5) end
  return table.concat(t,"   ")
 end
 return {headBrand[i].."   /   "..h[1].."   /   "..(h[9] and "aluminum" or "cast iron"),
  fmt("Valves   %.3f / %.3f in   /   %d cc chamber",h[7]/1000,h[8]/1000,h[3]),
  fmt("Intake runner   %d cc   /   %d lb on seat",h[6],h[5]),
  "Intake cfm   "..curve(h[4]),
  "Exhaust cfm   "..curve(h[4]*(h[8]/h[7])^2*1.15),
  "Pairs with "..(h[6]<170 and "a dual plane" or h[6]<200 and "a high rise dual plane" or "a high rise single plane")}
end
local function card(slot,i)
 if slot=="cam" then
  local c=cams[i]
  if c then return {motor700=i,intake=c[3],exhaust=c[4],il=c[5],el=c[6],lsa=c[7],icl=c[8]} end
 else
  local h=heads[i]
  if h then return {motor700=i,cc=h[3],flow=h[4],spring=h[5]} end
 end
end
function M.info(b)
 if b and b.motor700 then return (b.intake and cams or heads)[b.motor700] end
end
function M.valid(d)
 if type(d)~="table" or type(d.top)~="table" or type(d.top.orders or {})~="table" then return false end
 if shadetree_catalog900 and not shadetree_catalog900.valid(d) then return false end
 for _,u in pairs(d.top.orders or {}) do
  if type(u)~="table" or u.blueprint~=nil and type(u.blueprint)~="table" then return false end
  local b=u.blueprint
  if b and b.motor700~=nil then
   if type(u.sku)~="number" or type(b.motor700)~="number" then return false end
   local expected=card(u.sku<=5 and "cam" or "head",b.motor700)
   if not expected or (b.intake~=nil)~=(u.sku<=5) then return false end
   for k,v in pairs(expected) do if b[k]~=v then return false end end
  end
 end
 return true
end
function M.rows(d,page)
 local rows={}
 if page==1 then
  for i,c in ipairs(cams) do
   local n=shadetree_engineering.family(card("cam",i))
   rows[i]={name=c[1],price=c[2],spec=fmt("%d/%d° at .050   /   .%03d / .%03d in",c[3],c[4],c[5],c[6]),
    tip=fmt("%d° LSA   /   %d° ICL. %s",c[7],c[8],c[9]),mesh=n==1 and "camshaft" or "camshaft"..n,action="Order cam",lines=camCard(i,c)}
  end
 elseif page==2 then
  for i,h in ipairs(heads) do
   rows[i]={name=h[1],price=h[2],spec=fmt("%d cc chamber   /   %d cc port   /   %d cfm",h[3],h[6],h[4]),
    tip=fmt("%.3f / %.3f in valves. %d lb springs. %s",h[7]/1000,h[8]/1000,h[5],h[10]),
    mesh="head"..(shadetree_engineering.family(card("head",i))-5),action="Order pair",lines=headSheet(i,h)}
  end
 elseif page==4 or page==5 then
  local C=shadetree_catalog900
  local all=C.rows(d)
  local offset=page==4 and 0 or #C.carbs
  for i=1,(page==4 and #C.carbs or #C.intakes) do rows[i]=all[offset+i] end
 elseif page==3 or page==6 then
  local b=shadetree_bottom
  for i,r in ipairs(recipes) do
   local p=b.crowns[r[6]]
   local a={bore=p[1],stroke=b.cranks[r[4]],dish=p[3],pin=p[2],rod=b.rods[r[5]],deck=d.bottom.deck}
   local spec=b.spec(a,heads[r[3]][3])
   rows[i]={name=r[1],price=r[7],spec=fmt("%.3f × %.3f   /   %.2f:1 with %s",a.bore,a.stroke,spec.cr,heads[r[3]][1]),
    tip=fmt("Crank, rods and pistons only. Try %s. %s",cams[r[2]][1],r[8]),
    lines={b.products[r[4]][1],b.products[r[5]][1],b.products[r[6]][1],
     fmt("Bore %.3f in   /   Stroke %.3f in   /   Rod %.3f in",a.bore,a.stroke,a.rod),
     fmt("Pin height %.3f in   /   Piston dish %g cc",a.pin,a.dish),
     "Suggested cam   "..cams[r[2]][1],"Suggested heads   "..heads[r[3]][1]},
    bore140=a.bore,stroke140=a.stroke,rod140=a.rod,mesh="crankshaft",action="Order rotating kit"}
  end
  -- Induction catalog follows the rotating kits on the same sheet.
  if page==3 and shadetree_catalog900 then
   for _,v in ipairs(shadetree_catalog900.rows(d)) do rows[#rows+1]=v end
  end
 end
 return rows
end
-- Swap rack positions together with their wear records. Custom parts may
-- share the same 353 casting family but remain individually selectable.
function M.front(d,sku,slot,target)
 target=target or 1
 if slot<=target or slot>d.top.stock[sku] then return end
 local function swap(n) return n==target and slot or n==slot and target or n end
 for _,u in ipairs(d.top.orders or {}) do
  if u.sku==sku and u.at=="rack" and u.slot then u.slot=swap(u.slot) end
 end
 local q=d.health and d.health.shelf[(sku<=5 and "cam" or "head")..sku]
 if q then
  for _,v in ipairs(q) do v.at=swap(v.at) end
  table.sort(q,function(a,b) return a.at<b.at end)
 end
end
local function purchase(d,i,page)
 if type(i)~="number" or i%1~=0 or i<1 then return false,"Choose a part" end
 if page==4 or page==5 then
  local C=shadetree_catalog900
  if i>(page==4 and #C.carbs or #C.intakes) then return false,"Choose a part" end
  return C.buy(d,(page==4 and 0 or #C.carbs)+i)
 elseif page==6 then
  if i>#recipes then return false,"Choose a kit" end
  page=3
 end
 if page==3 and i>#recipes and shadetree_catalog900 then return shadetree_catalog900.buy(d,i-#recipes) end
 local r=M.rows(d,page)[i]
 if not r then return false,"Choose a build or part" end
 local b=shadetree_business.ensure(d)
 if b.economy and b.cash<r.price then return false,"Insufficient cash" end
 if d.bay1000 then
  local carrier=shadetree_carry1000
  if not (carrier and carrier.ship090) then return false,"Open the workshop first" end
  local pieces={}
  if page==3 then
   local kit=recipes[i]
   pieces[1]={k="crank",sku=kit[4]}
   for n=1,8 do pieces[#pieces+1]={k="piston",sku=kit[6],rod=kit[5]} end
  else
   local kind=page==1 and "cam" or "head"
   local sku=shadetree_engineering.family(card(kind,i))
   for n=1,(page==1 and 1 or 2) do
    pieces[n]={k=kind,sku=sku,order={i=1,u={at="rack",sku=sku,blueprint=card(kind,i)}}}
   end
  end
  local ok,msg=carrier.ship090(d,r.name,pieces)
  if ok then shadetree_business.post700(d,b,r.name,-r.price) end
  return ok,msg
 end
 if page==3 then
  local parts=recipes[i]
  local B=shadetree_bottom
  if not B.valid(d.bottom) then return false,"Check the short block" end
  for j=4,6 do if d.bottom.stock[parts[j]]>99970 then return false,"Shelf full" end end
  for j=4,6 do B.buy(d,parts[j]) end
 else
  local kind=page==1 and "cam" or "head"
  local sku=shadetree_engineering.family(card(kind,i))
  local n=page==1 and 1 or 2
  local t=d.top
  if t.stock[sku]+n>999 then return false,"Shelf full" end
  for j=1,n do
   local ok,msg=shadetree_shop.buy(d,sku,true)
   if not ok then return false,msg end
   local u=t.orders[#t.orders]
   u.blueprint,u.slot=card(kind,i),t.stock[sku]
   M.front(d,sku,u.slot,j)
  end
 end
 shadetree_business.post700(d,b,r.name,-r.price)
 return true,r.name.." ready at the parts bench"
end
local function copy(v)
 if type(v)~="table" then return v end
 local o={}
 for k,w in pairs(v) do o[k]=copy(w) end
 return o
end
function M.buy(d,i,page)
 if shadetree_career700 and shadetree_career700.truckOnly(d) then return false,"Buy a project car before ordering engine parts" end
 local A=shadetree_assembly
 if A and not A.valid(d) then return false,"Check garage records" end
 local old=copy(d)
 local run,ok,msg=pcall(purchase,d,i,page)
 if run and ok and (not A or A.valid(d)) then return true,msg end
 local function restore(t,s)
  for k in pairs(t) do if s[k]==nil then t[k]=nil end end
  for k,v in pairs(s) do
   if type(v)=="table" and type(t[k])=="table" then restore(t[k],v) else t[k]=v end
  end
 end
 restore(d,old)
 return false,run and not ok and msg or "Order rolled back"
end
return M
