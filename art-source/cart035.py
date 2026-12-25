"""Rolling assembly cabinet. Local origin on the work mat, +Y faces stand."""
def build(save,box,cyl,pipe):
    # Low shelf, swivel casters, tubular rails and recessed hardware.
    box('oxblood',0,0,-.792,1.31,.66,.048)
    box('rubber',0,0,-.745,1.27,.62,.009)
    for x in (-.595,.595):
        for y in (-.271,.271):
            box('red',x,y,-.747,.062,.062,.50)
            cyl('nickel',.043,-.825,-.791,x,y,16)
            for s in (-1,1):
                box('alloy',x+.019*s,y,-.885,.009,.054,.066)
            pipe('rubber',[(x-.016,y,-.879),(x+.016,y,-.879)],.05,20)
            pipe('chrome',[(x-.028,y,-.879),(x+.028,y,-.879)],.014,10)
            for s in (-1,1):box('alloy',x+s*.028,y,-.885,.002,.012,.012)
    for y in (-.32,.32):
        box('red',0,y,-.75,1.3,.019,.048)
        box('dark',0,y,-.342,1.28,.018,.292)
        for x,w in [(-.36,.54),(.27,.69)]:
            for z in [-.334,-.24,-.146]:
                box('red',x,y*1.03,z,w,.023,.089)
                box('dark',x,y*1.065,z+.042,w-.04,.012,.034)
                box('nickel',x,y*1.09,z+.069,w-.04,.018,.009)
                box('ivory',x-.17,y*1.07,z+.012,.064,.021,.019)
    box('red',0,0,-.355,1.305,.643,.316)
    box('dark',0,0,-.048,1.334,.69,.045)
    box('rubber',0,0,-.005,1.318,.679,.005)
    for x in [-.642,-.32,0,.32,.642]:
        box('ash',x,0,0,.005,.642,.004)
    for y in (-.331,.331):
        box('red',0,y,0,1.32,.016,.022)
        for i,x in enumerate([-.48,-.16,.16,.48]):
            for j in range(i+1):
                box('paper',x+(j-i*.5)*.018,y,.022,.011,.015,.002)
    pipe('chrome',[(-.64,-.24,-.055),(-.77,-.24,.04),(-.77,.24,.04),(-.64,.24,-.055)],.014)
    pipe('rubber',[(-.77,-.208,.04),(-.77,.208,.04)],.021)
    box('oxblood',.747,0,-.073,.184,.558,.034)
    box('rubber',.748,0,-.039,.175,.544,.008)
    for x in [.666,.83]:box('red',x,0,-.036,.011,.56,.028)
    for y in [-.275,.275]:box('red',.747,y,-.036,.171,.012,.028)
    for i in range(3):
        x=.699+.047*i
        cyl('nickel',.013+.002*i,-.03,.005,x,-.20,14)
        cyl('dark',.009+.002*i,.005,.006,x,-.20,6)
    save('serviceCart')
