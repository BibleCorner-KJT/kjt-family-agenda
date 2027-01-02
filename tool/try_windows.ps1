# Uses the finished installers as a family would. Writes to out\.
param($New, $Old)
$ErrorActionPreference = 'Continue'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$log = "$PWD\out\try.txt"
function Say($t) { "$t" | Tee-Object -FilePath $log -Append }
function Shot($n) { $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $i = New-Object System.Drawing.Bitmap $b.Width, $b.Height; $g = [System.Drawing.Graphics]::FromImage($i); $g.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size); $i.Save("$PWD\out\win-$n.png") }
$exe = "$env:LOCALAPPDATA\Programs\KJT Family Agenda\KJTFamilyAgenda.exe"
$data = "$env:APPDATA\Knowing Jesus Today\KJT Family Agenda"
function Ver { if (Test-Path $exe) { (Get-Item $exe).VersionInfo.ProductVersion } else { 'none' } }
function Count { @(Get-Process KJTFamilyAgenda -ErrorAction SilentlyContinue).Count }
function Close { Get-Process KJTFamilyAgenda -ErrorAction SilentlyContinue | ForEach-Object { [void]$_.CloseMainWindow() }; Start-Sleep 30 }
function Kept { Get-ChildItem $data | ForEach-Object { Say "  $($_.Name) $($_.Length)" }
  $f = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes("$data\family.json")); Say "  starts $($f.Substring(0,5)), names readable: $($f.Contains('Luke'))"; Say "  key $((Get-Content $data\family.key -Raw).Substring(0,2))" }
function Serve($good) { python tool/try_update.py $New $good | Tee-Object -FilePath $log -Append }

Say "== the old version is installed"
Start-Process $Old '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -Wait
Say "version $(Ver)"; Say "menu $(Test-Path "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\KJT Family Agenda.lnk") desktop $(Test-Path ([Environment]::GetFolderPath('Desktop') + '\KJT Family Agenda.lnk'))"
Say "== a file with a wrong signature"
Serve 'no'
$srv = Start-Process python '-m http.server 8123 --bind 127.0.0.1 --directory site' -PassThru -WindowStyle Hidden
Start-Process $exe; Start-Sleep 30; Shot 'old-app'; Kept; Say "running $(Count)"
Start-Process $exe; Start-Sleep 5; Say "after opening it twice: running $(Count)"
Close; Say "closed: running $(Count), version $(Ver) (must be the old one)"
Say "== the right signature, put in place when the app is closed"
Serve 'yes'
Start-Process $exe; Start-Sleep 30; Shot 'new-is-ready'; Close
Say "closed: running $(Count), version $(Ver) (must be the new one)"
Start-Process $exe; Start-Sleep 20; Shot 'new-app'; Say "new app running $(Count)"; Kept
Say "== as after the button Update: closes the app, installs, opens it again"
$p = Start-Process $New '/SILENT /OPEN=1 /SUPPRESSMSGBOXES /NORESTART /CLOSEAPPLICATIONS' -PassThru; [void]$p.WaitForExit(120000); Start-Sleep 20
Say "running $(Count), version $(Ver)"; Shot 'after-button'
Say "== removed"
Close; Start-Process (Join-Path (Split-Path $exe) 'unins000.exe') '/VERYSILENT'; Start-Sleep 20
Say "app there: $(Test-Path $exe), family kept: $(Test-Path "$data\family.json")"
Stop-Process $srv.Id
Say "== the first page of the installer"
Start-Process $New; Start-Sleep 8; Shot 'installer'; Get-Process | Where-Object { $_.Name -like 'kjt-family-agenda-windows*' } | Stop-Process -Force
