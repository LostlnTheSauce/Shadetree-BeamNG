from pathlib import Path
exec(Path('project700.py').read_text().split('# wash station')[0])
for side in [-1,1]:
 x=side*1.53
 b('alloy',x,0,1.67,.23,.24,3.34)
 b('concrete',x,0,.27,.55,.61,.54)
 b('paper',x,0,.83,.26,.26,.55)
 for i in range(3):b('rubber',x,0,.61+i*.19,.265,.265,.062)
b('dark',0,0,3.78,4.54,.35,2.77)
b('blue',0,-.18,4.884,4.53,.025,.48)
sign('ALDER',0,-.21,4.884,.32)
for i,s in enumerate(['ET','MPH']):
 z=4.066-1.034*i
 b('rubber',0,-.187,z,4.34,.03,.982)
 sign(s,-1.744,-.231,z,.243,'paper')
save('tower900')
b('dark',0,0,.875,.065,.066,1.75)
b('paper',0,0,.295,.08,.08,.3)
b('rubber',0,0,1.68,.32,.18,1.52)
for j in range(7):pipe('dark',[(0,-.085,2.29-j*.202),(0,-.208,2.29-j*.202)],.093,16)
save('tree900')
