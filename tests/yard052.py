from pathlib import Path
exec(Path("tests/visual510.py").read_text().split('\nvm.execute("""')[0])
for name in "undercar performance systems running600 coach600 ownership600 clock600 tools1000 bounds1000 salvage700 delivery170 minors1000".split():
 vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
src=Path("tests/salvage700.py").read_text()
vm.execute(src.split('\nvm.execute("""')[1].split('local function yard()')[0]+"""
local V=shadetree_bay1000
V.prepare(d)
B.ensure(d).economy=false
local c=shadetree_undercar.ensure(d)
local seen={}
local function buy(i,key,sku)
 local p=find(d,i,key)
 take(d,i,key)
 for k,r in ipairs(Y.rows(d,1)) do
  if r.action and r.action:match("^Pay") and r.name:find(p.part,1,true)==1 then
   assert(Y.buy(d,k,1))
   if sku then
    local orders=d.delivery170.orders
    local a=orders[#orders].pieces[1].item.repair510
    assert(a.used and a.sku==sku and a.w>0 and not seen[a.tag],a.tag)
    seen[a.tag]=true
    print(key,a.tag,a.w)
    shadetree_parts.repair510.migrate(d)
    assert(orders[#orders].pieces[1].item.repair510==a)
   end
   assert(A.valid(d) and Y.valid(d),key)
   return true
  end
 end
 for _,r in ipairs(Y.rows(d,1)) do if r.name:find(p.part,1,true)==1 and r.action=="Unavailable" then return false end end
 error(p.part)
end
local auto,rad
for day=1,6 do
 buy(1,"push530",12)
 buy(1,"beam056",24)
 buy(1,"pump550",17)
 for i=1,4 do
  if not auto and find(d,i,"gearbox") and Y.list(d)[i].short=="Hank's rig" then
    assert(buy(i,"gearbox"))
    assert(c.used.gearbox4>0)
    auto=true
  end
  if not rad and find(d,i,"radiator") and find(d,i,"radiator").part=="Aluminum radiator" then
   if buy(i,"radiator") then
   assert(shadetree_systems.cool550.wear(d,"radiator",2)>0)
   rad=true end
  end
 end
 T.skip(d,168)
end
local total=0;for _ in pairs(seen) do total=total+1 end;assert(total>8,total)
assert(auto and rad,tostring(auto)..":"..tostring(rad))
""")
