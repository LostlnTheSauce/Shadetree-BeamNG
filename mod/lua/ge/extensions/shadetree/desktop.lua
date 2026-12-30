-- Serialize UI data only. The browser sends an action and an integer,
-- never a price, an inventory mutation, or an engine record.
local M={vicPage130=5}
local function row(name,spec,tip,mesh,price,stock)
 return {name=name,spec=spec,tip=tip,mesh=mesh or "longblock",price=price,stock=stock}
end
local function label(d)
 return string.format("#%04d  %s",d.serial,d.projectName)
end
local function size(d)
 local s=shadetree_dyno.spec(d)
 if not d.bottom.crank then return string.format("%.3f in bore   /   crank out",d.bottom.bore) end
 if d.top.head[1]==0 or d.top.head[2]==0 then return string.format("%.1f ci   /   heads incomplete",s.ci) end
 return string.format("%.1f ci   /   %.2f:1 static   /   %.3f stroke",s.ci,s.cr,s.stroke)
end
local function bottomMesh(i)
 if i<5 or i==12 or i==13 then return "crankshaft" elseif i<7 then return "conrod" else return "piston" end
end
local function pending(d)
 if d.parcel then return #d.parcel.." parts" end
 if d.ship>0 then return shadetree_bottom.products[d.ship][1] end
 if d.delivery>0 then return shadetree_shop.name(d.delivery) end
end
-- Same test as the workshop's rear1000: managed or named garages use E, the wheel and Alt tool keys.
local function named()
 if shadetree_mode800 and shadetree_mode800.active() then return true end
 return not not (shadetree_saves800 and shadetree_saves800.current and shadetree_saves800.current())
end
local levels={"Home garage","Tool wall","Machine bench","Speed shop"}
local light={"Daylight","Warm evening","Bright inspection"}
local stations={"Packed away","Stand","Laptop","Machine bench"}
local function garage(d)
 return d.garage or {level=0,light=1,tripod=0}
end
local function upgrades(d)
 local g=garage(d)
 local rows={}
 local function option(name,spec,tip,mesh,action)
  local r=row(name,spec,tip,mesh)
  r.action=action
  rows[#rows+1]=r
 end
 local n=g.level
 option("Workshop upgrades",levels[n+1].."    /    "..n.." of 3",
   ({"Hang a steel and timber tool board and unlock the movable work light.","Add a machinist bench with a vise and dial indicator.","Finish the bay with enamel number boards and racing stripes.","All upgrades fitted. Switch layouts whenever you like."})[n+1],
   ({"toolWall","machinist","raceArt","toolWall"})[n+1],n==3 and "Return to home layout" or "Fit "..levels[n+2])
 option("Shop lighting",light[g.light],"Cycle daylight, warm evening and bright inspection lighting.","workTripod","Change lighting")
 option("Portable light",g.tripod>0 and g.spot070 and "Placed by hand" or stations[g.tripod+1],n==0 and "Fit the tool wall to unlock this equipment." or "Move the tripod to the stand, laptop or machine bench. Cycle again to put it away. Grab the mast to carry it. Use the red clamp to change height.","workTripod","Move lamp")
 return rows
end
local function items(d,tab,slot)
 local B,F,H=shadetree_bottom,shadetree_fleet,shadetree_shop
 local rows={}
 if tab==19 then return shadetree_accessories.rows(d) end
 if tab==20 then
  for i,r in ipairs(shadetree_contracts.rows(d,slot)) do
   rows[i]=row(r[1],r[2],r[3],"crateV8")
   rows[i].action=r[4] or "Review"
  end
  return rows
 end
 if tab>=9 then return shadetree_business.rows(d,tab) end
 if tab==8 then return upgrades(d) end
 if tab==1 then
   for i,r in ipairs(H.list) do
     local mesh=i<=5 and ("camshaft"..(i==1 and "" or i)) or "head"..((i-6)%3+1)
     local spec=i<=5 and ("Duration @ .050    Lift (in)    LSA   /   "..r[3]) or (r[3].." nominal   /   one bank")
     rows[i]=row(H.name(i),spec,r[4],mesh,r[2],d.top.stock[i])
     if i<=5 then
      local k=({
       {"Idle to 4,500","Smooth","Factory iron and 2V","Keep the original feel and easy starting."},
       {"1,000 to 4,800","Mild","Stock heads and 2V","Pulls well from low speed. A good first swap."},
       {"1,800 to 5,800","Lopey","Street heads and 4V","Trades launch torque for stronger breathing at speed."},
       {"2,500 to 6,200","Rough","High compression and headers","Needs revs. Check clearance and spring control."},
       {"3,500 to 6,500","Very rough","High-flow heads and 4V","For the strip. Expect weak pull around town."}
      })[i]
      rows[i].guide=k
      rows[i].tip=k[4]
     end
   end
 elseif tab==2 then
   for i,r in ipairs(B.products) do
     rows[i]=row(r[1],r[3],r[4],bottomMesh(i),r[2],d.bottom.stock[i])
   end
 elseif tab==3 or tab==5 then
   for i,r in ipairs(tab==3 and F.products or B.services) do
     rows[i]=row(r[1],r[3],r[4],tab==5 and i==5 and "crankshaft" or tab==3 and i>=4 and "crateV8" or "longblock",r[2])
   end
 elseif tab==4 or tab==6 then
   rows[1]=row(label(d),size(d),tab==4 and "Active project. Store a spare from Engines, then swap at the upright stand." or "Active engine")
   for i,spare in ipairs(d.rack) do
     rows[i+1]=row(label(spare),size(spare),tab==4 and "Stored project. Swap exchanges engines. Salvage dismantles this one permanently." or "Stored engine")
   end
 else
   if shadetree_handbook805 then
     local letter=row("A note from Vic","Bench notes","")
     letter.art805={art="note",title="Before you start",kicker="Shop correspondence"}
     letter.lines={}
     local active=named()
     if active then
      local guide=shadetree_story800 and shadetree_story800.guide(d)
      local function card(title,kicker,intro,lines,tip,art)
       local entry=row(title,kicker,tip)
       entry.art805={art=art or "block",title=title,kicker=kicker,intro=intro,rows=lines,tip=tip}
       rows[#rows+1]=entry
      end
      card("Start here",guide and guide.title or "First job",guide and guide.objective or "Walk over to the Barstow and face the grille.",{
       {"At the car","E at the grille opens the hood. Tap Alt J to lean in."},
       {"Pick a tool","Tab > Hand tools. Choose a tool and size, then Equip."},
       {"Work by hand","E lifts, fits and places parts. Scroll down loosens, up tightens."},
       {"Check the V8","Check the oil, coolant and battery. Take a probe beside the orange charger."},
       {"Test start","With the engine fitted, open Tab > Work on car > Test start."},
       {"Next step","Press Esc for your next step or read Shop Notes beside this manual."}
      },guide and guide.tip or "Hold Alt I for a closer look at a part.")
      card("Battery & charger","Electrical",d.vehicle600 and d.vehicle600.rear160 and "Press E above the rear plate. Look on the right in the trunk for both clamps and aim at the case to check charge." or "Look beside the radiator for the two battery clamps. Aim at the case to see the charge.",{
       {"Power off","Stop the engine. Use a 1/2 in wrench. Scroll down on both clamps, then on the two hold-down nuts. Red with black still on can spark."},
       {"Lift","With both clamps clear, press E on the case. Scroll on a loose clamp to clean it."},
       {"Charge","Press E on the pad of the orange charger on the left bench."},
       {"Time","E on the charger face skips the wait. E on the battery lifts it."},
       {"Return","E seats the battery. Scroll up on the hold-down nuts and both clamps, all to 3/3."}
      },"The display shows percent charged. You can keep working while it charges.","battery130")
      card("Oil & coolant","Before starting","Leave your hands free and switch off the engine.",{
       {"Oil","E on the dipstick shows the oil level. E again returns it."},
       {"Coolant","Wait for a cool engine. E on the radiator cap checks coolant."},
       {"Bottles","Oil and coolant start under the left bench. E takes a jug or sets it down on a clear surface."},
       {"Top up","E at the matching filler starts pouring. E again stops early."},
       {"Drain","Put the catch basin underneath before opening the drain."}
      },"The V8 takes 5 qt of oil. Have the oil filter and drain plug fitted before filling.","stick130")
      card("First diagnosis","Diagnostic tray","If it turns over but will not fire, check the basic systems first.",{
       {"Tests","E at the red tray takes a probe. E tests or sets it down."},
       {"Equipment","Testers on the laptop sells probes and brings lost ones back."},
       {"No fuel","Check both ends of the feed line and the filter."},
       {"Change the filter","Release the fuel inlet. E removes the filter. Set it down."},
       {"Fresh element","Hold the new element. Press E at the empty mount. Set down the spent element, refit the filter and reconnect."}
      },"Esc returns the probe to where you picked it up.","fuel")
     end
     if not active or d.business and d.business.careerSlot==8 then rows[#rows+1]=letter end
     local chapters=shadetree_handbook805.pages(active)
     if active and shadetree_manual210 then shadetree_manual210.extend(d,rows,chapters) end
     for _,chapter in ipairs(chapters) do
       local entry=row(chapter.title,chapter.kicker,chapter.tip)
       entry.art805=chapter
       entry.lines={chapter.intro}
       rows[#rows+1]=entry
     end
   end
   local offset,swaps=#rows,named() and H.named or {}
   for i,r in ipairs(H.book) do
     rows[i+offset]=row(r[1],"353 service   /   "..i.." of "..#H.book,"Game specifications only")
     local lines={unpack(r,2)}
     for j,v in pairs(swaps[i] or {}) do lines[j]=v end
     rows[i+offset].lines=lines
   end
   if tab==7 and named() and shadetree_manual210 and shadetree_tools1000 then rows=shadetree_manual210.arrange(rows) end
 end
 return rows
end
local function index(n,count)
 return type(n)=="number" and n%1==0 and n>=1 and n<=count
end
function M.payload(p)
 local d=p.d
 if not index(p.tab,p.walkIn and 2 or (shadetree_contracts and shadetree_accessories and 20 or shadetree_accessories and 19 or shadetree_business and 18 or 8)) then p.tab=1 end
 local rows=p.tab==17 and p.bins and shadetree_parts.rows(d,true) or items(d,p.tab,p.offer)
 if not index(p.i,#rows) then p.i=1 end
 local box=pending(d)
 local status=box and ("Outside   /   "..box) or "Sandbox credit   /   Scrap $"..d.scrap
 local data={cell=p.cell,shelf=p.shelf,carb=p.carb,wait=shadetree_shop.remaining(d),confirm=p.confirm,book=p.book,tab=p.tab,i=p.i,rows=rows,counter=not not p.walkIn,engine=label(d),status=status}
 if data.wait>0 then data.status="In transit   /   "..box end
 if p.book and named() then
  data.named=true
  if p.tab==7 and shadetree_controls800 and shadetree_controls800.help130 then
   data.keys=shadetree_controls800.labels()
   local function key(t)
    if type(t)~="string" then return t end
    local text=shadetree_controls800.help130(t,data.keys)
    return (text:gsub("{store}",function()return data.keys.store or "G" end))
   end
   for _,entry in ipairs(rows) do
    if entry.art805 then
     local c=entry.art805
     c.intro=key(c.intro);c.tip=key(c.tip)
     for _,line in ipairs(c.rows or {}) do line[2]=key(line[2]) end
    end
    for j,line in ipairs(entry.lines or {}) do entry.lines[j]=key(line) end
   end
  end
 end
 if p.message and p.message~="" then data.message=p.message end
 if p.tab==6 then
   local plot,why=shadetree_dyno.pull(p.i==1 and d or d.rack[p.i-1])
   data.plot=plot
   rows[p.i].tip=plot and string.format("Calculated gross output   /   Torque peak %d rpm   /   Power peak %d rpm",plot.nmRPM,plot.hpRPM)
     or "Cannot calculate   /   "..(why or "Incomplete engine")
 end
 if shadetree_business then shadetree_business.decorate(data,p) end
 return data
end
function M.unpack(d)
 if shadetree_shop.remaining(d)>0 then return false,"Order still in transit" end
 if d.parcel then return shadetree_business.open(d) end
 d.eta=nil
 if d.ship==0 then return shadetree_shop.open(d) end
 local ok,msg=shadetree_bottom.buy(d,d.ship)
 if ok then d.ship=0 end
 return ok,msg
end
local function check(d,tab,i)
 if tab==1 then
   if i<=5 then
     return "353 cam fits. Remove both gears and all lifters before changing."
   end
   local cc=({76,64,60})[(i-6)%3+1]
   local s=shadetree_bottom.spec(d.bottom,cc)
   return string.format("353 pattern. Matched pair at current dimensions gives %.2f:1 static.",s.cr)
 end
 local b=d.bottom
 local crank,rod,piston=b.wantCrank,b.wantRod,b.wantPiston
 if i==1 then crank,rod,piston=3,5,7
 elseif i==2 then crank,rod,piston=4,5,8
 elseif shadetree_bottom.cranks[i] then crank=i
 elseif i<=6 then rod=i
 else piston=i end
 local bore,pin=unpack(shadetree_bottom.crowns[piston])
 local stroke=shadetree_bottom.cranks[crank]
 local gap=b.deck-stroke/2-shadetree_bottom.rods[rod]-pin
 if b.bore~=bore then return string.format("Pistons need %.3f bore. This block is %.3f.",bore,b.bore) end
 if stroke>3.51 and not b.clearanced then return "Request stroker clearance at the machine shop." end
 if gap+.039<=0 then return "Interference. Try a shorter pin height or rod." end
 if gap>.1 then return "Piston too low. Check rod length and pin height." end
 return string.format("Selected geometry fits. Deck gap %.3f in. Piston to head %.3f in.",gap,gap+.039)
end
local function command(p,action,n)
 local d=p.d
 local B,F,H=shadetree_bottom,shadetree_fleet,shadetree_shop
 local confirm=p.confirm
 p.confirm=nil;p.message=nil
 local function result(ok,msg,changed,close,swapped)
   p.message=msg
   return not not ok,not not (ok and changed),not not (ok and close),not not (ok and swapped)
 end
 if action=="close" then return result(true,nil,false,true) end
 local max=p.walkIn and 2 or (shadetree_contracts and shadetree_accessories and 20 or shadetree_accessories and 19 or shadetree_business and 18 or 8)
 if action=="tab" then
   if n==17 or not index(n,max) then return result(false,"Unavailable tab") end
   p.bins=nil;p.offer=1;p.tab=n;p.i=n==1 and d.top.selected or n==2 and d.bottom.selected or 1
   return result(true)
 end
 if not index(p.tab,max) then return result(false,"Unavailable tab") end
 local t,i=p.tab,p.i
 local count=t==17 and p.bins and #shadetree_parts.rows(d,true) or #items(d,t)
 if action=="row" then
   if not index(n,count) then return result(false,"Choose an item") end
   p.i=n;return result(true)
 end
 if not index(i,count) then return result(false,"Choose an item") end
 if t==19 or t==20 then
  if action=="use" then
   if t==19 then
    local ok,msg=shadetree_accessories.action(d,i)
    return result(ok,msg,true)
   end
   return shadetree_contracts.action(p,result,confirm)
  end
  if action~="next" then return result(false,"Choose an action") end
 end
 if t>=9 and action~="next" then return shadetree_business.act(p,action,n,confirm,result) end
 if action=="next" or (action=="use" and t==7) then
   p.i=(i-1+(n==-1 and -1 or 1))%count+1
   return result(true)
 end
 if action=="check" and t<=2 then return result(true,check(d,t,i)) end
 if action=="select" and t<=2 then
   local ok,msg
   if t==1 then d.top.selected=i;ok,msg=true,H.name(i).." selected"
   else ok,msg=B.select(d,i) end
   return result(ok,msg,true,true)
 end
 if action=="rename" and t==4 and i==1 then
   local ok,msg=F.rename(d)
   return result(ok,msg,true)
 end
 if action=="scrap" and t==4 and i>1 then
   local id=d.rack[i-1].serial
   if confirm~=id then
     p.confirm=id
     return result(true,"Press Salvage again to permanently scrap #"..id)
   end
   local ok,msg=F.salvage(d,i-1)
   if ok then p.i=1 end
   return result(ok,msg,true)
 end
 if action~="use" then return result(false,"Choose an action") end
 local ok,msg
 if t<=2 then
   if not p.walkIn and pending(d) then return result(false,"Open the parcel outside before ordering again") end
   if t==1 then ok,msg=H.buy(d,i,p.walkIn)
   elseif p.walkIn then ok,msg=B.buy(d,i)
   else
     d.ship=i
     ok,msg=true,B.products[i][1].." delivered outside. K by parcel."
   end
   if ok and not p.walkIn then
     d.eta=os.time()+25
     msg="Order placed. Collect the parcel outside the garage door."
   end
 elseif t==8 then
   local g=garage(d)
   if i==3 or i==1 and (g.level==3 or g.level==0) then
    local lamp=shadetree_tripod070
    local blocked=lamp and lamp.blocked1500 and lamp.blocked1500(d)
    if blocked then return result(false,blocked) end
   end
   if i==1 then g.level=(g.level+1)%4;g.tripod=g.level==0 and 0 or g.level==1 and 1 or g.tripod
   elseif i==2 then g.light=g.light%3+1
   elseif g.level==0 then return result(false,"Fit the tool wall first")
   else g.tripod=(g.tripod+1)%4;g.spot070=nil end
   d.garage=g
   return result(true,upgrades(d)[i].spec,true)
 elseif t==3 then ok,msg=F.buy(d,i)
 elseif t==4 then
   if i==1 then return result(false,"Choose a stored project") end
   ok,msg=F.swap(d,i-1)
   if ok then p.i=1 end
   return result(ok,msg,true,true,true)
 elseif t==5 then
   ok,msg=B.machine(d,i)
   return result(ok,msg,i~=1)
 else return result(true,"Calculated projection refreshed") end
 return result(ok,msg,true)
end
function M.command(p,action,n)
 if not shadetree_business then return command(p,action,n) end
 return shadetree_business.route(p,action,n,command,items)
end
return M
