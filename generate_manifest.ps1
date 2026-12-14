param(
    [string]$Version = "2.6.0"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$rootNorm = (Resolve-Path $root).Path.TrimEnd('\') + '\'
$excludeNames = @("manifest.json", "generate_manifest.ps1", "README.md", ".gitignore")

$entries = @()
$files = Get-ChildItem -Path $root -Recurse -File | Where-Object {
    $rel = $_.FullName.Substring($rootNorm.Length).Replace('\', '/')
    if ($rel.StartsWith(".git/")) { return $false }
    if ($rel.StartsWith("garrysmod/data/")) { return $false }
    if ($excludeNames -contains $rel) { return $false }
    return $true
} | Sort-Object FullName

foreach ($f in $files) {
    $rel = $f.FullName.Substring($rootNorm.Length).Replace('\', '/')
    $hash = (Get-FileHash -Path $f.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    $entries += [ordered]@{
        path   = $rel
        size   = $f.Length
        sha256 = $hash
    }
}

$manifest = [ordered]@{
    version    = $Version
    updated_at = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    file_count = $entries.Count
    files      = $entries
}

$json = $manifest | ConvertTo-Json -Depth 5
$outPath = Join-Path $root "manifest.json"
[System.IO.File]::WriteAllText($outPath, $json, (New-Object System.Text.UTF8Encoding($false)))
Write-Host ("Generated manifest.json v{0}: {1} files" -f $Version, $entries.Count)
