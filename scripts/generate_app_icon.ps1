Add-Type -AssemblyName System.Drawing

$outDir = "d:\quraan\app\assets\icon"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

function Render-TumaIcon {
    param(
        [string]$OutPath,
        [bool]$TransparentBg = $false,
        [double]$IconScale = 0.72
    )

    $size = 1024
    $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality

    if ($TransparentBg) {
        $g.Clear([System.Drawing.Color]::Transparent)
    } else {
        $g.Clear([System.Drawing.Color]::FromArgb(255, 31, 86, 66)) # #1F5642 Emerald
    }

    # Coordinate transform: map 64x64 viewBox centered into 1024x1024 with IconScale
    $s = ($size * $IconScale) / 64.0
    $offset = ($size - (64.0 * $s)) / 2.0

    $gold = [System.Drawing.Color]::FromArgb(255, 196, 164, 107) # #C4A46B
    $white = [System.Drawing.Color]::White

    # 1. Golden Halo Arc: center (32, 32), radius 16, from 180 deg to 360 deg (top semicircle)
    $arcPen = New-Object System.Drawing.Pen($gold, [float](5.5 * $s))
    $arcPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $arcPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $arcRect = New-Object System.Drawing.RectangleF(
        [float]($offset + 16.0 * $s),
        [float]($offset + 16.0 * $s),
        [float](32.0 * $s),
        [float](32.0 * $s)
    )
    $g.DrawArc($arcPen, $arcRect, 180.0, 180.0)

    # 2. Central Golden Dot: center (32, 29), radius 4.5
    $goldBrush = New-Object System.Drawing.SolidBrush($gold)
    $g.FillEllipse(
        $goldBrush,
        [float]($offset + (32.0 - 4.5) * $s),
        [float]($offset + (29.0 - 4.5) * $s),
        [float](9.0 * $s),
        [float](9.0 * $s)
    )

    # 3. White Open Book Base (smooth bezier curves matching our exact SVG)
    $bookBrush = New-Object System.Drawing.SolidBrush($white)
    $gPath = New-Object System.Drawing.Drawing2D.GraphicsPath

    function P([double]$x, [double]$y) {
        return New-Object System.Drawing.PointF([float]($offset + $x * $s), [float]($offset + $y * $s))
    }

    # Approximate quadratic curves with cubic Beziers for crisp GDI+ rendering
    $gPath.AddBezier((P 11 35), (P 11 33), (P 12 32), (P 14 32))
    $gPath.AddLine((P 14 32), (P 25 32))
    $gPath.AddBezier((P 25 32), (P 28.5 32), (P 31 34.2), (P 32 37.2))
    $gPath.AddBezier((P 32 37.2), (P 33 34.2), (P 35.5 32), (P 39 32))
    $gPath.AddLine((P 39 32), (P 50 32))
    $gPath.AddBezier((P 50 32), (P 52 32), (P 53 33), (P 53 35))
    $gPath.AddLine((P 53 35), (P 53 46))
    $gPath.AddBezier((P 53 46), (P 53 48), (P 52 49), (P 50 49))
    $gPath.AddLine((P 50 49), (P 38 49))
    $gPath.AddBezier((P 38 49), (P 35 49), (P 33 50.6), (P 32 52.8))
    $gPath.AddBezier((P 32 52.8), (P 31 50.6), (P 29 49), (P 26 49))
    $gPath.AddLine((P 26 49), (P 14 49))
    $gPath.AddBezier((P 14 49), (P 12 49), (P 11 48), (P 11 46))
    $gPath.CloseFigure()

    $g.FillPath($bookBrush, $gPath)

    $bmp.Save($OutPath, [System.Drawing.Imaging.ImageFormat]::Png)

    $gPath.Dispose()
    $bookBrush.Dispose()
    $goldBrush.Dispose()
    $arcPen.Dispose()
    $g.Dispose()
    $bmp.Dispose()
}

Render-TumaIcon -OutPath "$outDir\app_icon.png" -TransparentBg $false -IconScale 0.78
Render-TumaIcon -OutPath "$outDir\app_icon_foreground.png" -TransparentBg $true -IconScale 0.62
Write-Output "Generated 1024x1024 app_icon.png and app_icon_foreground.png successfully!"
