-- Circuit time attack for West Coast track days. Solo PB ghost, rolling delta,
-- gate and sector bests, track day log and a read-only paddock overview.
-- Owns business.circuit900 only. Reads racing500, never writes it.
-- Legacy saves are valid when the record is nil.
local M={}
local fmt,min,max,floor,sqrt=string.format,math.min,math.max,math.floor,math.sqrt
local CAP,GATES,HISTORY,DAYS,TRACKS=360,128,10,8,8
local COURSES={
 ["016-Short"]={name="West Coast Short",km=2.58,targets={88.483,94.126,100.725,107.503,115.206,123.695,135.308}},
 ["013-Long"]={name="West Coast Long",km=4.36,targets={139.371,147.907,158.463,167.526,176.954,189.242,207.329}}
}
local ORDER={"016-Short","013-Long"}
local CLUB={"Mara","Luis","Jules","Rocco","Ivy","Wes","Kit"}
local MEDALS={{1,"Platinum"},{3,"Gold"},{5,"Silver"},{7,"Bronze"}}
local session -- live track day, never saved
local armed -- confirmation ticket for permanent actions, never saved

local function num(x,a,b) return type(x)=="number" and x==x and x>=a and x<=b end
local function int(x,a,b) return num(x,a,b) and x%1==0 end
local function round(x,n) local f=10^(n or 3);return floor(x*f+.5)/f end
local function clone(t)
 if type(t)~="table" then return t end
 local u={}
 for k,v in pairs(t) do u[k]=clone(v) end
 return u
end
local function time(t)
 if not num(t,0,1e5) then return "-:--.---" end
 return fmt("%d:%06.3f",floor(t/60),t%60)
end
local function signed(x) return num(x,-1e5,1e5) and fmt("%+.3f s",x) or "" end
local function today() return os and os.date and os.date("%Y-%m-%d %H:%M") or "" end
local function vector(p)
 local k=type(p)
 return k=="table" or k=="userdata" or k=="cdata"
end

-- Validation -----------------------------------------------------------------
local function list(t,n,fn)
 if type(t)~="table" or #t>n then return false end
 for k,v in pairs(t) do if not int(k,1,n) or not fn(v) then return false end end
 return true
end
local function seconds(v) return num(v,0,1e5) end
local function point(p)
 return type(p)=="table" and #p==5 and list(p,5,function(x) return num(x,-1e6,1e6) end)
end
local function pair(p) return type(p)=="table" and #p==2 and num(p[1],0,1e5) and num(p[2],-1e6,1e6) end
local function entry(h)
 return type(h)=="table" and num(h.t,0,1e5) and type(h.valid)=="boolean" and (h.pb==nil or type(h.pb)=="boolean")
  and (h.score==nil or num(h.score,0,1e6)) and (h.delta==nil or num(h.delta,-1e5,1e5))
end
local function day(x)
 return type(x)=="table" and int(x.laps,0,1e6) and int(x.clean,0,1e6) and (x.best==nil or seconds(x.best))
  and (x.gain==nil or seconds(x.gain)) and (x.score==nil or num(x.score,0,1e9)) and (x.date==nil or type(x.date)=="string")
end
local function track(tr)
 if type(tr)~="table" then return false end
 for _,k in ipairs({"laps","clean","bestStreak"}) do if tr[k]~=nil and not int(tr[k],0,1e9) then return false end end
 for _,k in ipairs({"best","first","score"}) do if tr[k]~=nil and not num(tr[k],0,1e6) then return false end end
 if tr.sectors~=nil and not list(tr.sectors,3,seconds) then return false end
 if tr.segs~=nil and not list(tr.segs,GATES,seconds) then return false end
 if tr.history~=nil and not list(tr.history,HISTORY,entry) then return false end
 if tr.days~=nil and not list(tr.days,DAYS,day) then return false end
 local g=tr.ghost
 if g~=nil then
  if type(g)~="table" or not num(g.t,1,1e5) or not list(g.trace,CAP+1,point) or #g.trace<2 then return false end
  if g.gates~=nil and not list(g.gates,GATES,pair) then return false end
  if g.splits~=nil and not list(g.splits,3,seconds) then return false end
  if g.build~=nil and type(g.build)~="string" or g.date~=nil and type(g.date)~="string" then return false end
 end
 return true
end
function M.valid(r)
 if r==nil then return true end
 if type(r)~="table" or r.v~=1 or type(r.tracks)~="table" then return false end
 if r.ghost~=nil and type(r.ghost)~="boolean" or r.delta~=nil and type(r.delta)~="boolean" then return false end
 local n=0
 for k,tr in pairs(r.tracks) do
  n=n+1
  if n>TRACKS or type(k)~="string" or #k>32 or not track(tr) then return false end
 end
 return true
end
-- business table, then record: nil none yet, false damaged.
local function book(d)
 local b=type(d)=="table" and type(d.business)=="table" and d.business or nil
 if not b then return end
 if not M.valid(b.circuit900) then return b,false end
 return b,b.circuit900
end

-- Scoring --------------------------------------------------------------------
local function medal(course,t)
 local c=COURSES[course]
 if not c or not num(t,0,1e5) then return end
 for _,m in ipairs(MEDALS) do if t<c.targets[m[1]] then return m[2] end end
end
local function rank(course,t)
 local c=COURSES[course]
 if not c or not num(t,0,1e5) then return end
 for i,v in ipairs(c.targets) do if t<v then return i end end
 return #CLUB+1
end
-- Slowest club benchmark still ahead of you.
local function benchmark(course,t)
 local c=COURSES[course]
 if not c then return end
 for i=#c.targets,1,-1 do
  local v=c.targets[i]
  if not t or t>=v then return {name=CLUB[i],t=v,gap=t and round(t-v) or nil} end
 end
end
-- 1000 points at the club record, +2% per extra consecutive clean lap, max +20%.
local function points(course,t,streak,tr)
 local c=COURSES[course]
 local ref=c and c.targets[1] or tr.first or t
 return floor(1000*ref/t*(1+min(.2,.02*max(0,streak-1)))+.5)
end
local function ideal(tr)
 local list=tr and (tr.segs and #tr.segs>=2 and tr.segs or tr.sectors and #tr.sectors==3 and tr.sectors)
 if not list then return end
 local s=0
 for _,v in ipairs(list) do s=s+v end
 return round(s)
end
local function colour(s,k,v)
 local best=s.sectors and s.sectors[k]
 if not best or v<best then return "purple" end
 local pb=s.ghost and s.ghost.splits and s.ghost.splits[k]
 if pb and v<pb then return "green" end
 return "yellow"
end

-- Live session ---------------------------------------------------------------
-- Cursor search on a monotonic trace column. O(1) amortised per frame.
local function lookup(trace,c,x,k)
 local n=#trace
 if n<2 then return nil,1 end
 c=max(1,min(c or 1,n-1))
 while c<n-1 and trace[c+1][k]<=x do c=c+1 end
 while c>1 and trace[c][k]>x do c=c-1 end
 local a,b=trace[c],trace[c+1]
 local span=b[k]-a[k]
 return span>0 and max(0,min(1,(x-a[k])/span)) or 0,c
end
function M.begin(d,course,gates,build)
 session=nil
 armed=nil
 if type(course)~="string" or #course>32 or not int(gates,2,GATES) then return false end
 local b,r=book(d)
 if not b or r==false then return false end
 local tr=r and r.tracks[course]
 session={d=d,course=course,n=gates,build=type(build)=="string" and build:sub(1,80) or nil,
  ghost=tr and clone(tr.ghost),sectors=tr and clone(tr.sectors),segs=tr and tr.segs and #tr.segs==gates and clone(tr.segs) or nil,
  start=tr and tr.best,ideal=ideal(tr),opts={ghost=not r or r.ghost~=false,delta=not r or r.delta~=false},
  laps=0,clean=0,streak=0,score=0,top=0}
 return true
end
function M.active() return session~=nil end
function M.launch()
 local s=session
 if not s then return end
 s.lap={trace={},gates={{0,0}},dist=0,next=2,nextT=0,interval=.25,offset=0}
 s.dc,s.gc,s.roll,s.gateDelta,s.segDelta=1,1,nil,nil,nil
end
function M.tick(pos,t)
 local s=session
 local L=s and s.lap
 if not L or not vector(pos) or not num(t,0,1e5) then return end
 local x,y,z=pos.x,pos.y,pos.z
 if not (num(x,-1e6,1e6) and num(y,-1e6,1e6) and num(z,-1e6,1e6)) then return end
 if L.x then
  local step=sqrt((x-L.x)^2+(y-L.y)^2+(z-L.z)^2)
  if step<60 then L.dist=L.dist+step else L.broken=true end
 end
 L.x,L.y,L.z,L.t=x,y,z,t
 if t>=L.nextT then
  local trace=L.trace
  trace[#trace+1]={round(t),round(x,2),round(y,2),round(z,2),round(L.dist,1)}
  L.nextT=t+L.interval
  if #trace>=CAP then
   local small={}
   for i=1,#trace,2 do small[#small+1]=trace[i] end
   L.trace,L.interval=small,L.interval*2
  end
 end
 local g=s.ghost
 if g then
  local f,c=lookup(g.trace,s.dc,L.dist+L.offset,5)
  s.dc=c
  if f then
   local a,b=g.trace[c],g.trace[c+1]
   s.roll=round(t-(a[1]+(b[1]-a[1])*f),2)
  end
 end
end
-- Gates 2..n in order. Each one re-anchors the rolling delta to the ghost.
function M.gate(i,at)
 local s=session
 local L=s and s.lap
 if not L or not int(i,2,s.n) or not num(at,0,1e5) then return end
 if i~=L.next then L.skip=true end
 L.next=i+1
 if L.gates[i] then return end
 L.gates[i]={round(at),round(L.dist,1)}
 local g=s.ghost and s.ghost.gates and s.ghost.gates[i]
 if g then
  s.gateDelta=round(at-g[1])
  L.offset=g[2]-L.dist
 end
 local prev=L.gates[i-1]
 local best=s.segs and s.segs[i-1]
 s.segDelta=prev and best and round(at-prev[1]-best) or nil
end
function M.lap(d,row,persist)
 local s=session
 local L=s and s.lap
 if s then s.lap,s.roll=nil,nil end
 if not L or d~=s.d or type(row)~="table" or not num(row.elapsed,1,1e5) then return end
 local b,old=book(d)
 if not b or old==false then return end
 local t=round(row.elapsed)
 local valid=row.valid==true and not L.broken
 if L.x then L.trace[#L.trace+1]={t,round(L.x,2),round(L.y,2),round(L.z,2),round(L.dist,1)} end
 local r=old and clone(old) or {v=1,tracks={}}
 local tr=r.tracks[s.course]
 if not tr then
  local n=0
  for _ in pairs(r.tracks) do n=n+1 end
  if n>=TRACKS then return end
  tr={laps=0,clean=0};r.tracks[s.course]=tr
 end
 tr.laps=(tr.laps or 0)+1
 local beforeClean,beforeStreak=s.clean,s.streak
 local info={t=t,valid=valid,delta=s.ghost and round(t-s.ghost.t) or nil}
 local sp=row.splits
 sp=type(sp)=="table" and #sp==3 and list(sp,3,seconds) and sp or nil
 if valid then
  tr.clean=(tr.clean or 0)+1
  s.clean,s.streak=s.clean+1,s.streak+1
  tr.bestStreak=max(tr.bestStreak or 0,s.streak)
  info.score,info.medal,info.streak=points(s.course,t,s.streak,tr),medal(s.course,t),s.streak
  tr.first=tr.first or t
  if not tr.best or t<tr.best then info.pb=true;tr.best=t end
  tr.score=max(tr.score or 0,info.score)
  if sp then
   info.sectors={}
   tr.sectors=tr.sectors or {}
   for k=1,3 do
    info.sectors[k]=colour(s,k,sp[k])
    tr.sectors[k]=min(tr.sectors[k] or 1e5,round(sp[k]))
   end
  end
  local complete=not L.skip
  for k=1,s.n do if not L.gates[k] then complete=false end end
  if complete then
   if not tr.segs or #tr.segs~=s.n then tr.segs={} end
   for k=1,s.n do
    local seg=round((k<s.n and L.gates[k+1][1] or t)-L.gates[k][1])
    if seg>0 then tr.segs[k]=min(tr.segs[k] or 1e5,seg) end
   end
   if #tr.segs~=s.n then tr.segs=nil end
  end
  if (not tr.ghost or t<tr.ghost.t) and #L.trace>=2 then
   tr.ghost={t=t,trace=L.trace,gates=complete and L.gates or nil,splits=sp and clone(sp),build=s.build,date=today()}
   info.ghost=true
  end
 else
  s.streak=0
 end
 tr.history=tr.history or {}
 table.insert(tr.history,1,{t=t,valid=valid,pb=info.pb,score=info.score,delta=info.delta})
 while #tr.history>HISTORY do table.remove(tr.history) end
 info.ideal=ideal(tr)
 b.circuit900=r
 if persist then
  local ok,saved=pcall(persist,d)
  if not (ok and saved) then s.clean,s.streak=beforeClean,beforeStreak;b.circuit900=old;info.saved=false;s.last=info;return info end
 end
 s.laps=s.laps+1;info.saved=true
 if info.ghost then s.ghost=clone(tr.ghost) end
 s.sectors,s.ideal=clone(tr.sectors),info.ideal
 s.segs=tr.segs and clone(tr.segs) or nil
 if valid then
  s.best=min(s.best or 1e5,t)
  s.score,s.top=s.score+info.score,max(s.top,info.score)
 end
 s.last=info
 return info
end
-- Ends the track day and logs it. Returns the day card or nil.
function M.stop(d,persist)
 local s=session
 session=nil
 armed=nil
 if not s or s.laps==0 or d~=s.d then return end
 local b,old=book(d)
 local tr=old and old.tracks[s.course]
 if not tr then return end
 local r=clone(old)
 tr=r.tracks[s.course]
 local card={date=today(),laps=s.laps,clean=s.clean,best=s.best,score=s.score}
 if s.best and s.start and s.best<s.start then card.gain=round(s.start-s.best) end
 tr.days=tr.days or {}
 table.insert(tr.days,1,card)
 while #tr.days>DAYS do table.remove(tr.days) end
 b.circuit900=r
 if persist then
  local ok,saved=pcall(persist,d)
  if not (ok and saved) then b.circuit900=old;return end
 end
 card=clone(card);card.course=s.course
 return card
end
-- Compact HUD payload for the lap panel. Nil when no track day is open.
function M.hud(splits)
 local s=session
 if not s then return nil end
 local h={course=s.course,laps=s.laps,clean=s.clean,streak=s.streak,best=s.best,score=s.score,top=s.top,
  ghost=s.ghost and s.ghost.t,ideal=s.ideal,gate=s.gateDelta,segment=s.segDelta,last=s.last,
  medal=medal(s.course,s.best),next=benchmark(s.course,s.best or s.start)}
 if s.opts.delta then h.delta=s.roll end
 if type(splits)=="table" then
  h.sectors={}
  for k=1,min(3,#splits) do if seconds(splits[k]) then h.sectors[k]=colour(s,k,splits[k]) end end
 end
 return h
end
-- Optional PB ghost marker. Visual only, skipped beyond 300 m of the player.
function M.draw(player)
 local s=session
 local L=s and s.lap
 local g=s and s.ghost
 if not L or not g or not L.t or not s.opts.ghost or not debugDrawer or not vec3 or not ColorF then return end
 local f,c=lookup(g.trace,s.gc,L.t,1)
 if not f then return end
 s.gc=c
 local a,b=g.trace[c],g.trace[c+1]
 local x,y,z=a[2]+(b[2]-a[2])*f,a[3]+(b[3]-a[3])*f,a[4]+(b[4]-a[4])*f
 if vector(player) and num(player.x,-1e6,1e6) and num(player.y,-1e6,1e6) and (x-player.x)^2+(y-player.y)^2>90000 then return end
 pcall(function()
  debugDrawer:drawSphere(vec3(x,y,z+.7),.9,ColorF(.62,.42,1,.45))
  if s.opts.delta and s.roll and ColorI then
   debugDrawer:drawTextAdvanced(vec3(x,y,z+2.3),"PB  "..signed(s.roll),ColorF(1,1,1,1),true,false,ColorI(40,20,70,200))
  end
 end)
end

-- Paddock --------------------------------------------------------------------
-- Read-only digest of racing500 plus circuit bests for each West Coast layout.
function M.paddock(d)
 local b,cr=book(d)
 local rc=b and type(b.racing500)=="table" and b.racing500 or nil
 local o={laps=0,clean=0,passes=0,wins=0,entries=0,courses={}}
 local recent={}
 if rc then
  o.entries=int(rc.entries,0,1e9) and rc.entries or 0
  for _,v in ipairs(type(rc.runs)=="table" and rc.runs or {}) do
   if type(v)=="table" then
    if v.kind=="lap" then
     o.laps=o.laps+1
     if v.valid==true then
      o.clean=o.clean+1
      local c=v.course
      if type(c)=="string" and num(v.elapsed,1,1e5) and (not recent[c] or v.elapsed<recent[c]) then recent[c]=v.elapsed end
     end
    elseif v.kind=="drag" then
     o.passes=o.passes+1
     if v.win==true then o.wins=o.wins+1 end
    end
    if not o.last and type(v.event)=="string" then
     o.last={event=v.event,result=type(v.result)=="string" and v.result or "",date=type(v.date)=="string" and v.date or ""}
    end
   end
  end
 end
 local cups=rc and type(rc.cups)=="table" and rc.cups or {}
 for _,id in ipairs(ORDER) do
  local c=COURSES[id]
  local tr=cr and cr.tracks[id]
  local cup=num(cups[id],0,1e5) and cups[id] or nil
  o.courses[#o.courses+1]={id=id,name=c.name,km=c.km,recent=recent[id],cup=cup,rank=rank(id,cup),
   best=tr and tr.best,medal=tr and medal(id,tr.best),laps=tr and tr.laps or 0}
 end
 return o
end
-- Neat read-only data for a custom UI.
function M.summary(d)
 local _,r=book(d)
 local out={ok=r~=false,ghost=not r or r.ghost~=false,delta=not r or r.delta~=false,tracks={},paddock=M.paddock(d),live=M.hud()}
 for _,id in ipairs(ORDER) do
  local c=COURSES[id]
  local tr=r and r.tracks[id] or {}
  out.tracks[#out.tracks+1]={id=id,name=c.name,km=c.km,best=tr.best,medal=medal(id,tr.best),ideal=ideal(tr),
   score=tr.score,laps=tr.laps or 0,clean=tr.clean or 0,bestStreak=tr.bestStreak or 0,ghost=tr.ghost and tr.ghost.t,
   sectors=clone(tr.sectors),days=clone(tr.days) or {},history=clone(tr.history) or {},next=benchmark(id,tr.best)}
 end
 return out
end

-- Laptop ---------------------------------------------------------------------
-- Rows 1 ghost, 2 delta, 3 Short record, 4 Long record, 5 paddock.
function M.rows(d)
 local b,r=book(d)
 if not b then return {} end
 local t={}
 local function row(name,spec,tip,action,lines)
  t[#t+1]={name=name,spec=spec,tip=tip,action=action,mesh="longblock",lines=lines}
 end
 if r==false then
  row("Circuit records","Check garage records","The time attack record could not be read. Nothing will be changed.","Locked")
  return t
 end
 local ghost,delta=not r or r.ghost~=false,not r or r.delta~=false
 row("Ghost car   "..(ghost and "On" or "Off"),"Personal best   /   replay on track",
  "A translucent marker replays your fastest clean lap of this layout. Visual only, no collision.","Toggle")
 row("Live delta   "..(delta and "On" or "Off"),"Rolling   /   gate   /   sector",
  "Live gap to your PB ghost. Resyncs at every numbered gate so it never drifts.","Toggle")
 for _,id in ipairs(ORDER) do
  local c=COURSES[id]
  local tr=r and r.tracks[id]
  local lines={}
  if tr and tr.best then
   local m=medal(id,tr.best)
   lines[#lines+1]=fmt("Personal best   %s%s",time(tr.best),m and "   /   "..m or "")
   local i=ideal(tr)
   if i then lines[#lines+1]=fmt("Ideal lap   %s   /   %.3f s on the table",time(i),max(0,tr.best-i)) end
   if tr.sectors and #tr.sectors==3 then
    lines[#lines+1]=fmt("Best sectors   %.3f   /   %.3f   /   %.3f",tr.sectors[1],tr.sectors[2],tr.sectors[3])
   end
   lines[#lines+1]=fmt("Time attack   %d pts   /   %d laps   /   %d clean   /   best streak %d",tr.score or 0,tr.laps or 0,tr.clean or 0,tr.bestStreak or 0)
   if tr.ghost then lines[#lines+1]=fmt("Ghost   %s   /   %s",time(tr.ghost.t),tr.ghost.date or "") end
  else
   lines[#lines+1]="No clean lap yet. Arm a West Coast track day and set a time."
  end
  local nb=benchmark(id,tr and tr.best)
  lines[#lines+1]=nb and fmt("Next benchmark   %s   %s%s",nb.name,time(nb.t),nb.gap and fmt("   /   %.3f s to find",nb.gap) or "") or "Every club benchmark beaten."
  for k=1,min(3,tr and tr.days and #tr.days or 0) do
   local x=tr.days[k]
   lines[#lines+1]=fmt("Track day   %s   /   %d laps, %d clean   /   %s%s",x.date or "",x.laps,x.clean,time(x.best),x.gain and fmt("   /   -%.3f s",x.gain) or "")
  end
  row(c.name,(tr and tr.best and "PB "..time(tr.best) or "No time").."   ·   "..fmt("%.2f km",c.km),
   "Clears this layout's PB, ghost, sectors and track day log. Race night history stays.",armed==id and "Confirm clear" or "Clear record",lines)
 end
 local p=M.paddock(d)
 local lines={fmt("Race office entries   %d",p.entries)}
 for _,c in ipairs(p.courses) do
  lines[#lines+1]=fmt("%s   /   circuit PB %s   /   Coast Cup %s%s",c.name,time(c.best),time(c.cup),c.rank and fmt("   P%d of 8",c.rank) or "")
 end
 if p.last then lines[#lines+1]=fmt("Last   %s   /   %s   /   %s",p.last.event,p.last.result,p.last.date) end
 row("Paddock",fmt("%d laps   /   %d strip passes   /   %d wins",p.laps,p.passes,p.wins),
  "Recent race nights and track days from the timing office. Read only.","Overview",lines)
 return t
end
-- Every change commits whole or not at all.
function M.buy(d,i)
 local confirm=armed
 armed=nil
 if not int(i,1,5) then return false,"Choose a row" end
 local b,r=book(d)
 if not b then return false,"Open a workshop first" end
 if r==false then return false,"Check garage records" end
 if i==5 then
  local p=M.paddock(d)
  return true,fmt("Paddock   /   %d laps, %d clean   /   %d passes, %d wins",p.laps,p.clean,p.passes,p.wins)
 end
 local old=b.circuit900
 local opt
 local ok,done,msg=pcall(function()
  local n=old and clone(old) or {v=1,tracks={}}
  if i<=2 then
   local k=i==1 and "ghost" or "delta"
   local on=n[k]==false
   if on then n[k]=nil else n[k]=false end
   b.circuit900=n
   opt={k,on}
   return true,(i==1 and "Ghost car   " or "Live delta   ")..(on and "On" or "Off")
  end
  local id=ORDER[i-2]
  if session and session.course==id then return false,"End the track session first" end
  if not (old and old.tracks[id]) then return false,"No record to clear" end
  if confirm~=id then armed=id;return true,"Press again to clear "..COURSES[id].name end
  n.tracks[id]=nil
  b.circuit900=n
  return true,COURSES[id].name.." record cleared"
 end)
 if ok and done and M.valid(b.circuit900) then
  if opt and session then session.opts[opt[1]]=opt[2] end
  return true,msg
 end
 b.circuit900=old
 armed=nil
 return false,ok and msg or "Change rolled back"
end

function M.onExtensionUnloaded() session=nil;armed=nil end
M.courses,M.time=COURSES,time
M.onClientEndMission=M.onExtensionUnloaded
return M
