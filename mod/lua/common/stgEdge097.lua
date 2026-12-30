-- Straightedge and feeler blades on the gasket face of a removed head.
-- The blade either slides under the bar or it does not. The player does the rest.
local E={}
E.view={.60,.80,.04,true}
local blades={2,3,4,5,6,8,10,12,15}
-- Share of the bow found along each line. A head bends mostly end to end.
local lines={
 {"Lengthwise",1,0},{"Corner to corner",.93,math.atan(130/590)},
 {"Other corners",.86,-math.atan(130/590)},{"Across the middle",.22,math.pi*.5}}
function E.owned(d) return shadetree_garage290 and shadetree_garage290.owns350(d,"edge097") or false end
local function held(S)
 local o=S.grip10 and S.data.bay1000 and S.data.bay1000.items[S.grip10]
 if o and o.cargo and o.cargo.k=="head" and S.inspect105 then return o end
end
function E.state(S)
 local o=held(S)
 local m=S.edge097
 if not o or m and m.o~=o then S.edge097=nil;return end
 return m,o
end
-- Thousandths of bow in this casting, whatever gasket it wore.
function E.bow(o)
 local c=o.cargo
 for _,r in ipairs(c.wear or {}) do if r.key=="head"..c.sku then return r.warp097 or 0 end end
 return 0
end
function E.slides(o,line,blade) return blades[blade]<=.6+E.bow(o)*lines[line][2] end
local function text(o,m)
 return string.format("%s   /   .%03d blade %s",lines[m.line][1],blades[m.blade],E.slides(o,m.line,m.blade) and "slides under" or "will not go under")
end
function E.hint(S)
 local m,o=E.state(S)
 if m then return text(o,m).."   /   Scroll   Blade   /   E   Move bar" end
 o=held(S)
 if o and E.owned(S.data) then return "E   Lay straightedge on the face   /   Scroll   Turn" end
end
function E.act(S,cmd,delta)
 local o=held(S)
 if not o or not E.owned(S.data) or (cmd~="use" and cmd~="scroll" and cmd~="wheelFallback") then return end
 local m=E.state(S)
 if cmd=="use" then
  if not m then S.edge097={o=o,line=1,blade=1}
  elseif m.line==#lines then S.edge097=nil
  else m.line=m.line+1 end
  S.visualChange=true
  return true
 end
 if not m or delta==0 then return end
 m.blade=math.max(1,math.min(#blades,m.blade+(delta>0 and 1 or -1)))
 S.visualChange=true
 return true
end
-- p and q are the head's own frame. The gasket face is z=0 looking down.
function E.draw(S,o,p,q,show)
 local m=E.state(S)
 if not m or m.o~=o then
  if S.objects and S.objects.edge097 then show("edge097","edge097",vec3(0,0,-1000),q);show("feeler097","feeler097",vec3(0,0,-1000),q) end
  return
 end
 local r=quatFromEuler(0,0,lines[m.line][3])*q
 show("edge097","edge097",p,r)
 -- A blade that fits is pushed under the bar. One that does not stops at it.
 show("feeler097","feeler097",p+r*vec3(E.slides(o,m.line,m.blade) and -.014 or .012,.03,-.0012),r)
end
return E
