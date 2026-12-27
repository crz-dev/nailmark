# Names, opens and switches boards in real windows, through the real Windows dialogs.
param([string]$Keep)
$ErrorActionPreference = 'Stop'
$src = Get-Content "$PSScriptRoot\measure.ps1" -Raw
$from = $src.IndexOf('Add-Type -AssemblyName'); $to = $src.IndexOf('$Exe = (Resolve-Path')
Invoke-Expression $src.Substring($from, $to - $from)
$src = Get-Content "$PSScriptRoot\export-test.ps1" -Raw
$from = $src.IndexOf("Add-Type @'"); $to = $src.IndexOf('$env:NAILMARK_DATA')
Invoke-Expression $src.Substring($from, $to - $from)
$exe = (Resolve-Path "$PSScriptRoot\..\build\nailmark.exe").Path
$root = Join-Path ([IO.Path]::GetTempPath()) "nailmark-boards-$PID"
$data = "$root\data"; $mine = "$root\mine"; $env:NAILMARK_DATA = $data
[void](New-Item -ItemType Directory $mine)
$script:failed = 0
function Check($name, $ok) { '{0}  {1}' -f ($(if ($ok) { 'ok  ' } else { $script:failed++; 'FAIL' })), $name }
function Open-App($File) { $script:p = if ($File) { Start-Process $exe "`"$File`"" -PassThru -WorkingDirectory $root } else { Start-Process $exe -PassThru }; $script:h = [IntPtr]::Zero; $w = [Diagnostics.Stopwatch]::StartNew()
  while ($script:h -eq [IntPtr]::Zero -and $w.ElapsedMilliseconds -lt 15000) { $script:h = [NailProbe]::Find($script:p.Id) }; if ($script:h -eq [IntPtr]::Zero) { throw 'no window' }; Start-Sleep -Milliseconds 400 }
function Send($m, $w, $x, $y) { [void][NailProbe]::PostMessage($h, $m, [IntPtr]$w, [IntPtr](([int]$y -shl 16) -bor [int]$x)) }
function Draw($x, $y) { Send 0x100 0x50 0 0; Send 0x201 1 $x $y; foreach ($i in 1..12) { Send 0x200 1 ($x + $i * 12) ($y + ($i % 4) * 9) }; Send 0x202 0 ($x + 144) $y; Send 0x2A3 0 0 0; Start-Sleep -Milliseconds 60 }
function Close-App { [void][NailProbe]::PostMessage($h, 0x10, 0, 0); if (-not $p.WaitForExit(9000)) { $p.Kill(); throw 'did not close' } }
# The menu, then a new board (0), open a file (1), name and save (2), or all boards (3).
function Press($n) { if ($n -eq 3) { Send 0x201 1 128 36; Send 0x202 0 128 36; Send 0x2A3 0 0 0; Start-Sleep -Milliseconds 250; return }; $y = 88 + 33 * $n; Send 0x201 1 60 39; Send 0x202 0 60 39; Send 0x201 1 90 $y; Send 0x202 0 90 $y; Send 0x2A3 0 0 0; Start-Sleep -Milliseconds 250 }
function Wait-Dialog([bool]$Open = $true) { $t = [Diagnostics.Stopwatch]::StartNew(); do { Start-Sleep -Milliseconds 50; $d = [Dlg]::Dialog($p.Id) } while (($d -ne [IntPtr]::Zero) -ne $Open -and $t.ElapsedMilliseconds -lt 10000); $d }
function Answer($path) { $d = Wait-Dialog; if ($d -eq [IntPtr]::Zero) { throw 'no dialog' }; Start-Sleep -Milliseconds 700
  $e = [Dlg]::Edit($d); $script:first = [Dlg]::Text($e); [void][Dlg]::SendMessage($e, 0xC, [IntPtr]0, $path); [void][Dlg]::PostMessage($d, 0x111, [IntPtr]1, [IntPtr]0); Start-Sleep -Milliseconds 900 }
# What a message says, after closing it.
function Read-Message { $d = Wait-Dialog; if ($d -eq [IntPtr]::Zero) { return '(none)' }; $s = [Dlg]::Says($d); [void][Dlg]::PostMessage($d, 0x111, [IntPtr]2, [IntPtr]0); [void](Wait-Dialog $false); $s }
function Title { [Dlg]::Text($h) }
function Get-Print { $b = [NailProbe]::Grab($h); $s = [Text.StringBuilder]::new(); $n = 0
  for ($y = 80; $y -lt $b.Height - 90; $y += 3) { for ($x = 0; $x -lt $b.Width; $x += 3) { $g = $b.GetPixel($x, $y).G; if ($g -gt 150) { $n++; [void]$s.Append("$x,$y,$g;") } } }; $b.Dispose(); $script:lit = $n; $s.ToString() }
# Apart from the list of named boards.
function Names { (@(Get-ChildItem $data -Name | ? { $_ -ne 'boards.txt' } | Sort-Object) -join ' ') }
function Key($c) { Send 0x100 $c 0 0; Send 0x101 $c 0 0; Start-Sleep -Milliseconds 60 }
try {
  $plan = "$mine\Plän 图.nail"
  Open-App; $blank = Get-Print; Draw 200 200; Press 2; Answer $plan
  Check "naming a board (suggested '$first') moves it there" ((Test-Path $plan) -and (Names) -eq 'current.txt')
  Check "the title shows it ($(Title))" ((Title) -eq 'Plän 图 - Nailmark')
  $size = (Get-Item $plan).Length; Draw 300 320; Start-Sleep -Milliseconds 900; $one = Get-Print
  Check 'it goes on saving itself there' ((Get-Item $plan).Length -gt $size)
  Press 0; $now = Get-Print
  Check "a new board is empty and has no name ($(Names))" ($now -eq $blank -and (Title) -eq 'Nailmark' -and (Names) -eq 'board.nail current.txt')
  Draw 500 420; $two = Get-Print; Press 0
  Check "another new board keeps the last one ($(Names))" ((Names) -eq 'board-2.nail board.nail current.txt')
  Press 1; Answer $plan
  Check 'opening the named board shows its drawing' ((Get-Print) -eq $one -and (Title) -eq 'Plän 图 - Nailmark')
  Check "the board nothing was drawn on is gone ($(Names))" ((Names) -eq 'board.nail current.txt')
  # Undo and redo on the board that just came back, using the toolbar.
  $window = [NailProbe]::Grab($h)
  $bottom = $window.Height - 36
  $window.Dispose()
  Send 0x201 1 37 $bottom; Send 0x202 0 37 $bottom; Send 0x2A3 0 0 0; Start-Sleep -Milliseconds 180
  $undone = Get-Print
  Check 'undo is still available after switching back' ($undone -ne $one -and $undone -ne $blank)
  Send 0x201 1 71 $bottom; Send 0x202 0 71 $bottom; Send 0x2A3 0 0 0; Start-Sleep -Milliseconds 180
  Check 'redo returns exactly to the saved drawing' ((Get-Print) -eq $one)
  # The finder: every board as a card, and a search that forgives accents.
  Press 3; Start-Sleep -Milliseconds 700; [void](Get-Print); $cards = $lit; Key 0x27; Key 0x0D; Start-Sleep -Milliseconds 400
  Check "all boards are shown, and the arrows and Enter open one" ($cards -gt 0 -and (Get-Print) -eq $two -and (Title) -eq 'Nailmark')
  Press 3; Start-Sleep -Milliseconds 500; foreach ($c in 'plan'.ToCharArray()) { Send 0x102 ([int]$c) 0 0 }; Start-Sleep -Milliseconds 300; Key 0x0D; Start-Sleep -Milliseconds 400
  Check "searching finds a board by its name ($(Title))" ((Get-Print) -eq $one -and (Title) -eq 'Plän 图 - Nailmark')
  Press 3; Start-Sleep -Milliseconds 300; Key 0x1B; Start-Sleep -Milliseconds 400
  Check 'Esc goes back to the board' ((Get-Print) -eq $one)
  if ($Keep) { $b = [NailProbe]::Grab($h); $b.Save($Keep); $b.Dispose() }
  $p.Kill(); $p.WaitForExit(); Open-App
  Check 'a new launch opens the board used last' ((Get-Print) -eq $one -and (Title) -eq 'Plän 图 - Nailmark')
  Press 1; Answer "$data\board.nail"
  Check 'the untitled board is still there' ((Get-Print) -eq $two -and (Title) -eq 'Nailmark')
  $bad = [IO.File]::ReadAllBytes($plan); $bad[60] = $bad[60] -bxor 1; [IO.File]::WriteAllBytes("$mine\bad.nail", $bad)
  Press 1; Answer "$mine\bad.nail"; $said = Read-Message
  Check 'a damaged file is refused, unchanged, and the board stays' ($said -match 'damaged' -and (Get-Print) -eq $two -and [Convert]::ToHexString([IO.File]::ReadAllBytes("$mine\bad.nail")) -eq [Convert]::ToHexString($bad))
  # The current board can't be saved: switching away would lose it.
  $lock = [IO.File]::Open("$data\board.nail", 'Open', 'Read', 'None'); Draw 200 200; $three = Get-Print; Press 0; $said = Read-Message; $lock.Dispose()
  Check 'a board that cannot be saved is not left' ($said -match "isn't saved yet" -and (Get-Print) -eq $three)
  Press 1; Answer $plan; Close-App
  # Gone at the next launch.
  Rename-Item $mine 'away'; Open-App; $said = Read-Message; $title = Title; Close-App
  Check "a missing board is mentioned and a new one started" ($said -match "couldn't be opened" -and $title -eq 'Nailmark' -and (Get-Content "$data\current.txt" -Raw) -eq "$data\board-2.nail" -and (Test-Path "$data\board.nail") -and (Test-Path "$root\away\*.nail"))
  # Gone while Nailmark is open.
  Rename-Item "$root\away" 'mine'; Open-App; Press 1; Answer $plan; Rename-Item $mine 'away'; Draw 500 420; $four = Get-Print; Start-Sleep -Milliseconds 800; $title = Title; Close-App; Open-App
  $notice = Read-Message
  Check "the recovery notice identifies the copy" ($notice -match "recovery copy" -and $notice.Contains((Get-Content "$data\current.txt" -Raw)))
  Check "a board whose folder vanishes is kept in Nailmark's own ($title)" ($title -match "couldn't save" -and (Get-Print) -eq $four)
  Close-App
  # Files named on the command line, as Explorer does it.
  Rename-Item "$root\away" 'mine'; Copy-Item $plan "$mine\two words & ünï.nail"; Remove-Item -Recurse $data
  Open-App "$mine\two words & ünï.nail"
  Check "a file can be opened at launch" ((Get-Print) -eq $one -and (Title) -eq 'two words & ünï - Nailmark' -and (Get-Content "$data\current.txt" -Raw) -eq "$mine\two words & ünï.nail")
  Close-App; Open-App 'mine\two words & ünï.nail'
  Check 'also by a path relative to the current folder' ((Get-Print) -eq $one -and (Get-Content "$data\current.txt" -Raw) -eq "$mine\two words & ünï.nail"); Close-App
  Open-App "$mine\bad.nail"; $said = Read-Message
  Check 'a damaged one is mentioned, and the last board opens' ($said -match 'damaged' -and (Get-Print) -eq $one); Close-App
  # Without NAILMARK_DATA Nailmark allows one window. Point the normal location at the scratch folder.
  if (Get-Process Nailmark -ErrorAction Ignore) { 'skip  handing a file over: Nailmark is already open' } else {
    $real = $env:LOCALAPPDATA; $env:NAILMARK_DATA = $null; $env:LOCALAPPDATA = $root
    try {
      Open-App; Draw 500 420; $two = Get-Print
      $again = Start-Process $exe "`"$plan`"" -PassThru; $gone = $again.WaitForExit(6000); Start-Sleep -Milliseconds 400
      Check 'a second launch hands its file to the open window' ($gone -and (Get-Print) -eq $one -and (Title) -eq 'Plän 图 - Nailmark')
      Press 1; [void](Wait-Dialog); $again = Start-Process $exe "`"$root\Nailmark\board.nail`"" -PassThru; $gone = $again.WaitForExit(6000)
      [void][Dlg]::PostMessage([Dlg]::Dialog($p.Id), 0x111, [IntPtr]2, [IntPtr]0); [void](Wait-Dialog $false); Start-Sleep -Milliseconds 400
      Check 'even while a dialog is open, once it closes' ($gone -and (Get-Print) -eq $two -and (Title) -eq 'Nailmark')
      Close-App
    } finally { $env:NAILMARK_DATA = $data; $env:LOCALAPPDATA = $real }
  }
} finally {
  if ($p -and -not $p.HasExited) { $p.Kill(); $p.WaitForExit() }
  if (Test-Path $root) { Remove-Item -Recurse -Force $root }
}
if ($failed) { "$failed failed"; exit 1 } else { 'all passed' }
