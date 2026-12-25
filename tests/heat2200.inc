  local strip=shadetree_strip
  local function pass(name)
   local _,d=W.state800()
   if not strip.enabled() then assert(strip.toggle()) end
   local lane,dx,dy,ang=strip.axle(v)
   local f,right=lane.f,lane.right
   local index=#r.passes+1
   local current={name=name}
   r.passes[index]=current
   -- Hold Drive with the brake, then creep up to the beams using the front axle.
   send("controller.mainController.setGearboxMode('realistic');controller.mainController.shiftToGearIndex(2);input.event('parkingbrake',0,1);input.event('brake',1,1)")
   wait(.65)
   local p
   for i=1,2100 do
    p=strip.status()
    if not p or p.state=="foul" or p.light==4 then break end
    local _,x,y,a,s=strip.axle(v,lane)
    if i%40==1 then r.pose={x,y,a,s};report("stage") end
    if y>.25 or math.abs(x)>3.6 then break end
    local goal=math.min(2.4,math.max(.17,-y*.88))
    local steer=math.max(-.32,math.min(.32,-.09*x-.024*a))
    if y>-.115 then drive(0,1,0)
    else drive(math.max(0,math.min(.42,.28*(goal-s))),math.max(0,math.min(.8,.54*(s-goal))),steer) end
    wait(.016)
   end
   current.stage=deepcopy(p)
   if not p or p.light~=4 then park();shot(name.."Stage");return end
   send("controller.mainController.setGearboxMode('arcade');input.event('parkingbrake',0,1)")
   for i=1,5000 do
    p=strip.status()
    local _,x,y,a,s=strip.axle(v,lane)
    if not p or p.state=="foul" or p.state=="results" or y>405 or math.abs(x)>3.8 then break end
    local steering=math.max(-.075,math.min(.075,-.008*x-.026*v:getVelocity():dot(right)-.004*a))
    drive(1,0,steering)
    if y>20 and not current.launch then current.launch=true;require("screenshot").createScreenshotTracked({filename="screenshots/"..name.."Launch",writeJPG=true,superSampling=1}) end
    if i%60==0 then report("pass") end
    wait(0)
   end
   current.result=deepcopy(strip.status())
   send("controller.mainController.setGearboxMode('realistic');controller.mainController.shiftToGearIndex(0)")
   for i=1,680 do
    local _,x,y,a,s=strip.axle(v,lane)
    drive(0,.62,math.max(-.11,math.min(.11,-.015*x-.024*v:getVelocity():dot(right)-.008*a)))
    if s<.5 then break end
    wait(.02)
   end
   park();wait(1.2);shot(name.."Slip")
   current.review=shadetree_friday220.review(d)
   current.goals=shadetree_friday220.card(d)
   current.cash=d.business.cash
   current.driver=R.status()
   strip.cancel()
  end
  local function attend(job)
   if job.cancel then strip.cancel() end
   if job.lane then
    local _,d=W.state800()
    assert(R.buy(d,job.lane))
    assert(W.save800())
   end
   if job.pass then pass(job.pass) end
   if job.shop then
    if strip.enabled() then strip.cancel() end
    commands.setGameCamera()
    send("input.event('parkingbrake',1,1);electrics.setIgnitionLevel(0)")
    wait(1)
    if not gameplay_walk.isWalking() then gameplay_walk.toggleWalkingMode() end
    wait(3)
    S=W.input800()
    if S then
     d=S.data;c,q=S.centre,S.rot
     if job.swap then
      commands.setFreeCamera();wait(.85)
      local ok,err=pcall(swap)
      if not ok then r.swapError=tostring(err) end
      commands.setGameCamera()
     end
     if W.computer("open") then
      wait(1.2);shot(job.shop.."Hub")
      be:queueJS([[document.getElementById("shadetree-workshop").shadowRoot.querySelector('#sd5 [data-view210="friday"]').click()]])
      wait(1);shot(job.shop.."Log")
      W.computer("close")
     end
    else r.noShop=true end
   end
   if job.leave then
    commands.setGameCamera()
    assert(W.close800());wait(.55)
    v=m.project901();be:enterVehicle(0,v);wait(1.6)
   end
  end
