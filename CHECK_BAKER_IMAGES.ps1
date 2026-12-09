$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$imageRoot = Join-Path $root 'assets\images'
Write-Host 'BAKER KIRYOWA - IMAGE FILE CHECK' -ForegroundColor Cyan
if (-not (Test-Path -LiteralPath $imageRoot -PathType Container)) {
    Write-Host 'ERROR: assets\images folder is missing.' -ForegroundColor Red
    exit 1
}
$files = @(Get-ChildItem -LiteralPath $imageRoot -File | Where-Object { $_.Extension -match '^\.(jpg|jpeg|png|webp)$' })
Write-Host ('Found ' + $files.Count + ' image files.') -ForegroundColor Green
$pages = @('index.html','about.html','portfolio.html','projects.html','services.html','contact.html')
$missing = @()
foreach ($page in $pages) {
    $path = Join-Path $root $page
    if (-not (Test-Path -LiteralPath $path)) { $missing += $page; continue }
    $html = Get-Content -LiteralPath $path -Raw
    $matches = [regex]::Matches($html, '(?i)(?:src|data-image)=["'']\.?/assets/images/([^"'']+)')
    foreach ($m in $matches) {
        $file = Join-Path $imageRoot $m.Groups[1].Value
        if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { $missing += ($page + ' -> ' + $m.Groups[1].Value) }
    }
}
if ($missing.Count -gt 0) {
    Write-Host 'MISSING REFERENCES:' -ForegroundColor Red
    $missing | ForEach-Object { Write-Host $_ -ForegroundColor Red }
    exit 2
}
Write-Host 'All page image references are present.' -ForegroundColor Green
Start-Process (Join-Path $root 'CHECK_IMAGES.html')
