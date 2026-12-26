# Takes the phone screenshots for Google Play.
# Connect the phone with USB debugging on, open ABCMOZ in Portuguese, in the light theme and run, in the B4A folder:
#   powershell -ExecutionPolicy Bypass -File capture-store.ps1
# If adb is not found, add its path:  -Adb "C:\Android\platform-tools\adb.exe"
# To take only some of them:  -Only 2,3
param([string]$Adb = "", [string]$Only = "")

$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$out = Join-Path $root "docs\play-store\phone-raw"

if ($Adb -eq "") {
    $found = Get-Command adb -ErrorAction SilentlyContinue
    if ($found) { $Adb = $found.Source }
}
if ($Adb -eq "") {
    $places = @("C:\Android\platform-tools\adb.exe", "C:\Android\SDK\platform-tools\adb.exe", "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe", "$env:ANDROID_HOME\platform-tools\adb.exe")
    foreach ($place in $places) { if (($Adb -eq "") -and (Test-Path $place)) { $Adb = $place } }
}
# The adb that is already running, or the one in the SDK that B4A uses
if ($Adb -eq "") {
    $running = Get-Process adb -ErrorAction SilentlyContinue | Where-Object { $_.Path } | Select-Object -First 1
    if ($running) { $Adb = $running.Path }
}
$ini = "$env:APPDATA\Anywhere Software\Basic4android\b4xV5.ini"
if (($Adb -eq "") -and (Test-Path $ini)) {
    foreach ($line in (Get-Content $ini)) {
        if ($line -match "^(PlatformFolder|ToolsFolder)=(.+)$") {
            $folder = $Matches[2].Trim()
            while (($Adb -eq "") -and $folder) {
                $place = "$folder\platform-tools\adb.exe"
                if (Test-Path $place) { $Adb = $place }
                $folder = Split-Path $folder -Parent
            }
        }
    }
}
if (($Adb -eq "") -or -not (Test-Path $Adb)) { Write-Host "adb.exe was not found. Run again with -Adb and its path; scrcpy also has one in its folder." -ForegroundColor Red; exit 1 }

$state = & $Adb get-state
if ("$state".Trim() -ne "device") { Write-Host "Connect one phone and accept the USB debugging request on it." -ForegroundColor Red; exit 1 }

New-Item -ItemType Directory -Force $out | Out-Null

$screens = @(
    @("1-learn", "Home, Learn tab"),
    @("2-letters", "Letters, level A, with half of the letter traced"),
    @("3-animals", "Animals, level 3"),
    @("4-provinces", "Provinces, level 3, with two or three found"),
    @("5-play", "Home, Play tab"),
    @("6-balloons", "Letter balloons, level 2, with several balloons"),
    @("7-parrot", "Talking parrot"),
    @("8-trophies", "Trophies, with stickers and a certificate")
)
& $Adb shell am start -n com.abdullcadre.abcmoz/.main | Out-Null
Write-Host "Prepare the app first:" -ForegroundColor Yellow
Write-Host "  1. In Settings, choose Portuguese and Light, and leave the name empty."
Write-Host "  2. Play some levels, so that there are stars."
Write-Host "  3. Turn on Do not disturb."
Read-Host "Press Enter when it is ready" | Out-Null
$wanted = @($Only -split "[, ]+" | Where-Object { $_ -ne "" })
foreach ($screen in $screens) {
    if (($wanted.Count -gt 0) -and ($wanted -notcontains $screen[0].Substring(0, 1))) { continue }
    $answer = Read-Host "Show on the phone: $($screen[1]). Press Enter to take it, or S to skip"
    if ($answer -eq "s") { continue }
    & $Adb shell screencap -p /sdcard/abcmoz-shot.png
    $file = Join-Path $out "$($screen[0]).png"
    & $Adb pull /sdcard/abcmoz-shot.png $file | Out-Null
    if ((Test-Path $file) -and ((Get-Item $file).Length -gt 0)) {
        Write-Host "  saved $($screen[0]).png" -ForegroundColor Green
    } else {
        Write-Host "  not saved, run again with -Only $($screen[0].Substring(0, 1))" -ForegroundColor Red
    }
}
& $Adb shell rm -f /sdcard/abcmoz-shot.png
Write-Host "Done: $out"
