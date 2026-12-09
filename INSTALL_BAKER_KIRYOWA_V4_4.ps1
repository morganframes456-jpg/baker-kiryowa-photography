$ErrorActionPreference = 'Stop'
try {
    Write-Host ''
    Write-Host 'BAKER KIRYOWA PHOTOGRAPHY - V4.4 ALL-PAGE PHOTO BLEND' -ForegroundColor Cyan
    $source = $PSScriptRoot
    if (-not (Test-Path (Join-Path $source 'index.html'))) {
        $nested = Join-Path $PSScriptRoot 'Baker_Kiryowa_Portfolio_V4'
        if (Test-Path (Join-Path $nested 'index.html')) { $source = $nested }
        else { throw 'Project index.html was not found. Extract the complete ZIP first.' }
    }
    $required = @('index.html','about.html','portfolio.html','projects.html','services.html','contact.html','styles.css','script.js','assets\images\hero-baker-camera-panel-blend.webp')
    foreach ($file in $required) {
        if (-not (Test-Path -LiteralPath (Join-Path $source $file) -PathType Leaf)) { throw ('Missing required project file: ' + $file) }
    }
    $projectsRoot = Join-Path $env:USERPROFILE 'PycharmProjects'
    $destination = Join-Path $projectsRoot 'Baker_Kiryowa_Portfolio_V4'
    New-Item -ItemType Directory -Path $projectsRoot -Force | Out-Null
    if (Test-Path -LiteralPath $destination) {
        $stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
        $backup = $destination + '_backup_' + $stamp
        Move-Item -LiteralPath $destination -Destination $backup
        Write-Host ('Previous project backed up to: ' + $backup) -ForegroundColor Yellow
    }
    New-Item -ItemType Directory -Path $destination -Force | Out-Null
    Get-ChildItem -LiteralPath $source -Force | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $destination -Recurse -Force }
    $count = @(Get-ChildItem -LiteralPath (Join-Path $destination 'assets\images') -Filter '*.jpg' -File).Count
    Write-Host ('Installed original JPG photographs: ' + $count) -ForegroundColor Green
    $pycharm = $null
    foreach ($name in @('pycharm64.exe','pycharm.exe')) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue
        if ($cmd) { $pycharm = $cmd.Source; break }
    }
    if (-not $pycharm) {
        $roots = @((Join-Path $env:ProgramFiles 'JetBrains'),(Join-Path $env:LOCALAPPDATA 'Programs\PyCharm'),(Join-Path $env:LOCALAPPDATA 'JetBrains\Toolbox\apps\PyCharm'))
        foreach ($r in $roots) {
            if (Test-Path $r) {
                $found = Get-ChildItem -Path $r -Filter 'pycharm64.exe' -File -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
                if ($found) { $pycharm = $found.FullName; break }
            }
        }
    }
    if ($pycharm) { Start-Process -FilePath $pycharm -ArgumentList ('"' + $destination + '"') }
    else { Start-Process -FilePath 'explorer.exe' -ArgumentList ('"' + $destination + '"') }
    Start-Process -FilePath (Join-Path $destination 'index.html')
    Write-Host 'V4.4 ALL-PAGE PHOTO BLEND INSTALLED.' -ForegroundColor Green
    Write-Host ('Project location: ' + $destination) -ForegroundColor Cyan
} catch {
    Write-Host ('INSTALLATION FAILED: ' + $_.Exception.Message) -ForegroundColor Red
} finally {
    Write-Host ''
    Read-Host 'Press ENTER to close' | Out-Null
}
