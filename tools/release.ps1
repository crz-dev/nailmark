# Makes the files of a release out of build\nailmark.exe, in build\release: the setup, which is the program under a name that has it offer to install, and the program by itself.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..").Path; $exe = "$root\build\nailmark.exe"; $dir = "$root\build\release"
& "$PSScriptRoot\imports.ps1"; if ($LASTEXITCODE) { throw 'nailmark.exe needs files that Windows does not have.' }
[void](New-Item -ItemType Directory -Force $dir)
foreach ($name in 'Nailmark-Setup.exe', 'nailmark.exe') { Copy-Item $exe "$dir\$name" -Force }
'version {0}, {1:n0} KB, SHA-256 {2}' -f (Get-Item $exe).VersionInfo.ProductVersion, ((Get-Item $exe).Length / 1KB), (Get-FileHash $exe).Hash.ToLower()
