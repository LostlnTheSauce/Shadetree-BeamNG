from pathlib import Path
base=Path('mod/lua/ge/extensions/shadetree')
def edit(file,*pairs):
 p=base/(file+'.lua')
 s=p.read_text(encoding='utf-8')
 for old,new in pairs:
  assert old in s,(p,old)
  s=s.replace(old,new,1)
 p.write_text(s,encoding='utf-8')
edit("shop",
 ('{"Indexing","Fit cam, then both sprockets","Aim at cam gear before installing chain","U / O    Set tooth offset to zero","One off impairs power, two block firing","Refit chain and remaining drive in reverse"}','{"Indexing","Fit cam, then both sprockets","Gold dots face at 6 and 12 o’clock","Scroll the cam gear before installing the chain","One tooth off costs power. Two prevent firing.","One crank turn from dots facing gives #1 compression."}'),
 ('RMB / LMB at the cam gear set the tooth offset. Aim for zero.','Chain off. Scroll cam dot down. Crank dot up.'))
edit("story800",
 ('   for i=1,8 do if plugs[i]~=true or wires[i]~=i or seat and seat[i]~=3 then dead=dead+1 end end','''   if shadetree_phase260 then
    local p=shadetree_phase260.state(d)
    dead=p.dead
    if p.cam~=0 then return say("Valve timing",p.why,"Expose the chain, lift it and scroll the large gear until its gold dot points down.") end
    if p.index~=0 and dead>0 then return say("Distributor","Check the rotor index.","Disconnect the boots, lift the cap and scroll the exposed rotor to zero.") end
    if p.tight>0 or p.ticks>0 then return say("Rocker preload",p.severe>0 and "A valve is held open." or "Check rocker nuts and preload.",
     "With the engine off, check pivot torque. Turn the crank on the stand until the rocker rests. Scroll the brass screw to Set.") end
   else
    for i=1,8 do if plugs[i]~=true or wires[i]~=i or seat and seat[i]~=3 then dead=dead+1 end end
   end'''),
 ('   if q[1]=="seal" and not t.cover and not t.seal then','''   if q[1]=="chain" and shadetree_phase260 then
    if not t.chain and d.bottom.angle%360~=shadetree_phase260.profile.dots then
     return say("Crank dot","Turn the small gear's gold dot to 12 o'clock.","3/4 in spanner. Scroll the crank snout until the dot points straight up.","turn")
    elseif not t.chain and t.offset~=0 then
     return say("Cam dot","Scroll the large gear until its gold dot points down.","The two dots should face each other before you fit the chain.","camgear")
    elseif not t.chain then
     return say("Front drive","Fit the timing chain over both gears.",right.." Gold dots face each other at #6 compression.","chain")
    elseif t.offset~=0 then
     return say("Valve timing","The cam gear is off by "..math.abs(t.offset).." tooth positions.","Remove the chain. Scroll the large gear until its dot points down and the crank dot points up.")
    end
   end
   if q[1]=="seal" and not t.cover and not t.seal then'''),
 ('  local j=missed(s.covers,true)','''  if shadetree_phase260 and d.phase260 then
   for i=1,16 do
    if shadetree_phase260.preload(d,i)~=0 then
     local bank=i<=8 and 1 or 2
     if s.covers[bank] then return say("Preload","Lift cover "..bank.." to check rocker "..i..".","3/8 in spanner. Loosen all four cover bolts first.") end
     local _,rise=shadetree_shortblock.lift(d,i)
     if rise>0.00001 then return say("Preload","Rocker "..i.." is lifted.","3/4 in spanner. Scroll the crank bolt until the rocker rests.","turn") end
     return say("Preload","Set rocker "..i.." at rest.","Select the screwdriver. Scroll the small brass screw above the pushrod to Set.","lash"..i)
    end
   end
  end
  local j=missed(s.covers,true)'''),
 ('   if not k[q[1]] then return say("Ignition","Fit the "..q[2]..".",left) end','''   if q[1]=="cap" and not k.cap and shadetree_phase260 then
    if d.phase260 and d.phase260.index~=0 then return say("Distributor","Scroll the rotor to zero.","At #1 compression the brass tip points to the gold tower.","rotor") end
    return say("Ignition","Fit the distributor cap.",left.." At #1 compression the rotor points to the gold tower.")
   end
   if not k[q[1]] then return say("Ignition","Fit the "..q[2]..".",left) end'''),
 ('   if w~=i then return say("Ignition leads","Connect lead "..i.." to plug "..i..".","Press E on the lead. Check each boot against the plug.") end','''   local target=shadetree_phase260 and shadetree_phase260.expected(d,i) or i
   if w~=target then
    local tip="Clockwise from gold 1 / 1 5 4 2 6 3 7 8. "
    if d.phase260 and d.phase260.index~=0 then tip=tip.."Scroll to route, or release all leads and re-index the rotor."
    elseif w==0 then tip=tip.."E on the loose boot. Free any crossed leads first."
    else tip=tip.."E releases a crossed lead. Reconnect both boots." end
    return say("Ignition leads","Connect lead "..i.." to plug "..target..".",tip,"wire"..i)
   end'''))

