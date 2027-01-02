<#
.SYNOPSIS
    Checks the rules for the names and the dependencies of the addons, see "Names" in docs\DESIGN.md.

.DESCRIPTION
    core and core_* are engines, fx_* are effects, and main, modules, presets and dev are the rest.
      1. An addon has one of these names.
      2. An effect uses no other effect, and not presets.
      3. An engine uses no effect and not presets, and it has only base classes of effect presets.
      4. An effect and presets have every engine that they use in requiredAddons, and presets every effect.
      5. No file of the repository has a name from before 0.6.6, when the engines were fx_, some effects sfx_,
         and fx_leafabscission was called leaves.
    Comments don't count for 2 to 4. Runs on GitHub too (.github\workflows\validate_addons.yml).
    Exit code 0 when everything fits, 1 otherwise.

.EXAMPLE
    .\tools\check-addons.ps1
#>

$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$problems = New-Object System.Collections.Generic.List[string]

# Strings come first in the pattern, so a // in a string is no comment
$comments = [regex]'(?s)("(?:[^"\r\n]|"")*")|//[^\r\n]*|/\*.*?\*/|<!--.*?-->'

function Get-Code([string]$path) {
    $comments.Replace([IO.File]::ReadAllText($path), '$1')
}

$addons = @(Get-ChildItem (Join-Path $root "addons") -Directory | ForEach-Object { $_.Name } | Sort-Object)
$effects = @($addons | Where-Object { $_ -like "fx_*" })
$engines = @($addons | Where-Object { $_ -like "core_*" })
if ($effects.Count -eq 0 -or $engines.Count -eq 0) { throw "No effects or no engines found in $root\addons" }

foreach ($addon in $addons) {
    if ($addon -cnotmatch '^(core|main|modules|presets|dev|core_[a-z]+|fx_[a-z]+)$') {
        $problems.Add("addons\$addon`: an addon is core_ (engine), fx_ (effect), or one of core, main, modules, presets, dev")
    }

    $isEffect = $addon -like "fx_*"
    $isEngine = $addon -eq "core" -or $addon -like "core_*"
    if (-not ($isEffect -or $isEngine -or $addon -eq "presets")) { continue }

    $folder = Join-Path $root "addons/$addon"
    $required = @()
    $block = [regex]::Match((Get-Code (Join-Path $folder "config.cpp")), '(?s)requiredAddons\[\]\s*=\s*\{(.*?)\}')
    if ($block.Success) { $required = @([regex]::Matches($block.Groups[1].Value, '(?:"storm_|QPVAR\()([a-z_]+)') | ForEach-Object { $_.Groups[1].Value }) }

    # What it uses: storm_fx_wind_..., EGVAR(fx_wind,...), \fx_wind\... and so on
    $others = @($effects + $engines + "presets" | Where-Object { $_ -ne $addon })
    $pattern = [regex]('(?:storm_|\(|\\)(' + ($others -join '|') + ')(?![a-z])')
    $used = @{}
    foreach ($name in $required) { if ($others -contains $name) { $used[$name] = "config.cpp" } }
    foreach ($file in Get-ChildItem $folder -Recurse -File | Where-Object { $_.Extension -in ".sqf", ".hpp", ".cpp", ".xml" }) {
        $code = Get-Code $file.FullName
        foreach ($match in $pattern.Matches($code)) {
            $name = $match.Groups[1].Value
            if (-not $used.ContainsKey($name)) { $used[$name] = $file.FullName.Substring($folder.Length + 1) }
        }
        if ($isEngine -and $code -match '(?s)class\s+CfgStorm_EffectPresets\s*\{.*?\bscope\s*=\s*2') {
            $problems.Add("addons\$addon\$($file.Name): an engine has only base classes of effect presets (scope = 0), the others belong into presets")
        }
    }

    foreach ($name in $used.Keys | Sort-Object) {
        $where = "addons\$addon\$($used[$name])"
        if ($isEffect -and ($name -like "fx_*" -or $name -eq "presets")) {
            $problems.Add("$where`: the effect $addon uses $name, but an effect uses only engines")
        } elseif ($isEngine -and ($name -like "fx_*" -or $name -eq "presets")) {
            $problems.Add("$where`: the engine $addon uses $name, but an engine knows no effect and no preset")
        } elseif (-not $isEngine -and $required -notcontains $name) {
            $problems.Add("$where`: $addon uses $name, but `"storm_$name`" is not in its requiredAddons")
        }
    }
}

# The brackets keep this file from finding itself. Sounds of the game are in a folder Sfx, they are no problem
$old = '[s]fx_[a-z]|(?<![a-z])[f]x_(particle|sound|post|leaves)(?![a-z])|[S]FX [A-Z]'
Push-Location $root
try { $files = @(git -c core.quotepath=off ls-files --cached --others --exclude-standard) } finally { Pop-Location }
if ($files.Count -eq 0) { throw "git lists no files in $root" }
foreach ($file in $files) {
    if ($file -cmatch $old) { $problems.Add("$file`: old name in the path") }
    if ($file -match '\.(paa|png|jpe?g|ogg|wss|wav|p3d|blend|psd|zip)$') { continue }
    $path = Join-Path $root $file
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { continue }
    $number = 0
    foreach ($line in [IO.File]::ReadAllLines($path)) {
        $number++
        if ($line -cmatch $old) { $problems.Add("$file`:$number`: old name `"$($Matches[0])`"") }
    }
}

if ($problems.Count -gt 0) {
    $problems | ForEach-Object { Write-Host $_ -ForegroundColor Red }
    Write-Host "$($problems.Count) problem(s), see Names in docs\DESIGN.md" -ForegroundColor Red
    exit 1
}
Write-Host "Addons OK: $($engines.Count + 1) engines, $($effects.Count) effects, $($files.Count) files without old names" -ForegroundColor Green
exit 0
