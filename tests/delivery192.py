"""Quote alternate EFI seats, pay once, then unpack on the delivery pallet."""
from pathlib import Path
src=Path('tests/market120.py').read_text(encoding='utf8')
exec(src.split('for _,mesh in ipairs')[0].replace('race120 street120','race120 street120 delivery170')+"""
local F=shadetree_delivery170
local P=shadetree_parts120
local function quote(n,cost)
 for _,r in ipairs(c.market) do
  if r.department=="efi" then assert(r.efiDue==cost and r.efiMissing==n,r.efiDue) end
 end
end
local money=b.cash
order("efiRacePack120")
quote(6,1768-79)
order("efiRacePump120")
quote(5,1768-79-209)
order("m4radiator4")
assert(b.cash==money-499-389-545)
assert(not shadetree_efi120.feed(d) and d.systems.fitted.radiator==1)
assert(F.valid(d))
s.data=reload_save(d)
d=s.data
F.update(s)
for _,k in ipairs({"efiRacePack","efiRacePump","m4radiator4"}) do
 local box
 for _,o in ipairs(d.delivery170.orders) do
  if o.pieces[1].sku==k then box=o.box end
 end
 assert(box,k)
 assert(F.act(s,box,"scroll",-1))
 assert(F.act(s,box,"use",0))
 assert(s.grip10=="unit_"..k)
 s.grip10=nil
 assert(F.valid(d) and P.valid(d) and shadetree_assembly.valid(reload_save(d)))
end
print("PASS alternative pricing, payment, pallet delivery and reload")
\"\"\")""")
