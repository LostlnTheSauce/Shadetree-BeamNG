"""Original drive-through Alder pit shelter and burnout lane markers.
Run in the Shadetree folder. The service lane is four metres wide and open
at both ends. All equipment stays outside the painted travel path.
"""
from pathlib import Path
exec(Path('project700.py').read_text(encoding='utf8').split('# wash station')[0])
# Four telescoping columns on rubberized runners, trusses and striped canopy.
for x in [-2.32,2.32]:
    for y in [-2.92,2.92]:
        b('rubber',x,y,0,.39,.42,.34)
        b('alloy',x,y,1.44,.105,.105,2.84)
        b('nickel',x,y,.92,.145,.145,1.69)
        for z in [.34,.67,1.62]: b('dark',x,y,z,.18,.18,.083)
        for z in [.5,.83]: b('paper',x,y,z,.156,.156,.145)
        pipe('alloy',[(x,y,2.06),(x,y*.763,2.72)],.039,6)
        pipe('alloy',[(x,y,2.06),(x*.69,y,2.72)],.039,6)
    b('dark',x,0,2.83,.15,6.15,.13)
    for y in [-1.54,1.54]:
        b('dark',x*.86,y,2.75,.215,2.21,.094)
        b('glow',x*.86,y,2.695,.17,2.13,.025)
    for y in [-3,0,3]:
        pipe('alloy',[(x,y,2.77),(0,y,3.64)],.043,6)
        b('dark',0,y,2.81,4.61,.099,.082)
    b('denim',x*1.04,0,2.824,.075,6.17,.315)
    b('paper',x*1.04,0,2.662,.077,6.18,.055)
    for k in range(12):
        y=-3.09+.515*k
        p,q=(x*1.06,y,2.98),(x*1.06,y+.515,2.98)
        u,v=(0,y,3.815),(0,y+.515,3.815)
        for a,c,e in [(p,u,q),(v,q,u)]:
            mat='ivory' if k in (1,10) else 'blue'
            tri(mat,a,c,e);tri(mat,a,e,c)
for end in [-1,1]:
    y=3.08*end
    b('dark',0,y,2.85,4.98,.085,.505)
    b('paper',0,y,2.583,4.98,.091,.039)
    for x in (-2.12,2.12):
        for k in range(5):
            for j in range(4):
                if (k+j)%2==0:b('ivory',x+.121*(k-2),y+.054*end,2.85+.121*(j-1.5),.121,.025,.121)
    sign('ALDER PITS',0,y+.055*end,2.858,.36,'glow',end==1)
    for x in [-2.44,2.44]:
        tri('denim',(0,y,3.801),(x,y,2.982),(0,y,2.982))
        tri('denim',(0,y,3.801),(0,y,2.982),(x,y,2.982))
    # Low-profile, two-sided last-pass readout on the end trusses.
    # Dynamic digits share the same strip-lane transform in timing900.lua.
    b('alloy',0,3.147*end,3.296,1.81,.114,.408)
    b('dark',0,3.210*end,3.296,1.77,.022,.375)
    sign('ET',.697*end,3.230*end,3.296,.157,'ivory',end==1)
# Tool chest and slick rack, entirely on one side.
b('rubber',2.25,-.15,.035,.59,1.38,.255)
b('oxblood',2.25,-.15,.599,.59,1.38,.896)
b('nickel',2.25,-.15,1.063,.632,1.417,.047)
for k in range(6):
    b('red',1.957,-.15,.245+k*.14,.027,1.30,.123)
    b('chrome',1.922,-.15,.277+k*.14,.05,1.19,.021)
for k in range(3):
    z=.273*k
    lathe('rubber',[(.198,z),(.312,z),(.342,z+.035),(.342,z+.24),(.312,z+.27),(.198,z+.27),(.198,z)],2.38,1.6,20)
    lathe('faded',[(.247,z+.271),(.26,z+.271)],2.38,1.6,20)
for k in range(3):
    y=-.58+.223*k
    cyl('blue',.066,1.09,1.316,2.25,y,10)
    cyl('ivory',.067,1.136,1.239,2.25,y,10)
    cyl('dark',.033,1.315,1.356,2.25,y,10)
save("pit130")
# Marker boards along both outer edges and short stripes on the lane edges.
for origin,x in ((0,2.95),(-8.9,-2.95)):
    for off in [-2.07,2.07]:
        for k in range(15):
            b('faded' if k%4 else 'paper',origin+off,-34.5+k*2.12,.019,.084,1.25,.006)
        for y in (-35,-3):
            b('paper',origin+off*.79,y,.019,.94,.091,.006)
    for y,name in ((-33,'BURNOUT'),(-5,'STAGE')):
        xx=origin+x
        b('rubber',xx,y,.061,.85,.48,.181)
        b('dark',xx,y,.53,.08,.08,.94)
        b('dark',xx,y,.846,1.45,.12,.50)
        sign(name,xx,y-.069,.846,.21,'ivory')
        b('paper',xx,y-.067,.632,1.43,.021,.064)
        for dx in [-.55,.55]: b('glow',xx+dx,y-.067,1.035,.22,.018,.029)
save("burnout130")

