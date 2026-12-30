-- Body parts drawn away from the car. The game lights a car's lamps, mirrors and
-- plates per vehicle, so those paints are empty on anything else: white lamps, an
-- orange plate. Every one of them gets its unlit paint here, and thin shells that
-- were only ever seen from one side get a back.
local M={}
local dark="barstow_lights"
local clear="barstow_glass"
M.paints={
 barstow_brakelight=dark,barstow_reverselight=dark,barstow_taillight_L=dark,barstow_taillight_R=dark,barstow_signal_L=dark,barstow_signal_R=dark,
 barstow_brakelightglass=clear,barstow_reverselightglass=clear,barstow_taillightglass_L=clear,barstow_taillightglass_R=clear,
 barstow_signalglass_L=clear,barstow_signalglass_R=clear,
 barstow_lowbeam="sealedbeam",barstow_highbeam="sealedbeam",barstow_lowbeamglass="sealedbeam_glass",barstow_highbeamglass="sealedbeam_glass",
 mirror_F="stg_mirror186",mirror_CE="stg_mirror186",mirror_CX="stg_mirror186",
}
-- Only on things drawn as plain scenery. The carrier of a bent panel never holds these.
M.loose={
 old_beacon_glass="policeparts_glass_red",old_beacon_glass_b="policeparts_glass_blue",
 police_search_light_L="policeparts_lights_red",police_search_light_R="policeparts_lights_red",
 police_search_light_glass_L="policeparts_glass_white",police_search_light_glass_R="policeparts_glass_white",
 shiftlight_single_l0="shiftlight_off",screen_gps="screen_off",generic_gauges_odo="stg_dark",
 licenseplate="stg_plate186",["licenseplate-52-11"]="stg_plateEU186",
 barstow_interior="stg_dash186",barstow_lettering="stg_badge186",rollcage_01a="stg_tube186",
}
for i=0,7 do M.loose["shiftlight_multi_l"..i]="shiftlight_off" end
function M.paint(name) return M.loose[name] or M.paints[name] or name end
-- What the carrier vehicle switches each lamp to. Nothing ever lights it.
function M.glow()
 local t={}
 for k,off in pairs(M.paints) do t[k]={simpleFunction="stgStill186",off=off,on=off} end
 return t
end
-- Backs and housings, modelled in body186.py in the workshop's car frame.
M.backs={
 barstow_taillight_L="lampback186L",barstow_taillight_R="lampback186R",
 barstow_doorpanel_L="doorback186L",barstow_doorpanel_R="doorback186R",barstow_interior="dashback186",
}
-- The back flag keeps them out of the measured size, so the part hangs where it did.
-- Plain copies, the car's own index of native meshes stays as it was.
local lists={}
function M.list(key,list)
 local back=M.backs[key]
 if not list or not back then return list end
 if not lists[key] then
  local t={}
  for i,e in ipairs(list) do t[i]=e end
  t[#t+1]={mesh="stg_"..back,path="/art/shapes/shadetree_grant/stg_"..back..".dae",rot={z=180},back=true}
  lists[key]=t
 end
 return lists[key]
end
return M
