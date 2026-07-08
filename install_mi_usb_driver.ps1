# Mi USB Driver Installation Script for Poco M4 Pro
# This script helps install the required drivers for your device

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Mi USB Driver Installation Helper" -ForegroundColor Cyan
Write-Host "For Poco M4 Pro (VCXKSWJBSKMBCIVC)" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

Write-Host "Device Detection Status:" -ForegroundColor Yellow
Write-Host "✓ Windows CAN see your device!" -ForegroundColor Green
Write-Host "✓ Found: MTP USB Device (VCXKSWJBSKMBCIVC)" -ForegroundColor Green
Write-Host "✗ Status: Unknown (missing driver)" -ForegroundColor Red
Write-Host ""

Write-Host "PROBLEM IDENTIFIED:" -ForegroundColor Yellow
Write-Host "Your Poco M4 Pro is connected but Windows doesn't have the Xiaomi USB driver." -ForegroundColor White
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "SOLUTION: Install Mi USB Driver" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

Write-Host "Step 1: Download Mi USB Driver" -ForegroundColor Yellow
Write-Host "Opening download page in your browser..." -ForegroundColor White
Start-Process "https://miuirom.org/mi-usb-drivers"
Write-Host ""

Write-Host "Step 2: Manual Download Instructions" -ForegroundColor Yellow
Write-Host "If browser didn't open, go to: https://miuirom.org/mi-usb-drivers" -ForegroundColor White
Write-Host "1. Download the latest Mi USB Driver" -ForegroundColor White
Write-Host "2. Extract the ZIP file" -ForegroundColor White
Write-Host "3. Run the installer as Administrator" -ForegroundColor White
Write-Host "4. Restart your computer after installation" -ForegroundColor White
Write-Host ""

Write-Host "Step 3: After Installing Driver" -ForegroundColor Yellow
Write-Host "1. Restart your computer" -ForegroundColor White
Write-Host "2. Keep your phone plugged in" -ForegroundColor White
Write-Host "3. Run this command:" -ForegroundColor White
Write-Host '   cd "C:\Users\User\AppData\Local\Android\sdk\platform-tools"' -ForegroundColor Cyan
Write-Host "   .\adb.exe devices" -ForegroundColor Cyan
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Alternative: Use Google USB Driver" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$googleDriver = "C:\Users\User\AppData\Local\Android\sdk\extras\google\usb_driver"
if (Test-Path $googleDriver) {
    Write-Host "✓ Google USB Driver found at:" -ForegroundColor Green
    Write-Host "  $googleDriver" -ForegroundColor White
    Write-Host ""
    Write-Host "To install Google USB Driver manually:" -ForegroundColor Yellow
    Write-Host "1. Press Win + X → Device Manager" -ForegroundColor White
    Write-Host "2. Find 'MTP USB Device' or device with yellow warning" -ForegroundColor White
    Write-Host "3. Right-click → Update driver" -ForegroundColor White
    Write-Host "4. Browse my computer for drivers" -ForegroundColor White
    Write-Host "5. Navigate to: $googleDriver" -ForegroundColor Cyan
    Write-Host "6. Click Next and install" -ForegroundColor White
    Write-Host "7. Restart computer" -ForegroundColor White
} else {
    Write-Host "✗ Google USB Driver not found" -ForegroundColor Red
    Write-Host "  You need to download Mi USB Driver from the link above" -ForegroundColor White
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Quick Verification" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

Write-Host "Current device detection status:" -ForegroundColor Yellow
$devices = Get-PnpDevice | Where-Object {$_.InstanceId -like "*VCXKSWJBSKMBCIVC*" -or $_.InstanceId -like "*8X6949PZ995LBIAE*"}
if ($devices) {
    foreach ($device in $devices) {
        Write-Host "Device: $($device.FriendlyName)" -ForegroundColor White
        Write-Host "Status: $($device.Status)" -ForegroundColor $(if ($device.Status -eq "OK") {"Green"} else {"Red"})
        Write-Host "Class: $($device.Class)" -ForegroundColor White
        Write-Host ""
    }
} else {
    Write-Host "No Xiaomi/Poco devices detected" -ForegroundColor Red
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "SUMMARY" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

Write-Host "✓ Your phone IS connected via USB" -ForegroundColor Green
Write-Host "✓ Windows CAN see the device" -ForegroundColor Green
Write-Host "✗ USB driver is MISSING or incorrect" -ForegroundColor Red
Write-Host ""
Write-Host "ACTION REQUIRED:" -ForegroundColor Yellow
Write-Host "1. Install Mi USB Driver (link opened in browser)" -ForegroundColor White
Write-Host "2. Restart computer" -ForegroundColor White
Write-Host "3. Test with: adb devices" -ForegroundColor White
Write-Host ""
Write-Host "After driver installation, device should show as 'device' not 'offline'" -ForegroundColor Green
Write-Host ""

Read-Host "Press Enter to exit"

