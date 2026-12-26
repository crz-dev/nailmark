# Starts Nailmark where lyne, as it was called before, has left boards: all of them have to come
# along, and lyne's own folder has to stay as it was.
$ErrorActionPreference = 'Stop'
$src = Get-Content "$PSScriptRoot\boards-test.ps1" -Raw
$from = $src.IndexOf('$src = Get-Content'); $to = $src.IndexOf("try {`n"); if ($to -lt 0) { $to = $src.IndexOf("try {`r`n") }
Invoke-Expression $src.Substring($from, $to - $from).Replace('nailmark-boards-', 'nailmark-move-').Replace('$PSScriptRoot', $PSScriptRoot)
if (Get-Process nailmark -ErrorAction Ignore) { 'Nailmark is open. Close it first.'; exit 1 }
$real = $env:LOCALAPPDATA; $old = "$root\lyne"; $new = "$root\Nailmark"
function Sums($dir) { (Get-ChildItem $dir -Recurse -File | Sort-Object FullName | % { "$($_.FullName) $((Get-FileHash $_.FullName).Hash) $($_.LastWriteTimeUtc.Ticks)" }) -join "`n" }
try {
  # Two boards to pass for lyne's: the files are the same but for their names.
  Open-App; Draw 200 200; $one = Get-Print; Press 0; Draw 500 420; $two = Get-Print; Close-App
  [void](New-Item -ItemType Directory "$old\library")
  Copy-Item "$data\board.nail" "$old\board.lyne"; Copy-Item "$data\board-2.nail" "$old\board-2.lyne"
  Copy-Item "$data\board.nail" "$old\library\My phone.lyne"; Copy-Item "$data\board.nail" "$mine\Plän 图.lyne"
  (Get-Item "$old\board.lyne").LastWriteTime = (Get-Date).AddDays(-24); $when = (Get-Item "$old\board.lyne").LastWriteTimeUtc
  [IO.File]::WriteAllText("$old\current.txt", "$old\board-2.lyne"); [IO.File]::WriteAllText("$old\boards.txt", "$mine\Plän 图.lyne`n$old\Own.lyne")
  $was = Sums $old
  $env:NAILMARK_DATA = $null; $env:LOCALAPPDATA = $root; $data = $new
  Open-App; Check 'the board used last opens' ((Get-Print) -eq $two -and (Title) -eq 'Nailmark')
  Check "all boards came along ($(Names))" ((Names) -eq 'board-2.nail board.nail current.txt library' -and (Test-Path "$new\library\My phone.nail"))
  Check 'with their dates' ((Get-Item "$new\board.nail").LastWriteTimeUtc -eq $when)
  Check 'the lists lead to the new places, and to named boards where they were' ((Get-Content "$new\current.txt" -Raw) -eq "$new\board-2.nail" -and (Get-Content "$new\boards.txt" -Raw) -eq "$mine\Plän 图.lyne`n$new\Own.nail")
  Press 1; Answer "$mine\Plän 图.lyne"; Check "a named one still opens ($(Title))" ((Get-Print) -eq $one -and (Title) -eq 'Plän 图 - Nailmark')
  $size = (Get-Item "$mine\Plän 图.lyne").Length; Draw 300 320; Start-Sleep -Milliseconds 900; $more = Get-Print
  Check 'and goes on saving in its own file' ((Get-Item "$mine\Plän 图.lyne").Length -gt $size -and -not (Test-Path "$mine\Plän 图.nail")); Close-App
  Check "lyne's folder is as it was" ((Sums $old) -eq $was)
  Open-App; Check 'it happens only once' ((Get-Print) -eq $more -and @(Get-ChildItem $root -Filter '*.moving').Count -eq 0); Close-App
  Check 'and still nothing there has changed' ((Sums $old) -eq $was)
  Remove-Item -Recurse $new; $lock = [IO.File]::Open("$old\board.lyne", 'Open', 'Read', 'None'); Open-App; $said = Read-Message; $lock.Dispose()
  Check 'if it cannot be done, it says so and where they are' ($said -match "couldn't be brought over" -and $said.Contains($old)); Close-App
  Check 'without touching them' ((Sums $old) -eq $was)
} finally {
  $env:LOCALAPPDATA = $real; if ($p -and -not $p.HasExited) { $p.Kill(); $p.WaitForExit() }
  if (Test-Path $root) { Remove-Item -Recurse -Force $root }
}
if ($failed) { "$failed failed"; exit 1 } else { 'all passed' }
