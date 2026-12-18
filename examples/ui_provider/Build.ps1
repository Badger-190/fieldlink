$ErrorActionPreference = 'Stop'
# Stage only explicit runtime sources. Keep the editable example layout intact.
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$stage = Join-Path $PSScriptRoot '.build'
$addon = Join-Path $stage 'addons/main'
$output = Join-Path $PSScriptRoot 'dist/@Fieldlink_Equipment_Example'
foreach ($directory in @($addon,(Join-Path $stage '.hemtt'),(Join-Path $output 'addons'))) {
    New-Item -ItemType Directory -Force -Path $directory | Out-Null
}
foreach ($file in @('config.cpp','script_component.hpp','instances.hpp','equipment_items.hpp','equipment_objects.hpp','fn_layout.sqf','$PBOPREFIX$')) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $file) -Destination (Join-Path $addon $file) -Force
}
@'
name = "Fieldlink Equipment Example"
prefix = "example_ui_provider"
mainprefix = "ib"
[version]
path = "addons/main/script_macros.hpp"
git_hash = 0
[files]
include = ["mod.cpp"]
'@ | Set-Content -LiteralPath (Join-Path $stage '.hemtt/project.toml')
@'
#define MAJOR 0
#define MINOR 1
#define PATCH 0
#define BUILD 1
'@ | Set-Content -LiteralPath (Join-Path $addon 'script_macros.hpp')
@'
name = "Fieldlink Equipment Example (requires Fieldlink 217+)";
author = "Ironburrow Studios";
tooltip = "Custom radio ranges and inherited equipment";
overview = "2.1 km SR, 12 km LR and inherited Fieldlink equipment. Existing models, independent example addon.";
'@ | Set-Content -LiteralPath (Join-Path $stage 'mod.cpp')
Push-Location $stage
try {
    hemtt build
    if ($LASTEXITCODE -ne 0) { throw 'Example HEMTT build failed.' }
} finally { Pop-Location }
$pbo = Join-Path $stage '.hemttout/build/addons/example_ui_provider_main.pbo'
if (!(Test-Path -LiteralPath $pbo)) { throw "Missing built PBO: $pbo" }
$inspection = (& hemtt utils pbo inspect $pbo 2>&1) -join "`n"
if ($LASTEXITCODE -ne 0 -or $inspection -notmatch 'prefix: ib\\example_ui_provider\\addons\\main(\r?\n|$)') {
    throw 'Example PBO prefix does not match its function paths.'
}
Copy-Item -LiteralPath $pbo -Destination (Join-Path $output 'addons/ib_example_ui_provider.pbo') -Force
Copy-Item -LiteralPath (Join-Path $stage 'mod.cpp') -Destination (Join-Path $output 'mod.cpp') -Force
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TESTING.md') -Destination (Join-Path $output 'TESTING.md') -Force
Copy-Item -LiteralPath (Join-Path $repo 'LICENSE') -Destination (Join-Path $output 'LICENSE') -Force
$zip = Join-Path $PSScriptRoot 'dist/Fieldlink-Equipment-Example-0.1.0.1.zip'
Compress-Archive -LiteralPath $output -DestinationPath $zip -Force
Write-Output "Load local mod folder: $output"
Write-Output "Shareable archive: $zip"
