"""Matched 353 and 383 engine dyno sweeps. Run from Shadetree with Lua 5.1 via Lupa.

This fixture reuses the inspection-off EFI conversion from tests/efi120.py.
The garage and wallet exist in memory only. A prior release ZIP can be loaded
with --release for an apples-to-apples comparison against the same fixtures.
"""
import argparse
import csv
import json
from pathlib import Path
from zipfile import ZipFile

from lupa.lua51 import LuaRuntime

out = Path("../../outputs/Shadetree-121")
# Original shop part IDs, separate from the custom-grind builder.
builds = [
    ("353 stock", 1, 1, 1, False),
    ("353 Street 268", 3, 1, 1, False),
    ("353 Street 268 + street alloy", 3, 2, 1, False),
    ("353 Street 268 + street alloy + shorties", 3, 2, 2, False),
    ("353 Street/Strip + competition alloy + long tubes", 4, 3, 3, False),
    ("353 Competition + competition alloy + long tubes", 5, 3, 3, False),
    ("383 Competition + competition alloy + long tubes", 5, 3, 3, True),
]
induction = [
    ('500 vacuum', 8, False),
    ('650 shop', 1, False),
    ('750 vacuum', 10, False),
    ('850 mechanical', 6, False),
    ('800 EFI base', 11, False),
    ('800 EFI learned', 11, True),
]

def plain(x):
    if not hasattr(x, "items"):
        return x
    t = {k: plain(v) for k, v in x.items()}
    if t and set(t) == set(range(1, len(t)+1)):
        return [t[i+1] for i in range(len(t))]
    return t

def fixture(release):
    vm = LuaRuntime()
    vm.globals().reload_save = lambda d: vm.table_from(
        json.loads(json.dumps(plain(d), allow_nan=False)), recursive=True)
    vm.execute(Path('tests/restore1100.py').read_text(encoding='utf8').split('"""')[3])
    vm.execute('package.path="mod/lua/common/?.lua;"..package.path')
    names = ("top bottom fleet shop assembly tune dyno engineering performance catalog900 "
             "metering900 systems accessories maintenance business tools1000 loose1000 "
             "bounds1000 fixtures1000 minors1000 heads1000 pistons1000 carry1000 "
             "bundle1000 direct1000 bay1000 service finish installed parts120 efi120 street120")
    if release:
        with ZipFile(release) as prev:
            # Include shared physics modules from the same version as the GE code.
            for key in prev.namelist():
                if key.startswith('lua/common/') and key.endswith('.lua'):
                    vm.globals().package.preload[Path(key).stem] = vm.compile(prev.read(key).decode('utf-8-sig'))
            for k in names.split():
                vm.globals()["shadetree_"+k] = vm.execute(prev.read(
                    'lua/ge/extensions/shadetree/'+k+'.lua').decode('utf-8-sig'))
    else:
        for k in names.split():
            p = Path('mod/lua/ge/extensions/shadetree', k+'.lua')
            vm.globals()["shadetree_"+k] = vm.execute(p.read_text(encoding='utf-8-sig'))
    source = Path('tests/efi120.py').read_text(encoding='utf-8-sig')
    start = source.index('A,E,P,B,T,D,C,Y=')
    stop = source.index('local practice=reload_save(d)', start)
    vm.execute(source[start:stop].replace('local before=assert(D.pull(d))',
               'carb_d=reload_save(d)\nlocal before=assert(D.pull(d))'))
    return vm

solver = """
function simulate(cam,head,exhaust,stroker,variant,learn)
 local efi=variant==11
 local x=reload_save(efi and d or carb_d)
 x.catalog900=x.catalog900 or C.new()
 local c=x.catalog900
 if not efi then
  c.carb=variant;c.stageCarb=variant
  if variant~=1 then c.owned["c"..variant]=true end
  -- Test both with the same air cleaner removed.
  for _,part in ipairs({"nut","lid","filter","base"}) do x.loc[part]=d.loc[part] end
  x.wing=d.wing
 end
 x.top.cam=cam;x.top.head={head,head}
 if stroker then x.bottom=shadetree_bottom.new("383") end
 if exhaust>1 then
  shadetree_business.ensure(x).economy=false
  assert(shadetree_accessories.action(x,exhaust-1))
  x.aux.fitted.left=exhaust;x.aux.fitted.right=exhaust
  assert(P.reconcile(x))
 end
 -- All engine combinations get the same gasoline, distributor and jet targets.
 x.tune.fuel=3
 if efi then
  assert(E.adjust(x,"setup"))
  if learn then
   local ecu=T.report(x).efi
   local shared=require("stgEfi120")
   for i=1,600 do shared.step(ecu,4500,1,true,true,.05) end
   assert(ecu.learning)
   local packet={ecu.a[1],ecu.rpm,ecu.psi,ecu.duty,ecu.lambda,ecu.target,ecu.zone,ecu.advance,1,unpack(ecu.trims)}
   E.receive(x,table.concat(packet,","))
   assert(math.abs(c.efi.trims[3]-ecu.trims[3])<.01)
  end
 end
 -- One kind of gas: tall compression gives up timing until it stops pinging.
 while T.report(x).knock>0 do
  if efi then c.efi.spark[3]=c.efi.spark[3]-1 else x.tune.mechanical=x.tune.mechanical-1 end
 end
 assert(A.valid(x) and C.valid(x) and B.valid(x),"invalid engine")
 assert(A.fault(x)==0,select(3,A.fault(x)))
 local y=assert(D.pull(x))
 local p=y.calibration
 assert(p.induction.carbId==variant and p.induction.intakeId==1 and x.loc.filter~=0,"hardware mismatch")
 assert(p.knock==0 and p.advance<=34 and p.advance>=26 and p.ready and p.octane==93,"inconsistent calibration "..p.advance.." / "..p.knock)
 local function airflow(rpm)
  if T.airflow then return T.airflow(p,rpm) end
  return {demand=p.cfm*rpm/5000}
 end
 for _,row in ipairs(y.sweep.points) do row.air=airflow(row.rpm) end
 local ecu=p.efi
 if ecu then
  require("stgEfi120").step(ecu,y.sweep.hpRPM,1,false,true,0)
  assert(ecu.psi>40 and ecu.duty<96 and math.abs(ecu.lambda-.875)<.012,"fuel-limited build")
 end
 local trim=efi and c.efi.trims[3] or 0
 return y.sweep,{ci=p.ci,compression=p.cr,advance=p.advance,capacity=p.capacity,lambda=p.lambda,
   trim=trim,octane=p.octane,carb=p.induction.carb,psi=ecu and ecu.psi,duty=ecu and ecu.duty,
   airPeak=airflow(y.sweep.hpRPM),air5000=airflow(5000)}
end
"""

def summary(release):
    vm = fixture(release)
    # Replay the same measured Barstow baseline in the production dyno.
    # 0.12.0 reads only the upper range. Its first 17 points stay rounded.
    assert vm.globals().shadetree_dyno.vehicleBase(Path("tests/353m121.txt").read_text().strip())
    vm.execute(solver)
    results = []
    points = []
    for build,cam,head,exhaust,stroker in builds:
        hp = []
        for name,variant,learn in induction:
            sweep, spec = map(plain, vm.globals().simulate(cam,head,exhaust,stroker,variant,learn))
            key = dict(build=build, induction=name, body=spec["carb"])
            power = round(sweep["peakHP"], 3)
            hp.append(power)
            q = dict(**key, hp=power, hp_rpm=sweep['hpRPM'], nm=round(sweep['peakNm'],3), nm_rpm=sweep['nmRPM'],
                     displacement_ci=round(spec['ci'],3), compression=round(spec['compression'],3),
                     rated_cfm=spec['capacity'], rated_drop_inHg=spec['airPeak'].get('ratedDrop',''),
                     octane=spec['octane'], advance_deg=spec['advance'],
                     lambda_5000=round(spec['lambda'],5), power_trim_pct=round(spec['trim'],4) if learn else '',
                     efi_psi_hp_peak=round(spec['psi'],2) if 'psi' in spec else '',
                     efi_duty_pct_hp_peak=round(spec['duty'],2) if 'duty' in spec else '')
            for rpm, a in (('hp_peak',spec['airPeak']),('5000',spec['air5000'])):
                for k,label in [('demand','demand_cfm'),('cfm','flow_cfm'),('drop','drop_inHg')]:
                    q[label+'_'+rpm] = round(a[k],4) if k in a else ''
            for pt in sweep['points']:
                a = pt['air']
                row = dict(**key,rpm=pt['rpm'],hp=round(pt['hp'],3),nm=round(pt['nm'],3),
                           demand_cfm=round(a['demand'],4),flow_cfm=round(a['cfm'],4) if 'cfm' in a else '',
                           drop_inHg=round(a['drop'],4) if 'drop' in a else '')
                points.append(row)
                if pt['rpm']%1000==0: q['nm_'+str(pt['rpm'])]=row['nm']
                if 'cfm' in a:
                    assert 0 < a['cfm'] <= a['demand'] and a['drop']>0
                    expected=a['ratedDrop']*(a['cfm']/spec['capacity'])**2
                    assert abs(a['drop']-expected)<1e-6, (key,pt['rpm'])
            results.append(q)
        print(f'{build:49s}', ' '.join(f'{x:7.2f}' for x in hp))
    return results,points

if __name__ == '__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--release', type=Path, help='Compare the given local mod archive under the previous- prefix')
    args=parser.parse_args()
    out.mkdir(parents=True,exist_ok=True)
    prefix='previous-' if args.release else ''
    print('Columns: ' + ' | '.join(row[0] for row in induction))
    for name,rows in zip(['dyno','curves'],summary(args.release)):
        keys=list(dict.fromkeys(k for row in rows for k in row))
        with (out/(prefix+name+'.csv')).open('w',newline='',encoding='utf8') as f:
            writer=csv.DictWriter(f,fieldnames=keys)
            writer.writeheader()
            writer.writerows(rows)
        print(f'Wrote {len(rows)} rows to {prefix}{name}.csv')

