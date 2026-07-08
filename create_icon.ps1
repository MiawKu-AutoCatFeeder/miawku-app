Add-Type -AssemblyName System.Drawing

$iconDir = "C:\Document\UNUD\kuliah\SMT 6\skripsi\app mamank mathew\miawku-app\assets\icon"
if (-not (Test-Path $iconDir)) {
    New-Item -ItemType Directory -Force -Path $iconDir | Out-Null
}

$size = 1024
$bitmap = New-Object System.Drawing.Bitmap($size, $size)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.SmoothingMode = 'AntiAlias'

# Draw green background circle
$greenBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(76, 175, 80))
$graphics.FillEllipse($greenBrush, 0, 0, $size, $size)

# Draw white cat face
$whiteBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
$faceSize = [int]($size * 0.7)
$facePos = [int](($size - $faceSize) / 2)
$graphics.FillEllipse($whiteBrush, $facePos, $facePos, $faceSize, $faceSize)

# Draw cat ears (triangles)
$earPoints1 = @(
    (New-Object System.Drawing.Point([int]($size * 0.3), [int]($size * 0.25))),
    (New-Object System.Drawing.Point([int]($size * 0.25), [int]($size * 0.35))),
    (New-Object System.Drawing.Point([int]($size * 0.35), [int]($size * 0.35)))
)
$graphics.FillPolygon($whiteBrush, $earPoints1)

$earPoints2 = @(
    (New-Object System.Drawing.Point([int]($size * 0.7), [int]($size * 0.25))),
    (New-Object System.Drawing.Point([int]($size * 0.65), [int]($size * 0.35))),
    (New-Object System.Drawing.Point([int]($size * 0.75), [int]($size * 0.35)))
)
$graphics.FillPolygon($whiteBrush, $earPoints2)

# Draw eyes
$eyeSize = [int]($size * 0.08)
$graphics.FillEllipse($greenBrush, [int]($size * 0.38), [int]($size * 0.4), $eyeSize, $eyeSize)
$graphics.FillEllipse($greenBrush, [int]($size * 0.54), [int]($size * 0.4), $eyeSize, $eyeSize)

# Draw nose
$pinkBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::HotPink)
$noseSize = [int]($size * 0.04)
$graphics.FillEllipse($pinkBrush, [int]($size * 0.48), [int]($size * 0.52), $noseSize, $noseSize)

# Draw whiskers
$greenPen = New-Object System.Drawing.Pen($greenBrush, [int]($size * 0.01))
$graphics.DrawLine($greenPen, [int]($size * 0.2), [int]($size * 0.5), [int]($size * 0.35), [int]($size * 0.48))
$graphics.DrawLine($greenPen, [int]($size * 0.2), [int]($size * 0.55), [int]($size * 0.35), [int]($size * 0.54))
$graphics.DrawLine($greenPen, [int]($size * 0.65), [int]($size * 0.48), [int]($size * 0.8), [int]($size * 0.5))
$graphics.DrawLine($greenPen, [int]($size * 0.65), [int]($size * 0.54), [int]($size * 0.8), [int]($size * 0.55))

# Save the icon
$iconPath = Join-Path $iconDir "app_icon.png"
$bitmap.Save($iconPath, [System.Drawing.Imaging.ImageFormat]::Png)

# Cleanup
$graphics.Dispose()
$bitmap.Dispose()
$greenBrush.Dispose()
$whiteBrush.Dispose()
$pinkBrush.Dispose()
$greenPen.Dispose()

Write-Host "✓ Icon generated successfully at: $iconPath" -ForegroundColor Green

# Verify file was created
if (Test-Path $iconPath) {
    $fileInfo = Get-Item $iconPath
    Write-Host "  File size: $($fileInfo.Length) bytes" -ForegroundColor Cyan
} else {
    Write-Host "✗ Failed to create icon" -ForegroundColor Red
}

