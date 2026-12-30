"""End to end market quotes, paid loose items, EFI preflight and repeated clicks."""
from pathlib import Path
exec(Path('tests/toolbox112.py').read_text(encoding='utf-8-sig').split('vm.execute("""\nshadetree_scenarios=nil')[0])
for name in "accessories systems front1100 service maintenance surgery parts120 efi120 diagnosis parts desktop undercar running600 trackheat900 desk500 race120 street120 delivery170 bay1000 clock600".split():
    vm.globals()['shadetree_'+name]=vm.execute((d/(name+'.lua')).read_text(encoding='utf-8-sig'))
vm.execute("""
package.path="mod/lua/common/?.lua;"..package.path
shadetree_scenarios=nil
shadetree_systems.sound=function() end
guihooks={trigger=function() end}
gameplay_walk={isWalking=function() return true end}
local W=shadetree_workshop
local d=shadetree_assembly.new()
local b=shadetree_business.ensure(d)
b.economy=true;b.cash=65000
shadetree_bay1000.prepare(d)
local s={data=d,id=1,centre=vec3(0,0,0),rot=Q,rear1000=true,pos={},mount=vec3(0,0,0)}
W.fixture(s)
assert(W.computer("open"))
local c=s.computer
local buy=dofile("tests/buy184.lua")
assert(c.page184=="parts" and #c.market>240 and #c.market<1000)
snapshot=reload_save(c)
for _,row in ipairs(c.market) do if row.department=="efi" then assert(row.efiDue==1768 and row.efiMissing==7) end end
assert(W.computer("app",61))
assert(c.efi120 and not c.efi120.ready and c.efi120.issue)
assert(W.computer("fi_setup",0) and not c.efi120.ready)
assert(W.computer("page184","parts"))
local function find(mesh)
 for i,v in ipairs(c.market) do if v.mesh==mesh then return c.marketVersion*1000+i,v end end
 error("Missing "..mesh)
end
local function order(mesh)
 local id,item=find(mesh)
 local cash=b.cash
 assert(item.price and item.price>0,mesh)
 assert(buy(W,id),mesh.." / "..tostring(c.message))
 assert(b.cash==cash-item.price,mesh.." / "..tostring(c.message))
 assert(not buy(W,id) and b.cash==cash-item.price)
 local row=select(2,find(mesh))
 assert(not row.price or row.again186 and row.action=="Order",mesh)
 assert(row.location and row.location~="In stock" and row.location~="Installed",mesh.." / "..tostring(row.location))
 assert(shadetree_assembly.valid(reload_save(d)),mesh)
 print("PASS",mesh,row.location,c.message)
end
for _,mesh in ipairs({"auxFuel","efiBody120","efiPump120","efiReg120","efiFilter120","efiO2120","efiHarness120","efiScreen120","spacer120","coil120","element120","elementRace120","r6Case3","r6Snout4","p5plate","p12prog","p12heater","p12safety","p12blanket","p12gauge","p12purge"}) do order(mesh) end
for _,row in ipairs(c.market) do if row.department=="efi" then assert(row.efiDue==0 and row.efiMissing==0) end end
assert(d.aux.fitted.pump==1 and not shadetree_efi120.installed(d))
assert(W.computer("app",61))
efiData=reload_save(c.efi120)
assert(W.computer("page184","parts"))
emptyMounts=reload_save(c)
print("PASS",#c.market,"items, 21 purchases, storage, reloaded saves, setup guard, stale order guard")
""")

