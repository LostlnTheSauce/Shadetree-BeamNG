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
 ('local ranks={}',('local ranks={}\nlocal camPressure={[0]=1,.87,.57}')),
 (' local p=d.phase260\n if p==nil then return true end',' if type(d)~="table" then return false end\n local p=d.phase260\n if p==nil then return true end'),
 (' -- A full numeric array survives the JSON table/array round trip.',' -- A full numeric array survives the JSON table/array round trip.\n for i in pairs(p.preload) do if not integer(i,1,2*spec.plugCount) then return false end end'),
 ('local p=({[0]=1,.87,.57})[math.abs(offset)] or .57','local p=camPressure[math.abs(offset)] or .57'),
 (' if not d.top.chain then\n  stroke=',' if phase%90==0 then stroke="#"..spec.order[phase/90+1].." compression TDC" end\n if not d.top.chain then\n  stroke='),
 ('local msg=offset==0 and "Dot down" or string.format("%+d tooth / %s",offset,offset>0 and "Scroll down" or "Scroll up")','local msg=offset==0 and "Dot down / Wheel index" or string.format("%+d / %s",offset,offset>0 and "Scroll down" or "Scroll up")'),
 (' -- Black cap +X lug is #1.',' -- Gold +X lug is #1.'),
 ('if not d.aux or d.aux.fitted.pulley>0 then','if not d.aux or d.aux.fitted and (d.aux.fitted.pulley or 0)>0 then'))
edit("bottom",('   b.angle=(b.angle+(delta<0 and -step or step))%720','''   -- An older save may carry a non-detent angle. The first turn finds
   -- the next detent in the selected direction, so TDC is always reachable.
   local slot=delta<0 and math.ceil(b.angle/step)-1 or math.floor(b.angle/step)+1
   b.angle=(slot*step)%720'''))

