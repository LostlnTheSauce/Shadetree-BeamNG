"""Original V8 drive marks, cooling fins, throttle bellcrank. Dimensions in metres."""
from pathlib import Path
exec(Path('undercar500.py').read_text().split('def wheel(')[0])
box('ivory',0,0,-.001,.011,.013,.002)
box('rubber',.002,0,-.0012,.002,.014,.0024)
save('belt806')
pipe('dark',[(0,-.004,0),(0,.001,0)],.031,36)
pipe('nickel',[(0,.001,0),(0,.006,0)],.014,24)
pipe('chrome',[(0,.006,0),(0,.011,0)],.009,6)
for i in range(9):
    a=i*2*pi/9
    pipe('alloy',[(.013*cos(a),.003,.013*sin(a)),(.028*cos(a+.25),.003,.028*sin(a+.25))],.0028,6)
box('ember',.022,.006,-.002,.011,.001,.004)
save('rotor806')
pipe('brass',[(-.036,0,0),(.009,0,0)],.005,12)
pipe('nickel',[(0,0,0),(0,-.008,.023),(0,.002,.031)],.005,8)
pipe('brass',[(-.006,.002,.031),(.008,.002,.031)],.0045,8)
pipe('dark',[(.009,.002,.031),(.009,-.033,.03)],.002,8)
save('lever806')
