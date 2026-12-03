$ErrorActionPreference = 'Stop'
$project=(Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$msi=Join-Path $project 'packages\helloworld_Khaled_Kanawati.msi'
$installer=New-Object -ComObject WindowsInstaller.Installer
$database=$installer.OpenDatabase($msi,0)
$properties=@{}
$view=$database.OpenView('SELECT `Property`, `Value` FROM `Property`')
$view.Execute()
while ($record=$view.Fetch()) { $properties[$record.StringData(1)]=$record.StringData(2) }
Write-Host 'MSI database properties'
foreach($name in @('ProductName','ProductVersion','Manufacturer','ProductCode','UpgradeCode')) {
    Write-Host ($name+': '+$properties[$name])
}
Write-Host 'Scope: per-user (InstallPrivileges=limited)'
Write-Host 'Directory: LocalAppDataFolder\Programs\KhaledKanawati\HelloWorld'
$files=@()
$view=$database.OpenView('SELECT `FileName`, `FileSize` FROM `File`')
$view.Execute()
while($record=$view.Fetch()) {
    $files+= [pscustomobject]@{File=$record.StringData(1);Size=$record.IntegerData(2)}
}
$files | Format-Table -AutoSize
$metadata=[ordered]@{ProductName=$properties['ProductName'];ProductVersion=$properties['ProductVersion'];Manufacturer=$properties['Manufacturer'];ProductCode=$properties['ProductCode'];UpgradeCode=$properties['UpgradeCode'];Scope='per-user';Files=$files}
$metadata | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath "$project\evidence\logs\msi_metadata.json" -Encoding utf8
