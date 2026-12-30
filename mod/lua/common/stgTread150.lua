-- Both VMs read the same mounted tire data. Front runners and rear drag
-- radials share catalog index 4 but use different cold inflation targets.
-- Window in C, grip lost cold and hot, cold psi, pressure sensitivity,
-- wear %/J of slip and %/m rolled, tread heat capacity J/K, rolling coefficient.
local function tire(lo,hi,cold,hot,psi,sens,slipWear,roadWear,heat,roll)
 return {lo=lo,hi=hi,cold=cold,hot=hot,psi=psi,sens=sens,slipWear=slipWear,roadWear=roadWear,heat=heat,roll=roll}
end
local compounds={
 tire(25,70,.05,.14,32,.9,.55e-6,.6e-5,520,.012), -- steel economy
 tire(35,85,.07,.12,30,.8,.9e-6,1e-5,500,.011), -- rally street
 tire(50,95,.09,.12,33,1,1.1e-6,1.2e-5,560,.010), -- sport
 tire(55,100,.15,.16,16,1.6,2e-6,4e-5,640,.015), -- drag radial
 tire(75,115,.2,.14,26,1.3,1.6e-6,3e-5,700,.011), -- slick
 tire(60,105,.12,.12,29,1.1,1.3e-6,2e-5,620,.010)} -- track
local runner=tire(20,70,.03,.15,38,.7,.7e-6,.8e-5,260,.006)
return function(i,kind)
 return kind==4 and i<=2 and runner or compounds[kind]
end
