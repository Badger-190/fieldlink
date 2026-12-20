param([switch]$Test,[switch]$NoStage,[string]$MusicTestFolder="",[string]$BroadcastTestFolder="")
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
$vs = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
if (!$vs) { throw 'Visual Studio C++ x64 tools are required.' }
$toolVersion = (Get-Content (Join-Path $vs 'VC\Auxiliary\Build\Microsoft.VCToolsVersion.default.txt')).Trim()
$vc = Join-Path $vs "VC\Tools\MSVC\$toolVersion"
$sdk = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows Kits\Installed Roots').KitsRoot10
$sdkVersion = (Get-ChildItem (Join-Path $sdk 'Include') -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'um\Windows.h') } | Sort-Object { [version]$_.Name } -Descending | Select-Object -First 1).Name
if (!$sdkVersion) { throw 'A Windows SDK is required.' }
$out = Join-Path $projectRoot 'work\native'
New-Item -ItemType Directory -Path $out -Force | Out-Null
$compiler = Join-Path $vc 'bin\Hostx64\x64\cl.exe'
$includes = @("/I$vc\include", "/I$sdk\Include\$sdkVersion\ucrt", "/I$sdk\Include\$sdkVersion\shared", "/I$sdk\Include\$sdkVersion\um", "/I$sdk\Include\$sdkVersion\winrt")
$link = @('/link', "/LIBPATH:$vc\lib\x64", "/LIBPATH:$sdk\Lib\$sdkVersion\ucrt\x64", "/LIBPATH:$sdk\Lib\$sdkVersion\um\x64", 'kernel32.lib', 'user32.lib', 'winmm.lib', 'ws2_32.lib', 'bcrypt.lib', 'crypt32.lib', 'ole32.lib', 'mfplat.lib', 'mfreadwrite.lib', 'mfuuid.lib', 'mmdevapi.lib', 'oleaut32.lib', 'uuid.lib')
$common = @('/nologo', '/TP', '/std:c++20', '/EHsc', '/O2', '/W4', '/MT', '/DNOMINMAX', '/DWIN32_LEAN_AND_MEAN') + $includes
if ($Test -or $MusicTestFolder -or $BroadcastTestFolder) {
    & $compiler @common (Join-Path $projectRoot 'addons\voice\native\tests.cc') "/Fo$out\tests.obj" "/Fe$out\fieldlink-tests.exe" @link
    if ($LASTEXITCODE -ne 0) { throw 'Native test compilation failed.' }
    if ($BroadcastTestFolder) { & (Join-Path $out 'fieldlink-tests.exe') --broadcast $BroadcastTestFolder } elseif ($MusicTestFolder) { & (Join-Path $out 'fieldlink-tests.exe') --music $MusicTestFolder } else { & (Join-Path $out 'fieldlink-tests.exe') }
    if ($LASTEXITCODE -ne 0) { throw 'Native tests failed.' }
}
& $compiler @common /LD (Join-Path $projectRoot 'addons\voice\native\fieldlink.cc') "/Fo$out\fieldlink.obj" "/Fe$out\fieldlink_x64.dll" @link
if ($LASTEXITCODE -ne 0) { throw 'Native extension compilation failed.' }
& $compiler @common (Join-Path $projectRoot 'addons\voice\native\audio_host.cc') "/Fo$out\audio_host.obj" "/Fe$out\FieldlinkAudioHost.exe" @link 'mmdevapi.lib'
if ($LASTEXITCODE -ne 0) { throw 'Audio host compilation failed.' }
if ($NoStage) { Write-Output "Native build validated in work/native; packaged and staged DLLs unchanged."; return }
Copy-Item -LiteralPath (Join-Path $out 'fieldlink_x64.dll') -Destination (Join-Path $projectRoot 'include\fieldlink_x64.dll') -Force
Copy-Item -LiteralPath (Join-Path $out 'FieldlinkAudioHost.exe') -Destination (Join-Path $projectRoot 'include\FieldlinkAudioHost.exe') -Force
Write-Output 'Fieldlink x64 extension staged. Run hemtt build to package it.'
