"""Dial caliper, 1.8.3. Millimetres, lying face up, jaws to -Y.
../render143/runtime/python.exe caliper183.py      safe to run again"""
_c=open('tools160b.py').read();exec(_c[:_c.index('@part\ndef compression')])
X0=-112
def beam():
    prism('satin111',[(X0,-8),(118,-8),(118,8),(X0,8)],4,8,bevel=.5)
    prism('steel807',[(X0+22,-1.6),(116,-1.6),(116,1.6),(X0+22,1.6)],7.9,8.25)
    for i in range(37):
        x=X0+26+i*5;L=4.6 if i%2==0 else 2.8
        loft('dark',[[(x-.22,-7.6,z),(x+.22,-7.6,z),(x+.22,-7.6+L,z),(x-.22,-7.6+L,z)] for z in (7.9,8.2)])
    for i in range(1,8):flat(str(i),X0+26+i*25.4-4,4.7,8.05,3.2,'dark')
    pin('zinc',(118,0,4),(118,0,8),2.2,12)
def jaw(s,x):
    """Outside jaw below, knife edge inside jaw above. s is the side the jaw closes to."""
    q=[(x,-8),(x,-48),(x-s*4,-50),(x-s*7,-44),(x-s*12,-26),(x-s*20,-12),(x-s*20,-8)]
    prism('satin111',q if s<0 else q[::-1],3.4,8.6,bevel=.5)
    q=[(x,8),(x,29),(x-s*2.4,28),(x-s*8,16),(x-s*14,8)]
    prism('satin111',q if s>0 else q[::-1],4.4,7.6,bevel=.3)
def slide(x):
    # brass lined carriage around the beam, dial on top, thumb roller and lock screw
    prism('satin111',[(x-18,-12),(x+44,-12),(x+44,12),(x-18,12)],2.4,10.6,bevel=.9)
    c=(x+15,2);dial(c,19.5,20.5,10,['0','20','40','60','80'],'IN',4,small=3,ribs=False,boot='satin111')
    pointer(c,21.6,13.5,.42)
    turn('dark',(x+38,-13,3),[(0,6.4),(.8,7.2),(6.6,7.2),(7.4,6.4)],Z,26)
    knurl((x+38,-13,3.6),Z,7.6,6,'zinc',18,.6)
    turn('zinc',(x+32,12,6.5),[(0,2.4),(2,2.4),(2.6,4.2),(8,4.2),(8.6,3.4)],Y,18)
    for a in (-14,40):turn('zinc',(x+a,-8.4,10.5),[(0,2.3),(.6,1.9)],Z,12)
GAP=22
beam();jaw(1,X0+22);jaw(-1,X0+22+GAP);slide(X0+40+GAP)
out('p5caliper183')
