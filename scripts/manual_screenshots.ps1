param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('windows-check','debian-build','debian-check')]
    [string]$Phase
)
$ErrorActionPreference='Stop'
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
            Tee-Object -FilePath "$project\evidence\logs\windows_install.txt"
    }
    'debian-build' {
        docker start lab11-debian-khaled | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'The existing Debian test container is required.' }
        docker exec lab11-debian-khaled sh scripts/build_deb.sh *>&1 |
            Tee-Object -FilePath "$project\evidence\logs\debian_build.txt"
        if ($LASTEXITCODE -ne 0) { throw 'DEB build failed.' }
    }
    'debian-check' {
        docker start lab11-debian-khaled | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'The existing Debian test container is required.' }
        docker exec lab11-debian-khaled sh scripts/verify_deb.sh *>&1 |
            Tee-Object -FilePath "$project\evidence\logs\debian_install.txt"
        if ($LASTEXITCODE -ne 0) { throw 'DEB verification failed.' }
    }
}

Get-FileHash -LiteralPath 'packages\helloworld_Khaled_Kanawati.msi','packages\helloworld_Khaled_Kanawati_1.0.0_amd64.deb' -Algorithm SHA256 |
    ForEach-Object { $_.Hash.ToLower()+'  '+[IO.Path]::GetFileName($_.Path) } |
    Set-Content -LiteralPath 'evidence\logs\SHA256SUMS.txt' -Encoding utf8
Read-Host 'Take the screenshot with the pointer outside this window, then press Enter'
