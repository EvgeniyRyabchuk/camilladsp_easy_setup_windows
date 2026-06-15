$ErrorActionPreference = "Continue"

# Detect folder path
$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Get-Location }

Write-Host "Current working directory: $scriptDir" -ForegroundColor Cyan

# =========================================
# RESET PROMPT
# =========================================
$reset = Read-Host "Reset config? (Y/n, Enter=Yes)"

$shouldReset = (
    [string]::IsNullOrWhiteSpace($reset) -or
    $reset.ToLower() -eq "y"
)

# =========================================
# VB-CABLE CHECK (FIXED)
# =========================================
Write-Host "Checking VB-CABLE installation..."

$vbCable = Get-CimInstance Win32_PnPSignedDriver |
Where-Object {
    $_.DeviceName -match "CABLE" -or
    $_.DriverProviderName -match "VB-Audio"
}

if ($vbCable) {
    Write-Host "VB-CABLE detected." -ForegroundColor Green
}
else {
    Write-Host "VB-CABLE NOT installed." -ForegroundColor Red

    $installer = Join-Path $scriptDir "virtual_cable\VBCABLE_Setup_x64.exe"

    if (Test-Path $installer) {
        Start-Process $installer -Verb RunAs -Wait
        Read-Host "Reboot required? Press Enter"
    } else {
        Write-Host "Installer not found at: $installer"
        Read-Host
        exit
    }
}

# =========================================
# DEVICE VARIABLES
# =========================================
$captureDevice = $null
$playbackDevice = $null

# =========================================
# DEVICE SELECTION ONLY IF RESET
# =========================================
if ($shouldReset) {

    Clear-Host
    Write-Host "Loading audio devices..."

    $deviceObjects = @(Get-PnpDevice -Class AudioEndpoint -ErrorAction SilentlyContinue |
        Select-Object FriendlyName, Status |
        Where-Object { $_.FriendlyName })

    if ($deviceObjects.Count -eq 0) {
        Write-Host "No audio devices found."
        Read-Host
        exit
    }

    $menuItems = @()
    foreach ($dev in $deviceObjects) {
        $menuItems += "$($dev.FriendlyName) [$($dev.Status)]"
    }

    function Show-Menu {
        param([string[]]$Items, [string]$Title)

        $selected = 0

        while ($true) {
            Clear-Host
            Write-Host "====================================="
            Write-Host " CamillaDSP Installer"
            Write-Host "====================================="
            Write-Host ""
            Write-Host $Title
            Write-Host ""

            for ($i = 0; $i -lt $Items.Count; $i++) {
                if ($i -eq $selected) {
                    Write-Host "> $($Items[$i])" -ForegroundColor Black -BackgroundColor White
                } else {
                    Write-Host "  $($Items[$i])"
                }
            }

            $key = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

            switch ($key.VirtualKeyCode) {
                38 { if ($selected -gt 0) { $selected-- } }
                40 { if ($selected -lt ($Items.Count - 1)) { $selected++ } }
                13 { return $selected }
            }
        }
    }

    $captureIndex = Show-Menu $menuItems "Select CAPTURE device"
    $captureDevice = $deviceObjects[$captureIndex].FriendlyName.Trim()

    $playbackIndex = Show-Menu $menuItems "Select PLAYBACK device"
    $playbackDevice = $deviceObjects[$playbackIndex].FriendlyName.Trim()

    Clear-Host
    Write-Host "Selected:"
    Write-Host "Capture : $captureDevice"
    Write-Host "Playback: $playbackDevice"
}
else {
    Write-Host "Skipping device selection (using existing config)" -ForegroundColor Yellow
}

# =========================================
# PATHS
# =========================================
$serverFolder = Join-Path $scriptDir "server"
$configPath = Join-Path $serverFolder "config.yml"

if (!(Test-Path $serverFolder)) {
    New-Item -ItemType Directory -Path $serverFolder -Force | Out-Null
}

# Cleanup state files
$stateFile = Join-Path $serverFolder "statefile.yml"
$guiStateFile = Join-Path $scriptDir "statefile.yml"

if (Test-Path $stateFile) { Remove-Item $stateFile -Force -ErrorAction SilentlyContinue }
if (Test-Path $guiStateFile) { Remove-Item $guiStateFile -Force -ErrorAction SilentlyContinue }

# =========================================
# CONFIG GENERATION
# =========================================
if ($shouldReset) {

    Write-Host "Generating config.yml ..."

    $config = @"
devices:
  samplerate: 48000
  chunksize: 1024
  queuelimit: 4

  capture:
    type: Wasapi
    device: "$captureDevice"
    format: null
    channels: 2

  playback:
    type: Wasapi
    device: "$playbackDevice"
    format: null
    channels: 2

pipeline:
  - type: Mixer
    name: stereo

mixers:
  stereo:
    channels:
      in: 2
      out: 2

    mapping:
      - dest: 0
        sources:
          - channel: 0
            gain: 0.0
            mute: false

      - dest: 1
        sources:
          - channel: 1
            gain: 0.0
            mute: false
"@

    $config = $config.Trim()
    $config = $config -replace "`r`n", "`n"

    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($configPath, $config, $utf8NoBom)

    Write-Host "Config written to:" -ForegroundColor Green
    Write-Host $configPath
}
else {
    if (!(Test-Path $configPath)) {
        Write-Host "ERROR: config.yml not found. Run reset first." -ForegroundColor Red
        Read-Host
        exit
    }

    Write-Host "Using existing config.yml"
}

# =========================================
# SHORTCUT
# =========================================
$desktop = [Environment]::GetFolderPath("Desktop")
$shortcut = Join-Path $desktop "CamillaDSP.lnk"

try {
    $ws = New-Object -ComObject WScript.Shell
    $s = $ws.CreateShortcut($shortcut)
    $s.TargetPath = Join-Path $scriptDir "start.bat"
    $s.WorkingDirectory = $scriptDir
    $s.Save()

    Write-Host "Shortcut created." -ForegroundColor Green
} catch {
    Write-Host "Shortcut failed." -ForegroundColor Yellow
}

# =========================================
# LAUNCH
# =========================================
$batPath = Join-Path $scriptDir "start.bat"

if (Test-Path $batPath) {
    Start-Process -FilePath $batPath -WorkingDirectory $scriptDir
    # Stop-Process -Id $PID
    exit
}
else {
    Write-Host "start.bat not found!" -ForegroundColor Red
    Read-Host
}
