from pathlib import Path
base=Path('mod/lua/ge/extensions/shadetree')
def edit(file,*pairs):
 p=base/(file+'.lua')
 s=p.read_text(encoding='utf-8')
 for old,new in pairs:
  assert old in s,(p,old)
  s=s.replace(old,new,1)
 p.write_text(s,encoding='utf-8')
edit("assembly",
 ('"fixtures1000","bay1000"','"fixtures1000","bay1000","surface280","phase260"'),
 ('function M.valid(d,stored)\n if type(d)=="table" then','function M.valid(d,stored)\n if type(d)=="table" then\n  if shadetree_firstfire270 and not shadetree_firstfire270.valid(d.fire270) then return false end'),
 (' elseif delta~=0 then return false,"Use K to remove or fit"', ''' elseif k=="rotor" and delta~=0 and shadetree_phase260 then return shadetree_phase260.index(d,delta)
 elseif delta~=0 then return false,"Use K to remove or fit"'''),
 ('if s.dist then s.loose180=nil end','if s.dist then s.loose180=nil;if shadetree_phase260 then shadetree_phase260.reset(d) end end'),
 ('function M.looseSpark(d)','function M.looseSpark(d)\n if shadetree_phase260 then shadetree_phase260.reset(d) end'),
 ('s.cap,s.rotor,s.dist,s.loose180=false,false,false,nil','s.cap,s.rotor,s.dist,s.loose180=false,false,false,nil\n   if shadetree_phase260 then shadetree_phase260.reset(d) end'),
 ('s.rockers[i]=not s.rockers[i]','s.rockers[i]=not s.rockers[i]\n   if shadetree_phase260 then shadetree_phase260.reset(d,i) end'),
 (' local dead,loose=0,0',''' if shadetree_phase260 and d.phase260 then
   local st=shadetree_phase260.state(d)
   if st.severe>0 or st.index~=0 then return st.dead,st.dead>0 and st.why or nil end
 end
 local dead,loose=0,0'''),
 (' return timing*(1-math.min(3,(M.sparkStatus(d)))/8)',''' if shadetree_phase260 and d.phase260 then
   local st=shadetree_phase260.state(d)
   timing=timing*.99^st.ticks*.96^(st.tight-st.severe)
 end
 return timing*(1-math.min(3,(M.sparkStatus(d)))/8)'''))
edit('phase260',('if not s then return true end','if not s or not s.wires or not s.plugs then return true end'),
 ('v.torque[k]<3','v.torque and (v.torque[k] or 0)<3'),
 ('local t=d.top\n local shaft','local t=d.top or {}\n local shaft'),
 ('spec.tooth*t.offset','spec.tooth*(t.offset or 0)'))
edit('direct1000',(' delta=delta or 0',''' delta=delta or 0
 if shadetree_phase260 then
  local ok,msg=shadetree_phase260.action(S,hit,delta)
  if ok~=nil then return ok,msg end
 end'''))
edit('shortblock',
 ('at(.015,.236,-.495)','at(.015,.258,-.482)'),
 ('at(0,-.022,-.55)','at(0,.015,-.603)'),
 ('if b.crank then mark("turn",at(0,.397,-.38),"Crank   "..b.angle.." deg    U / O index 15 deg",3) end','''if b.crank and not S.grip10 then
    mark("turn",at(0,t.balancer and .422 or .384,-.379),shadetree_phase260 and shadetree_phase260.crankLabel(S.data) or ("Crank   "..b.angle.." deg    U / O index 15 deg"),3)
  end'''),
 ('if math.abs(a)>=width*.5 then return 0,0 end','''local bias=shadetree_phase260 and shadetree_phase260.preload(data,i) or 0
  local offset=bias==2 and .00060 or bias*.00015
  if math.abs(a)>=width*.5 then return v.rockers[i] and v.rods[i] and math.max(0,offset) or 0,0 end'''),
 ('and cam*ratio or 0,cam','and math.max(0,cam*ratio+offset) or 0,cam'))
edit('service',
 ('      small("rod",cup,rodAxis,.20)','''      if shadetree_phase260 then
        local n=shadetree_phase260.preload(S.data,i)
        local screw=pivot+turn*vec3(-.025,0,-n*.00045)
        local id="lash"..i
        part(id,"adjust260",installed and screw or hidden,quatFromEuler(0,0,n*math.pi/3)*turn)
        if installed and stand and S.service and not fitted and d.torque[i]==3 then
          targets[id]=screw+turn*vec3(0,0,.010)
        end
      end
      small("rod",cup,rodAxis,.20)'''),
 ('if r<math.max(radius<.05 and radius+.005 or radius,t*(pattern and .035 or .026))','''local near=k=="turn" and .020 or k:match("^lash%d+$") and .012
        if r<(near or math.max(radius<.05 and radius+.005 or radius,t*(pattern and .035 or .026)))'''),
 ('local function state(S,k)','local function state(S,k)\n  if k:match("^lash%d+$") then return true,"efi","Preload" end'),
 ('function M.label(S,k)','function M.label(S,k)\n  if shadetree_phase260 and k:match("^lash%d+$") then return shadetree_phase260.lashLabel(S.data,tonumber(k:sub(5))) end'))

