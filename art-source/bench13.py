import math
def build(box,cyl,save,pipe):
    m=.006;C,S,P=math.cos,math.sin,math.pi
    box('rubber',0,0,m/2,1.2,.52,m)
    for i in range(-23,24):box('rubber',i*.025,0,m+.001,.006,.5,.002)
    x,y=-.33,.02
    cyl('red',.085,m,m+.028,x,y,32);cyl('dark',.088,m+.028,m+.032,x,y,32);cyl('red',.078,m+.032,m+.05,x,y,32)
    for d in(-1,1):
        box('red',x+d*.1,y,m+.008,.06,.075,.016);cyl('chrome',.011,m+.016,m+.026,x+d*.11,y,6)
        pipe('chrome',[(x+d*.07,y-.03,m+.04),(x+d*.1,y-.065,m+.04)],.005,8)
        box('red',x+d*.058,y+.03,m+.088,.008,.15,.05);box('red',x+d*.045,y-.05,m+.14,.01,.07,.03)
    box('red',x,y+.03,m+.088,.11,.17,.076)
    box('red',x,y+.09,m+.16,.2,.05,.07);box('red',x,y+.145,m+.155,.08,.06,.05)
    box('red',x,y+.01,m+.16,.2,.05,.07);box('red',x,y-.075,m+.115,.08,.12,.07)
    box('chrome',x,y+.062,m+.175,.19,.006,.036);box('chrome',x,y+.038,m+.175,.19,.006,.036)
    for k in range(7):
        box('dark',x,y+.0585,m+.16+k*.005,.19,.001,.0012);box('dark',x,y+.0415,m+.16+k*.005,.19,.001,.0012)
    zs=m+.11
    pipe('chrome',[(x,y-.1,zs),(x,y-.17,zs)],.011,16)
    pipe('chrome',[(x,y-.134,zs),(x,y-.139,zs)],.017,16)
    pipe('chrome',[(x+.0125*C(t*.4),y-.14-t*.0006,zs+.0125*S(t*.4)) for t in range(46)],.0025,6)
    pipe('chrome',[(x,y-.168,zs),(x,y-.2,zs)],.017,16)
    pipe('chrome',[(x-.13,y-.185,zs),(x+.07,y-.185,zs)],.0055,10)
    pipe('chrome',[(x-.142,y-.185,zs),(x-.128,y-.185,zs)],.01,12)
    pipe('chrome',[(x+.068,y-.185,zs),(x+.082,y-.185,zs)],.01,12)
    dx,dy=.02,.08
    box('dark',dx,dy,m+.033,.05,.06,.054);box('alloy',dx,dy,m+.003,.052,.062,.006)
    pipe('chrome',[(dx+.025,dy,m+.035),(dx+.04,dy,m+.035)],.006,12)
    pipe('red',[(dx+.04,dy,m+.035),(dx+.04,dy-.02,m+.045)],.003,8)
    cyl('chrome',.006,m+.06,m+.27,dx,dy,16);box('chrome',dx,dy,m+.24,.018,.018,.018)
    pipe('chrome',[(dx,dy-.009,m+.24),(dx,dy-.12,m+.24)],.004,10)
    yd,dz=dy-.125,m+.165
    box('chrome',dx,yd,m+.24,.016,.016,.016);cyl('chrome',.003,m+.188,m+.232,dx,yd,10)
    cyl('chrome',.005,m+.187,m+.196,dx,yd,12)
    pipe('chrome',[(dx,yd+.008,dz),(dx,yd-.008,dz)],.026,32)
    pipe('ivory',[(dx,yd-.008,dz),(dx,yd-.009,dz)],.022,32)
    pipe('ivory',[(dx+.008,yd-.009,dz-.008),(dx+.008,yd-.0094,dz-.008)],.005,16)
    for k in range(50):
        a=2*P*k/50;s=.0014 if k%5==0 else .0007
        box('dark',dx+.019*S(a),yd-.0093,dz+.019*C(a),s,.0005,s)
    for k in range(9):box('red',dx+.0021*k*S(.6),yd-.0097,dz+.0021*k*C(.6),.0011,.0005,.0011)
    pipe('chrome',[(dx,yd-.009,dz),(dx,yd-.0115,dz)],.0025,12)
    pipe('glass',[(dx,yd-.0099,dz),(dx,yd-.011,dz)],.0225,32)
    cyl('chrome',.0045,dz-.042,dz-.024,dx,yd,12);cyl('chrome',.0018,dz-.06,dz-.042,dx,yd,8)
    cyl('red',.003,dz-.064,dz-.06,dx,yd,10);box('alloy',dx,yd,m+.05,.05,.04,.098)
    ox,oy=.2,-.05
    cyl('brass',.05,m,m+.075,ox,oy,32);cyl('dark',.051,m+.004,m+.008,ox,oy,32)
    cyl('paper',.0505,m+.025,m+.055,ox,oy,32);cyl('red',.0507,m+.033,m+.047,ox,oy,32)
    for i in range(6):cyl('brass',.05-.0065*i,m+.075+i*.006,m+.081+i*.006,ox,oy,32)
    cyl('brass',.009,m+.111,m+.125,ox,oy,16);cyl('chrome',.012,m+.122,m+.132,ox,oy,6)
    cyl('chrome',.008,m+.03,m+.1,ox-.056,oy,16);cyl('chrome',.011,m+.1,m+.105,ox-.056,oy,16)
    pipe('brass',[(ox,oy+.045,m+.02),(ox,oy+.075,m+.03),(ox,oy+.085,m+.06),(ox,oy+.07,m+.09),(ox,oy+.03,m+.1)],.004,8)
    h=[(0,0,.13),(0,-.005,.16),(.01,-.025,.18),(.03,-.06,.17),(.05,-.1,.12),(.07,-.13,.06),(.09,-.155,.025),(.11,-.17,.014)]
    pipe('rubber',[(ox+a,oy+b,m+c) for a,b,c in h],.005,10)
    pipe('brass',[(ox+.105,oy-.166,m+.014),(ox+.13,oy-.182,m+.014)],.0065,10)
    pipe('brass',[(ox+.13,oy-.182,m+.014),(ox+.145,oy-.192,m+.014)],.003,8)
    cyl('dark',.012,m,m+.0008,ox+.15,oy-.19,16)
    sx,sy,W,D=.46,-.01,.2,.14
    box('blue',sx,sy,m+.003,W,D,.006);box('dark',sx,sy,m+.009,W-.012,D-.012,.006)
    for d in(-1,1):
        box('blue',sx,sy+d*(D/2-.003),m+.02,W,.006,.04);box('blue',sx+d*(W/2-.003),sy,m+.02,.006,D,.04)
        box('chrome',sx+d*.06,sy-D/2-.002,m+.032,.02,.004,.012)
    box('blue',sx,sy+D/2+.008,m+.04+D/2,W,.008,D);box('paper',sx,sy+D/2+.0035,m+.12,.1,.001,.04)
    pipe('chrome',[(sx-W/2,sy+D/2+.004,m+.04),(sx+W/2,sy+D/2+.004,m+.04)],.004,10)
    pipe('chrome',[(sx-.04,sy+.078,m+.18),(sx-.03,sy+.078,m+.2),(sx+.03,sy+.078,m+.2),(sx+.04,sy+.078,m+.18)],.004,8)
    box('alloy',sx,sy+.035,m+.0135,.18,.012,.003)
    for i in range(8):
        r=.0065+i*.0008;px=sx-.08+i*.022
        cyl('chrome',r,m+.012,m+.037+i*.001,px,sy+.035,16);cyl('dark',r*.6,m+.03,m+.0375+i*.001,px,sy+.035,6)
    for i in range(6):
        px=sx-.075+i*.03
        cyl('chrome',.0085,m+.012,m+.05,px,sy-.005,16);cyl('dark',.005,m+.04,m+.0505,px,sy-.005,6)
    pipe('chrome',[(sx-.07,sy-.026,m+.016),(sx+.06,sy-.026,m+.016)],.0035,10)
    box('chrome',sx+.064,sy-.026,m+.016,.008,.007,.007)
    pipe('chrome',[(sx-.07,sy-.047,m+.019),(sx+.042,sy-.047,m+.019)],.0055,10)
    pipe('rubber',[(sx-.078,sy-.047,m+.019),(sx-.02,sy-.047,m+.019)],.0068,10)
    cyl('chrome',.013,m+.012,m+.027,sx+.055,sy-.047,20);box('dark',sx+.055,sy-.047,m+.029,.006,.012,.004)
    save('machinist')
