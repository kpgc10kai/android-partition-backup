param(
    [string]$Destination = ".\backup_img",
    [string]$Source = "/sdcard/backup_img"
)

$ErrorActionPreference = "Stop"

if (Test-Path $Destination) {
    throw "Destination already exists: $Destination. Choose a new directory."
}

Write-Host "Pulling $Source to $Destination"
adb pull $Source $Destination
if ($LASTEXITCODE -ne 0) {
    throw "adb pull failed"
}

$sumFile = Join-Path $Destination "SHA256SUMS"
if (-not (Test-Path $sumFile)) {
    throw "SHA256SUMS not found in $Destination"
}

$checked = 0
$failed = 0
foreach ($line in Get-Content $sumFile) {
    if ($line -notmatch '^([0-9a-fA-F]{64})\s+(.+)$') {
        continue
    }
    $expected = $matches[1].ToLowerInvariant()
    $name = $matches[2].Trim()
    $path = Join-Path $Destination $name
    if (-not (Test-Path $path)) {
        Write-Host "MISSING $name"
        $failed++
        continue
    }
    $actual = (Get-FileHash $path -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -eq $expected) {
        Write-Host "OK      $name"
        $checked++
    } else {
        Write-Host "FAILED  $name"
        $failed++
    }
}

Write-Host "checked=$checked failed=$failed"
if ($failed -ne 0) {
    exit 1
}
