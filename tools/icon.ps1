# Draws app\nailmark.ico: the five nails of a hand and the marks they leave, in white on black.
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
  # Smaller sizes get wider nails and marks, a clearer gap between them, and fill more of the square.
  $fill, $wide, $high, $mark, $gap, $long = if ($size -le 24) { 84, 9, 19, 11.6, 7, 0.86 } elseif ($size -le 48) { 76, 8.1, 18.5, 10.4, 5.4, 0.95 } else { 66, 7.3, 18, 9, 4, 1 }
  # Where the fingertips of a right hand are, thumb first, and how far each has scratched.
  $xs = 11, 32, 50, 68, 85.5; $ys = 38, 8, 0, 6, 20; $lens = 44, 58, 64, 58, 47
  $left = 11 - $wide; $right = 85.5 + $wide; $top = -$gap - 64 * $long; $foot = 38 + $high
  $grow = $fill / [math]::Max($right - $left, $foot - $top)
  $g.TranslateTransform(50, 50); $g.ScaleTransform($grow, $grow); $g.TranslateTransform(-($left + $right) / 2, -($top + $foot) / 2)
  $white = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(245, 245, 245))
  for ($f = 0; $f -lt 5 -and $size -gt 16; $f++) {
    # The nail: round at its tip, a little narrower at its root.
    $x = $xs[$f]; $y = $ys[$f]; $w = $wide; $n = $w * 0.86; $t = $y + $w * 0.95; $e = $y + $high; $c = $e - $w * 0.6
    $p = [Drawing.Drawing2D.GraphicsPath]::new()
    $p.AddBezier($x - $w, $t, $x - $w, $y + $w * 0.19, $x - $w * 0.55, $y, $x, $y); $p.AddBezier($x, $y, $x + $w * 0.55, $y, $x + $w, $y + $w * 0.19, $x + $w, $t)
    $p.AddBezier($x + $n, $c, $x + $n * 0.93, $e - $w * 0.06, $x + $n * 0.5, $e, $x, $e); $p.AddBezier($x, $e, $x - $n * 0.5, $e, $x - $n * 0.93, $e - $w * 0.06, $x - $n, $c)
    $p.CloseFigure(); $g.FillPath($white, $p)
    # Its mark: widest near the nail, thinning away to a point.
    $sides = foreach ($side in 1, -1) { foreach ($i in 0..60) { $u = $(if ($side -gt 0) { $i } else { 60 - $i }) / 60; $r = $mark / 2 * [math]::Pow([math]::Max(0.0, [math]::Sin([math]::PI * [math]::Pow($u, 0.404))), 0.75); [Drawing.PointF]::new($x + $side * $r, $y - $gap - $u * $lens[$f] * $long) } }
    $g.FillPolygon($white, [Drawing.PointF[]]$sides)
  }
  $g.Dispose()
  # Halve step by step: a plain average, so no detail is skipped.
  while ($b.Width -ge 2 * $size) { $n = [math]::Max($size, [int]($b.Width / 2)); $h = Shrink $b $n; $b.Dispose(); $b = $h }
  if ($b.Width -ne $size) { $h = Shrink $b $size; $b.Dispose(); $b = $h }
  # So few pixels are placed by hand: each finger is two wide, one apart. The top of its mark, and of its nail.
  if ($size -eq 16) {
    $x = 1; foreach ($finger in (7, 12), (3, 10), (1, 9), (2, 10), (5, 11)) { $top, $nail = $finger
      foreach ($y in $top..($nail + 1)) { if ($y -ne $nail - 1) { $v = if ($y -eq $top) { 105 } elseif ($y -eq $top + 1) { 175 } else { 245 }; $b.SetPixel($x, $y, [Drawing.Color]::FromArgb($v, $v, $v)); $b.SetPixel($x + 1, $y, [Drawing.Color]::FromArgb($v, $v, $v)) } }
      $x += 3
    }
  }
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
