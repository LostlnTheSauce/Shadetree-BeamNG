import math

def build(box,cyl,save,pipe):
    L=lambda a,b,t:tuple(a[i]+(b[i]-a[i])*t for i in range(3))
    # tripod legs, feet, braces and hub
    for ang in (90,210,330):
        c,s=math.cos(math.radians(ang)),math.sin(math.radians(ang))
        top=(0.03*c,0.03*s,0.58); foot=(0.33*c,0.33*s,0.03)
        pipe('chrome',[top,foot],0.012,10)
        cyl('rubber',0.024,0.0,0.03,0.33*c,0.33*s,12)
        cyl('dark',0.016,0.03,0.05,0.33*c,0.33*s,10)
        pipe('chrome',[L(top,foot,0.55),(0.026*c,0.026*s,0.34)],0.006,8)
        box('dark',0.034*c,0.034*s,0.58,0.02,0.02,0.03)
    cyl('dark',0.036,0.55,0.62,0,0,16)
    cyl('dark',0.03,0.32,0.36,0,0,14)
    cyl('chrome',0.022,0.30,0.95,0,0,16)
    cyl('dark',0.027,0.92,0.96,0,0,14)
    cyl('chrome',0.016,0.95,1.19,0,0,14)
    pipe('dark',[(0,-0.025,0.94),(0,-0.06,0.94)],0.006,8)
    box('red',0,-0.068,0.94,0.04,0.016,0.022)
    # T fitting and crossbar
    cyl('dark',0.024,1.165,1.215,0,0,16)
    pipe('chrome',[(-0.30,0,1.19),(0.30,0,1.19)],0.011,12)
    pipe('dark',[(0,-0.022,1.19),(0,-0.05,1.19)],0.006,8)
    box('ember',0,-0.058,1.19,0.036,0.014,0.02)
    # junction box with switch
    box('dark',0,0.047,0.86,0.07,0.044,0.09)
    box('red',0,0.073,0.875,0.018,0.012,0.026)
    box('paper',0,0.0695,0.835,0.05,0.002,0.025)
    for x in (-0.028,0.028):
        cyl('brass',0.005,0.904,0.914,x,0.047,8)
    zc=1.33
    for c in (-0.16,0.16):
        # yoke arms and pivot bolts
        for ax in (c-0.147,c+0.147):
            box('brass',ax,0,1.27,0.008,0.03,0.18)
            box('dark',ax,0,zc,0.012,0.022,0.022)
            box('brass',ax,0,1.19,0.01,0.03,0.03)
        # brass housing and bezel frame
        box('brass',c,0.01,zc,0.26,0.07,0.20)
        box('brass',c,-0.03,zc+0.1,0.28,0.02,0.02)
        box('brass',c,-0.03,zc-0.1,0.28,0.02,0.02)
        box('brass',c-0.13,-0.03,zc,0.02,0.02,0.22)
        box('brass',c+0.13,-0.03,zc,0.02,0.02,0.22)
        for sx in (-1,1):
            for sz in (-1,1):
                cyl('chrome',0.004,zc+sz*0.1-0.004,zc+sz*0.1+0.004,c+sx*0.13,-0.041,8)
        # reflector, LED cores, lens
        box('ivory',c,-0.026,zc,0.24,0.008,0.18)
        for i in range(4):
            for j in range(3):
                box('glow',c-0.084+i*0.056,-0.032,zc-0.054+j*0.054,0.036,0.006,0.036)
        box('glass',c,-0.037,zc,0.24,0.003,0.18)
        # wire cage
        for dx in (-0.1,-0.05,0,0.05,0.1):
            pipe('dark',[(c+dx,-0.04,zc+0.1),(c+dx,-0.062,zc+0.088),(c+dx,-0.062,zc-0.088),(c+dx,-0.04,zc-0.1)],0.0028,6)
        for dz in (-0.05,0,0.05):
            pipe('dark',[(c-0.13,-0.04,zc+dz),(c-0.116,-0.065,zc+dz),(c+0.116,-0.065,zc+dz),(c+0.13,-0.04,zc+dz)],0.0028,6)
        # rear heat sink fins and label
        for k in range(11):
            box('dark',c-0.11+k*0.022,0.056,zc,0.006,0.024,0.18)
        box('dark',c,0.05,zc,0.24,0.012,0.18)
        box('paper',c,0.01,zc+0.101,0.09,0.04,0.002)
        box('red',c,-0.0105,zc+0.1015,0.2,0.006,0.003)
        # angled carry handle with rubber grip
        pipe('chrome',[(c-0.09,0.01,zc+0.1),(c-0.07,0.02,1.535),(c+0.07,0.02,1.535),(c+0.09,0.01,zc+0.1)],0.009,10)
        pipe('rubber',[(c-0.05,0.02,1.535),(c+0.05,0.02,1.535)],0.015,12)
        for hx in (c-0.09,c+0.09):
            box('brass',hx,0.01,zc+0.104,0.026,0.026,0.008)
        # cable gland and lead to junction box
        cyl('dark',0.01,zc-0.115,zc-0.1,c+0.06,0.03,10)
        pipe('rubber',[(c+0.06,0.03,zc-0.115),(c*0.6+0.06,0.05,1.17),(c*0.2,0.06,1.05),(c*0.15,0.05,0.905)],0.006,8)
    # main supply cable down mast and across floor to plug
    pipe('rubber',[(0,0.05,0.815),(0.02,0.06,0.6),(0.03,0.09,0.3),(0.05,0.14,0.009),(0.15,0.35,0.009),(0.05,0.55,0.009),(-0.12,0.62,0.009)],0.008,8)
    box('dark',-0.155,0.63,0.02,0.06,0.04,0.04)
    box('ember',-0.155,0.63,0.041,0.03,0.02,0.003)
    for py in (0.622,0.638):
        box('brass',-0.195,py,0.02,0.02,0.004,0.008)
    save('workTripod')
