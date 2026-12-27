# Installs, updates and removes Nailmark in a folder and a part of the registry of its own.
param([string]$Keep)
$ErrorActionPreference = 'Stop'
$src = Get-Content "$PSScriptRoot\boards-test.ps1" -Raw
$from = $src.IndexOf('$src = Get-Content'); $to = $src.IndexOf('try {')
Invoke-Expression $src.Substring($from, $to - $from).Replace('nailmark-boards-', 'nailmark-setup-').Replace('$PSScriptRoot', $PSScriptRoot)
$env:NAILMARK_SETUP = "$root\pc"; $setup = "$root\Nailmark-Setup (1).exe"; $there = "$root\pc\Nailmark\nailmark.exe"; $reg = 'HKCU:\Software\Nailmark-try'
[void](New-Item -ItemType Directory $env:NAILMARK_SETUP); Copy-Item $exe $setup
# As if it was downloaded.
Set-Content -LiteralPath $setup -Stream Zone.Identifier "[ZoneTransfer]`r`nZoneId=3"
function Read-Link($name) { (New-Object -ComObject WScript.Shell).CreateShortcut("$root\pc\$name.lnk") }
function Get-Default($key) { if (Test-Path "$reg\$key") { (Get-Item "$reg\$key").GetValue('') } }
function Shoot($name) { if ($Keep) { Start-Sleep -Milliseconds 300; $b = [NailProbe]::Grab($h); $b.Save("$Keep\$name.png"); $b.Dispose() } }
# Without the shell, which would first ask about a download.
function Start-It($File, $With) { $i = [Diagnostics.ProcessStartInfo]::new($File, [string]$With); $i.UseShellExecute = $false; [Diagnostics.Process]::Start($i) }
function Start-Setup($File, $With) { $script:p = Start-It $File $With; $script:h = [IntPtr]::Zero; $t = [Diagnostics.Stopwatch]::StartNew(); while ($script:h -eq [IntPtr]::Zero -and $t.ElapsedMilliseconds -lt 9000) { $script:h = [NailProbe]::Find($p.Id) }; Wait-Dialog }
function Answer-Setup($d, $button) { [void][Dlg]::PostMessage($d, 0x111, [IntPtr]$button, [IntPtr]0) }
try {
  $d = Start-Setup $setup; $said = [Dlg]::Says($d); Shoot setup; Answer-Setup $d 2
  Check "a download offers to install, and no means no ($($said -replace '\s+', ' '))" ($said -like 'Install Nailmark*' -and $p.WaitForExit(5000) -and -not (Test-Path $there))
  $d = Start-Setup $setup; $t = [Diagnostics.Stopwatch]::StartNew(); Answer-Setup $d 6; $done = $p.WaitForExit(9000); $ms = $t.ElapsedMilliseconds
  $w = [Diagnostics.Stopwatch]::StartNew(); do { Start-Sleep -Milliseconds 30; $app = Get-Process nailmark -ErrorAction Ignore | ? Path -eq $there } while (-not $app -and $w.ElapsedMilliseconds -lt 5000)
  Check "yes installs it and opens it ($ms ms)" ($done -and $p.ExitCode -eq 0 -and $app)
  Check 'the program is the same, and no longer marked as a download' ((Get-FileHash $there).Hash -eq (Get-FileHash $exe).Hash -and -not (Get-Item -LiteralPath $there -Stream Zone.Identifier -ErrorAction Ignore))
  $links = 'Nailmark', 'Nailmark sketch', 'Nailmark screenshot', 'Nailmark over' | % { $l = Read-Link $_; "$($l.Arguments)=$($l.Hotkey)=$($l.TargetPath -eq $there)" }
  Check "the Start menu has it, with keys ($($links -join ', '))" (($links -join ' ') -match '^==True -new=(Alt\+Ctrl\+D)?=True -snip=(Alt\+Ctrl\+G)?=True -over=(Alt\+Ctrl\+F)?=True$')
  Check '.nail files open with it' ((Get-Default 'Classes\.nail') -eq 'Nailmark.board' -and (Get-Default 'Classes\Nailmark.board\shell\open\command') -eq "`"$there`" `"%1`"")
  $listed = Get-ItemProperty "$reg\Uninstall"; Check "it is among the installed apps ($($listed.DisplayName) $($listed.DisplayVersion), $($listed.EstimatedSize) KB)" ($listed.UninstallString -eq "`"$there`" -uninstall" -and $listed.DisplayVersion -eq (Get-Item $exe).VersionInfo.ProductVersion)
  # Once more, over the top, with a key that was changed and one that was taken away.
  $app | % { $h = [NailProbe]::Find($_.Id); [void][NailProbe]::PostMessage($h, 0x10, 0, 0); [void]$_.WaitForExit(5000) }
  $l = Read-Link 'Nailmark sketch'; $l.Hotkey = 'Ctrl+Alt+J'; $l.Save(); $l = Read-Link 'Nailmark over'; $l.Hotkey = ''; $l.Save()
  Set-Item "$reg\Classes\.nail" 'Someone.else'
  $p = Start-It $setup '-quiet'; [void]$p.WaitForExit(9000)
  Check "updating keeps your keys, and what belongs to another program ($((Read-Link 'Nailmark sketch').Hotkey))" ($p.ExitCode -eq 0 -and (Read-Link 'Nailmark sketch').Hotkey -eq 'Alt+Ctrl+J' -and (Read-Link 'Nailmark over').Hotkey -eq '' -and (Get-Default 'Classes\.nail') -eq 'Someone.else')
  Set-Item "$reg\Classes\.nail" 'Nailmark.board'
  $d = Start-Setup $there '-uninstall'; Shoot uninstall; Answer-Setup $d 6; Start-Sleep -Milliseconds 700; $d = Wait-Dialog; $said = [Dlg]::Says($d); Shoot gone; Answer-Setup $d 2; [void]$p.WaitForExit(5000)
  Check "removing leaves nothing behind ($($said -replace '\s+', ' '))" ($said -like 'Nailmark is gone*' -and -not (Get-ChildItem $env:NAILMARK_SETUP) -and -not (Test-Path "$reg\Uninstall") -and -not (Test-Path "$reg\Classes\.nail") -and -not (Test-Path "$reg\Classes\Nailmark.board"))
  Check 'but the boards' ((Get-ChildItem $data -Filter *.nail))
} finally {
  Get-Process nailmark* -ErrorAction Ignore | ? { $_.Path -like "$root\*" } | Stop-Process -Force
  if (Test-Path $reg) { Remove-Item -Recurse $reg }
  Get-ChildItem $env:TEMP -Filter 'nailmark-removed-*.exe' | Remove-Item -ErrorAction Ignore
  Start-Sleep -Milliseconds 200; Remove-Item -Recurse -Force $root
}
if ($script:failed) { "$script:failed failed"; exit 1 }; 'all passed'
