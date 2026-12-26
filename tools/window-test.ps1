# The window's own controls and grip, in a real window: what Windows is told about each place, and
# that they minimise, fill the screen, restore and close.
param([string]$Keep)
$ErrorActionPreference = 'Stop'
$src = Get-Content "$PSScriptRoot\measure.ps1" -Raw
$from = $src.IndexOf('Add-Type -AssemblyName'); $to = $src.IndexOf('$Exe = (Resolve-Path')
Invoke-Expression $src.Substring($from, $to - $from)
Add-Type -Name Win -Namespace W -MemberDefinition @'
[StructLayout(LayoutKind.Sequential)] public struct R { public int L, T, X, B; }
[StructLayout(LayoutKind.Sequential)] public struct P { public int X, Y; }
[DllImport("user32")] public static extern bool GetWindowRect(IntPtr h, out R r);
[DllImport("user32")] public static extern bool GetClientRect(IntPtr h, out R r);
[DllImport("user32")] public static extern bool ClientToScreen(IntPtr h, ref P p);
[DllImport("user32")] public static extern bool IsZoomed(IntPtr h);
[DllImport("user32")] public static extern bool IsIconic(IntPtr h);
[DllImport("user32")] public static extern bool ShowWindow(IntPtr h, int how);
[DllImport("user32")] public static extern int GetDpiForSystem();
[DllImport("user32")] public static extern IntPtr SendMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
[DllImport("user32")] public static extern IntPtr SetProcessDpiAwarenessContext(IntPtr c);
'@
[void][W.Win]::SetProcessDpiAwarenessContext(-4)
$root = Join-Path ([IO.Path]::GetTempPath()) "nailmark-window-$PID"; $env:NAILMARK_DATA = $root
$script:bad = 0
function Check($what, $ok) { if ($ok) { "ok    $what" } else { $script:bad++; "FAIL  $what" } }
function Open-App { $script:p = Start-Process "$PSScriptRoot\..\build\nailmark.exe" -PassThru; $script:h = [IntPtr]::Zero; $t = [Diagnostics.Stopwatch]::StartNew(); while ($h -eq [IntPtr]::Zero -and $t.ElapsedMilliseconds -lt 15000) { $script:h = [NailProbe]::Find($p.Id) }; Start-Sleep -Milliseconds 400 }
function Measure-Window { $script:r = [W.Win+R]::new(); $script:c = [W.Win+R]::new(); $script:o = [W.Win+P]::new(); [void][W.Win]::GetWindowRect($h, [ref]$r); [void][W.Win]::GetClientRect($h, [ref]$c); [void][W.Win]::ClientToScreen($h, [ref]$o) }
function Pack($x, $y) { [IntPtr]((([int]$y -band 0xFFFF) -shl 16) -bor ([int]$x -band 0xFFFF)) }
function Ask($x, $y) { [int][W.Win]::SendMessageW($h, 0x84, 0, (Pack ($o.X + $x) ($o.Y + $y))) }
function Press($code) { foreach ($m in 0xA0, 0xA1, 0xA2) { [void][NailProbe]::PostMessage($h, $m, $code, 0) }; Start-Sleep -Milliseconds 500 }
function Shoot($name) { if ($Keep) { $b = [NailProbe]::Grab($h); $b.Save("$Keep\$name.png"); $b.Dispose() } }
$k = [W.Win]::GetDpiForSystem() / 96
try {
  Open-App; Measure-Window; $w = $c.X; $mid = 14 * $k + 22 * $k
  Check 'the board starts at the top of the window' ($o.Y -eq $r.T)
  $first = "$($r.L),$($r.T),$($r.X),$($r.B)"
  $x = { param($n) $w - (14 + 6 + 36 * $n - 18) * $k }
  Check 'Windows knows close, fill and minimise' ((Ask (& $x 1) $mid) -eq 20 -and (Ask (& $x 2) $mid) -eq 9 -and (Ask (& $x 3) $mid) -eq 8)
  Check 'the top edge sizes and the space under it moves' ((Ask ($w / 2) 1) -eq 12 -and (Ask 2 1) -eq 13 -and (Ask ($w / 2) (10 * $k)) -eq 2)
  Check 'the board and the tools are left alone' ((Ask ($w / 2) ($c.B / 2)) -eq 1 -and (Ask ($w / 2) $mid) -eq 1)
  Check 'the side and bottom edges still size' ((Ask -3 ($c.B / 2)) -eq 10 -and (Ask ($w / 2) ($c.B + 2)) -eq 15)
  Shoot 'window'; [void][NailProbe]::PostMessage($h, 0xA0, 20, 0); Start-Sleep -Milliseconds 200; Shoot 'over-close'
  Press 9; Measure-Window; Check 'it fills the screen, with nothing cut off at the top' ([W.Win]::IsZoomed($h) -and $o.Y -eq $r.T + ($o.X - $r.L))
  $w = $c.X; Check 'close reaches the corner then' ((Ask ($w - 1) 0) -eq 20); Shoot 'filled'
  Press 9; Measure-Window; Check 'and goes back to where it was' (-not [W.Win]::IsZoomed($h) -and "$($r.L),$($r.T),$($r.X),$($r.B)" -eq $first)
  Press 8; Check 'it minimises' ([W.Win]::IsIconic($h)); [void][W.Win]::ShowWindow($h, 9); Start-Sleep -Milliseconds 400
  [void][NailProbe]::PostMessage($h, 0xA1, 20, 0); [void][NailProbe]::PostMessage($h, 0xA2, 9, 0); Start-Sleep -Milliseconds 300
  Check 'letting go elsewhere does nothing' (-not $p.HasExited -and -not [W.Win]::IsZoomed($h))
  [void][NailProbe]::PostMessage($h, 0x201, 1, (Pack (22 * $k) (17 * $k))); [void][NailProbe]::PostMessage($h, 0x202, 0, (Pack (22 * $k) (17 * $k))); Start-Sleep -Milliseconds 100
  Press 20; Check 'and it closes' $p.WaitForExit(3000)
  Open-App; Measure-Window; Check "it opens again in the same place ($first, now $($r.L),$($r.T),$($r.X),$($r.B))" ("$($r.L),$($r.T),$($r.X),$($r.B)" -eq $first); [void][NailProbe]::PostMessage($h, 0x10, 0, 0); [void]$p.WaitForExit(3000)
} finally { if ($p -and -not $p.HasExited) { $p.Kill(); $p.WaitForExit() }; if (Test-Path $root) { Remove-Item -Recurse $root } }
if ($bad) { "$bad failed"; exit 1 } else { 'all passed' }
