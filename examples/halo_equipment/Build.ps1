$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    python tools/generate.py
    if ($LASTEXITCODE -ne 0) { throw 'Asset generation failed.' }
    python tools/test.py
    if ($LASTEXITCODE -ne 0) { throw 'Example validation failed.' }
    hemtt build
    if ($LASTEXITCODE -ne 0) { throw 'Example build failed.' }
    $build = Join-Path $PSScriptRoot '.hemttout/build'
    $output = Join-Path $PSScriptRoot 'dist/@Fieldlink_Halo_Example'
    New-Item -ItemType Directory -Force (Join-Path $output 'addons') | Out-Null
    Copy-Item -LiteralPath (Join-Path $build 'addons/ib_halo_main.pbo') -Destination (Join-Path $output 'addons/ib_halo_main.pbo') -Force
    foreach ($file in @('mod.cpp', 'README.md', 'NOTICE.md', 'LICENSE', 'TABLET-SOURCE.txt', 'VALIDATION.md')) {
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot $file) -Destination (Join-Path $output $file) -Force
    }
    $zip = Join-Path $PSScriptRoot 'dist/Fieldlink-Halo-Example-0.1.0.1.zip'
    Compress-Archive -LiteralPath $output -DestinationPath $zip -Force
    Write-Output "Built local example: $zip"
} finally { Pop-Location }
