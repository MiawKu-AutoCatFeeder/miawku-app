# Device Connection Diagnostic Script for Poco M4 Pro
# Run this in PowerShell to diagnose the offline device issue

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Device Connection Diagnostics" -ForegroundColor Cyan
Write-Host "Device: Poco M4 Pro (VCXKSWJBSKMBCIVC)" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Define ADB path
$adbPath = "C:\Users\User\AppData\Local\Android\sdk\platform-tools\adb.exe"

# Check 1: ADB exists
Write-Host "[1/8] Checking if ADB exists..." -ForegroundColor Yellow
if (Test-Path $adbPath) {
    Write-Host "✅ ADB found at: $adbPath" -ForegroundColor Green
} else {
    Write-Host "❌ ADB not found at expected location!" -ForegroundColor Red
    Write-Host "   Please check Android SDK installation." -ForegroundColor Red
    exit
}

# Check 2: Kill existing ADB server
Write-Host "`n[2/8] Killing existing ADB server..." -ForegroundColor Yellow
try {
    & $adbPath kill-server 2>$null
    Start-Sleep -Seconds 1
    Write-Host "✅ ADB server stopped" -ForegroundColor Green
} catch {
    Write-Host "⚠️  No existing ADB server running" -ForegroundColor Yellow
}

# Check 3: Start ADB server
Write-Host "`n[3/8] Starting ADB server..." -ForegroundColor Yellow
try {
    $output = & $adbPath start-server 2>&1
    Start-Sleep -Seconds 2
    Write-Host "✅ ADB server started" -ForegroundColor Green
} catch {
    Write-Host "❌ Failed to start ADB server" -ForegroundColor Red
    Write-Host "   Error: $_" -ForegroundColor Red
}

# Check 4: List devices
Write-Host "`n[4/8] Checking connected devices..." -ForegroundColor Yellow
$devices = & $adbPath devices
Write-Host $devices -ForegroundColor White

if ($devices -match "VCXKSWJBSKMBCIVC") {
    if ($devices -match "device$") {
        Write-Host "✅ Device VCXKSWJBSKMBCIVC is ONLINE!" -ForegroundColor Green
    } elseif ($devices -match "unauthorized") {
        Write-Host "⚠️  Device is UNAUTHORIZED" -ForegroundColor Yellow
        Write-Host "   → Check your phone screen for authorization popup" -ForegroundColor Yellow
        Write-Host "   → Tap 'Allow' and check 'Always allow from this computer'" -ForegroundColor Yellow
    } elseif ($devices -match "offline") {
        Write-Host "❌ Device is OFFLINE" -ForegroundColor Red
        Write-Host "   → Try unplugging and replugging USB cable" -ForegroundColor Red
        Write-Host "   → Disable and re-enable USB debugging" -ForegroundColor Red
        Write-Host "   → Restart phone" -ForegroundColor Red
    }
} else {
    Write-Host "❌ Device VCXKSWJBSKMBCIVC not detected!" -ForegroundColor Red
    Write-Host "   Possible causes:" -ForegroundColor Red
    Write-Host "   1. USB cable not connected" -ForegroundColor Red
    Write-Host "   2. USB debugging not enabled" -ForegroundColor Red
    Write-Host "   3. USB drivers not installed" -ForegroundColor Red
    Write-Host "   4. Wrong USB mode (should be File Transfer/MTP)" -ForegroundColor Red
}

# Check 5: Detailed device list
Write-Host "`n[5/8] Getting detailed device information..." -ForegroundColor Yellow
$detailedDevices = & $adbPath devices -l
Write-Host $detailedDevices -ForegroundColor White

# Check 6: USB connection test
Write-Host "`n[6/8] Testing USB connection..." -ForegroundColor Yellow
if ($devices -match "device$") {
    try {
        $shellTest = & $adbPath shell echo "Connection test" 2>&1
        if ($shellTest -eq "Connection test") {
            Write-Host "✅ USB connection working - can execute commands" -ForegroundColor Green
        } else {
            Write-Host "⚠️  Partial connection - shell access limited" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "❌ Cannot execute shell commands" -ForegroundColor Red
    }
} else {
    Write-Host "⚠️  Skipped - device not connected" -ForegroundColor Yellow
}

# Check 7: Flutter devices
Write-Host "`n[7/8] Checking Flutter device detection..." -ForegroundColor Yellow
try {
    $flutterDevices = flutter devices 2>&1
    Write-Host $flutterDevices -ForegroundColor White

    if ($flutterDevices -match "VCXKSWJBSKMBCIVC" -or $flutterDevices -match "Poco") {
        Write-Host "✅ Flutter can detect the device" -ForegroundColor Green
    } else {
        Write-Host "⚠️  Flutter cannot detect the device yet" -ForegroundColor Yellow
    }
} catch {
    Write-Host "❌ Flutter command failed" -ForegroundColor Red
}

# Check 8: USB drivers
Write-Host "`n[8/8] Checking USB drivers..." -ForegroundColor Yellow
$usbDriverPath = "C:\Users\User\AppData\Local\Android\sdk\extras\google\usb_driver"
if (Test-Path $usbDriverPath) {
    Write-Host "✅ Google USB drivers found" -ForegroundColor Green
} else {
    Write-Host "⚠️  Google USB drivers not found" -ForegroundColor Yellow
    Write-Host "   Consider installing Mi USB Driver for Xiaomi/Poco devices" -ForegroundColor Yellow
}

# Summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "DIAGNOSIS SUMMARY" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "`nQuick Actions:" -ForegroundColor Yellow
Write-Host "1. Check USB cable is data cable (not charge-only)" -ForegroundColor White
Write-Host "2. On phone: Settings → About → Tap MIUI version 7 times" -ForegroundColor White
Write-Host "3. On phone: Additional settings → Developer options → Enable USB debugging" -ForegroundColor White
Write-Host "4. On phone: Tap USB notification → Select 'File Transfer' mode" -ForegroundColor White
Write-Host "5. On phone: Allow USB debugging popup when prompted" -ForegroundColor White
Write-Host "6. Download & install Mi USB Driver: https://miuirom.org/mi-usb-drivers" -ForegroundColor White

Write-Host "`nFor detailed troubleshooting, see:" -ForegroundColor Yellow
Write-Host "DEVICE_OFFLINE_TROUBLESHOOTING.md" -ForegroundColor Cyan

Write-Host "`n========================================`n" -ForegroundColor Cyan

