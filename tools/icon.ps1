# Draws app\nailmark.ico: a fingertip with its nail, in white on black. The arch is also an n.
param([string]$Preview)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot
function Draw([int]$size) {
  $big = [math]::Max(1024, $size * 4); $s = $big / 100
  $b = [Drawing.Bitmap]::new($big, $big); $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'; $g.ScaleTransform($s, $s)
  # Small sizes fill more of the square and get a bolder line, so they stay readable.
  $edge = if ($size -le 24) { 0 } elseif ($size -le 48) { 2 } else { 5 }
  $side = 100 - 2 * $edge; $d = 44
  $shape = [Drawing.Drawing2D.GraphicsPath]::new()
  $shape.AddArc($edge, $edge, $d, $d, 180, 90); $shape.AddArc($edge + $side - $d, $edge, $d, $d, 270, 90); $shape.AddArc($edge + $side - $d, $edge + $side - $d, $d, $d, 0, 90); $shape.AddArc($edge, $edge + $side - $d, $d, $d, 90, 90); $shape.CloseFigure()
  $paper = [Drawing.Drawing2D.LinearGradientBrush]::new([Drawing.PointF]::new(0, 0), [Drawing.PointF]::new(0, 100), [Drawing.Color]::FromArgb(26, 26, 26), [Drawing.Color]::FromArgb(0, 0, 0))
  $g.FillPath($paper, $shape)
  # A thin edge, so the black doesn't get lost on a dark taskbar.
  $g.SetClip($shape); $rim = [Drawing.Pen]::new([Drawing.Color]::FromArgb(255, 58, 58, 58), $(if ($size -le 24) { 7 } elseif ($size -le 48) { 4 } else { 1.6 })); $g.DrawPath($rim, $shape); $g.ResetClip()
  # Smaller sizes get a bolder line and fill more of the square.
  $line = if ($size -le 16) { 9.5 } elseif ($size -le 24) { 8.5 } elseif ($size -le 48) { 6.8 } else { 5.4 }
  $gap = if ($size -le 24) { 7 } elseif ($size -le 48) { 5.4 } else { 4.2 }
  $grow = if ($size -le 24) { 0.84 } elseif ($size -le 48) { 0.76 } else { 0.68 }
  function Trace($numbers) { $p = for ($i = 0; $i -lt $numbers.Count; $i += 2) { [Drawing.PointF]::new($numbers[$i], $numbers[$i + 1]) }; $path = [Drawing.Drawing2D.GraphicsPath]::new(); $path.AddBeziers([Drawing.PointF[]]$p); $path }
  $white = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(245, 245, 245))
  $g.TranslateTransform(50, 50); $g.ScaleTransform($grow, $grow); $g.TranslateTransform(-50, -49.5)
  $pen = [Drawing.Pen]::new($white, $line); $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
  $g.DrawPath($pen, (Trace (21.5, 90, 21.5, 56, 20, 9, 50, 9, 80, 9, 78.5, 56, 78.5, 90)))
  $nail = Trace (50, 21.5, 64, 21.5, 66.5, 33, 66.5, 47, 66.5, 61, 62, 66, 50, 66, 38, 66, 33.5, 61, 33.5, 47, 33.5, 33, 36, 21.5, 50, 21.5)
  # A dark line parts the crescent at its root from the rest.
  $band = [Drawing.Region]::new([Drawing.RectangleF]::new(0, 0, 100, 100)); $over = [Drawing.Drawing2D.GraphicsPath]::new(); $over.AddEllipse(33, 55 - $gap / 2, 34, 30); $under = [Drawing.Drawing2D.GraphicsPath]::new(); $under.AddEllipse(33, 55 + $gap / 2, 34, 30)
  $band.Intersect($over); $band.Exclude($under)
  $all = [Drawing.Region]::new($nail); $all.Exclude($band); $g.FillRegion($white, $all)
  $g.Dispose()
  # Halve step by step: a plain average, so no detail is skipped.
  while ($b.Width -ge 2 * $size) { $n = [math]::Max($size, [int]($b.Width / 2)); $h = Shrink $b $n; $b.Dispose(); $b = $h }
  if ($b.Width -ne $size) { $h = Shrink $b $size; $b.Dispose(); $b = $h }
  $b
}
function Shrink($from, [int]$n) {
  $to = [Drawing.Bitmap]::new($n, $n); $g = [Drawing.Graphics]::FromImage($to); $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
  $wrap = [Drawing.Imaging.ImageAttributes]::new(); $wrap.SetWrapMode('TileFlipXY')
  $g.DrawImage($from, [Drawing.Rectangle]::new(0, 0, $n, $n), 0, 0, $from.Width, $from.Height, 'Pixel', $wrap); $g.Dispose(); $to
}
$sizes = 16, 20, 24, 32, 40, 48, 64, 256
$images = foreach ($size in $sizes) { $b = Draw $size; $m = [IO.MemoryStream]::new(); $b.Save($m, [Drawing.Imaging.ImageFormat]::Png); $b.Dispose(); , $m.ToArray() }
# An icon file: a list of sizes, then a PNG for each.
$out = [IO.MemoryStream]::new(); $w = [IO.BinaryWriter]::new($out)
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$sizes.Count); $at = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) {
  $w.Write([byte]($sizes[$i] % 256)); $w.Write([byte]($sizes[$i] % 256)); $w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]32)
  $w.Write([uint32]$images[$i].Length); $w.Write([uint32]$at); $at += $images[$i].Length
}
foreach ($m in $images) { $w.Write([byte[]]$m) }
[IO.File]::WriteAllBytes("$root\app\nailmark.ico", $out.ToArray())
'app\nailmark.ico: {0:n1} KB' -f ($out.Length / 1KB)
if ($Preview) {
  # Every size on light and dark, with the small ones also enlarged.
  $b = [Drawing.Bitmap]::new(1000, 560); $g = [Drawing.Graphics]::FromImage($b); $g.InterpolationMode = 'NearestNeighbor'; $g.PixelOffsetMode = 'Half'
  $g.Clear([Drawing.Color]::FromArgb(243, 243, 243)); $g.FillRectangle([Drawing.Brushes]::Black, 0, 280, 1000, 280)
  foreach ($y in 10, 290) { $x = 10
    for ($i = $sizes.Count - 1; $i -ge 0; $i--) { $p = [Drawing.Image]::FromStream([IO.MemoryStream]::new($images[$i])); $g.DrawImage($p, $x, $y, $sizes[$i], $sizes[$i]); $x += $sizes[$i] + 12; $p.Dispose() }
    $x = 290; foreach ($i in 0, 2, 3) { $p = [Drawing.Image]::FromStream([IO.MemoryStream]::new($images[$i])); $g.DrawImage($p, $x, $y + 85, 180, 180); $x += 200; $p.Dispose() } }
  $g.Dispose(); $b.Save($Preview); $b.Dispose()
}
