"""Shop trolley and independent ratcheting stands. Origin at the pad centre on the slab."""
from pathlib import Path
exec(Path('undercar500.py').read_text(encoding='utf8').split('def around')[0])
for s in (-1,1):
    y=s*.092
    box('red',-.248,y,.061,.676,.028,.063)
    box('oxblood',-.248,y,.041,.64,.031,.015)
    pipe('red',[(-.56,y,.077),(-.41,y,.117),(-.29,y,.064)],.022,10)
    for x,r in [(-.534,.038),(.044,.044)]:
        a=s*.128
        pipe('rubber',[(x,a-.022,r),(x,a+.022,r)],r,20)
        pipe('ash',[(x,a-.024,r),(x,a+.024,r)],r*.7,16)
        pipe('nickel',[(x,a-.028,r),(x,a+.028,r)],r*.28,6)
    for x in (-.522,-.412,-.308):
        pipe('chrome',[(x,y-.02,.066),(x,y+.02,.066)],.013,6)
box('dark',-.436,0,.079,.26,.156,.061)
box('paper',-.396,0,.111,.11,.096,.003)
for i in range(5): box('oxblood',-.435+i*.014,0,.113,.004,.078,.002)
pipe('nickel',[(-.55,-.13,.109),(-.55,.13,.109)],.019,14)
cyl('brass',.015,.116,.14,-.498,.046,6)
box('ash',-.108,0,.048,.29,.166,.031)
save('trolley430')
pipe('dark',[(0,0,0),(-.064,0,.122)],.033)
pipe('red',[(-.05,0,.092),(-.492,0,.924)],.019)
pipe('nickel',[(-.358,0,.672),(-.37,0,.695)],.022)
pipe('rubber',[(-.37,0,.695),(-.492,0,.924)],.027)
save('lever430')
# Paired articulated arms use a variable horizontal span and a 0.54 m link.
for s in (-1,1):
    box('red',.27,s*.052,0,.54,.034,.045)
    box('oxblood',.27,s*.071,0,.475,.006,.02)
for x in (0,.54):pipe('nickel',[(x,-.083,0),(x,.083,0)],.014,10)
save('arms430')
cyl('dark',.039,-.01,.012,0,0,18)
cyl('red',.073,.012,.029,0,0,24)
cyl('rubber',.068,.029,.042,0,0,24)
for i in range(4):
    a=pi*i/2
    box('ash',.064*cos(a),.064*sin(a),.034,.016,.016,.018)
save('pad430')
for x in (-1,1):
    for y in (-1,1):
        box('oxblood',x*.1,y*.1,.007,.064,.064,.014)
        pipe('red',[(x*.105,y*.105,.012),(x*.029,y*.029,.185)],.026,6)
    box('red',0,x*.104,.026,.212,.015,.036)
    box('red',x*.104,0,.026,.015,.212,.036)
box('red',0,0,.176,.096,.095,.129)
box('oxblood',0,0,.235,.106,.1,.016)
box('ivory',0,-.049,.178,.067,.003,.045)
for i in range(3):box('dark',0,-.051,.167+i*.01,.052,.001,.004)
pipe('nickel',[(0,-.059,.208),(0,.06,.208)],.012)
pipe('dark',[(0,-.055,.208),(.114,-.055,.182)],.012)
pipe('red',[(.082,-.055,.189),(.15,-.055,.174)],.018)
save('tripod430')
box('ash',0,0,-.134,.056,.051,.268)
for i in range(11):box('dark',.03,0,-.026-i*.022,.013,.052,.011)
box('dark',0,0,-.012,.141,.06,.024)
for s in (-1,1):box('ash',s*.062,0,.003,.017,.059,.033)
save('post430')

