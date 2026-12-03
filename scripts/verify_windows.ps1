param([string]$MsiPath)
$ErrorActionPreference = 'Stop'
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
if (-not $MsiPath) { $MsiPath = Join-Path $project 'packages\helloworld_Khaled_Kanawati.msi' }
$MsiPath = (Resolve-Path -LiteralPath $MsiPath).Path
$logPath = Join-Path $env:TEMP 'lab11_Khaled_Kanawati\msi_install_verbose.txt'
New-Item -ItemType Directory -Force -Path (Split-Path $logPath) | Out-Null

Write-Host '> msiexec /i helloworld_Khaled_Kanawati.msi /qn /norestart /L*v msi_install_verbose.txt'
$process = Start-Process -FilePath msiexec.exe -ArgumentList @('/i',('"'+$MsiPath+'"'),'/qn','/norestart','/L*v',('"'+$logPath+'"')) -WorkingDirectory (Split-Path $MsiPath) -WindowStyle Hidden -Wait -PassThru
Write-Host "Windows Installer exit code: $($process.ExitCode)"
if ($process.ExitCode -notin @(0,3010)) { throw 'MSI installation failed.' }
Copy-Item -LiteralPath $logPath -Destination "$project\evidence\logs\msi_install_verbose.txt" -Force

$installDir = Join-Path $env:LOCALAPPDATA 'Programs\KhaledKanawati\HelloWorld'
Write-Host '> HelloWorld.exe (installed copy)'
$greeting = & (Join-Path $installDir 'HelloWorld.exe')
Write-Host $greeting
if ($greeting -ne 'Hello, World from Khaled_Kanawati!') { throw 'Unexpected application output.' }
foreach ($name in @('HelloWorld.exe','README.md','HELP.txt','user_guide.txt')) {
    if (-not (Test-Path -LiteralPath (Join-Path $installDir $name))) { throw "Missing installed file: $name" }
}
Get-ChildItem -LiteralPath $installDir | Select-Object Name,Length
$sourceHash=(Get-FileHash -LiteralPath "$project\build\windows\HelloWorld.exe" -Algorithm SHA256).Hash
$installedHash=(Get-FileHash -LiteralPath "$installDir\HelloWorld.exe" -Algorithm SHA256).Hash
if ($sourceHash -ne $installedHash) { throw 'Installed executable differs from compiled source.' }
Write-Host 'PASS: installed executable hash and all three documentation files verified.'
