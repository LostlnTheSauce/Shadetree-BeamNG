gameplay_walk={isWalking=function()return true end}
scenetree={findObjectById=function() return {setScale=function()end} end}
-- Use BeamNG's real transform math and the same three-dimensional targets that
-- the renderer registers. No inspection. Static raycast only stubs the room.
local up=vec3(0,0,1)
local D=shadetree_direct1000
local groups={shortblock="bottomTargets",service="serviceTargets",surgery="surgeryTargets",spark="sparkTargets"}
local hits,biased,total,obstructed=0,0,0,{}
local function probe(S,kind,id,n)
 if not groups[kind] then return end
 local d=S.data
 S.rot=quatFromEuler(0,0,.7)
 S.mount=vec3(2.8,3,1.2)
 S.bench=vec3(2,1,.9)
 S.objects,S.pos=S.objects or {},{}
 S.standStage=d.service.stage
 local function spawn(k)S.objects[k]=k end
 local function move(k,p,q)assert(S.objects[k] and p.x and q.w,k)end
 local q=quatFromEuler(0,d.service.index*math.pi/4,0)*S.rot
 assert(D.prepare(S))
 for _,mod in ipairs({shadetree_spark,shadetree_service,shadetree_surgery,shadetree_shortblock,shadetree_maintenance}) do
  mod.position(S,spawn,move,q)
 end
 D.finish(S)
 local p=assert(S[groups[kind]][id],kind.." "..id.." target missing")
 local function good(eye,x)
  local h=D.pick(S,eye,(x-eye):normalized())
  return h and h.kind==kind and h.id==id and h.level==n,h
 end
 local side=(p-S.mount):dot(S.rot*vec3(1,0,0))>0 and 1 or -1
 local cp=id:find("^front") and vec3(.26*side,.98,.41) or vec3(.73*side,.19,.58)
 local eye=S.mount+S.rot*cp
 local ok,h=good(eye,p)
 local name=kind.."."..id
 if not ok then
  local blocked=h and h.kind.."."..h.id or "none"
  eye=S.mount+S.rot*vec3(.82*side,-.32,.45)
  ok,h=good(eye,p)
  if not ok then
   obstructed[name]=blocked.." / "..(h and h.kind.."."..h.id or "none")
   return
  end
 end
 hits=hits+1
 local x=(eye-p):cross(up):normalized()*.004
 for _,edge in ipairs({p+x,p-x,p+up*.004,p-up*.004}) do
  local hit,other=good(eye,edge)
  if hit then biased=biased+1 else print("Edge miss",name,other and other.kind.."."..other.id or "none") end
  total=total+1
 end
 core_camera.getPosition=function() return eye end
 core_camera.getForward=function() return (p-eye):normalized() end
 return true
end
local function report()
 local errors={}
 for k,v in pairs(obstructed) do errors[#errors+1]=k.." -> "..v end
 table.sort(errors)
 print("Direct targets: "..hits.." centers, "..biased.." / "..total.." (4 mm edge samples)")
 assert(#errors==0,table.concat(errors,"; "))
 assert(hits>=481 and biased>=total*.98)
end
