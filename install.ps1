$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$base = 'https://raw.githubusercontent.com/ReadyPlayer3S/office365/main'

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    # Relaunch elevated and hidden, then close this window
    try {
        Start-Process powershell -Verb RunAs -WindowStyle Hidden -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command `"irm '$base/install.ps1' | iex`""
    } catch {
        Add-Type -AssemblyName PresentationFramework
        [void][System.Windows.MessageBox]::Show('Admin rights were declined. Nothing was installed.', 'Office installer', 'OK', 'Warning')
    }
    exit
}

try {
    $d = Join-Path $env:TEMP 'odt'
    New-Item $d -ItemType Directory -Force | Out-Null
    Set-Location $d

    iwr "$base/setup.exe" -OutFile setup.exe -UseBasicParsing
    iwr "$base/c.xml"     -OutFile c.xml     -UseBasicParsing

    $p = Start-Process .\setup.exe -ArgumentList '/configure c.xml' -WindowStyle Hidden -Wait -PassThru
    if ($p.ExitCode -ne 0) { throw "Installer exited with code $($p.ExitCode)" }
}
catch {
    Add-Type -AssemblyName PresentationFramework
    [void][System.Windows.MessageBox]::Show("Office install failed: $($_.Exception.Message)", 'Office installer', 'OK', 'Error')
}
