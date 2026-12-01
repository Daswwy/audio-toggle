param([string]$OutFile)

Import-Module AudioDeviceCmdlets

$devices = Get-AudioDevice -List | Where-Object { $_.Type -eq "Playback" }

if ($OutFile) {
    $devices | ForEach-Object { "$($_.ID)`t$($_.Name)" } | Set-Content -Path $OutFile -Encoding UTF8
} else {
    $devices | Select-Object Default, Name, ID | Format-Table -AutoSize
}
