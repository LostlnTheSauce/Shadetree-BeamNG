"""Five US gallon track jugs. Millimetres, handle opening, cap, vent, ridges and grade badges."""
from pathlib import Path
exec(Path("art120.py").read_text().split("cast('steel807',-57")[0])
characters={"E":"111100111100111","8":"111101111101111","5":"111100111001111","1":"010110010010111","0":"111101101101111"}
for grade,k in (("100","red"),("E85","teal807")):
 cast(k,0,0,0,317,204,333,27)
 for z in (12,294):cast(k,0,0,z,323,212,20,9)
 for x in (-117,117):cast(k,x,0,60,32,216,190,8)
 # Carry handle rises above shoulders, vent sits at the rear.
 for x in (-70,70):cast(k,x,0,325,38,58,77,11)
 cast(k,0,0,382,172,53,33,12)
 for i in range(-3,4):cast('epdm',i*13,0,381,9,55,34,3)
 C(k,31,325,368,-111,-43,24)
 C('epdm',36,355,387,-111,-43,28)
 C('oxide',29,387,390,-111,-43,28)
 C('epdm',14,331,353,116,-21)
 C('brass',10,353,356,116,-21)
 for s in (-1,1):
  B('epdm',0,103*s,85,184,3,147)
  B('ivory',0,105*s,93,168,2,131)
  B(k,0,107*s,102,146,2,7)
  for j,ch in enumerate(grade):
   for i,p in enumerate(characters[ch]):
    if p=='1':B('epdm',-s*((j-1)*49+(i%3-1)*13),107*s,131+(4-i//3)*15,13,2,15)
 save('fuelJug210'+grade)
