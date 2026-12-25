from pathlib import Path
base=Path('mod/lua/ge/extensions/shadetree')
def edit(file,*pairs):
 p=base/(file+'.lua')
 s=p.read_text(encoding='utf-8')
 for old,new in pairs:
  assert old in s,(p,old)
  s=s.replace(old,new,1)
 p.write_text(s,encoding='utf-8')
edit("spark",
 ('local takeoff=at(x,y-.037,-.062)','local takeoff=at(x,y+(j<2 and -.037 or -.090),-.062)'),
 ('span(a,a+up*.046,at(side*.205,-.373-j*.012,.061+j*.008),mid,0,4)','span(a,a+up*(.049+j*.006),at(side*.205,-.373-j*.012,.061+j*.008),mid,0,5)'),
 ('comb,4,4)','comb,5,4)'),
 ('k.."arc6",comb,takeoff','k.."arc7",comb,takeoff'),
 ('span(takeoff,takeoff+q*vec3(0,.045,-.015),tip+q*vec3(side*.040,0,.020),tip,9,4)','span(takeoff,takeoff+q*vec3(side*.014,.057,-.011),tip+q*vec3(side*.052,0,.007),tip,10,6)'),
 ('for j=1,10 do local id=k.."arc"','for j=1,13 do local id=k.."arc"'))

