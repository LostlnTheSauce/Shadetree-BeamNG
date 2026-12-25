-- Vehicle-side four-stroke starter load. No GE or audio state.
-- Config and report are versioned decimal fields, never executable game data.
local M={}
local min,max,floor,abs=math.min,math.max,math.floor,math.abs
local function clip(x) return min(1,max(0,x)) end
local function round(n) return floor(n+.5) end
local function bounded(v,n) return min(n,max(0,round(v))) end
-- The GE phase profile supplies the compression event order, so a different
-- bank numbering scheme does not require a separate vehicle-side model.
function M.configure(m,packet)
 local s=m.support
 if not s or type(packet)~="string" or not packet:match("^%d[%d,]*$") then m.fire=nil;return end
 local a={}
 for x in packet:gmatch("%d+") do a[#a+1]=tonumber(x) end
 if #a~=20 or a[1]<1 or a[1]>2147483646 then m.fire=nil;return end
 for i=2,18 do if a[i]>(i>=11 and 400 or 10000) then m.fire=nil;return end end
 local events=tostring(a[19])
 if #events~=8 or events:find("[^1-8]") or a[20]>65535 then m.fire=nil;return end
 local f=m.fire
 if not f or f.rev~=a[1] then
  f={rev=a[1],progress=a[3]/100,wear=a[4]/100,phase=0}
  s.bowl=a[2]/10000
  s.prime=s.bowl<.75 and true or nil
  m.fire=f
 end
 f.dead,f.ticks,f.tight,f.blocked,f.open,f.split=a[5],a[6],a[7],a[8]>0,a[9]>0,a[10]/100
 if f.open or s.config[20]==0 then s.bowl=0;s.prime=true end
 local lo,hi=400,0
 f.psi,f.events,f.mask={},{},a[20]
 for i=1,#events do
  local idx=tonumber(events:sub(i,i))
  f.events[i]=idx
  local psi=a[10+idx]
  f.psi[i]=psi
  lo,hi=min(lo,psi),max(hi,psi)
 end
 f.uneven=clip((hi-lo)/max(50,hi))
end
-- The stock Beam engine applies a constant cranking load. Modulate the
-- available torque once per compression event. A leaking cylinder passes
-- without the expected slowing. Never supply torque above the native value.
function M.spin(f,dt,rpm,cranking,spin)
 f.cranking=cranking
 f.weak=1-spin
 if not cranking then return spin end
 f.phase=(f.phase+dt*rpm*#f.psi/120)%#f.psi
 local psi=f.psi[1+floor(f.phase)]
 local compression=.5-.5*math.cos(2*math.pi*f.phase)
 local load=clip(psi/190)
 return spin*(1-.28*load*compression-.15*clip((psi-165)/65))
end
-- Give the speed screw, both mixture screws and initial advance separate
-- effects on part-throttle combustion without changing the WOT map.
function M.idle(f,m,t,rpm,throttle,timing)
 if m.efi then f.trim=0;f.rough=0;return end
 local mismatch=clip((f.split-.25)/1.5)
 local off=clip((abs((t.idleLambda or .963)-.963)-.045)/.26)
 local late=clip((9-timing)/18)
 local kick=clip((timing-19)/11)
 local load=clip((1650-rpm)/580)*clip((.16-throttle)/.12)
 f.rough=max(off,mismatch,late*.73,kick*.88,clip(f.dead*.38))*load
 f.trim=load*(min(24,max(-58,4*(timing-10)))-kick*58)
end
-- No break-in since 0.98. A new engine is ready to race, so all this follows
-- is a valve held off its seat.
function M.bed(f,m,dt,rpm,running)
 f.running=running
 if not running then return end
 local dtSafe=min(dt,.25)
 local a=m.damage
 if a and f.tight>0 then
  -- A valve held off its seat cannot shed heat. Damage only the actual
  -- affected intake or exhaust seat, never another low cylinder.
  for i,idx in ipairs(f.events) do
   local mask=floor(f.mask/4^(idx-1))%4
   local heat=clip((140-f.psi[i])/100)*clip((rpm-950)/2400)
   if mask%2==1 then a[32+idx]=min(100,a[32+idx]+dtSafe*heat*.14) end
   if mask>=2 then a[40+idx]=min(100,a[40+idx]+dtSafe*heat*.14) end
  end
 end
end
-- Trailer goes on the health report. Older vehicles with no fire config
-- continue to send the unextended packet.
function M.report(f,m,fields,psi,rpm)
 local s=m.support
 local flags=(f.cranking and 1 or 0)+(f.running and 2 or 0)+(s.prime and 4 or 0)
    +(m.efi and 8 or 0)+(f.noFuel and 32 or 0)+(f.blocked and 64 or 0)+(f.dry and 128 or 0)
 local v={270,f.rev,bounded(s.bowl*10000,10000),bounded(f.progress*100,10000),
  bounded(f.wear*100,10000),flags,bounded(psi*10,1000),bounded(rpm,30000),
  bounded((f.weak or 0)*100,100),bounded(f.uneven*100,100),min(f.ticks,16),bounded((f.rough or 0)*100,100)}
 for _,x in ipairs(v) do fields[#fields+1]=x end
end
return M
