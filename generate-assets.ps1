Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$assetDir = Join-Path $root "assets"
New-Item -ItemType Directory -Force -Path $assetDir | Out-Null

function ColorFromHex {
  param([string]$Hex)
  return [System.Drawing.ColorTranslator]::FromHtml($Hex)
}

function New-Path {
  param([float]$X, [float]$Y, [float]$W, [float]$H, [float]$Radius)

  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = $Radius * 2
  $path.AddArc($X, $Y, $d, $d, 180, 90)
  $path.AddArc($X + $W - $d, $Y, $d, $d, 270, 90)
  $path.AddArc($X + $W - $d, $Y + $H - $d, $d, $d, 0, 90)
  $path.AddArc($X, $Y + $H - $d, $d, $d, 90, 90)
  $path.CloseFigure()
  return $path
}

function Fill-RoundRect {
  param(
    [System.Drawing.Graphics]$Graphics,
    [float]$X,
    [float]$Y,
    [float]$W,
    [float]$H,
    [float]$Radius,
    [System.Drawing.Brush]$Brush
  )

  $path = New-Path $X $Y $W $H $Radius
  $Graphics.FillPath($Brush, $path)
  $path.Dispose()
}

function Stroke-RoundRect {
  param(
    [System.Drawing.Graphics]$Graphics,
    [float]$X,
    [float]$Y,
    [float]$W,
    [float]$H,
    [float]$Radius,
    [System.Drawing.Pen]$Pen
  )

  $path = New-Path $X $Y $W $H $Radius
  $Graphics.DrawPath($Pen, $path)
  $path.Dispose()
}

function Save-Bitmap {
  param(
    [System.Drawing.Bitmap]$Bitmap,
    [string]$Name
  )

  $path = Join-Path $assetDir $Name
  $Bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
}

function New-Canvas {
  param(
    [int]$Width,
    [int]$Height,
    [string]$ColorA,
    [string]$ColorB
  )

  $bitmap = New-Object System.Drawing.Bitmap($Width, $Height)
  $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
  $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
  $rect = New-Object System.Drawing.Rectangle(0, 0, $Width, $Height)
  $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, (ColorFromHex $ColorA), (ColorFromHex $ColorB), [System.Drawing.Drawing2D.LinearGradientMode]::ForwardDiagonal)
  $graphics.FillRectangle($brush, $rect)
  $brush.Dispose()

  return [PSCustomObject]@{
    Bitmap = $bitmap
    Graphics = $graphics
  }
}

function Add-Backdrop {
  param(
    [System.Drawing.Graphics]$Graphics,
    [int]$Width,
    [int]$Height,
    [string]$Accent
  )

  $white = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(115, 255, 255, 255))
  $accentBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(70, (ColorFromHex $Accent)))
  $shadow = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(36, 24, 32, 43))

  $Graphics.FillEllipse($white, 80, 62, $Width - 160, $Height - 160)
  $Graphics.FillEllipse($accentBrush, $Width - 280, 36, 190, 190)
  $Graphics.FillEllipse($accentBrush, 80, $Height - 240, 170, 170)
  $Graphics.FillEllipse($shadow, 236, $Height - 130, $Width - 472, 38)

  $white.Dispose()
  $accentBrush.Dispose()
  $shadow.Dispose()
}

function Draw-Lamp {
  param([System.Drawing.Graphics]$G, [int]$X, [int]$Y, [double]$Scale)

  $ink = New-Object System.Drawing.Pen((ColorFromHex "#1f3b45"), ([float](10 * $Scale)))
  $gold = New-Object System.Drawing.SolidBrush((ColorFromHex "#f3b73f"))
  $cream = New-Object System.Drawing.SolidBrush((ColorFromHex "#fff8e8"))
  $cord = New-Object System.Drawing.Pen((ColorFromHex "#e85d4f"), ([float](5 * $Scale)))

  $G.DrawLine($ink, $X + 200 * $Scale, $Y + 140 * $Scale, $X + 95 * $Scale, $Y + 380 * $Scale)
  $G.DrawLine($ink, $X + 95 * $Scale, $Y + 380 * $Scale, $X + 255 * $Scale, $Y + 380 * $Scale)
  $G.DrawLine($cord, $X + 216 * $Scale, $Y + 210 * $Scale, $X + 250 * $Scale, $Y + 380 * $Scale)

  $shade = @(
    [System.Drawing.PointF]::new([float]($X + 150 * $Scale), [float]($Y + 85 * $Scale)),
    [System.Drawing.PointF]::new([float]($X + 305 * $Scale), [float]($Y + 118 * $Scale)),
    [System.Drawing.PointF]::new([float]($X + 265 * $Scale), [float]($Y + 220 * $Scale)),
    [System.Drawing.PointF]::new([float]($X + 118 * $Scale), [float]($Y + 186 * $Scale))
  )
  $G.FillPolygon($gold, $shade)
  $G.FillEllipse($cream, [float]($X + 130 * $Scale), [float]($Y + 160 * $Scale), [float](140 * $Scale), [float](52 * $Scale))

  $ink.Dispose()
  $gold.Dispose()
  $cream.Dispose()
  $cord.Dispose()
}

function Draw-Speaker {
  param([System.Drawing.Graphics]$G, [int]$X, [int]$Y, [double]$Scale)

  $body = New-Object System.Drawing.SolidBrush((ColorFromHex "#18202b"))
  $teal = New-Object System.Drawing.SolidBrush((ColorFromHex "#16847f"))
  $coral = New-Object System.Drawing.SolidBrush((ColorFromHex "#e85d4f"))
  $ring = New-Object System.Drawing.Pen((ColorFromHex "#f4f7f7"), ([float](8 * $Scale)))

  Fill-RoundRect $G ($X + 82 * $Scale) ($Y + 92 * $Scale) (260 * $Scale) (260 * $Scale) (34 * $Scale) $body
  $G.FillEllipse($teal, [float]($X + 132 * $Scale), [float]($Y + 138 * $Scale), [float](156 * $Scale), [float](156 * $Scale))
  $G.DrawEllipse($ring, [float]($X + 148 * $Scale), [float]($Y + 154 * $Scale), [float](124 * $Scale), [float](124 * $Scale))
  $G.FillEllipse($coral, [float]($X + 194 * $Scale), [float]($Y + 200 * $Scale), [float](34 * $Scale), [float](34 * $Scale))

  $body.Dispose()
  $teal.Dispose()
  $coral.Dispose()
  $ring.Dispose()
}

function Draw-Bowls {
  param([System.Drawing.Graphics]$G, [int]$X, [int]$Y, [double]$Scale)

  $green = New-Object System.Drawing.SolidBrush((ColorFromHex "#6c9b3b"))
  $mist = New-Object System.Drawing.SolidBrush((ColorFromHex "#d9e8e6"))
  $coral = New-Object System.Drawing.SolidBrush((ColorFromHex "#c85c46"))
  $line = New-Object System.Drawing.Pen((ColorFromHex "#ffffff"), ([float](8 * $Scale)))

  $G.FillEllipse($green, [float]($X + 110 * $Scale), [float]($Y + 140 * $Scale), [float](240 * $Scale), [float](90 * $Scale))
  $G.FillPie($green, [float]($X + 108 * $Scale), [float]($Y + 144 * $Scale), [float](244 * $Scale), [float](190 * $Scale), 0, 180)
  $G.DrawEllipse($line, [float]($X + 126 * $Scale), [float]($Y + 154 * $Scale), [float](208 * $Scale), [float](58 * $Scale))

  $G.FillEllipse($mist, [float]($X + 78 * $Scale), [float]($Y + 210 * $Scale), [float](230 * $Scale), [float](84 * $Scale))
  $G.FillPie($mist, [float]($X + 76 * $Scale), [float]($Y + 214 * $Scale), [float](234 * $Scale), [float](172 * $Scale), 0, 180)

  $G.FillEllipse($coral, [float]($X + 165 * $Scale), [float]($Y + 260 * $Scale), [float](220 * $Scale), [float](82 * $Scale))
  $G.FillPie($coral, [float]($X + 163 * $Scale), [float]($Y + 264 * $Scale), [float](224 * $Scale), [float](166 * $Scale), 0, 180)

  $green.Dispose()
  $mist.Dispose()
  $coral.Dispose()
  $line.Dispose()
}

function Draw-Backpack {
  param([System.Drawing.Graphics]$G, [int]$X, [int]$Y, [double]$Scale)

  $body = New-Object System.Drawing.SolidBrush((ColorFromHex "#263238"))
  $pocket = New-Object System.Drawing.SolidBrush((ColorFromHex "#e85d4f"))
  $gold = New-Object System.Drawing.SolidBrush((ColorFromHex "#f3b73f"))
  $line = New-Object System.Drawing.Pen((ColorFromHex "#ffffff"), ([float](5 * $Scale)))

  Fill-RoundRect $G ($X + 105 * $Scale) ($Y + 70 * $Scale) (230 * $Scale) (330 * $Scale) (38 * $Scale) $body
  Fill-RoundRect $G ($X + 138 * $Scale) ($Y + 224 * $Scale) (166 * $Scale) (126 * $Scale) (24 * $Scale) $pocket
  Fill-RoundRect $G ($X + 162 * $Scale) ($Y + 98 * $Scale) (118 * $Scale) (34 * $Scale) (17 * $Scale) $gold
  $G.DrawArc($line, [float]($X + 54 * $Scale), [float]($Y + 100 * $Scale), [float](106 * $Scale), [float](250 * $Scale), 90, 180)
  $G.DrawArc($line, [float]($X + 284 * $Scale), [float]($Y + 100 * $Scale), [float](106 * $Scale), [float](250 * $Scale), 270, 180)
  $G.DrawLine($line, [float]($X + 158 * $Scale), [float]($Y + 280 * $Scale), [float]($X + 282 * $Scale), [float]($Y + 280 * $Scale))

  $body.Dispose()
  $pocket.Dispose()
  $gold.Dispose()
  $line.Dispose()
}

function Draw-Watch {
  param([System.Drawing.Graphics]$G, [int]$X, [int]$Y, [double]$Scale)

  $strap = New-Object System.Drawing.SolidBrush((ColorFromHex "#111827"))
  $case = New-Object System.Drawing.SolidBrush((ColorFromHex "#16847f"))
  $screen = New-Object System.Drawing.SolidBrush((ColorFromHex "#d8fbf5"))
  $accent = New-Object System.Drawing.Pen((ColorFromHex "#e85d4f"), ([float](9 * $Scale)))

  Fill-RoundRect $G ($X + 178 * $Scale) ($Y + 50 * $Scale) (72 * $Scale) (330 * $Scale) (34 * $Scale) $strap
  Fill-RoundRect $G ($X + 110 * $Scale) ($Y + 140 * $Scale) (210 * $Scale) (170 * $Scale) (48 * $Scale) $case
  Fill-RoundRect $G ($X + 136 * $Scale) ($Y + 166 * $Scale) (158 * $Scale) (118 * $Scale) (32 * $Scale) $screen
  $G.DrawArc($accent, [float]($X + 166 * $Scale), [float]($Y + 190 * $Scale), [float](92 * $Scale), [float](56 * $Scale), 16, 240)

  $strap.Dispose()
  $case.Dispose()
  $screen.Dispose()
  $accent.Dispose()
}

function Draw-Bottle {
  param([System.Drawing.Graphics]$G, [int]$X, [int]$Y, [double]$Scale)

  $body = New-Object System.Drawing.SolidBrush((ColorFromHex "#16847f"))
  $cap = New-Object System.Drawing.SolidBrush((ColorFromHex "#18202b"))
  $shine = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(120, 255, 255, 255), ([float](14 * $Scale)))

  Fill-RoundRect $G ($X + 155 * $Scale) ($Y + 82 * $Scale) (150 * $Scale) (300 * $Scale) (72 * $Scale) $body
  Fill-RoundRect $G ($X + 178 * $Scale) ($Y + 52 * $Scale) (104 * $Scale) (58 * $Scale) (18 * $Scale) $cap
  $G.DrawLine($shine, [float]($X + 198 * $Scale), [float]($Y + 138 * $Scale), [float]($X + 198 * $Scale), [float]($Y + 300 * $Scale))

  $body.Dispose()
  $cap.Dispose()
  $shine.Dispose()
}

function Draw-Diffuser {
  param([System.Drawing.Graphics]$G, [int]$X, [int]$Y, [double]$Scale)

  $glass = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(205, (ColorFromHex "#d4e7e1")))
  $oil = New-Object System.Drawing.SolidBrush((ColorFromHex "#b85a50"))
  $reed = New-Object System.Drawing.Pen((ColorFromHex "#8d774f"), ([float](6 * $Scale)))

  $G.DrawLine($reed, [float]($X + 190 * $Scale), [float]($Y + 70 * $Scale), [float]($X + 130 * $Scale), [float]($Y + 290 * $Scale))
  $G.DrawLine($reed, [float]($X + 218 * $Scale), [float]($Y + 62 * $Scale), [float]($X + 220 * $Scale), [float]($Y + 292 * $Scale))
  $G.DrawLine($reed, [float]($X + 250 * $Scale), [float]($Y + 74 * $Scale), [float]($X + 306 * $Scale), [float]($Y + 290 * $Scale))
  Fill-RoundRect $G ($X + 128 * $Scale) ($Y + 238 * $Scale) (194 * $Scale) (144 * $Scale) (42 * $Scale) $glass
  Fill-RoundRect $G ($X + 148 * $Scale) ($Y + 296 * $Scale) (154 * $Scale) (70 * $Scale) (28 * $Scale) $oil

  $glass.Dispose()
  $oil.Dispose()
  $reed.Dispose()
}

function Draw-Trainers {
  param([System.Drawing.Graphics]$G, [int]$X, [int]$Y, [double]$Scale)

  $upper = New-Object System.Drawing.SolidBrush((ColorFromHex "#f3b73f"))
  $sole = New-Object System.Drawing.SolidBrush((ColorFromHex "#18202b"))
  $teal = New-Object System.Drawing.Pen((ColorFromHex "#16847f"), ([float](8 * $Scale)))

  $shoe1 = @(
    [System.Drawing.PointF]::new([float]($X + 78 * $Scale), [float]($Y + 238 * $Scale)),
    [System.Drawing.PointF]::new([float]($X + 228 * $Scale), [float]($Y + 176 * $Scale)),
    [System.Drawing.PointF]::new([float]($X + 335 * $Scale), [float]($Y + 244 * $Scale)),
    [System.Drawing.PointF]::new([float]($X + 380 * $Scale), [float]($Y + 300 * $Scale)),
    [System.Drawing.PointF]::new([float]($X + 76 * $Scale), [float]($Y + 300 * $Scale))
  )
  $G.FillPolygon($upper, $shoe1)
  Fill-RoundRect $G ($X + 58 * $Scale) ($Y + 290 * $Scale) (340 * $Scale) (58 * $Scale) (28 * $Scale) $sole
  $G.DrawLine($teal, [float]($X + 180 * $Scale), [float]($Y + 220 * $Scale), [float]($X + 270 * $Scale), [float]($Y + 248 * $Scale))
  $G.DrawLine($teal, [float]($X + 166 * $Scale), [float]($Y + 248 * $Scale), [float]($X + 250 * $Scale), [float]($Y + 276 * $Scale))

  $upper.Dispose()
  $sole.Dispose()
  $teal.Dispose()
}

function New-ProductAsset {
  param(
    [string]$Name,
    [string]$BackgroundA,
    [string]$BackgroundB,
    [string]$Accent,
    [string]$Kind
  )

  $canvas = New-Canvas 900 700 $BackgroundA $BackgroundB
  $g = $canvas.Graphics
  Add-Backdrop $g 900 700 $Accent

  switch ($Kind) {
    "lamp" { Draw-Lamp $g 230 118 1.05 }
    "speaker" { Draw-Speaker $g 230 128 1.08 }
    "bowls" { Draw-Bowls $g 235 92 1.02 }
    "backpack" { Draw-Backpack $g 228 92 1.04 }
    "watch" { Draw-Watch $g 235 98 1.06 }
    "bottle" { Draw-Bottle $g 225 100 1.08 }
    "diffuser" { Draw-Diffuser $g 230 92 1.05 }
    "trainers" { Draw-Trainers $g 220 114 1.08 }
  }

  Save-Bitmap $canvas.Bitmap $Name
  $g.Dispose()
  $canvas.Bitmap.Dispose()
}

function New-HeroAsset {
  $canvas = New-Canvas 1600 900 "#b9efea" "#f9f4e8"
  $g = $canvas.Graphics
  $teal = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(92, (ColorFromHex "#16847f")))
  $coral = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(86, (ColorFromHex "#e85d4f")))
  $amber = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(116, (ColorFromHex "#f3b73f")))
  $shelf = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(210, (ColorFromHex "#18202b")))
  $shadow = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(40, 24, 32, 43))

  $g.FillEllipse($teal, 760, 50, 560, 560)
  $g.FillEllipse($coral, 1110, 300, 330, 330)
  $g.FillEllipse($amber, 590, 470, 250, 250)
  Fill-RoundRect $g 780 690 650 34 17 $shelf
  $g.FillEllipse($shadow, 840, 720, 520, 44)

  Draw-Lamp $g 800 240 0.92
  Draw-Speaker $g 1090 360 0.72
  Draw-Bottle $g 1225 340 0.7
  Draw-Backpack $g 980 330 0.7

  Save-Bitmap $canvas.Bitmap "hero.png"

  $teal.Dispose()
  $coral.Dispose()
  $amber.Dispose()
  $shelf.Dispose()
  $shadow.Dispose()
  $g.Dispose()
  $canvas.Bitmap.Dispose()
}

New-HeroAsset
New-ProductAsset "arc-lamp.png" "#e6f5f2" "#fff2d6" "#f3b73f" "lamp"
New-ProductAsset "wave-speaker.png" "#d6ecea" "#f5f7fb" "#16847f" "speaker"
New-ProductAsset "stoneware-set.png" "#f5f8ef" "#e2efec" "#6c9b3b" "bowls"
New-ProductAsset "atlas-backpack.png" "#eaf1f2" "#f8e0d9" "#e85d4f" "backpack"
New-ProductAsset "tempo-watch.png" "#e4f4f0" "#f7f8fb" "#16847f" "watch"
New-ProductAsset "aero-bottle.png" "#edf7f4" "#fff0df" "#16847f" "bottle"
New-ProductAsset "calm-diffuser.png" "#edf6ef" "#f9e6df" "#b85a50" "diffuser"
New-ProductAsset "pulse-trainers.png" "#fff3cb" "#e2f2ef" "#f3b73f" "trainers"

Write-Host "Generated storefront assets in $assetDir"
