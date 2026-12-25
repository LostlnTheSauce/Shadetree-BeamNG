from pathlib import Path
base=Path('mod/lua/ge/extensions/shadetree')
def edit(file,*pairs):
 p=base/(file+'.lua')
 s=p.read_text(encoding='utf-8')
 for old,new in pairs:
  assert old in s,(p,old)
  s=s.replace(old,new,1)
 p.write_text(s,encoding='utf-8')
edit("top",
 ('     return true,n==0 and "Timing marks aligned" or "Timing offset "..n','''     if shadetree_phase260 then return true,shadetree_phase260.camLabel(d) end
     return true,n==0 and "Timing marks aligned" or "Timing offset "..n'''),
 ('   if k=="camgear" then t.offset=0 end','''   if k=="camgear" then t.offset=0 end
   if shadetree_phase260 and k=="crankgear" and d.bottom and not t.crankgear then
     d.bottom.angle=shadetree_phase260.profile.dots
   end'''),
 ('     return toggle(t,k,names[k])','''     if k=="chain" and shadetree_phase260 and d.bottom then
       local dots=shadetree_phase260.profile.dots
       if not t.chain and d.bottom.angle%360~=dots then return false,"Turn crank to dot up / 3/4 in on snout" end
       d.bottom.angle=dots
       t.chain=not t.chain
       if not t.chain then return true,"Chain off / Scroll the cam gear to match the dots" end
       return true,t.offset==0 and "Dots face / Turn crank once for #1 compression" or "Cam off / E lift chain to correct"
     end
     return toggle(t,k,names[k])'''))
edit("surgery",
 ('.36,-.379,0,.418,-.379','.36,-.379,-.052,.412,-.379'),
 ('.334,-.379,0,.343,-.379','.334,-.379,-.024,.346,-.379'),
 ('   if key=="camgear" or key=="cam" and on then','''   if shadetree_phase260 and on then
     local dots=shadetree_phase260.profile.dots
     local crank=S.angle806 or S.data.bottom and S.data.bottom.angle or 0
     local shaft=(t.chain and crank or dots)+shadetree_phase260.profile.tooth*t.offset
     if key=="camgear" or key=="cam" then
       rot=quatFromEuler(0,-math.rad(shaft-(key=="camgear" and dots or 0))/2,0)*q
     elseif key=="crankgear" or key=="balancer" then
       rot=quatFromEuler(0,-math.rad(crank-(key=="crankgear" and dots or 0)),0)*q
     end
   elseif key=="camgear" or key=="cam" and on then'''),
 ('function M.label(S,key) return S.surgeryLabels[key] end','''function M.label(S,key)
 if shadetree_phase260 then
  local d=S.data
  if key=="camgear" and d.top.camgear then return shadetree_phase260.camLabel(d) end
  if key=="chain" then
   if d.top.chain then return shadetree_phase260.camLabel(d) end
   if d.bottom.angle%360~=shadetree_phase260.profile.dots then return "3/4 in / Turn crank dot up" end
   return d.top.offset==0 and "Dots face / E fit chain" or "Dots off / Wheel on cam gear"
  end
 end
 return S.surgeryLabels[key]
end'''))
edit("spark",
 ('local twist=quatFromEuler(0,0,(s.timing-10)*math.pi/180)*q','local twist=quatFromEuler(0,0,(s.timing-10)*math.pi/(shadetree_phase260 and -360 or 180))*q'),
 ('    if k=="rotor" and s.rotor and S.transfer','''    if k=="rotor" and s.rotor and shadetree_phase260 then
      rotation=quatFromEuler(0,0,math.rad(shadetree_phase260.rotor(S.data,S.angle806)))*q
    elseif k=="rotor" and s.rotor and S.transfer'''),
 ('local theta=(i-1)*math.pi/4','local theta=shadetree_phase260 and shadetree_phase260.tower(i) or (i-1)*math.pi/4'),
 ('  if k:sub(1,4)=="wire" then\n    local n=s.wires[i]','''  if k=="rotor" and s.rotor and shadetree_phase260 then return shadetree_phase260.indexLabel(S.data) end
  if k:sub(1,4)=="wire" then
    local n=s.wires[i]
    if shadetree_phase260 and n>0 and n~=shadetree_phase260.expected(S.data,i) then
      return "Lead "..i.." to "..n.." / Crossed / E release"
    end'''))
edit("handbook805",
 ('With chain off, aim at the cam gear. Set offset to zero.','Chain off. Scroll the cam gear until its dot points down, crank dot up.'),
 ('Fit the chain, cover gasket and timing cover.','Fit chain, gasket and cover. Dot to dot is #6 compression.'),
 ('Fit the balancer, water pump and belt.','Fit balancer, pump and belt. Scroll the centre bolt with 3/4 in to turn 15°.'), 
 ('A pivot left at 16 Nm can tick and wear the lifter. Stop the engine before lifting the cover to check it.','Stand, engine off. Turn the crank until the rocker rests. Scroll its brass screw with the screwdriver to Set. Loose ticks. Too tight leaks compression.'),
 ('Seat the distributor, then the rotor and cap.','At #1 compression, the rotor points to the gold lug. Scroll the exposed rotor to zero.'),
 ('The lead labels identify cylinders. Read the firing sequence as a timeline. Connect each lead to the plug carrying its number.','Scroll the 3/4 in crank bolt one turn after aligning the dots for #1 compression. Two turns complete a cycle. Read towers clockwise from the gold lug.'))

