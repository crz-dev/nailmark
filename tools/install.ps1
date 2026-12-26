# Installs Nailmark for the current user, so double-clicking a .nail file opens it. Needs no admin rights.
#   pwsh tools/install.ps1              copies build\nailmark.exe, or the nailmark.exe next to this file, to %LOCALAPPDATA%\Programs\Nailmark and registers .nail files
#   pwsh tools/install.ps1 -StartMenu   also adds Nailmark to the Start menu, with a shortcut key each for a new sketch, for drawing on a screenshot and for drawing over the screen
#   pwsh tools/install.ps1 -SketchKey 'Ctrl+Alt+J' -ScreenshotKey '' -OverKey ''   chooses those keys; '' is none
#   pwsh tools/install.ps1 -Remove      undoes all of it; boards are never touched
param([switch]$StartMenu, [switch]$Remove, [string]$SketchKey = 'Ctrl+Alt+D', [string]$ScreenshotKey = 'Ctrl+Alt+G', [string]$OverKey = 'Ctrl+Alt+F')
$ErrorActionPreference = 'Stop'
$dir = "$env:LOCALAPPDATA\Programs\Nailmark"; $exe = "$dir\nailmark.exe"
$classes = 'HKCU:\Software\Classes'; $kind = 'Nailmark.board'
$menu = [Environment]::GetFolderPath('Programs')
# What Nailmark was called before. An installed one is replaced, and .lyne files go on opening.
$was = "$env:LOCALAPPDATA\Programs\lyne"; $wasExe = "$was\lyne.exe"; $wasKind = 'lyne.board'; $endings = '.nail', '.lyne'
$link = "$menu\Nailmark.lnk"; $sketch = "$menu\Nailmark sketch.lnk"; $shot = "$menu\Nailmark screenshot.lnk"; $over = "$menu\Nailmark over.lnk"
Add-Type -Name Shell -Namespace Nailmark -MemberDefinition '[DllImport("shell32")] public static extern void SHChangeNotify(int what, uint how, IntPtr a, IntPtr b); [DllImport("user32")] public static extern int ToUnicodeEx(uint key, uint scan, byte[] state, byte[] text, int size, uint flags, IntPtr layout);'
function Get-Kind($ending) { if (Test-Path "$classes\$ending") { (Get-Item "$classes\$ending").GetValue('') } }
if (Get-Process Nailmark -ErrorAction Ignore | Where-Object Path -eq $exe) { throw 'Nailmark is open. Close it first.' }
if (-not $Remove -and (Get-Process lyne -ErrorAction Ignore | Where-Object Path -eq $wasExe)) { throw 'lyne is open. Close it first, so that Nailmark can take its place.' }
if ($Remove) {
  foreach ($ending in $endings) { if ((Get-Kind $ending) -eq $kind) { Remove-Item -Recurse "$classes\$ending" } }
  if (Test-Path "$classes\$kind") { Remove-Item -Recurse "$classes\$kind" }
  foreach ($file in $link, $sketch, $shot, $over, $exe) { if (Test-Path $file) { Remove-Item $file } }
  if ((Test-Path $dir) -and -not (Get-ChildItem -Force $dir)) { Remove-Item $dir }
  [Nailmark.Shell]::SHChangeNotify(0x08000000, 0, 0, 0)
  'Nailmark is removed. Your boards are still where they were.'
  return
}
$other = Get-Kind '.nail'
if ($other -and $other -ne $kind) { throw ".nail files already belong to '$other'." }
$new = "$PSScriptRoot\nailmark.exe"
if (-not (Test-Path $new)) { $new = "$PSScriptRoot\..\build\nailmark.exe" }
if (-not (Test-Path $new)) { throw 'nailmark.exe is missing. If you downloaded a zip, extract all of it first.' }
[void](New-Item -ItemType Directory -Force $dir)
Copy-Item $new $exe -Force
function Set-Default($key, $value) { [void](New-Item -Force "$classes\$key"); Set-Item "$classes\$key" $value }
Set-Default $kind 'Nailmark board'
Set-Default "$kind\DefaultIcon" "`"$exe`",0"
Set-Default "$kind\shell\open\command" "`"$exe`" `"%1`""
Set-Default '.nail' $kind
$old = Get-Kind '.lyne'
if (-not $old -or $old -in $kind, $wasKind) { Set-Default '.lyne' $kind }
# On some keyboards Ctrl+Alt, which is AltGr, types a character with this key. That one has to go on working.
function Test-Types($key) {
  if ($key -notmatch '^Ctrl\+Alt\+([A-Z0-9])$') { return $false }
  $code = [uint32][char]$Matches[1].ToUpper(); $state = New-Object byte[] 256; foreach ($held in 0x11, 0x12, 0xA2, 0xA5) { $state[$held] = 0x80 }
  Add-Type -AssemblyName System.Windows.Forms
  foreach ($language in [Windows.Forms.InputLanguage]::InstalledInputLanguages) { if ([Nailmark.Shell]::ToUnicodeEx($code, 0, $state, (New-Object byte[] 16), 8, 4, $language.Handle) -ne 0) { return $true } }
  $false
}
# Adds a shortcut. One that is there already keeps its key, also if you changed it, unless another is asked for.
function Set-Link($file, $arguments, $about, $key, $asked) {
  $there = Test-Path $file
  $s = (New-Object -ComObject WScript.Shell).CreateShortcut($file)
  $s.TargetPath = $exe; $s.Arguments = $arguments; $s.Description = $about
  if ($asked) { $s.Hotkey = $key } elseif (-not $there -and $key) { if (Test-Types $key) { "$key types a character on your keyboard, so it is left alone." } else { $s.Hotkey = $key } }
  $s.Save()
  if ($arguments) { '{0}: {1}' -f $about, $(if ($s.Hotkey) { $s.Hotkey } else { 'no shortcut key' }) }
}
# The shortcuts of lyne make way for these, which keep their keys: two can't share one.
$keys = @{}
foreach ($name in '', ' sketch', ' screenshot', ' over') {
  $file = "$menu\lyne$name.lnk"; if (-not (Test-Path $file)) { continue }
  $s = (New-Object -ComObject WScript.Shell).CreateShortcut($file); if ($s.TargetPath -ne $wasExe) { continue }
  $keys[$name] = $s.Hotkey; Remove-Item $file; $StartMenu = $true
}
if (Test-Path $wasExe) { Remove-Item $wasExe }
if ((Test-Path $was) -and -not (Get-ChildItem -Force $was)) { Remove-Item $was }
if (Test-Path "$classes\$wasKind") { Remove-Item -Recurse "$classes\$wasKind" }
$askedSketch = $PSBoundParameters.ContainsKey('SketchKey'); $askedShot = $PSBoundParameters.ContainsKey('ScreenshotKey'); $askedOver = $PSBoundParameters.ContainsKey('OverKey')
if ($StartMenu -or $askedSketch -or $askedShot -or $askedOver) {
  if ($keys.ContainsKey(' sketch') -and -not $askedSketch) { $SketchKey = $keys[' sketch']; $askedSketch = $true }
  if ($keys.ContainsKey(' screenshot') -and -not $askedShot) { $ScreenshotKey = $keys[' screenshot']; $askedShot = $true }
  if ($keys.ContainsKey(' over') -and -not $askedOver) { $OverKey = $keys[' over']; $askedOver = $true }
  Set-Link $link '' 'A tiny whiteboard' '' $false
  Set-Link $sketch '-new' 'A new sketch' $SketchKey $askedSketch
  Set-Link $shot '-snip' 'Draw on a screenshot' $ScreenshotKey $askedShot
  Set-Link $over '-over' 'Draw over the screen' $OverKey $askedOver
}
[Nailmark.Shell]::SHChangeNotify(0x08000000, 0, 0, 0)
"Nailmark is installed in $dir, and .nail files open with it."
