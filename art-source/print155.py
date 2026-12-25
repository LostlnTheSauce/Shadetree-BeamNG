"""Hand-lettered shop enamel panels. Reuse the 140 atlas writer."""
from pathlib import Path
writer=Path("print140.py").read_text()
exec(writer[:writer.index('board(0,')].replace('4096','2048'))
for i,x in enumerate((-1.85,3.73)):
 im=Image.new('RGB',(2048,560),('#e7c797','#1b3540')[i]);D=ImageDraw.Draw(im)
 col=('#212d32','#ffdd9a')[i]
 stripe=('#b44425','#cf5735')[i]
 for y in (25,516):D.rectangle((18,y,2026,y+18),stripe)
 for j in range(3):
  for l in range(6):
   if (l+j)%2==0:D.rectangle((54+j*68,76+l*68,122+j*68,144+l*68),col)
 label(('ALDER SPEED SHOP','WEST COAST')[i],(320,78,1660,292),col,'impact')
 label(('MOTOR WORKS    /    EST. 1968','DRAG STRIP    •    FRIDAY NIGHT')[i],(332,396,1645,88),stripe if not i else cream,'arialbd')
 for j in range(10500):
  a,b=rng.randrange(2048),rng.randrange(560)
  D.point((a,b),rng.choice([cream,navy,red]))
 paste(im,0,i*2.25,x,6.625,2.792,2.041,.558)
for n,x in enumerate((.665,.966,1.34)):
 im=Image.new('RGB',(512,142),[red,blue,red][n]);D=ImageDraw.Draw(im)
 label(('GASKETS','FILTERS','REDLINE')[n],(16,15,480,112),cream,'impact')
 paste(im,n/2,5,x,4.517,.271,[.18,.16,.25][n],.067)
exec(writer[writer.index("A.save(out/"):].replace('140','155').replace('sling155','sling140'))

