from PIL import Image,ImageDraw,ImageFont
import sys,random
out=sys.argv[1]+'/paper.png';random.seed(4)
W,H=1296,1680;im=Image.new('RGB',(W,H),(246,243,232));d=ImageDraw.Draw(im)
F=lambda n,s:ImageFont.truetype('C:/Windows/Fonts/'+n,s)
P=F('consolab.ttf',38);hand=F('segoepr.ttf',44);small=F('segoepr.ttf',36);ink=(28,44,104);pr=(70,70,72)
for y in range(190,H-40,62):d.line((50,y,W-50,y),fill=(196,208,216),width=2)
def write(x,y,t,f=hand,c=ink):
    for ch in t:
        d.text((x,y+random.uniform(-1.6,1.6)),ch,font=f,fill=c,anchor='ls');x+=f.getlength(ch)
def head(y,t):
    d.rectangle((50,y-46,W-50,y+10),fill=(222,221,210));d.text((66,y),t,font=P,fill=pr,anchor='ls')
write(70,176,"Barstow",F('segoepr.ttf',56))
d.text((W-66,170),'IN THE GARAGE',font=P,fill=pr,anchor='rs')
y=252;head(y,'OFF THE CAR')
off=["Valve cover, left","Exhaust manifold, left","Spark plugs  1 3 5 7","Upper radiator hose"]
for i,t in enumerate(off):write(84,y+62*(i+1)-4,"-  "+t)
write(820,y+62*2-4,"left bench",small,(120,120,125));write(820,y+62*3-4,"left bench",small,(120,120,125))
y=252+62*6;head(y,'LAST READINGS');
for i,(a,b,c) in enumerate([("Compression","150 148 152 149","Tue"),("","151 147 150 149",""),("Oil, hot idle","34 psi","Mon"),("Last pass","15.23 @ 91.4","Sun")]):
    write(84,y+62*(i+1)-4,a);write(470,y+62*(i+1)-4,b);write(1100,y+62*(i+1)-4,c,small,(120,120,125))
y=252+62*12;head(y,'MY NOTES')
for i,t in enumerate(["look at #5 plug again before it goes back in","bolts for the manifold are in the tray","need: valve cover gasket","beat Wes!!"]):write(84,y+62*(i+1)-4,t,hand,(40,40,44))
im.save(out)
