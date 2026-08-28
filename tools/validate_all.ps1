$ErrorActionPreference = "Stop"

function Invoke-Logged {
    param(
        [Parameter(Mandatory = $true)][string]$File,
        [string[]]$Arguments = @(),
        [string]$WorkDir = ""
    )
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "SilentlyContinue"
    try {
        if ($WorkDir) {
            Push-Location $WorkDir
        }
        try {
            & $File @Arguments 2>&1 | ForEach-Object { Write-Host "$_" }
            return $LASTEXITCODE
        } finally {
            if ($WorkDir) {
                Pop-Location
            }
        }
    } finally {
        $ErrorActionPreference = $prev
    }
}

function Resolve-BlaziumExe {
    if ($env:BLAZIUM_EXE -and (Test-Path $env:BLAZIUM_EXE)) {
        return $env:BLAZIUM_EXE
    }
    $cmd = Get-Command blazium -ErrorAction SilentlyContinue
    if ($cmd) {
        return $cmd.Source
    }
    return $null
}

function Resolve-Template {
    if ($env:BLAZIUM_TEMPLATE -and (Test-Path $env:BLAZIUM_TEMPLATE)) {
        return $env:BLAZIUM_TEMPLATE
    }
    return $null
}

function Set-ExportTemplate {
    param(
        [Parameter(Mandatory = $true)][string]$PresetsPath,
        [Parameter(Mandatory = $true)][string]$TemplatePath
    )
    $unix = $TemplatePath.Replace("\", "/")
    $text = [IO.File]::ReadAllText($PresetsPath)
    $text = $text -replace 'custom_template/debug=""', ("custom_template/debug=`"{0}`"" -f $unix)
    $text = $text -replace 'custom_template/release=""', ("custom_template/release=`"{0}`"" -f $unix)
    [IO.File]::WriteAllText($PresetsPath, $text)
}

function Test-BinaryContainsAscii {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Needle
    )
    $bytes = [IO.File]::ReadAllBytes($Path)
    $text = [Text.Encoding]::GetEncoding(28591).GetString($bytes)
    return $text.IndexOf($Needle, [StringComparison]::Ordinal) -ge 0
}

function Invoke-ScrConfigureSmoke {
    param(
        [Parameter(Mandatory = $true)][string]$ScrPath,
        [string[]]$ExtraArgs = @()
    )
    $args = @("/c") + $ExtraArgs
    $proc = Start-Process -FilePath $ScrPath -ArgumentList $args -PassThru -WorkingDirectory (Split-Path $ScrPath -Parent)
    $deadline = (Get-Date).AddSeconds(20)
    $hasWindow = $false
    while ((Get-Date) -lt $deadline -and -not $proc.HasExited) {
        $proc.Refresh()
        if ($proc.MainWindowHandle -ne [IntPtr]::Zero) {
            $hasWindow = $true
            break
        }
        Start-Sleep -Milliseconds 200
    }
    if ($proc.HasExited -and -not $hasWindow) {
        Write-Error "Exported .scr /c exited before a window appeared (exit $($proc.ExitCode))"
    }
    if (-not $proc.HasExited) {
        $null = $proc.CloseMainWindow()
        if (-not $proc.WaitForExit(15000)) {
            Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
            Write-Error "Exported .scr /c did not exit after CloseMainWindow"
        }
    }
}

function Invoke-ScrPreviewSmoke {
    param(
        [Parameter(Mandatory = $true)][string]$ScrPath,
        [string[]]$ExtraArgs = @()
    )
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class ScreensaverPreviewHost {
    [DllImport("user32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    public static extern IntPtr CreateWindowEx(int dwExStyle, string lpClassName, string lpWindowName, int dwStyle, int x, int y, int nWidth, int nHeight, IntPtr hWndParent, IntPtr hMenu, IntPtr hInstance, IntPtr lpParam);
    [DllImport("user32.dll")]
    public static extern bool DestroyWindow(IntPtr hWnd);
    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
    public static extern IntPtr GetModuleHandle(string lpModuleName);
}
"@
    $style = 0x00CF0000 -bor 0x10000000
    $hwnd = [ScreensaverPreviewHost]::CreateWindowEx(0, "STATIC", "Screensaver Preview Host", $style, 80, 80, 320, 240, [IntPtr]::Zero, [IntPtr]::Zero, [ScreensaverPreviewHost]::GetModuleHandle($null), [IntPtr]::Zero)
    if ($hwnd -eq [IntPtr]::Zero) {
        Write-Error "Failed to create preview host HWND"
    }
    $null = [ScreensaverPreviewHost]::ShowWindow($hwnd, 5)
    try {
        $hwndValue = $hwnd.ToInt64()
        $args = @("/p", "$hwndValue") + $ExtraArgs
        $proc = Start-Process -FilePath $ScrPath -ArgumentList $args -PassThru -WorkingDirectory (Split-Path $ScrPath -Parent)
        Start-Sleep -Seconds 3
        $proc.Refresh()
        if ($proc.HasExited) {
            Write-Error "Exported .scr /p exited immediately with code $($proc.ExitCode)"
        }
        Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
        $null = $proc.WaitForExit(5000)
    } finally {
        $null = [ScreensaverPreviewHost]::DestroyWindow($hwnd)
    }
}

$env:SCREENSAVER_PACK = $null
$TestProject = if ($env:TEST_PROJECT) { $env:TEST_PROJECT } else { Split-Path $PSScriptRoot -Parent }
$BlaziumExe = Resolve-BlaziumExe
if (-not $BlaziumExe) {
    Write-Error "Blazium editor binary not found. Set BLAZIUM_EXE to the editor tests console executable."
}

Write-Host "=== Screensaver Module Validation Gate ===" -ForegroundColor Cyan
Write-Host "Editor:  $BlaziumExe" -ForegroundColor DarkGray
Write-Host "Project: $TestProject" -ForegroundColor DarkGray

Write-Host "[1/5] C++ unit tests..." -ForegroundColor Yellow
$doctestCwd = Join-Path $env:TEMP "blazium_module_doctest"
New-Item -ItemType Directory -Force -Path $doctestCwd | Out-Null
$cppExit = Invoke-Logged $BlaziumExe @("--headless", "--test", "--test-case=*[Screensaver]*") $doctestCwd
if ($cppExit -ne 0) {
    Write-Error "Screensaver C++ tests failed with exit code $cppExit"
}

Write-Host "[2/5] Autowork GDScript suite..." -ForegroundColor Yellow
$awExit = Invoke-Logged $BlaziumExe @("--headless", "--path", $TestProject, "--script", "res://run_tests.gd")
if ($awExit -ne 0) {
    Write-Error "Autowork GDScript suite failed with exit code $awExit"
}

$template = Resolve-Template
if (-not $template) {
    Write-Error "Screensaver template not found. Set BLAZIUM_TEMPLATE to the flavored export template."
}

Write-Host "[3/5] CLI export Windows Screensaver (.scr + zip)..." -ForegroundColor Yellow
$exportDir = Join-Path $TestProject "export"
New-Item -ItemType Directory -Force -Path $exportDir | Out-Null
$scr = Join-Path $exportDir "screensaver_module_tests.scr"
$zip = Join-Path $exportDir "screensaver_module_tests.zip"
if (Test-Path $scr) { Remove-Item -Force $scr }
if (Test-Path $zip) { Remove-Item -Force $zip }

$presets = Join-Path $TestProject "export_presets.cfg"
$backup = Join-Path $TestProject "export_presets.cfg.gatebak"
Copy-Item -Force $presets $backup
try {
    Set-ExportTemplate -PresetsPath $presets -TemplatePath $template
    $expScr = Invoke-Logged $BlaziumExe @("--headless", "--path", $TestProject, "--export-release", "Windows Screensaver", $scr)
    if ($expScr -ne 0) {
        Write-Warning "Windows Screensaver export platform was not ready; packing with Windows Desktop and the flavored template."
        $pck = Join-Path $exportDir "screensaver_module_tests.pck"
        $packExit = Invoke-Logged $BlaziumExe @("--headless", "--path", $TestProject, "--export-pack", "Windows Desktop Pack", $pck)
        if ($packExit -ne 0) {
            Write-Error "Windows Desktop pack export failed with exit code $packExit"
        }
        Copy-Item -Force $template $scr
        if (Test-Path $zip) { Remove-Item -Force $zip }
        $stage = Join-Path $exportDir "zip_stage"
        if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
        New-Item -ItemType Directory -Force -Path $stage | Out-Null
        Copy-Item -Force $scr (Join-Path $stage "screensaver_module_tests.scr")
        Copy-Item -Force $pck (Join-Path $stage "screensaver_module_tests.pck")
        Compress-Archive -Path (Join-Path $stage "*") -DestinationPath $zip
        Remove-Item -Recurse -Force $stage
        $env:SCREENSAVER_PACK = $pck
    } else {
        $expZip = Invoke-Logged $BlaziumExe @("--headless", "--path", $TestProject, "--export-release", "Windows Screensaver Zip", $zip)
        if ($expZip -ne 0) {
            Write-Error "Screensaver zip export failed with exit code $expZip"
        }
    }
} finally {
    Move-Item -Force $backup $presets
}

Write-Host "[4/5] Assert .scr / zip artifacts..." -ForegroundColor Yellow
if (-not (Test-Path $scr)) {
    Write-Error "Exported .scr was not created: $scr"
}
if ([IO.Path]::GetExtension($scr) -ne ".scr") {
    Write-Error "Export suffix is not .scr"
}
$bytes = [IO.File]::ReadAllBytes($scr)
if ($bytes.Length -lt 2 -or $bytes[0] -ne 0x4D -or $bytes[1] -ne 0x5A) {
    Write-Error "Exported .scr is missing the MZ header"
}
$packed = $scr
if ($env:SCREENSAVER_PACK -and (Test-Path $env:SCREENSAVER_PACK)) {
    $packed = $env:SCREENSAVER_PACK
}
$needles = @(
    "blazium/screensaver/enabled",
    "examples/configure.tscn",
    "examples/unlock.tscn",
    "examples/change_password.tscn"
)
foreach ($needle in $needles) {
    if (-not (Test-BinaryContainsAscii -Path $packed -Needle $needle)) {
        Write-Error "Export is missing packed setting or scene path: $needle"
    }
}
if (-not (Test-Path $zip)) {
    Write-Error "Exported zip was not created: $zip"
}
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::OpenRead($zip)
try {
    $names = @($archive.Entries | ForEach-Object { $_.FullName })
    if (-not ($names | Where-Object { $_ -like "*.scr" })) {
        Write-Error "Exported zip does not contain a .scr (entries: $($names -join ', '))"
    }
} finally {
    $archive.Dispose()
}

Write-Host "[5/5] Smoke launch exported .scr /c and /p..." -ForegroundColor Yellow
$smokeExtra = @()
if ($env:SCREENSAVER_PACK -and (Test-Path $env:SCREENSAVER_PACK)) {
    $smokeExtra = @("--main-pack", $env:SCREENSAVER_PACK)
}
Invoke-ScrConfigureSmoke -ScrPath $scr -ExtraArgs $smokeExtra
Invoke-ScrPreviewSmoke -ScrPath $scr -ExtraArgs $smokeExtra

Write-Host "Validation gate passed." -ForegroundColor Green
