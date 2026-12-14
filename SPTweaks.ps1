# Silver Palace Graphics Tweaks: installs a preset into the game's Engine.ini, or removes it.
# Only edits Saved\Config\WindowsClient\Engine.ini. No game files, no DLLs, nothing injected.
param(
    [string]$Preset = '',
    [switch]$Uninstall,
    [string]$GameDir = ''
)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$begin = '; >>> SP-Graphics-Tweaks (do not edit this block by hand; run Uninstall to remove)'
$end = '; <<< SP-Graphics-Tweaks'
$rel = 'SilverPalace\Saved\Config\WindowsClient'

function Find-GameDirs {
    $found = New-Object System.Collections.Generic.List[string]
    # 1) the tweak folder is inside the game folder
    $p = $here
    while ($p) {
        if (Test-Path (Join-Path $p 'SilverPalace\Binaries')) { $found.Add($p) }
        $p = Split-Path -Parent $p
    }
    # 2) installed programs (official launcher)
    $keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
            'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
            'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    foreach ($k in $keys) {
        Get-ItemProperty $k -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -match 'Silver\s*Palace' -and $_.InstallLocation } |
            ForEach-Object { $found.Add($_.InstallLocation.TrimEnd('\')) }
    }
    # 3) Epic Games Store
    $man = "$env:ProgramData\Epic\EpicGamesLauncher\Data\Manifests"
    if (Test-Path $man) {
        Get-ChildItem $man -Filter *.item | ForEach-Object {
            try { $j = Get-Content $_.FullName -Raw | ConvertFrom-Json } catch { return }
            if ($j.DisplayName -match 'Silver\s*Palace' -and $j.InstallLocation) { $found.Add($j.InstallLocation) }
        }
    }
    # 4) usual folders on every drive
    foreach ($d in (Get-PSDrive -PSProvider FileSystem).Root) {
        foreach ($sub in 'SilverPalaceGamesGlobal\Silver Palace', 'Silver Palace', 'Games\Silver Palace',
                         'Program Files\Silver Palace', 'Program Files\Epic Games\SilverPalace', 'Epic Games\SilverPalace') {
            $c = Join-Path $d $sub
            if (Test-Path (Join-Path $c 'SilverPalace')) { $found.Add($c) }
        }
    }
    # keep only real game folders, without repeats
    $found | Where-Object { Test-Path (Join-Path $_ 'SilverPalace') } | Select-Object -Unique
}

function Remove-Block([string]$text) {
    $pattern = '(?s)\r?\n?' + [regex]::Escape($begin) + '.*?' + [regex]::Escape($end) + '\r?\n?'
    return [regex]::Replace($text, $pattern, "`r`n").TrimEnd() + "`r`n"
}

Write-Host ''
Write-Host '  Silver Palace Graphics Tweaks' -ForegroundColor Cyan
Write-Host '  ----------------------------'

if (Get-Process -Name 'SilverPalaceClient*' -ErrorAction SilentlyContinue) {
    Write-Host '  Close the game first: it rewrites Engine.ini when it exits.' -ForegroundColor Yellow
    exit 1
}

if (-not $GameDir) {
    $dirs = @(Find-GameDirs)
    if ($dirs.Count -eq 1) { $GameDir = $dirs[0] }
    elseif ($dirs.Count -gt 1) {
        for ($i = 0; $i -lt $dirs.Count; $i++) { Write-Host ("  [{0}] {1}" -f ($i + 1), $dirs[$i]) }
        $n = Read-Host '  Which one is your game? Number'
        $GameDir = $dirs[[int]$n - 1]
    } else {
        $GameDir = Read-Host '  Game folder not found. Paste the folder that contains the "SilverPalace" folder'
    }
}
$GameDir = $GameDir.Trim('"', ' ', '\')
$cfgDir = Join-Path $GameDir $rel
if (-not (Test-Path (Join-Path $GameDir 'SilverPalace'))) { Write-Host "  Not a Silver Palace folder: $GameDir" -ForegroundColor Red; exit 1 }
if (-not (Test-Path $cfgDir)) { New-Item -ItemType Directory -Force $cfgDir | Out-Null }
$ini = Join-Path $cfgDir 'Engine.ini'
Write-Host "  Game: $GameDir"

$text = ''
if (Test-Path $ini) { $text = [IO.File]::ReadAllText($ini) }

if ($Uninstall) {
    if ($text -notmatch [regex]::Escape($begin)) { Write-Host '  Nothing to remove: the tweaks are not installed.'; exit 0 }
    [IO.File]::WriteAllText($ini, (Remove-Block $text), (New-Object Text.UTF8Encoding $false))
    Write-Host '  Tweaks removed. Your other Engine.ini settings are kept.' -ForegroundColor Green
    exit 0
}

$presets = Get-ChildItem (Join-Path $here 'presets') -Filter *.ini | Sort-Object Name
if (-not $Preset) {
    for ($i = 0; $i -lt $presets.Count; $i++) {
        $desc = (Get-Content $presets[$i].FullName -TotalCount 1) -replace '^;\s*', ''
        Write-Host ("  [{0}] {1}" -f ($i + 1), $desc)
    }
    $n = Read-Host '  Preset number'
    $file = $presets[[int]$n - 1]
} else {
    $file = $presets | Where-Object { $_.BaseName -eq $Preset } | Select-Object -First 1
    if (-not $file) { Write-Host "  No preset named $Preset" -ForegroundColor Red; exit 1 }
}

# one backup of the untouched file, made the first time only
$bak = "$ini.before-sp-tweaks.bak"
if ((Test-Path $ini) -and -not (Test-Path $bak)) { Copy-Item $ini $bak }

$lines = Get-Content $file.FullName | Where-Object { $_ -and -not $_.StartsWith(';') }
$block = @($begin, "; preset: $($file.BaseName)", '[SystemSettings]') + $lines + @($end)
$new = (Remove-Block $text).TrimEnd() + "`r`n`r`n" + ($block -join "`r`n") + "`r`n"
[IO.File]::WriteAllText($ini, $new.TrimStart(), (New-Object Text.UTF8Encoding $false))
Write-Host "  Installed preset: $($file.BaseName)" -ForegroundColor Green
Write-Host "  Backup of the old file: $bak"
