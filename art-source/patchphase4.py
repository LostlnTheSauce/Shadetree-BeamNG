from pathlib import Path
base=Path('mod/lua/ge/extensions/shadetree')
def edit(file,*pairs):
 p=base/(file+'.lua')
 s=p.read_text(encoding='utf-8')
 for old,new in pairs:
  assert old in s,(p,old)
  s=s.replace(old,new,1)
 p.write_text(s,encoding='utf-8')
edit("phase260",
 ('function M.crankLabel(d)','''-- The keyed snout, damper and accessory pulley are three separate
-- service layers with different front planes. One pick follows the hex.
function M.turnSeat(d)
 if not d.top.balancer then return .3806,true end
 if not d.aux or d.aux.fitted.pulley>0 then return .456,true end
 return .410,false
end
function M.crankLabel(d)'''),
 ('(h.kind=="service" and h.id:match("^lash%d+$"))','(h.kind=="service" and (h.id=="turn260" or h.id:match("^lash%d+$")))'),
 (' if h.id=="turn" then',' if h.id=="turn" or h.id=="turn260" then'),
 ('  local ok,msg=shadetree_bottom.act(d,h.id,delta)','  local ok,msg=shadetree_bottom.act(d,"turn",delta)'),
 ('   return false,"Select "..spec.crankSize','   return false,"Select "..spec.crankSize'),
 ('if not M.wheel(S,h) then return end','if not M.wheel(S,h) then return end'))
edit('bottom',
 (' if not d.service or d.service.stage~="stand" or not d.top then return false,"Use the engine stand" end\n if key=="turn" then',''' local inCar=key=="turn" and shadetree_phase260 and d.service and d.service.stage=="vehicle"
 if not d.service or not inCar and d.service.stage~="stand" or not d.top then return false,"Use the engine stand" end
 if key=="turn" then'''),
 ('   b.angle=(b.angle+(delta<0 and -15 or 15))%720','''   local step=shadetree_phase260 and shadetree_phase260.profile.step or 15
   b.angle=(b.angle+(delta<0 and -step or step))%720'''))
edit('shortblock',
 ('mark("turn",at(0,t.balancer and .422 or .384,-.379)','mark("turn",at(0,shadetree_phase260 and (shadetree_phase260.turnSeat(S.data)+.010) or .397,-.379)'))
edit('service',
 ('  if shadetree_front1100 then shadetree_front1100.position(S,q,part,at,hidden) end','''  if shadetree_phase260 and S.data.bottom then
    local y,extra=shadetree_phase260.turnSeat(S.data)
    if targets.auxpulley and not S.grip10 then targets.auxpulley=at(.041,.449,-.379) end
    local on=S.data.bottom.crank and extra
    if on or S.objects.svc_turn260 then
      local angle=S.angle806 or S.data.bottom.angle
      part("turn260","turn260",on and at(0,y,-.379) or hidden,quatFromEuler(0,-math.rad(angle),0)*q)
    end
    if vehicle and stand and S.service and S.data.bottom.crank and not S.grip10 then
      targets.turn260=at(0,y+.010,-.379)
    end
  end
  if shadetree_front1100 then shadetree_front1100.position(S,q,part,at,hidden) end'''),
 ('local near=k=="turn" and .020','local near=(k=="turn" or k=="turn260") and .020'),
 ('local function state(S,k)\n  if k:match("^lash','local function state(S,k)\n  if k=="turn260" then return true,"efi","Crank" end\n  if k:match("^lash'),
 ('function M.label(S,k)\n  if shadetree_phase260','function M.label(S,k)\n  if k=="turn260" and shadetree_phase260 then return shadetree_phase260.crankLabel(S.data) end\n  if shadetree_phase260'))
edit('story800',
 ('if w~=i then return say("Ignition lead","Reconnect lead "..i.." to plug "..i..".","Use E at the boot.") end','''local target=shadetree_phase260 and shadetree_phase260.expected(d,i) or i
   if w~=target then return say("Ignition lead","Reconnect lead "..i.." to plug "..target..".","Use E at the boot. Scroll to change routing.") end'''),
 ('The cam gear is off by "..math.abs(t.offset).." tooth positions.','The cam gear is "..(math.abs(t.offset)==1 and "one tooth" or "two teeth").." out.'))

