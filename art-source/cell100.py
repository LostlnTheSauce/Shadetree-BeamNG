"""Drive-through rolling road and portable engine analyzer. SI, local +Y forward."""
from math import sin,cos,tau
def build(box,cyl,pipe,tri,save):
    def rod(k,a,b,r,n=10):pipe(k,[a,b],r,n)
    def loop(k,x,y,z,r,t):
        pipe(k,[(x+r*cos(i*tau/40),y,z+r*sin(i*tau/40)) for i in range(41)],t,6)
    # Recessed steel channels, outboard tie downs and four grooved drums
    y=-1.37
    for s in [-1,1]:
        x=.76*s
        box('dark',x,0,.005,.82,6.4,.01)
        for i in range(18):
            v=-3.02+.355*i
            if abs(v-y)>.56:
                box('slate',x,v,.012,.75,.345,.006)
                for dx in [-.33,.33]:cyl('chrome',.012,.015,.018,x+dx,v,6)
        for dx in [-.39,.39]:
            box('paper',x+dx,0,.013,.028,6.4,.006)
        for v in [y-.219,y+.219]:
            rod('chrome',(x-.325,v,-.153),(x+.325,v,-.153),.18,48)
            for j in range(17):
                a=x-.30+j*.037
                rod('alloy',(a,v,-.153),(a+.008,v,-.153),.181,36)
        for u in [-1,1]:
            box('ember',x+.352*u,y,.022,.046,1.02,.018)
            for v in [-.43,0,.43]:cyl('chrome',.018,.031,.041,x+.352*u,y+v,6)
        for v in [-2.81,-2.38,.16,1.68,2.33]:
            for q in [1,-1]:
                rod('ivory',(x+.19*q,v,.017),(x,v+.14,.017),.016,6)
        box('paper',1.45*s,y,.006,.54,.075,.01)
        for j in range(9):
            a=1.27*s
            rod('paper',(a,y-.75+j*.17,.012),(a+.13*s,y-.67+j*.17,.012),.028,6)
        for v in [-2.2,1.6]:
            box('dark',1.41*s,v,.015,.22,.21,.03)
            loop('brass',1.41*s,v,.056,.063,.012)
    # Cooling fan and wheeled shroud
    fan_x=-2.02  # keep the center lane clear on exit
    for x in (fan_x-.47,fan_x+.47):
        box('dark',x,3.53,.14,.065,.82,.08)
        box('ember',x,3.53,.51,.052,.057,.77)
        for a in (-.29,.29):rod('rubber',(x-.046,3.53+a,.075),(x+.046,3.53+a,.075),.073,16)
    for v in (3.39,3.67):loop('ember',fan_x,v,.69,.43,.035)
    rod('dark',(fan_x,3.39,.69),(fan_x,3.67,.69),.431,40)
    for j in range(8):
        a=tau*j/8
        def fan(r,t):return (fan_x+r*cos(a+t),3.35,.69+r*sin(a+t))
        for t in [0,.27]:
            tri('alloy',fan(.055,.06),fan(.40,t),fan(.40,t+.27))
        rod('chrome',(fan_x,3.325,.69),(fan_x+.43*cos(a),3.325,.69+.43*sin(a)),.007,6)
    for j in range(1,7):loop('alloy',fan_x,3.32,.69,.062*j,.005)
    cyl('dark',.22,0,.065,1.87,1.35)
    cyl('alloy',.049,.06,1.63,1.87,1.35)
    box('rubber',1.87,1.35,1.63,1.18,.10,.71)
    box('dark',1.87,1.29,1.63,1.10,.027,.643)
    for j in range(6):box('slate',1.87,1.27,1.39+.082*j,1,.005,.005)
    for k,o in [('paper',.1),('glass',-.09)]:
        pipe(k,[(1.41+j*.06,1.26,1.46+o+.215*sin(j*.183)+.008*j) for j in range(16)],.011,6)
    box('ember',1.59,1.26,1.90,.42,.02,.035)
    pipe('rubber',[(1.82,1.36,1.36),(1.65,1.45,.95),(1.78,1.49,.04),(1.93,.87,.018),(1.6,.23,.018),(1.1,-.15,.018)],.016)
    save('dynoDeck')
    # Instrument cart, oscilloscope trace and two test leads
    for x in (-.245,.245):
        for v in (-.166,.166):
            rod('rubber',(x-.026,v,.047),(x+.026,v,.047),.046,16)
            box('chrome',x,v,.51,.025,.025,.85)
    for z in (.125,.48,.92):box('red',0,0,z,.59,.42,.038)
    for i in range(3):
        box('dark',0,0,.58+i*.122,.53,.36,.117)
        box('chrome',0,-.19,.606+i*.122,.37,.018,.021)
    box('ivory',0,0,1.098,.51,.32,.31)
    box('rubber',-.066,-.17,1.10,.32,.023,.25)
    for j in range(7):box('slate',-.066,-.183,1.004+j*.032,.30,.003,.002)
    pipe('glass',[(-.21+i*.004,-.188,1.105+.062*sin(i*.34)**9) for i in range(71)],.004,5)
    for j,k in enumerate(('red','rubber')):
        x=.145+j*.064
        for v in range(3):rod('dark',(x,-.155,1.083+v*.054),(x,-.187,1.083+v*.054),.021)
        pipe(k,[(x,-.166,1.01),(x,-.252,.92),(.27+j*.08,-.25,.405),(.37+j*.08,-.13,.355),(.399+j*.08,.12,.68),(.28,.115,.94)],.009)
    save('analyzer')
