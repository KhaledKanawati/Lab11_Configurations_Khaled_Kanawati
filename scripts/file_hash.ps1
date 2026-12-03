function Get-Sha256 {
    param([Parameter(Mandatory=$true)][string]$Path)
    $resolved=(Resolve-Path -LiteralPath $Path).ProviderPath
    $stream=[System.IO.File]::OpenRead($resolved)
    $sha=[System.Security.Cryptography.SHA256]::Create()
    try {
        [System.BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-','').ToLowerInvariant()
    } finally {
        $sha.Dispose()
        $stream.Dispose()
    }
}
