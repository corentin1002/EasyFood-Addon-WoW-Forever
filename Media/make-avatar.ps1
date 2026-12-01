param([string]$Out)
# Avatar CurseForge d'EasyFood : un morceau de fromage dessiné à la main (formes vectorielles), 400 x 400 px.
Add-Type -AssemblyName System.Drawing
$S = 400
$bmp = New-Object System.Drawing.Bitmap $S, $S
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.InterpolationMode = 'HighQualityBicubic'

function C($hex, $a = 255) { $c = [System.Drawing.ColorTranslator]::FromHtml($hex); [System.Drawing.Color]::FromArgb($a, $c) }
function P([float[]]$xy) {
  $pts = for ($i = 0; $i -lt $xy.Length; $i += 2) { New-Object System.Drawing.PointF $xy[$i], $xy[$i + 1] }
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $p.AddPolygon([System.Drawing.PointF[]]$pts)
  $p
}

# --- Fond : dégradé radial bleu nuit, coins arrondis ---
$g.Clear([System.Drawing.Color]::Transparent)
$bg = New-Object System.Drawing.Drawing2D.GraphicsPath
$r = 64
$bg.AddArc(0, 0, $r, $r, 180, 90); $bg.AddArc($S - $r, 0, $r, $r, 270, 90)
$bg.AddArc($S - $r, $S - $r, $r, $r, 0, 90); $bg.AddArc(0, $S - $r, $r, $r, 90, 90); $bg.CloseFigure()
$g.FillPath((New-Object System.Drawing.SolidBrush (C '#141B2D')), $bg)
$glowPath = New-Object System.Drawing.Drawing2D.GraphicsPath
$glowPath.AddEllipse(-40, -30, 480, 460)
$glow = New-Object System.Drawing.Drawing2D.PathGradientBrush $glowPath
$glow.CenterPoint = New-Object System.Drawing.PointF 200, 170
$glow.CenterColor = C '#3A5A8C'
$glow.SurroundColors = @((C '#141B2D'))
$g.SetClip($bg)
$g.FillPath($glow, $glowPath)

# petites étincelles
$spark = New-Object System.Drawing.SolidBrush (C '#FFE9A8' 150)
foreach ($s in @(@(70, 80, 6), @(330, 70, 4), @(355, 120, 3), @(48, 150, 3), @(300, 340, 4), @(80, 330, 3))) {
  $g.FillEllipse($spark, $s[0] - $s[2] / 2, $s[1] - $s[2] / 2, $s[2], $s[2])
}

# --- Ombre au sol ---
$sh = New-Object System.Drawing.Drawing2D.GraphicsPath
$sh.AddEllipse(55, 295, 300, 50)
$shb = New-Object System.Drawing.Drawing2D.PathGradientBrush $sh
$shb.CenterColor = C '#000000' 140
$shb.SurroundColors = @((C '#000000' 0))
$g.FillPath($shb, $sh)

# --- Le morceau de fromage (prisme triangulaire vu de trois quarts) ---
# Dessus : pointe à gauche, talon (croûte) à droite
# (attention PowerShell : dans une liste, la virgule passe avant le +, d'où les points calculés à l'avance)
$ax = 58;  $ay = 205        # pointe
$bx = 292; $by = 112        # talon, arrière
$cx = 348; $cy = 196        # talon, avant
$h = 96                     # épaisseur
$ay2 = $ay + $h; $by2 = $by + $h; $cy2 = $cy + $h
$top   = P @($ax, $ay, $bx, $by, $cx, $cy)
$front = P @($ax, $ay, $cx, $cy, $cx, $cy2, $ax, $ay2)
$side  = P @($cx, $cy, $bx, $by, $bx, $by2, $cx, $cy2)

# Faces avec dégradés
$fb = New-Object System.Drawing.Drawing2D.LinearGradientBrush ((New-Object System.Drawing.PointF 58, 200), (New-Object System.Drawing.PointF 348, 300), (C '#FFC93C'), (C '#F0A021'))
$g.FillPath($fb, $front)
$sb = New-Object System.Drawing.Drawing2D.LinearGradientBrush ((New-Object System.Drawing.PointF 292, 112), (New-Object System.Drawing.PointF 348, 290), (C '#E8922A'), (C '#C9741B'))
$g.FillPath($sb, $side)
$tb = New-Object System.Drawing.Drawing2D.LinearGradientBrush ((New-Object System.Drawing.PointF 60, 200), (New-Object System.Drawing.PointF 330, 120), (C '#FFF1A6'), (C '#FFD34D'))
$g.FillPath($tb, $top)

# Trous : sur le dessus (ellipses aplaties) et sur la face avant
function Hole($path, $x, $y, $w, $hh, $dark, $light) {
  $g.SetClip($path)
  $g.FillEllipse((New-Object System.Drawing.SolidBrush (C $dark)), $x, $y, $w, $hh)
  # reflet clair sur le bord bas du trou (effet creux)
  $g.FillEllipse((New-Object System.Drawing.SolidBrush (C $light)), $x + $w * 0.18, $y + $hh * 0.45, $w * 0.7, $hh * 0.5)
  $g.FillEllipse((New-Object System.Drawing.SolidBrush (C $dark)), $x + $w * 0.1, $y + $hh * 0.05, $w * 0.8, $hh * 0.62)
  $g.ResetClip()
}
Hole $top 180 150 46 18 '#E3A92E' '#FFE27A'
Hole $top 255 170 30 12 '#E3A92E' '#FFE27A'
Hole $top 120 186 24 9  '#E3A92E' '#FFE27A'
Hole $front 95 232 40 34 '#C9801C' '#F7BF45'
Hole $front 175 250 56 46 '#C9801C' '#F7BF45'
Hole $front 268 218 30 26 '#C9801C' '#F7BF45'
Hole $front 290 268 36 30 '#C9801C' '#F7BF45'
Hole $front 60 270 22 20 '#C9801C' '#F7BF45'   # trou coupé par le bord
Hole $side 305 175 22 30 '#A85F14' '#D88A2A'

# Contours
$g.SetClip($bg)
$pen = New-Object System.Drawing.Pen (C '#4A2A08'), 6
$pen.LineJoin = 'Round'
$g.DrawPath($pen, $front); $g.DrawPath($pen, $side); $g.DrawPath($pen, $top)

# Reflet sur l'arête du dessus
$hl = New-Object System.Drawing.Pen (C '#FFFFFF' 170), 4
$hl.StartCap = 'Round'; $hl.EndCap = 'Round'
$g.DrawLine($hl, 78, 200, 190, 157)

# Cadre doré discret
$g.ResetClip()
$frame = New-Object System.Drawing.Pen (C '#E8B64A' 200), 5
$g.DrawPath($frame, $bg)

$bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
"ok : $Out"
