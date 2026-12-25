from pathlib import Path
base=Path('mod/lua/ge/extensions/shadetree')
def edit(file,*pairs):
 p=base/(file+'.lua')
 s=p.read_text(encoding='utf-8')
 for old,new in pairs:
  assert old in s,(p,old)
  s=s.replace(old,new,1)
 p.write_text(s,encoding='utf-8')
edit('phase260',
 ('then return .456,true end','then return .454,false end'),
 (' local stroke=phase==0 and "#1 compression TDC" or phase==360 and "#1 overlap TDC" or\n   phase%180==0 and "#1 BDC" or phase<180 and "Power" or phase<360 and "Exhaust" or phase<540 and "Intake" or "Compression"',' local stroke=phase<180 and "Power" or phase<360 and "Exhaust" or phase<540 and "Intake" or "Compression"'))
edit('story800',('  if a.fitted.starter==0 then','  if a and a.fitted.starter==0 then'))

