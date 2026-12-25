from alderReport import *
import io
from PIL import Image
from zipfile import ZipFile,ZIP_DEFLATED
def take(q,x,angle,title):
 path=q/'screenshots'/(x['label']+angle+'.jpg')
 img=path.read_bytes()
 Image.open(io.BytesIO(img)).verify()
 return '<figure><img src="data:image/jpeg;base64,'+base64.b64encode(img).decode()+'"><figcaption>'+title+'</figcaption></figure>'
def figures():
 for n,txt in [('grid','Staged at Alder'),('motor','The winning motor'),('start','Off the line'),('engine','Engine bay'),('launch','Passing the tree'),('back','The stripped shell')]:
  f=q/'screenshots'/(x['label']+n+'.jpg')
  if f.exists():
   shutil.copyfile(f,out/(n+'.jpg'))
   yield take(q,x,n,txt)
 for n,title in [(9,'Cascade 8-71'),(11,'Apex 76')]:
  t,y,_,q2=data[n-1]
  yield take(q2,y,'engine',title+'   /   '+str(t['quarter'])+' s'+(' · Lost power' if t['status']!='Powered' else ''))
def listing():
 for t,y,c,_ in data:
  label='Best' if t==winner else t['status']
  yield '<tr'+(' class="best"' if t==winner else '')+'>'+''.join('<td>'+str(f)+'</td>' for f in [t['passNo'],t['cubes'],t['induction'],t['gears'],['4M','5M','6M','3A','4A','3A kit'][c['build'][6]-1],t['converter'],t['tire'],t['kg'],t['feet60'],t['eighth'],t['quarter'],t['quarterSpeed'],label])+'</tr>'
p=x['slip']
marks=[('Reaction','rt'),('60 ft','feet60'),('330 ft','ft330'),('1/8 mi','eighth'),('1,000 ft','ft1000'),('1/4 mi','quarter')]
splits=''.join('<tr><td>'+title+'</td><td>%.3f</td>'%p[k]+'<td>'+('%.2f'%p[k+'Speed'] if k+'Speed' in p else '—')+'</td></tr>' for title,k in marks)
main=winner['induction']
c=s['car']
trans={3:'Race six-speed manual',5:'Drag four-speed automatic',6:'Shift-kit three-speed automatic'}[s['build'][6]]
slick=s['build'][8]==5
rear="27×10 slicks" if slick else "26×10 drag radials"
parts=f"""{winner['cubes']} ci · Strip 292 cam · Race alloy heads · competition port and valve job · forged 4-inch crank · 6-inch rods · Basin Flow 850 DP · long tubes · {"race dual exhaust" if c["business"]["car500"]["pipes"] else "open headers"} · Race 100<br>{trans} · {winner['converter'].lower()+' stall' if s['build'][6]>3 else 'twin disc'} · {winner['gears']} locked rear · chromoly driveshaft · 26×4 front runners · {rear} · traction bars at six clicks"""
print('winner',s['build'],c['catalog900']['carb'],c['catalog900']['intake'],x['scale'])
assert c["top"]["orders"][0]["blueprint"]["motor700"]==5
assert c['catalog900']['carb']==6 and c['catalog900']['intake']==1
assert c['bottom']['balanced'] and c['bottom']['forged'] and s['build'][9]==0
assert x['choices']['barstow_differential_R']=='barstow_differential_R_locked'
assert x['choices']['barstow_exhaust_v8']==''
assert x['choices']['tire_R_15x10']==('tire_R_27_10_15_race' if slick else 'tire_R_26_10_15_drag')
assert not x['choices']['barstow_hood'] and not x['choices']['barstow_glass_F']
bore=4.03+s.get('over',0)/1000
table=[
('Short block', f'408 street stroker · {bore:.3f} × 4.000 in · {x["cr"]:.2f} to one compression · balanced forged crank · six-inch H-beam rods · flat-top pistons'),
('Cylinder heads','Race alloy · 60 cc · competition ports · valve job · 165 lb springs'),
('Camshaft','Strip 292 · 242° / 250° at .050 in · .565 / .580 in lift'),
('Induction','Shop dual plane · Basin Flow 850 DP · open inlet · high-volume mechanical pump with electric booster'),
('Calibration',f'Race 100 · {s.get("fuel",6)} L starting fuel · 68 / 74 jets · 10° initial plus 24° mechanical at 3,200 rpm'),
('Nitrous',f'{main} · confirmed by live telemetry' if winner['spray_samples'] else 'Wet plate installed · bottle closed · no spray'),
('Driveline',f'{trans} · {winner["converter"].lower()} stall · chromoly shaft · locked {winner["gears"]} rear'),
('Tires',f'26×4-15 front runners at 38 psi · {rear} at {c["business"]["car500"]["psi"][2]} psi · six clicks of traction bar preload'),
('Weight reduction','Removed hood, front fenders, trunk lid, doors, mirrors, glass, bumpers, grille, tail lamps, passenger and rear seats, sun visors and dual exhaust. Race bucket and driver retained.'),
('Acceleration',f'About {winner["mph0to60approx"]:.2f} s to 60 mph and {winner["mph0to100approx"]:.2f} s to 100 mph. Computed from forward velocity starting at 0.1 mph, without drag-strip rollout.'),
('At the stripe',f'Coolant {winner["coolantAtFinishC"]} °C · oil {winner["oilAtFinishC"]} °C · BeamNG overtorque counter {winner["endOverTorque"]:.1f} / 400 · Shadetree bottom-end wear {winner["wear"]}. Fresh car each pass.'),
('Track',f'Right lane · {winner["stagedRPM"]:,} rpm before engagement · {winner["finishRPM"]:,} rpm at the stripe · {winner["kg"]*2.20462262:,.0f} lb with driver'),
]
recipe=''.join('<dt>'+a+'</dt><dd>'+b+'</dd>' for a,b in table)
(out/'Build.txt').write_text('SHADETREE   /   ALDER   /   PASS %02d'%winner['passNo']+'\n\n'+'\n\n'.join(a.upper()+'\n'+b for a,b in table)+'\n\nGame setup only. The 408 pistons are listed for 4.030 inches. Additional machine-shop bore is a game abstraction. Each pass used a fresh lab car. JSON files are test fixtures, not player saves.',encoding='utf8')
options=[winner]+[t for t,y,_,_ in data if t!=winner and t["quarter"] and all(t[k] for k in ("feet60","eighth","ft1000","ft330"))]
compare=Path('tests/alderCompare.inc').read_text(encoding='utf-8-sig').replace('REPLACE_DATA',json.dumps(options))
html=f"""<!doctype html><html lang="en"><meta charset="utf-8"><title>Alder | Barstow</title>
<meta name="viewport" content="width=device-width,initial-scale=1">
<style>
*{{box-sizing:border-box}}body{{background:#141619;color:#f3f0e7;margin:0 auto;padding:4vw;max-width:1450px;font:16px/1.55 system-ui}}header,section{{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:18px;margin-bottom:18px}} header{{align-items:center;grid-template-columns:1.3fr 1fr}} h1{{font-size:clamp(3.8rem,9vw,8rem);line-height:.95;letter-spacing:-.07em;margin:18px 0}}h2{{line-height:1.2}}dt{{font-weight:bold;color:#ffad67}}dd{{margin:0 0 14px}}details{{border:1px solid #484e58;padding:15px 20px}}summary{{cursor:pointer;font-weight:bold}}small,b,.best{{color:#ffad67}}small{{font:bold 14px monospace;letter-spacing:.1em}}article{{background:#eeeae0;color:#152027;padding:22px;border-top:6px solid #f17335}}figure{{margin:0;background:#24272b}} img{{width:100%;display:block}}figcaption{{padding:9px 14px;font-size:14px}}table{{font:14px/1.6 monospace;border-collapse:collapse;width:100%;text-align:right;white-space:nowrap}}td,th{{padding:6px 9px;border-bottom:1px solid #89898950}}td:first-child,th:first-child{{text-align:left}}article tr:last-child,.best{{font-weight:bold}}.wrap{{overflow:auto}} p{{color:#c6c7c8;max-width:84ch}}article h2{{margin-top:0}}@media(max-width:780px){{header,section{{grid-template-columns:1fr}}article{{padding:14px}}}}
</style>
<header><div><small>SHADETREE  /  ALDER  /  RIGHT LANE</small><h1>{p['quarter']:.3f} s</h1>
<h2>{p['quarterSpeed']:.2f} mph &nbsp; · &nbsp; {winner['kg']:,.1f} kg</h2>
<b>PASS {winner['passNo']:02} &nbsp; / &nbsp; {main.upper()}</b><p>{parts}</p></div>
<article><h2>West Coast USA &nbsp; / &nbsp; 1320 ft</h2><table><tr><th>Beam</th><th>Seconds</th><th>mph</th></tr>{splits}</table><div style="font:12px monospace;margin-top:12px">SHADETREE STRIP TELEMETRY &nbsp; / &nbsp; REACTION EXCLUDED</div></article></header>
<section>{''.join(figures())}</section>
<details><summary>Winning build &nbsp; / &nbsp; Shopping list and settings</summary><dl>{recipe}</dl><p>The 408 flat tops are listed for a 4.030-inch bore. The game accepts additional machine work without a new piston set. Treat this as a simulation result.</p></details>
{compare}<h2>All {len(data)} passes</h2>
<div class="wrap"><table><tr><th>Pass</th><th>ci</th><th>Setup</th><th>Axle</th><th>Box</th><th>Stall</th><th>Tire</th><th>kg</th><th>60 ft</th><th>⅛ mi</th><th>¼ mi</th><th>mph</th><th>Finish</th></tr>{''.join(listing())}</table></div>
<p>BeamNG.drive · Shadetree 0.18.0 · Single-player test profiles. The test loaded parts configurations directly, placed the Barstow in the right lane and drove with scripted inputs and arcade shifting. The front axle triggered the mod’s timing beams. Each pass started with a fresh car. For the quickest starts the driver revved in neutral before the automatic engaged. This is a game test. The game used its normal vehicle physics and timing rules. The estimated dyno curve and the in-car torque curve diverged with exhaust changes, so the comparison uses measured strip times and speeds.</p>
<p>Photos are in-game captures. The slip is typeset from the recorded splits. Wet numbers are jet ratings. “No spray” means a plate was fitted but delivered no nitrous. The early test fixture retained an empty bottle in the vehicle. A corrected bottle state was verified in the later passes. Runs finishing with a dead motor are excluded from the record. Several variables changed between setups, so this table ranks complete combinations.</p></html>"""
(out/'Alder.html').write_text(html,encoding='utf8')
(out/'winner.json').write_text(json.dumps(s,indent=2))
(out/'telemetry.json').write_text(json.dumps(x,indent=2))
with ZipFile(out/'evidence.zip','w',compression=ZIP_DEFLATED) as z:
 for row,run,params,folder in data:
  i=row['passNo']
  z.write(folder/f'max{i}.json',f'telemetry/pass{i:02}.json')
  z.write(folder/'settings'/f'max{i}.json',f'config/pass{i:02}.json')
  z.write(folder/'mods/unpacked/stg_track/lua/ge/extensions/shadetree/track.lua',f'driver/track{i:02}.lua') if i in [1,8] else None
 for f in ('Alder.csv','winner.json','Alder.html','engines.csv','Build.txt'):z.write(out/f,f)
