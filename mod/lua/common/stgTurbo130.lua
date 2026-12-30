-- Original approximate compressor maps, standard atmosphere, 20 C intake.
-- Envelope: exhaust flow for onset/full boost, peak efficiency flow,
-- choke flow (lb/min), rotor time constant, rated shaft speed.
local M={}
local maps={
 [62]={115,238,43,71,.20,128000},
 [76]={162,321,63,97,.34,108000},
 [88]={231,409,82,125,.53,92000}
}
local min,max=math.min,math.max
local function clip(n) return max(0,min(1,n)) end
function M.solve(a,rpm,pedal,state,lambda,dt,cap)
 local map=maps[a[1]]
 local load=clip((pedal-.15)/.85)
 local q=a[3]*max(0,rpm)/5000*load
 local flow=q*2/(1+math.sqrt(1+4*1.5/29.92*(q/a[7])^2))*.075
 local exhaust=flow/.075
 -- Gas that leaks out ahead of the wheel spools it later and slower. Air that
 -- leaks out behind it never reaches the engine. Percent, absent when tight.
 local cold,hot=clip((a[8] or 0)*.01),clip((a[9] or 0)*.01)
 exhaust=exhaust/(1+.5*hot)
 local drive=clip((exhaust-map[1])/(map[2]-map[1]))
 -- Pressure energy scales roughly with squared shaft speed. Use the
 -- wastegate to clip potential, never a boost multiplier at idle.
 local desired=min(a[2],cap or a[2],drive^2*16)*load
 local psi=desired
 local soak=0
 if state then
  local shaft=state.shaft or state.psi
  local tau=desired>shaft and map[5]*(1+.55*(1-drive))*(1+hot) or .059
  psi=shaft+(desired-shaft)*(1-math.exp(-dt/tau))
  soak=state.soak
 end
 local shaft=psi
 psi=psi*(1-cold)
 local air=flow*(1+psi/14.7)
 local choke=clip((air/map[4]-.81)/.23)
 psi=psi*(1-.44*choke^2)
 local pr=1+psi/14.7
 local efficiency=max(.48,.77-.22*(air/map[3]-1)^2-.1*choke)
 local rise=293.15*(pr^.286-1)/efficiency
 local iat=20+rise*(.27+.15*choke)+soak
 local back=psi*(.76+.88*(air/map[4])^2)
 -- The boost harness supplies a reference retard. Existing distributor
 -- settings still influence margin under load.
 local demand=84+5.4*(a[4]-7)+.63*(a[6]-34)+psi*1.12+max(0,iat-38)*.12
 local lean=max(0,(lambda or .875)-.91)
 local knock=clip((demand-a[5])/9+lean*4)*load
 local density=pr*293.15/(273.15+iat)
 local ratio=1+load*(density*(1-.006*back-.035*choke)-1)-.23*knock*clip(psi*.33)-min(.50,lean*1.7)*clip(psi*.33)
 ratio=ratio*(extensions and require("stgRoots600") or dofile("mod/lua/common/stgRoots600.lua")).spark(a[6],psi)
 local rpmShaft=map[6]*math.sqrt(psi/19)*(.8+.22*air/map[4])
 return {psi=psi,shaft=shaft,iat=iat,rpm=rpmShaft,back=back,ratio=max(.55,ratio),knock=knock,
  soak=min(31,max(0,soak+(dt or 0)*(.12*psi-.063*soak))),load=load,efficiency=efficiency}
end
return M
