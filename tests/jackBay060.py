"""Walk the real trolley and stands between bays, then verify support ownership."""
from pathlib import Path
src = Path("tests/lift350.py").read_text()
exec(src.split(" assert((S.rigAim350")[0] + '''
 aim(S.rigAim350[1][2],vec3(-.74,.2,.63))
 assert(U.station290(S,eye,f)==27 and U.toggle(S))
 local u=S.under
 local j=assert(u.rig350)
 assert(u.hand=="jack")
 local g={pos=at(2.50,19.2),raised=false}
 local nodes={{cid=1,name="fx1l"},{cid=2,name="fx1r"},{cid=3,name="b1ll"},{cid=4,name="b2ll"}}
 function g:getPosition() return self.pos end
 function g:getDirectionVector() return Q*vec3(0,1,0) end
 function g:getWheelCount() return 4 end
 function g:getWheelAxisNodes(i) return {10+i,10+i} end
 function g:getNodePosition(i)
  local z=self.raised and .43 or .21
  if i<=2 then return Q*vec3(i==1 and -.5 or .5,1.67,z) end
  if i<=4 then return Q*vec3(-.82,i==3 and -.7 or .7,z) end
  return Q*vec3(i%2==0 and -.75 or .75,i<12 and 1.52 or -1.52,i<12 and self.raised and .43 or .315)
 end
 local cfg
 function serialize(t) cfg=t;return "{}" end
 function g:queueLuaCommand(cmd) self.cmd=cmd;if cmd:find("configure") then self.cfg=cfg end end
 S.job={ticket=77,live30=true}
 S.bayCar=24
 d.business.service600={job={n=77}}
 scenetree={findObjectById=function(id) if id==17 then return v elseif id==S.bayCar then return g end end}
 core_vehicle_manager={getVehicleData=function(id) if id==S.bayCar then return {vdata={nodes=nodes}} end end}
 local function bay(x,y) return g.pos+Q*vec3(x,y,0) end
 local function near(k,p) assert((poses[k][1]-p):length()<.005,k) end
 -- Looking ahead while rolling, then looking down for precise placement.
 for _,pt in ipairs({at(-3,12),at(-2.5,19.2),at(14.95,-.3),at(1,25)}) do
  eye=pt+Q*vec3(0,-1.65,1.5);f=Q*vec3(0,1,0)
  draw();near("und_trolley_trolley430",pt)
 end
 aim(at(6.56,6.16),vec3(0,1.3,1.2));hit("place350",0,"clear floor")
 aim(bay(-.75,1.52),vec3(-1.4,0,1.2));hit("place350",0,"clear floor")
 aim(bay(0,1.67),vec3(0,1.6,1.2))
 local ray=castRayStatic
 castRayStatic=function()return .5 end;hit("place350",0,"clear floor")
 castRayStatic=ray;hit("place350")
 assert(not u.descending and not J.customerBusy({data=d}))
 near("und_trolley_trolley430",bay(0,1.67))
 for i=1,10 do hit("jack",1) end
 assert(j.baySent==24 and not j.ownSent and g.cfg[1][4]>.54 and not v.cmd)
 assert(J.customerBusy({data=d}) and not J.customerSupported(S,1))
 assert(j.active.jack==77)
 local backup=reload_save(d)
 assert(U.valid(backup) and backup.business.jack350.jack[2]>19 and backup.business.support430.jack==77)
 -- Restore before the customer vehicle has spawned. Leave a project
 -- stand attached so a report from one vehicle cannot clear the other.
 local restored=reload_save(backup)
 local b=restored.business
 b.support430.stand2=true
 b.jack350.stand2={.82,.52,0}
 b.heights430.stand2=.34
 local rs={data=restored,objects={},id=17,rot=Q,centre=centre}
 local mask=L.mask
 L.mask=function()end
 J.tick(rs,.02);L.mask=mask
 local rr=assert(rs.under.rig350)
 assert(rr.ownSent==17 and not rr.baySent and b.support430.jack==77)
 rs.bayCar=24
 J.tick(rs,.02)
 assert(rr.baySent==24 and g.cfg[3][4]==0 and g.cfg[1][4]>.54)
 J.receive(rs,17,rr.id,{{.4,3000},{0,0},{.34,3500}})
 assert(rs.under.stands and rr.load.stand2==3500 and not rr.load.jack)
 J.receive(rs,24,rr.id,{{.42,3200},{0,0},{0,0}})
 assert(rs.under.stands and rr.load.stand2==3500 and rr.load.jack==3200)
 J.clear(rs);v.cmd=nil
 backup.business.support430.jack=1.5;assert(not U.valid(backup))
 backup.business.support430.jack=77;backup.business.jack350.jack[1]=1e12;assert(not U.valid(backup))
 g.raised=true
 J.receive(S,17,j.id,{{.55,5600}});assert(not J.customerSupported(S,1))
 J.receive(S,24,j.id,{{.55,5600}})
 assert(J.customerSupported(S,1) and J.customerSupported(S,2) and not J.customerSupported(S,3))
 assert(not u.lift and not u.stands and S.raise==0)
 S.job.task,S.job.phase="brakeFL",2
 hit("jack",-1,"Refit")
 hit("stand1")
 aim(bay(-.82,.5),vec3(-1.35,0,1.2));hit("place350")
 assert(j.active.stand1==77 and g.cfg[2][4]==.27)
 for i=1,10 do hit("jack",-1) end
 assert(J.customerBusy({data=d}))
 J.receive(S,24,j.id,{{.10,0},{.27,4300}})
 assert(not j.active.jack and J.customerSupported(S,1) and not u.stands and not u.lift)
 hit("stand1",0,"take the weight")
 -- The ticket survives a recreated customer vehicle. Old reports cannot
 -- unlock wheel actions on the project or new vehicle.
 S.bayCar=25;J.tick(S,.01)
 assert(j.baySent==25 and not J.customerSupported(S,1))
 J.receive(S,24,j.id,{{.1,0},{.27,4200}});assert(not J.customerSupported(S,1))
 J.receive(S,25,j.id,{{.1,0},{.27,4300}});assert(J.customerSupported(S,1))
 for i=1,10 do hit("jack",1) end
 J.receive(S,25,j.id,{{.55,5300},{.27,0}})
 hit("stand1")
 aim(at(-4,19),vec3(-1.3,0,1.2));hit("place350")
 S.job.task,S.job.phase=nil,nil
 for i=1,10 do hit("jack",-1) end
 assert(J.customerBusy({data=d}))
 J.receive(S,25,j.id,{{.10,0}})
 assert(not J.customerBusy({data=d}) and not j.sent and not v.cmd)
 hit("jack")
 aim(at(0,25),vec3(0,1.3,1.2));hit("place350")
 hit("jack",1)
 assert(not j.sent and not v.cmd)
end
print("PASS",checks,"jack and stand actions, two-bay support, mixed callbacks and reloads")
""")''')
