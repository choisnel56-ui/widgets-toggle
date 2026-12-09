# Génère les icônes (.ico multi-tailles) des widgets Bitcoin, Réseau et Nettoyage.
param([string]$PreviewDir)
Add-Type -AssemblyName System.Drawing

function New-RoundRect([single]$x, [single]$y, [single]$w, [single]$h, [single]$r) {
  $p = New-Object Drawing.Drawing2D.GraphicsPath
  $p.AddArc($x, $y, 2*$r, 2*$r, 180, 90); $p.AddArc($x+$w-2*$r, $y, 2*$r, 2*$r, 270, 90)
  $p.AddArc($x+$w-2*$r, $y+$h-2*$r, 2*$r, 2*$r, 0, 90); $p.AddArc($x, $y+$h-2*$r, 2*$r, 2*$r, 90, 90)
  $p.CloseFigure(); $p
}

function Draw-Glyph($g, [int]$s, [string]$text, [string]$font, [single]$ratio, [string]$color, [single]$dy = 0) {
  $f = New-Object Drawing.Font($font, [single]($s * $ratio), [Drawing.FontStyle]::Bold, [Drawing.GraphicsUnit]::Pixel)
  $sf = New-Object Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
  $g.TextRenderingHint = 'AntiAliasGridFit'
  $g.DrawString($text, $f, (New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml($color))), (New-Object Drawing.RectangleF(0, [single]($s*$dy), $s, $s)), $sf)
}

$painters = @{
  'bitcoin' = {
    param($g, $s)
    $m = [math]::Max(0.5, $s * 0.03)
    $g.FillEllipse((New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml('#F7931A'))), $m, $m, $s - 2*$m, $s - 2*$m)
    Draw-Glyph $g $s ([string][char]0x20BF) 'Segoe UI' 0.62 '#FFFFFF' 0.02
  }
  'reseau' = {
    param($g, $s)
    $m = [math]::Max(0.5, $s * 0.03)
    $g.FillPath((New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml('#0E1116'))), (New-RoundRect $m $m ($s-2*$m) ($s-2*$m) ($s*0.22)))
    # flèche bas (bleue) à gauche, flèche haut (orange) à droite
    $aw = $s * 0.30; $top = $s * 0.20; $bot = $s * 0.80; $hw = $aw * 0.5
    $down = [Drawing.PointF[]]@(
      [Drawing.PointF]::new($s*0.33 - $aw*0.18, $top), [Drawing.PointF]::new($s*0.33 + $aw*0.18, $top),
      [Drawing.PointF]::new($s*0.33 + $aw*0.18, $bot - $hw), [Drawing.PointF]::new($s*0.33 + $hw, $bot - $hw),
      [Drawing.PointF]::new($s*0.33, $bot), [Drawing.PointF]::new($s*0.33 - $hw, $bot - $hw),
      [Drawing.PointF]::new($s*0.33 - $aw*0.18, $bot - $hw))
    $up = [Drawing.PointF[]]@(
      [Drawing.PointF]::new($s*0.67 - $aw*0.18, $bot), [Drawing.PointF]::new($s*0.67 + $aw*0.18, $bot),
      [Drawing.PointF]::new($s*0.67 + $aw*0.18, $top + $hw), [Drawing.PointF]::new($s*0.67 + $hw, $top + $hw),
      [Drawing.PointF]::new($s*0.67, $top), [Drawing.PointF]::new($s*0.67 - $hw, $top + $hw),
      [Drawing.PointF]::new($s*0.67 - $aw*0.18, $top + $hw))
    $g.FillPolygon((New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml('#4AA8FF'))), $down)
    $g.FillPolygon((New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml('#FF8A3D'))), $up)
  }
  'nettoyage' = {
    param($g, $s)
    $m = [math]::Max(0.5, $s * 0.03)
    $g.FillPath((New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml('#E3242B'))), (New-RoundRect $m $m ($s-2*$m) ($s-2*$m) ($s*0.22)))
    # corbeille blanche
    $w = [Drawing.Brushes]::White
    $g.FillPath($w, (New-RoundRect ($s*0.40) ($s*0.17) ($s*0.20) ($s*0.10) ($s*0.03)))   # poignée
    $g.FillPath($w, (New-RoundRect ($s*0.22) ($s*0.25) ($s*0.56) ($s*0.09) ($s*0.03)))   # couvercle
    $g.FillPolygon($w, [Drawing.PointF[]]@([Drawing.PointF]::new($s*0.28, $s*0.37), [Drawing.PointF]::new($s*0.72, $s*0.37), [Drawing.PointF]::new($s*0.67, $s*0.83), [Drawing.PointF]::new($s*0.33, $s*0.83)))
    if ($s -ge 32) {
      $red = New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml('#E3242B'))
      foreach ($cx in 0.41, 0.50, 0.59) { $g.FillRectangle($red, [single]($s*$cx - $s*0.022), [single]($s*0.45), [single]($s*0.044), [single]($s*0.30)) }
    }
  }
}

$root = Join-Path $env:USERPROFILE 'claude'   # dossier qui contient les widgets
$targets = @{
  'bitcoin'   = Join-Path $root 'bitcoin-widget\icon.ico'
  'reseau'    = Join-Path $root 'reseau-widget\icon.ico'
  'nettoyage' = Join-Path $root 'nettoyage-widget\icon.ico'
}

foreach ($name in $targets.Keys) {
  $pngs = foreach ($s in 256, 48, 32, 16) {
    $bmp = New-Object Drawing.Bitmap $s, $s; $g = [Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'; $g.Clear([Drawing.Color]::Transparent)
    & $painters[$name] $g $s
    $g.Dispose(); $ms = New-Object IO.MemoryStream; $bmp.Save($ms, [Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
    ,@($s, $ms.ToArray())
  }
  $fs = [IO.File]::Create($targets[$name]); $bw = New-Object IO.BinaryWriter $fs
  $bw.Write([uint16]0); $bw.Write([uint16]1); $bw.Write([uint16]$pngs.Count)
  $offset = 6 + 16 * $pngs.Count
  foreach ($e in $pngs) { $sz = $e[0]; $bw.Write([byte]($sz % 256)); $bw.Write([byte]($sz % 256)); $bw.Write([byte]0); $bw.Write([byte]0); $bw.Write([uint16]1); $bw.Write([uint16]32); $bw.Write([uint32]$e[1].Length); $bw.Write([uint32]$offset); $offset += $e[1].Length }
  foreach ($e in $pngs) { $bw.Write([byte[]]$e[1]) }
  $bw.Close()
  if ($PreviewDir) { [IO.File]::WriteAllBytes((Join-Path $PreviewDir "$name.png"), $pngs[0][1]) }
  "$name -> $($targets[$name])"
}
