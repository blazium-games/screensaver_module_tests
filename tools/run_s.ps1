# Launch the exported .scr with CreateProcess so --screen / --screensaver-cover
# are not dropped by the Windows .scr open verb (which only passes /S).
param(
    [int]$Screen = -1,
    [ValidateSet("", "single", "virtual", "clone")]
    [string]$Cover = "",
    [string]$Scr = ""
)

$ErrorActionPreference = "Stop"
$exportDir = Join-Path (Split-Path $PSScriptRoot -Parent) "export"
if (-not $Scr) {
    $Scr = Join-Path $exportDir "screensaver_module_tests.scr"
}
if (-not (Test-Path $Scr)) {
    Write-Error "Screensaver not found: $Scr"
}

$args = @("/s")
if ($Screen -ge 0) {
    $args += @("--screen", "$Screen")
}
if ($Cover) {
    $args += @("--screensaver-cover", $Cover)
}

$info = New-Object System.Diagnostics.ProcessStartInfo
$info.FileName = (Resolve-Path $Scr).Path
$info.Arguments = ($args -join " ")
$info.UseShellExecute = $false
$info.WorkingDirectory = Split-Path $info.FileName -Parent
Write-Host "CreateProcess $($info.FileName) $($info.Arguments)"
[void][System.Diagnostics.Process]::Start($info)
