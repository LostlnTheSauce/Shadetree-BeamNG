# First launch in a completely empty profile. No saves, caches or fixtures.
param([Parameter(Mandatory)][string]$Package,[string]$Game="C:/Program Files (x86)/Steam/steamapps/common/BeamNG.drive",[string]$Labs="$env:TEMP/ShadetreeLab")
$ErrorActionPreference="Stop"
$zip=(Resolve-Path -LiteralPath $Package).Path
if(Get-Process BeamNG* -ErrorAction SilentlyContinue){throw "Close BeamNG first"}
$lab=Join-Path $Labs ("fresh"+(Get-Date -Format 'MMddHHmmss'));$q="$lab/current";$t="$q/mods/unpacked/stg_track"
New-Item -ItemType Directory -Path "$t/scripts/stg_track","$t/lua/ge/extensions/shadetree","$q/settings/cloud" | Out-Null
'{"onboardingPopupShown":true,"showedInputLayoutPopupV37":true,"onlineFeatures":"disable","telemetry":"disable"}'|Set-Content "$q/settings/cloud/settings.json" -Encoding ascii
'if FS:fileExists("scripts/stg_track/modScript.lua") then setExtensionUnloadMode("shadetree_track","manual") end'|Set-Content "$t/scripts/stg_track/modScript.lua" -Encoding ascii
Copy-Item "$PSScriptRoot/fresh.inc" "$t/lua/ge/extensions/shadetree/track.lua"
Copy-Item -LiteralPath $zip -Destination "$q/mods/"
$p=Start-Process "$Game/Bin64/BeamNG.drive.x64.exe" -WorkingDirectory "$Game/Bin64" -ArgumentList '-userpath',$lab -WindowStyle Hidden -PassThru
Write-Output "LAB $lab"
$limit=(Get-Date).AddMinutes(12);$a=$null
while((Get-Date) -lt $limit -and !$p.HasExited){Start-Sleep 2;if(Test-Path "$q/bay_controls.json"){try{$a=Get-Content "$q/bay_controls.json" -Raw|ConvertFrom-Json}catch{continue};if($a.done -or $a.error){break}}}
if(!$p.HasExited){$p.Refresh();$null=$p.CloseMainWindow();if(!$p.WaitForExit(90000)){throw "Still running at $lab"}}
Get-Content "$q/bay_controls.json" -Raw
if($a.error -or !$a.done){throw "FAILED $($a.error)"}
Write-Output "PASS"
