$ErrorActionPreference = 'Stop'
try {
    Write-Host ''
    Write-Host 'BAKER KIRYOWA PHOTOGRAPHY - MOBILE V4.3' -ForegroundColor Cyan
    Write-Host '========================================' -ForegroundColor DarkGray

    $source = $PSScriptRoot
    if (-not (Test-Path -LiteralPath (Join-Path $source 'index.html') -PathType Leaf)) {
        $nested = Join-Path $PSScriptRoot 'Baker_Kiryowa_Portfolio_V4'
        if (Test-Path -LiteralPath (Join-Path $nested 'index.html') -PathType Leaf) { $source = $nested }
        else { throw 'Project files were not found. Extract the complete ZIP before running this installer.' }
    }

    $required = @('index.html','styles.css','script.js','assets\images\hero-baker-camera-panel-blend.webp')
    foreach ($relative in $required) {
        if (-not (Test-Path -LiteralPath (Join-Path $source $relative) -PathType Leaf)) {
            throw ('Required file is missing: ' + $relative)
        }
    }

    $projectsRoot = Join-Path $env:USERPROFILE 'PycharmProjects'
    $destination = Join-Path $projectsRoot 'Baker_Kiryowa_Portfolio_V4'
    New-Item -ItemType Directory -Path $projectsRoot -Force | Out-Null

    if (Test-Path -LiteralPath $destination) {
        $stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
        $backup = $destination + '_backup_' + $stamp
        Write-Host ('Backing up existing project to: ' + $backup) -ForegroundColor Yellow
        Move-Item -LiteralPath $destination -Destination $backup
    }

    New-Item -ItemType Directory -Path $destination -Force | Out-Null
    Get-ChildItem -LiteralPath $source -Force | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $destination -Recurse -Force
    }

    $images = Join-Path $destination 'assets\images'
    $jpgCount = @(Get-ChildItem -LiteralPath $images -Filter '*.jpg' -File).Count
    Write-Host ('Installed original JPG photographs: ' + $jpgCount) -ForegroundColor Green
    Write-Host 'Mobile layout and optimized hero image installed.' -ForegroundColor Green

    $pycharm = $null
    foreach ($name in @('pycharm64.exe','pycharm.exe')) {
        $command = Get-Command $name -ErrorAction SilentlyContinue
        if ($command) { $pycharm = $command.Source; break }
    }
    if (-not $pycharm) {
        $roots = @(
            (Join-Path $env:ProgramFiles 'JetBrains'),
            (Join-Path $env:LOCALAPPDATA 'Programs\PyCharm'),
            (Join-Path $env:LOCALAPPDATA 'JetBrains\Toolbox\apps\PyCharm')
        )
        foreach ($rootPath in $roots) {
            if (Test-Path -LiteralPath $rootPath) {
                $found = Get-ChildItem -Path $rootPath -Filter 'pycharm64.exe' -File -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
                if ($found) { $pycharm = $found.FullName; break }
            }
        }
    }

    if ($pycharm) {
        Write-Host 'Opening project in PyCharm...' -ForegroundColor Cyan
        Start-Process -FilePath $pycharm -ArgumentList ('"' + $destination + '"')
    } else {
        Write-Host 'PyCharm was not detected. Opening the project folder.' -ForegroundColor Yellow
        Start-Process -FilePath 'explorer.exe' -ArgumentList ('"' + $destination + '"')
    }

    Write-Host 'Opening website in the default browser...' -ForegroundColor Cyan
    Start-Process -FilePath (Join-Path $destination 'index.html')
    Write-Host ''
    Write-Host 'MOBILE V4.3 INSTALLATION COMPLETED.' -ForegroundColor Green
    Write-Host ('Project location: ' + $destination) -ForegroundColor White
} catch {
    Write-Host ''
    Write-Host ('INSTALLATION FAILED: ' + $_.Exception.Message) -ForegroundColor Red
} finally {
    Write-Host ''
    Read-Host 'Press Enter to close' | Out-Null
}
