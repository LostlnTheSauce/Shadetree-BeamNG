"""Painted shop quick reference in a folded steel counter stand. Metres, local -X facing."""
from pathlib import Path
exec(Path('collision901.py').read_text().split('def block')[0])
src=Path('decor500.py').read_text()
exec(src[src.index('letters='):src.index('def text')])
letters.update({' ':[0]*7,'J':[7,2,2,2,18,18,12],'H':[17,17,17,31,17,17,17],
 'Y':[17,17,17,10,4,4,4],'M':[17,27,21,21,17,17,17],'D':[30,17,17,17,17,17,30],
 'T':[31,4,4,4,4,4,4],'F':[31,16,16,30,16,16,16],'O':[14,17,17,17,17,17,14],
 'U':[17,17,17,17,17,17,14],'K':[17,18,20,24,20,18,17],'Q':[14,17,17,17,21,18,13],
 'V':[17,17,17,17,10,10,4],'/':[1,1,2,4,8,16,16],'B':[30,17,17,30,17,17,30],
 '[':[14,8,8,8,8,8,14],']':[14,2,2,2,2,2,14],'Z':[31,1,2,4,8,16,31]})
def ink(k,x,y,z,w,h):
    a=(x,y,z); b=(x,y-w,z); c=(x,y-w,z+h); d=(x,y,z+h)
    tri(k,a,b,c);tri(k,a,c,d)
def printline(k,word,y,top,step):
    for n,ch in enumerate(word):
        for row,mask in enumerate(letters[ch]):
            bits=format(mask,"05b")
            for run in __import__('re').finditer('1+',bits):
                ink(k,-.0075,y-(n*6+run.start())*step,top-(row+1)*step,step*len(run.group()),step)
box('rubber',0,0,0,.123,.40,.008)
box('nickel',0,0,.008,.11,.39,.006)
box('dark',0,0,.014,.011,.385,.274)
box('ivory',-.0056,0,.022,.001,.37,.258)
ink('ember',-.0069,.185,.237,.37,.043)
printline('ivory','SHOP / 353',.163,.272,.00365)
for i,(key,name) in enumerate([('ALT J','LEAN IN'),('ALT I','INSPECT'),('ALT C','SPANNER'),('ALT R','TOOLS'),('ALT []','SIZE'),('ALT V','TORQUE'),('ALT NM','SET NM')]):
    z=.221-i*.0278
    printline('oxblood',key,.162,z,.0025)
    printline('dark',name,.008,z,.0025)
    ink('faded',-.0068,.162,z-.022,.324,.0009)
for y in (-.168,.168):box('chrome',-.008,y,.026,.008,.008,.008)
save('benchCard111')

