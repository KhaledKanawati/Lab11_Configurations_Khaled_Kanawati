param([Parameter(Mandatory=$true)][string]$WixBin)
$ErrorActionPreference = 'Stop'
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$wixTools = (Resolve-Path -LiteralPath $WixBin).Path
$buildDir = Join-Path $project 'build\windows'
$packages = Join-Path $project 'packages'
New-Item -ItemType Directory -Force -Path $buildDir,$packages | Out-Null
$compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path -LiteralPath $compiler)) {
    throw 'The .NET Framework C# compiler is required.'
}

Push-Location $project
try {
Write-Host 'Compiling HelloWorld.cs'
& $compiler /nologo /target:exe /platform:anycpu /optimize+ /out:build\windows\HelloWorld.exe src\windows\HelloWorld.cs
if ($LASTEXITCODE -ne 0) { throw 'C# compilation failed.' }
& .\build\windows\HelloWorld.exe

Write-Host 'candle.exe -arch x86 packaging\windows\Product.wxs'
& "$wixTools\candle.exe" -arch x86 '-dProjectDir=.' -out 'build\windows\Product.wixobj' 'packaging\windows\Product.wxs'
if ($LASTEXITCODE -ne 0) { throw 'WiX compilation failed.' }

$msi = Join-Path $packages 'helloworld_Khaled_Kanawati.msi'
# ICE91 concerns per-machine use of profile folders; this package is per-user only.
Write-Host 'light.exe -sice:ICE91 -out packages\helloworld_Khaled_Kanawati.msi build\windows\Product.wixobj'
& "$wixTools\light.exe" -sice:ICE91 -out packages\helloworld_Khaled_Kanawati.msi build\windows\Product.wixobj
if ($LASTEXITCODE -ne 0) { throw 'WiX linking or validation failed.' }
Get-Item -LiteralPath $msi | Select-Object Name,Length
Write-Host 'MSI build completed successfully.'
} finally {
    Pop-Location
}
