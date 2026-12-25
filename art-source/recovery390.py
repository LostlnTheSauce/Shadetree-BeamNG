"""Local workshop recovery hardware attached to the native 22 ft deck."""
from pathlib import Path
exec(Path('undercar500.py').read_text(encoding="utf8").split("def around")[0])
box("ash",0,0,0,.47,.26,.04)
for x in [-.15,.15]:
 box("red",x,0,.105,.035,.216,.16)
 pipe('ash',[(x-.022,0,.135),(x+.022,0,.135)],.1,20)
 for y in [-.083,.083]:cyl('nickel',.013,.04,.056,x*.75,y,6)
pipe('dark',[(-.13,0,.135),(.13,0,.135)],.078,20)
for i in range(-10,11):
 x=i*.012
 pipe('nickel',[(x-.003,0,.135),(x+.003,0,.135)],.081,20)
box("red",-.215,0,.14,.09,.179,.129)
box("rubber",-.215,-.04,.213,.07,.076,.019)
box("brass",-.215,-.04,.229,.041,.04,.013)
for z in [.097,.155]:pipe('chrome',[(-.114,-.115,z),(.114,-.115,z)],.017,16)
save('winch390')
cyl('ash',.009,0,1,0,0,12)
save('line390')
for i in range(7):
 w=.183-i*.022
 box('brass',0,0,.012+i*.018,.234,w,.019)
box('rubber',0,0,.011,.238,.19,.02)
for x in [-.119,.119]:box('red',x,0,.055,.009,.065,.05)
save('chock390')
box("red",0,0,0,.047,.01,1)
box("brass",.013,0,0,.006,.011,1)
save("web390")
box("ash",0,0,.002,.129,.215,.04)
for x in [-.043,.043]:box("brass",x,0,.06,.019,.18,.047)
pipe('nickel',[(-.061,0,.073),(.061,0,.073)],.027,12)
box("red",0,-.09,.087,.118,.044,.04)
save("clamp390")
box('ash',0,0,0,.51,.45,.31)
for z in [.034,.284]: box("dark",0,0,z,.52,.46,.028)
for x in [-.18,.18]:box("brass",x,0,.319,.035,.45,.02)
save("bin390")
