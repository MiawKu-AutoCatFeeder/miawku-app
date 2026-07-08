# Generate a simple cat icon for MiawKu app
Add-Type -AssemblyName System.Drawing

# Create main icon (1024x1024)
$size = 1024
$bitmap = New-Object System.Drawing.Bitmap $size, $size
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias

# Background - Green circle
$greenBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(76, 175, 80))
$graphics.FillEllipse($greenBrush, 0, 0, $size, $size)

# Cat emoji/text
$font = New-Object System.Drawing.Font("Segoe UI Emoji", 600, [System.Drawing.FontStyle]::Regular)
$whiteBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::White)
$catEmoji = "🐱"
$stringFormat = New-Object System.Drawing.StringFormat
$stringFormat.Alignment = [System.Drawing.StringAlignment]::Center
$stringFormat.LineAlignment = [System.Drawing.StringAlignment]::Center
$rect = New-Object System.Drawing.RectangleF 0, 0, $size, $size
$graphics.DrawString($catEmoji, $font, $whiteBrush, $rect, $stringFormat)

# Save main icon
$iconPath = "C:\Document\UNUD\kuliah\SMT 6\skripsi\app mamank mathew\miawku-app\assets\icon\app_icon.png"
$bitmap.Save($iconPath, [System.Drawing.Imaging.ImageFormat]::Png)

# Create foreground for adaptive icon (1024x1024)
$foregroundBitmap = New-Object System.Drawing.Bitmap $size, $size
$foregroundGraphics = [System.Drawing.Graphics]::FromImage($foregroundBitmap)
$foregroundGraphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$foregroundGraphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias

# Transparent background
$foregroundGraphics.Clear([System.Drawing.Color]::Transparent)

# White cat emoji
$foregroundGraphics.DrawString($catEmoji, $font, $whiteBrush, $rect, $stringFormat)

# Save foreground icon
$foregroundPath = "C:\Document\UNUD\kuliah\SMT 6\skripsi\app mamank mathew\miawku-app\assets\icon\app_icon_foreground.png"
$foregroundBitmap.Save($foregroundPath, [System.Drawing.Imaging.ImageFormat]::Png)

# Cleanup
$graphics.Dispose()
$bitmap.Dispose()
$foregroundGraphics.Dispose()
$foregroundBitmap.Dispose()
$greenBrush.Dispose()
$whiteBrush.Dispose()
$font.Dispose()

Write-Host "Icons generated successfully!" -ForegroundColor Green
Write-Host "Main icon: $iconPath"
Write-Host "Foreground icon: $foregroundPath"

