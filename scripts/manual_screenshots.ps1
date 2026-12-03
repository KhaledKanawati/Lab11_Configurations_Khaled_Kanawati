param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('windows-check','debian-build','debian-check')]
    [string]$Phase,
    [switch]$NoPause
)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'file_hash.ps1')
$project=(Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
Set-Location $project
$Host.UI.RawUI.WindowTitle="Lab 11 - Khaled Kanawati - $Phase"
Clear-Host
Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz'

switch ($Phase) {
    'windows-check' {
        $stage=Join-Path $env:TEMP 'lab11_Khaled_Kanawati'
        New-Item -ItemType Directory -Force -Path $stage | Out-Null
        Copy-Item -LiteralPath 'packages\helloworld_Khaled_Kanawati.msi' -Destination $stage -Force
        & .\scripts\verify_windows.ps1 -MsiPath "$stage\helloworld_Khaled_Kanawati.msi" *>&1 |
            Tee-Object -Variable phaseOutput | Out-Host
        $phaseOutput | Out-File -LiteralPath "$project\evidence\logs\windows_install.txt" -Encoding utf8
    }
    'debian-build' {
        docker start lab11-debian-khaled | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'The existing Debian test container is required.' }
        docker exec lab11-debian-khaled sh scripts/build_deb.sh *>&1 |
            Tee-Object -Variable phaseOutput | Out-Host
        if ($LASTEXITCODE -ne 0) { throw 'DEB build failed.' }
        $phaseOutput | Out-File -LiteralPath "$project\evidence\logs\debian_build.txt" -Encoding utf8
    }
    'debian-check' {
        docker start lab11-debian-khaled | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'The existing Debian test container is required.' }
        docker exec lab11-debian-khaled sh scripts/verify_deb.sh *>&1 |
            Tee-Object -Variable phaseOutput | Out-Host
        if ($LASTEXITCODE -ne 0) { throw 'DEB verification failed.' }
        $phaseOutput | Out-File -LiteralPath "$project\evidence\logs\debian_install.txt" -Encoding utf8
    }
}

$checksumLines=foreach($name in @('helloworld_Khaled_Kanawati.msi','helloworld_Khaled_Kanawati_1.0.0_amd64.deb')) {
    (Get-Sha256 (Join-Path 'packages' $name))+'  '+$name
}
$checksumLines | Set-Content -LiteralPath 'evidence\logs\SHA256SUMS.txt' -Encoding utf8
if (-not $NoPause) {
    Read-Host 'Take the screenshot with the pointer outside this window, then press Enter'
}
