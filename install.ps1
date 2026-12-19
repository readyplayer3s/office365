$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$base = 'https://raw.githubusercontent.com/ReadyPlayer3S/office365/main'

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host 'Not elevated, requesting admin rights...' -ForegroundColor Yellow
    try {
        Start-Process powershell -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Command `"irm '$base/install.ps1' | iex`""
    } catch {
        Write-Host 'Admin rights were declined. Nothing was installed.' -ForegroundColor Red
    }
}
else {
    Write-Host 'Elevated, starting Office install...' -ForegroundColor Green
    $d = Join-Path $env:TEMP 'odt'
    New-Item $d -ItemType Directory -Force | Out-Null
    Set-Location $d

    iwr "$base/setup.exe" -OutFile setup.exe -UseBasicParsing
    iwr "$base/c.xml"     -OutFile c.xml     -UseBasicParsing

    $p = Start-Process .\setup.exe -ArgumentList '/configure c.xml' -Wait -PassThru
    if ($p.ExitCode -eq 0) {
        Write-Host 'Office install finished.' -ForegroundColor Green
    } else {
        Write-Host "Installer exited with code $($p.ExitCode)." -ForegroundColor Red
    }
}
