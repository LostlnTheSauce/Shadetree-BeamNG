"""Redline parts terminal. Screen artwork is geometry so the cabinet needs no textures."""
from math import sin, cos, radians

def build(tri,box,cyl,pipe,save):
    # Local drawing dimensions are millimetres. The front of the desk faces -Y.
    a=radians(17)
    def lid(x,h,d):
        return x/1000,(118+h*sin(a)-d*cos(a))/1000,(16+h*cos(a)+d*sin(a))/1000
    def deck(x,y,h): return x/1000,y/1000,h/1000
    def face(mat,p):
        for i in range(2,len(p)):
            tri(mat,p[0],p[i-1],p[i])
    def pad(frame,mat,x,y,w,h,r,b,t):
        ring=[]
        for dx,dy,start in [(1,1,0),(-1,1,90),(-1,-1,180),(1,-1,270)]:
            for i in range(4):
                theta=radians(start+30*i)
                ring.append((x+dx*(w/2-r)+r*cos(theta),y+dy*(h/2-r)+r*sin(theta)))
        lo=[frame(X,Y,b) for X,Y in ring]
        hi=[frame(X,Y,t) for X,Y in ring]
        face(mat,hi)
        face(mat,lo[::-1])
        for i in range(len(lo)):
            face(mat,[lo[i-1],lo[i],hi[i],hi[i-1]])
    pad(deck,'rubber',0,0,406,267,12,0,11)
    pad(deck,'alloy',0,0,407,268,12,11,12)
    pad(deck,'dark',0,0,408,269,12,12,16)
    pad(deck,'rubber',0,28,369,134,6,16,17)
    pad(deck,'alloy',-18,-85,139,72,6,16,16.6)
    pad(deck,'rubber',-18,-85,137,70,5,16.6,17)
    box('red',-.018,-.118,.017,.033,.001,.0003)
    for s in (-1,1):
        pipe('rubber',[(s*.122,.118,.019),(s*.183,.118,.019)],.009,16)
        pipe('chrome',[(s*.126,.118,.019),(s*.13,.118,.019)],.0093,16)
        for n in range(14):
            box('rubber',s*.204,.014+n*.006,.005,.001,.003,.005)
    for row in range(6):
        keys=([1.4,1.1,1,1,5.5,1,1,1,1,1,1] if row==0 else
              [1+row*.12]+[1]*13+[2-row*.12])
        x=-.18
        for col,w in enumerate(keys):
            width=w*.0225
            color='red' if (row,col) in ((5,0),(2,14)) else 'dark'
            y=-.025+row*.021
            box(color,x+width/2,y,.017,width-.002,.018,.0025)
            box('chrome',x+width/2,y,.0195,.003 if w<2 else .018,.001,.0002)
            x+=width
    cyl('red',.005,.016,.017,.19,.086,16)
    box('glow',.168,-.134,.009,.007,.001,.0015)
    pad(lid,'dark',0,124,408,248,10,-5,2)
    pad(lid,'rubber',0,124,404,244,9,2,3)
    pad(lid,'dark',0,125,386,218,3,3,3.5)
    def panel(mat,x,h,w,t,d=4):
        face(mat,[lid(x+dx*w/2,h+dy*t/2,d) for dx,dy in ((-1,-1),(1,-1),(1,1),(-1,1))])
    panel('glass',0,239,4,3)
    panel('red',0,10,19,1)
    panel('rubber',0,216,385,35)
    panel('red',0,198,385,2,4.5)
    glyph={'R':'75765','E':'74747','D':'65556','L':'44447','I':'72227','N':'57775',
           '3':'71717','5':'74717','V':'55552','8':'75757'}
    def text(word,x,h,p,mat):
        for i,c in enumerate(word):
            if c=='N':
                for dx in (0,2): panel(mat,x+(4*i+dx)*p,h-2*p,.9*p,5*p,5)
                face(mat,[lid(x+(4*i+u)*p,h+v*p,5.1) for u,v in ((0,0),(2,-4),(2,-2.2),(0,.5))])
                continue
            for j,row in enumerate(glyph[c]):
                for k in range(3):
                    if int(row)&(4>>k): panel(mat,x+p*(4*i+k),h-p*j,p+.02,p+.02,5)
    for i in range(3):
        x=-180+i*8
        face('red',[lid(x+u,215+v,5) for u,v in ((0,-9),(5,-9),(11,9),(6,9))])
    text('REDLINE',-145,223,3.6,'glow')
    text('353',133,222,3,'chrome')
    text('V8',172,222,2.4,'red')
    panel('rubber',-150,106,85,181)
    for i in range(6):
        h=177-i*24
        panel('red' if i==1 else 'dark',-150,h,71,18,4.5)
        panel('ivory',-176,h,5,5,5)
        panel('chrome',-146,h,40-i%3*5,3,5)
    # Catalog tile, piston icon, price and call-to-action
    panel('rubber',-19,106,157,157)
    for i in range(6):
        panel('dark',-81+i*25,106,1,152,4.2)
        panel('dark',-19,44+i*25,152,1,4.2)
    panel('chrome',-19,95,13,68,5)
    panel('alloy',-19,95,6,66,5.1)
    def disc(mat,x,y,r,d):
        face(mat,[lid(x+r*cos(radians(i)),y+r*sin(radians(i)),d) for i in range(0,360,15)])
    disc('chrome',-19,60,19,5.2)
    disc('rubber',-19,60,12,5.4)
    panel('alloy',-19,135,64,50,5.2)
    panel('chrome',-29,135,30,50,5.3)
    for h in (143,149,155): panel('rubber',-19,h,65,3,5.4)
    disc('dark',-19,124,9,5.5)
    disc('ivory',-19,124,5,5.6)
    for i,w in enumerate((92,57,76,94,82,65,38)):
        panel('glow' if i==0 else 'chrome',76+w/2,173-i*14,w,6 if i==0 else 3)
    panel('red',128,49,106,27)
    panel('ivory',128,49,45,4,5)
    panel('glow',87,49,10,2,5)
    panel('glow',87,49,2,10,5.1)
    save('terminal')
