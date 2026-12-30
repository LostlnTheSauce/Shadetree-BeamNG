"""1.9.3: every message goes to one box, in one set of words, and says what is noticed."""
import re
from pathlib import Path
from lupa.lua51 import LuaRuntime
STR=re.compile(r'"((?:[^"\\\n]|\\.)*)"')
files={p:p.read_text(encoding='utf-8-sig') for p in Path('mod/lua').rglob('*.lua')}
bad=[]
def flag(p,i,why,text):bad.append(f'{p.as_posix()}:{i}: {why}: {text.strip()[:120]}')
SEND=re.compile(r'\b(?:note|tell|say)\(|notice170=')
FIX=re.compile(r'\b(tighten|loosen|replace|check|look (?:it )?over|add (?:fuel|oil|octane|retard)|warm it|lift now|purge before|back it up)\b',re.I)
# Refusals and steps the player asked for by hand may name the step.
ASKED=re.compile(r' first\b|Could not|workshop save|within 10 s|Quote changed|idle check')
STEPS=('story800.lua','learning210.lua') # the job card, help the player switched on
for p,s in files.items():
    try:compile_=LuaRuntime().eval('function(s,n) local f,e=loadstring(s,n) return e end')(s,p.name)
    except Exception as e:compile_=str(e)
    if compile_:flag(p,0,'does not compile',compile_)
    for i,line in enumerate(s.split('\n'),1):
        if line.lstrip().startswith('--'):continue
        if 'ui_message' in line and p.name!='stgSay193.lua':flag(p,i,'use stgSay193, not ui_message',line)
        if 'ShadetreeNote800' in line and p.name not in ('stgSay193.lua','crew100.lua','versus100.lua','mode800.lua'):flag(p,i,'use stgSay193',line)
        for t in STR.findall(line):
            if re.search(r'\bWheel(   | up\b| down\b)',t):flag(p,i,'say Scroll, not Wheel',t)
            if '   ' in t or t.endswith(' first'):
                if re.search(r'\b(Refit|Undo|undo|Put down|Install|Snug)\b|\bE   (Place|Seat)\b',t) and 'Place red probe' not in t:flag(p,i,'say loosen, tighten, set down or fit',t)
        if p.name not in STEPS and SEND.search(line) and not ASKED.search(line):
            for t in STR.findall(line[SEND.search(line).start():]):
                if FIX.search(t):flag(p,i,'says the fix, not what is noticed',t)
for p in Path('mod/ui').rglob('*.js'):
    for i,line in enumerate(p.read_text(encoding='utf-8').split('\n'),1):
        if re.search(r"'Wheel( [↓↑]|')",line):flag(p,i,'say Scroll, not Wheel',line)
assert not bad,'\n'+'\n'.join(bad)

lua=LuaRuntime()
lua.execute('package.path="mod/lua/common/?.lua;"..package.path')
lua.execute('''
local S=require("stgSay193")
local box,old={},{}
guihooks={trigger=function(k,v) assert(k=="ShadetreeNote800");box[#box+1]=v end}
ui_message=function(t) old[#old+1]=t end
S.say("a",3,"k");assert(#old==1 and #box==0,"before the box is up BeamNG shows it")
S.ready=true
S.say("b",3,"k");assert(#old==1 and box[1].text=="b" and box[1].key=="k" and box[1].time==3)
assert(not S.say(nil) and not S.say("") and #box==1)

local P=require("power120")
local list={{3,"rattle","knock"},{2,"scream","rotor",5000},{2,"chirp","chirp"},{1,"soft","vapor"}}
local seen={}
assert(P.notice193(list,seen,100,900)=="rattle")
assert(P.notice193(list,seen,102,900)==nil,"one at a time")
assert(P.notice193(list,seen,106,900)=="chirp","the scream needs revs")
assert(P.notice193(list,seen,112,900)==nil,"no nagging, level 1 stays quiet")
assert(P.notice193(list,seen,113,5200)=="scream")
assert(P.notice193(list,seen,161,900)=="rattle","again after a minute")
assert(P.notice193({},seen,999,900)==nil)
''')
text=files[Path('mod/lua/common/power120.lua')]
part=text[text.index('function M.warnings'):text.index('function M.notice193')]
keys=re.findall(r'add\(\d,"(\w+)"',part)
assert len(keys)==len(set(keys))==part.count('add(')-1,'every warning needs its own key'
assert not FIX.search(' '.join(STR.findall(part)))
print('PASS one message box, one set of words,',len(keys),'warnings say what is noticed')
