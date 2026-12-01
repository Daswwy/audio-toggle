$outFile = Join-Path $env:TEMP "audio-toggle.txt"

function Write-Result([string]$text) {
    Set-Content -Path $outFile -Value $text -Encoding UTF8
}

function Test-Device($device, [string]$spec) {
    if ($spec.StartsWith("{")) {
        return $device.ID -eq $spec
    }
    return $device.Name -like "*$spec*"
}

try {
    Import-Module AudioDeviceCmdlets -ErrorAction Stop
} catch {
    Write-Result "AudioDeviceCmdlets module is not installed"
    exit 1
}

$configPath = Join-Path $PSScriptRoot "config.ini"
if (-not (Test-Path $configPath)) {
    Write-Result "config.ini not found"
    exit 1
}

$config = @{}
Get-Content $configPath -Encoding UTF8 | ForEach-Object {
    $line = $_.Trim()
    if ($line -and -not $line.StartsWith(";") -and -not $line.StartsWith("[") -and $line.Contains("=")) {
        $key, $value = $line -split "=", 2
        $config[$key.Trim()] = $value.Trim()
    }
}

$device1 = $config["Device1"]
$device2 = $config["Device2"]

if (-not $device1 -or -not $device2) {
    Write-Result "Choose devices in the tray menu"
    exit 1
}

$current = Get-AudioDevice -Playback
$devices = Get-AudioDevice -List | Where-Object { $_.Type -eq "Playback" }

$targetSpec = if (Test-Device $current $device1) { $device2 } else { $device1 }
$target = $devices | Where-Object { Test-Device $_ $targetSpec } | Select-Object -First 1

if ($target) {
    Set-AudioDevice -ID $target.ID | Out-Null
    Write-Result "Audio: $($target.Name)"
} else {
    Write-Result "Target device is not connected"
    exit 1
}
