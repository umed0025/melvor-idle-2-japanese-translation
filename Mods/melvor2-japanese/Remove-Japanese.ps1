param([Parameter(Mandatory)][string]$GameDirectory)

$ErrorActionPreference = 'Stop'
$GameDirectory = [IO.Path]::GetFullPath($GameDirectory)
$exe = Join-Path $GameDirectory 'Melvor2.exe'
if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) {
    throw "Game executable not found: $exe"
}
if (Get-Process -Name Melvor2 -ErrorAction SilentlyContinue) {
    throw 'Close Melvor Idle 2 before removing the Japanese patch.'
}

$modsDirectory = Join-Path $GameDirectory 'Mods'
$patchDirectory = Join-Path $modsDirectory 'melvor2-japanese'
if (Test-Path -LiteralPath $patchDirectory) {
    foreach ($path in @($GameDirectory, $modsDirectory, $patchDirectory)) {
        $item = Get-Item -LiteralPath $path -Force
        if (-not $item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Unexpected directory or link: $path"
        }
    }
    $resolvedPatch = (Resolve-Path -LiteralPath $patchDirectory).ProviderPath
    if ($resolvedPatch -ine $patchDirectory -or $PSScriptRoot -ine $resolvedPatch) {
        throw "Unexpected patch directory: $resolvedPatch"
    }
    $patchFiles = @(Get-ChildItem -LiteralPath $resolvedPatch -Force)
    if ($patchFiles | Where-Object { $_.PSIsContainer -or ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) }) {
        throw "Unexpected directory or link inside the patch directory: $resolvedPatch"
    }
}

$config = Join-Path $GameDirectory 'override.cfg'
if (Test-Path -LiteralPath $config) {
    $file = Get-Item -LiteralPath $config -Force
    if ($file.PSIsContainer -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Unexpected configuration file or link: $config"
    }
}
$utf8 = [Text.UTF8Encoding]::new($false, $true)
$marker = '(?ms)^; BEGIN codex-melvor-ja\r?\n.*?^; END codex-melvor-ja\r?\n?'
$icuData = Join-Path $GameDirectory 'icudt_godot.dat'
# Line break data that patches up to buildid 27435141 put next to Melvor2.exe. The game now ships its own copy inside the PCK.
$icuDataHash = 'ad26c9eaa11dc41a225407fd5b9e5ea6c94c3b3ac0d4162ada6f5aef9e55a84f'
if (Test-Path -LiteralPath $config) {
    $original = [IO.File]::ReadAllText($config, $utf8)
    $blocks = [regex]::Matches($original, $marker)
    $remaining = [regex]::Replace($original, $marker, '')
    if ($blocks.Count -gt 1 -or $remaining -match '(?m)^; (BEGIN|END) codex-melvor-ja') {
        throw "Invalid Japanese patch markers. See README-Japanese.md in the ZIP: $config"
    }
}
# Delete the line break data only when it is the file an earlier patch installed.
if (Test-Path -LiteralPath $icuData) {
    $file = Get-Item -LiteralPath $icuData -Force
    if ($file.PSIsContainer -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Unexpected line break data file or link: $icuData"
    }
}
if (Test-Path -LiteralPath $config) {
    if ($blocks.Count -eq 1) {
        if (-not [string]::IsNullOrWhiteSpace($remaining)) {
            [IO.File]::WriteAllText($config, $remaining, $utf8)
        } else {
            Remove-Item -LiteralPath $config
        }
    }
}

if (Test-Path -LiteralPath $patchDirectory) {
    foreach ($file in $patchFiles) {
        Remove-Item -LiteralPath $file.FullName -Force
    }
    [IO.Directory]::Delete($resolvedPatch)
}
if (Test-Path -LiteralPath $icuData) {
    if ((Get-FileHash -LiteralPath $icuData -Algorithm SHA256).Hash -ieq $icuDataHash) {
        Remove-Item -LiteralPath $icuData -Force
    } else {
        Write-Output "Kept icudt_godot.dat because it differs from the file earlier patches installed."
    }
}
Write-Output 'Japanese patch removed. You can delete Remove-Japanese.cmd.'
