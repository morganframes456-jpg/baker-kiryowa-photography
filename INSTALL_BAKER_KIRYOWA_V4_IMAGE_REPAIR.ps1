$ErrorActionPreference = 'Stop'
try {
    Write-Host ''
    Write-Host 'BAKER KIRYOWA PHOTOGRAPHY - IMAGE REPAIR INSTALLER' -ForegroundColor Cyan
    $downloads = Join-Path $env:USERPROFILE 'Downloads'
    $zip = Get-ChildItem -LiteralPath $downloads -Filter 'Baker_Kiryowa_Portfolio_V4_IMAGE_REPAIR_PAP*.zip' -File | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $zip) { throw 'Image repair ZIP was not found in Downloads. Download it first.' }

    $work = Join-Path $env:TEMP ('Baker_Image_Repair_' + [guid]::NewGuid().ToString('N'))
    $extract = Join-Path $work 'extract'
    $stage = Join-Path $work 'stage'
    New-Item -ItemType Directory -Path $extract,$stage -Force | Out-Null
    Write-Host 'Extracting complete project...' -ForegroundColor Yellow
    Expand-Archive -LiteralPath $zip.FullName -DestinationPath $extract -Force
    $source = Join-Path $extract 'Baker_Kiryowa_Portfolio_V4_IMAGE_REPAIR'
    if (-not (Test-Path -LiteralPath (Join-Path $source 'index.html'))) { throw 'Homepage missing from ZIP.' }
    $sourceImages = Join-Path $source 'assets\images'
    if (-not (Test-Path -LiteralPath $sourceImages -PathType Container)) { throw 'The assets\images folder is missing from ZIP.' }
    $imageFiles = @(Get-ChildItem -LiteralPath $sourceImages -File | Where-Object { $_.Extension -match '^\.(jpg|jpeg|png|webp)$' })
    if ($imageFiles.Count -lt 18) { throw ('Only ' + $imageFiles.Count + ' photographs found. Expected at least 18.') }

    # Copy complete source into a staging folder first.
    Get-ChildItem -LiteralPath $source -Force | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $stage -Recurse -Force
    }
    $stagedImages = Join-Path $stage 'assets\images'
    $stagedCount = @(Get-ChildItem -LiteralPath $stagedImages -File | Where-Object { $_.Extension -match '^\.(jpg|jpeg|png|webp)$' }).Count
    if ($stagedCount -lt 18) { throw ('Image copy verification failed. Only ' + $stagedCount + ' images staged.') }

    # Verify every relative image reference in all six pages.
    $pages = @('index.html','about.html','portfolio.html','projects.html','services.html','contact.html')
    foreach ($page in $pages) {
        $pagePath = Join-Path $stage $page
        if (-not (Test-Path -LiteralPath $pagePath)) { throw ('Missing page: ' + $page) }
        $html = Get-Content -LiteralPath $pagePath -Raw
        $matches = [regex]::Matches($html, '(?i)(?:src|data-image)=["'']\.?/assets/images/([^"'']+)')
        foreach ($m in $matches) {
            $asset = Join-Path $stagedImages $m.Groups[1].Value
            if (-not (Test-Path -LiteralPath $asset -PathType Leaf)) { throw ('Broken photo reference: ' + $page + ' -> ' + $m.Groups[1].Value) }
        }
    }

    $projects = Join-Path $env:USERPROFILE 'PycharmProjects'
    $destination = Join-Path $projects 'Baker_Kiryowa_Portfolio_V4'
    New-Item -ItemType Directory -Path $projects -Force | Out-Null
    if (Test-Path -LiteralPath $destination) {
        $backup = $destination + '_backup_' + (Get-Date -Format 'yyyyMMdd_HHmmss')
        Move-Item -LiteralPath $destination -Destination $backup
        Write-Host ('Previous project backed up: ' + $backup) -ForegroundColor Yellow
    }
    Move-Item -LiteralPath $stage -Destination $destination

    $installedCount = @(Get-ChildItem -LiteralPath (Join-Path $destination 'assets\images') -File | Where-Object { $_.Extension -match '^\.(jpg|jpeg|png|webp)$' }).Count
    if ($installedCount -lt 18) { throw ('Installed image verification failed: ' + $installedCount + ' images.') }
    Write-Host ('SUCCESS: ' + $installedCount + ' original photographs installed and verified.') -ForegroundColor Green
    Write-Host 'Opening image diagnostics and homepage...' -ForegroundColor Cyan
    Start-Process -FilePath (Join-Path $destination 'CHECK_IMAGES.html')
    Start-Process -FilePath (Join-Path $destination 'index.html')

    $pycharm = $null
    foreach ($name in @('pycharm64.exe','pycharm.exe')) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue
        if ($cmd) { $pycharm = $cmd.Source; break }
    }
    if ($pycharm) { Start-Process -FilePath $pycharm -ArgumentList ('"' + $destination + '"') }
    Write-Host ('Project installed at: ' + $destination) -ForegroundColor Green
}
catch {
    Write-Host ''
    Write-Host ('IMAGE REPAIR FAILED: ' + $_.Exception.Message) -ForegroundColor Red
}
finally {
    Write-Host ''
    Read-Host 'Press ENTER to close' | Out-Null
}
