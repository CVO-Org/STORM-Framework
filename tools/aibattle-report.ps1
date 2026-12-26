<#
.SYNOPSIS
    Makes a table of the AI battles (.hemtt\missions\aibattle.VR) from the RPT: how well does the AI see and hit in a storm?

.DESCRIPTION
    The mission writes one line per battle:
      [storm][aibattle] battle|{"run":"B20261225T010203","condition":"both","intensity":0.5,"outcome":"undecided",...}
    This script reads every RPT given (default: the ones tools\aibattle.ps1 has saved in .hemttout\aibattle\rpt, and all in
    %LOCALAPPDATA%\Arma 3) and takes the newest run. -Run or -All put several runs together.
    The battles of a pass that was stopped are left out: only its quickest ones got to their end.
    Each row is one condition at one intensity:
      Undecided   battles stopped by the time limit or because nobody fired. They count in every other column too
      Noticed     median time and distance at which a side noticed the enemy, and how many sides ever did
      FirstShot   median time until a side fired
      Hits        hits of all battles / shots of all battles, and the lowest and highest battle
      Shots/out   shots of all battles / soldiers out of all battles
    Distances are measured to the target of the shooter at the moment of the shot.

    Output: .hemttout\aibattle\aibattle-<date>.md (tables) and aibattle-<date>.csv (one row per battle).

.EXAMPLE
    .\tools\aibattle-report.ps1
    .\tools\aibattle-report.ps1 -Run B20261225T010203,B20261226T010203
    .\tools\aibattle-report.ps1 -All
    .\tools\aibattle-report.ps1 C:\rpts\arma3_x64_2026-12-25_01-02-03.rpt
#>
param(
    # RPT files or folders (all *.rpt inside). Default: .hemttout\aibattle\rpt and %LOCALAPPDATA%\Arma 3.
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string[]] $Path = @(),
    # Only these runs, put together (the id in the lines, e.g. B20261225T010203).
    [string[]] $Run = @(),
    # All runs put together instead of the newest.
    [switch] $All,
    # No report, only the finished passes as objects, for tools\aibattle.ps1.
    [switch] $ListPasses,
    # Where to write the files. Default: .hemttout\aibattle in the repository.
    [string] $OutDir = ''
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
if (-not $Path) { $Path = @((Join-Path $repo '.hemttout\aibattle\rpt'), (Join-Path $env:LOCALAPPDATA 'Arma 3')) | Where-Object { Test-Path $_ } }
if (-not $OutDir) { $OutDir = Join-Path $repo '.hemttout\aibattle' }
$inv = [System.Globalization.CultureInfo]::InvariantCulture

$files = foreach ($p in $Path) {
    if (Test-Path $p -PathType Container) { Get-ChildItem $p -Filter *.rpt | Sort-Object LastWriteTime }
    elseif (Test-Path $p) { Get-Item $p }
    else { Write-Warning "Not found: $p" }
}
# a saved RPT can still be in the folder of the game too
$files = @($files | Group-Object Name | ForEach-Object { $_.Group[0] })
if (-not $files) { Write-Host 'No RPT found.' -ForegroundColor Red; exit 1 }

function Read-Lines([string] $file) {
    # the game may still be writing this file
    $stream = [System.IO.File]::Open($file, 'Open', 'Read', 'ReadWrite')
    $reader = New-Object System.IO.StreamReader($stream, [System.Text.Encoding]::UTF8)
    try { while ($null -ne ($line = $reader.ReadLine())) { $line } } finally { $reader.Dispose() }
}

$prefix = '[storm][aibattle] '
$battles = New-Object System.Collections.Generic.List[object]
$notes = New-Object System.Collections.Generic.List[object]
$starts = @{}
$passInfo = [ordered]@{}
$finished = @{}
$broken = 0

foreach ($file in $files) {
    foreach ($line in (Read-Lines $file.FullName)) {
        $at = $line.IndexOf($prefix)
        if ($at -lt 0) { continue }
        $kind, $rest = $line.Substring($at + $prefix.Length) -split '\|', 2
        if ($kind -eq 'battle') {
            try { $battles.Add(($rest | ConvertFrom-Json)) }
            catch { $broken++; Write-Warning "Unreadable battle in $($file.Name): $($_.Exception.Message)" }
            continue
        }
        $id, $text = $rest -split '\|', 2
        switch ($kind) {
            'start' { $starts[$id] = $text -split '\|' }
            'done' { $finished[$id] = $true }
            { $_ -in 'warning', 'pass', 'passDone' } { $notes.Add([pscustomobject]@{ run = $id; kind = $kind; text = $text }) }
            'pass' {
                $values = $text -split '\|'
                $passInfo["$id|$($values[0])"] = [pscustomobject]@{
                    run = $id; pass = [int]$values[0]; condition = $values[1]; intensity = [double]::Parse(($values[2] -replace '^intensity '), $inv)
                    battles = 0; finished = $false; rules = ''; preset = ($values | Select-Object -Skip 3) -join ', '
                }
            }
            'passDone' {
                $key = "$id|$(($text -split '\|')[0])"
                if ($passInfo.Contains($key)) { $passInfo[$key].finished = $true }
            }
        }
    }
}
function Get-Rules($id) { if ($starts[$id]) { ($starts[$id] | Where-Object { $_ -match '^(timeLimit|silence|skill|classes|ace) ' }) -join ', ' } }
foreach ($b in $battles) { $key = "$($b.run)|$($b.pass)"; if ($passInfo.Contains($key)) { $passInfo[$key].battles++ } }
foreach ($p in $passInfo.Values) { $p.rules = Get-Rules $p.run }
if ($ListPasses) { $passInfo.Values | Where-Object finished; exit 0 }

# the ids are times, so the last one is the newest
if ($Run) { $runs = $Run }
else {
    $runs = @($battles | ForEach-Object { $_.run } | Sort-Object -Unique)
    if (-not $All) { $runs = @($runs | Select-Object -Last 1) }
}
$list = @($battles | Where-Object { $runs -contains $_.run })
$isFinished = { $key = "$($_.run)|$($_.pass)"; $passInfo.Contains($key) -and $passInfo[$key].finished }
$stopped = @($list | Where-Object { -not (& $isFinished) })
$list = @($list | Where-Object $isFinished)
if (-not $list) { Write-Host "No battles of a finished pass found in $($files.Count) RPT(s)." -ForegroundColor Yellow; exit 1 }

# runs with other rules can't be compared
$rules = @($runs | ForEach-Object { Get-Rules $_ } | Where-Object { $_ } | Sort-Object -Unique)
if ($rules.Count -gt 1) { Write-Warning "These runs had different rules: $($rules -join ' / ')" }
$classes = @(25, 50, 100, 200)
$classLine = $runs | Where-Object { $starts[$_] } | ForEach-Object { $starts[$_] } | Where-Object { $_ -match '^classes \[(.*)\]$' } | Select-Object -Last 1
if ($classLine -and $classLine -match '\[(.*)\]') { $classes = @($Matches[1] -split ',' | ForEach-Object { [int]$_ }) }
$from = 0
$classNames = @(foreach ($c in $classes) { "$from-$c m"; $from = $c }) + @("over $from m")

function Get-Sum($values) { [double](@($values) | Measure-Object -Sum).Sum }
function Get-Median($values) {
    $sorted = @($values | Sort-Object)
    if (-not $sorted) { return $null }
    $middle = [int][math]::Floor($sorted.Count / 2)
    if ($sorted.Count % 2) { $sorted[$middle] } else { ($sorted[$middle - 1] + $sorted[$middle]) / 2 }
}
function Format-Number($value, $digits = 0, $unit = '') { if ($null -eq $value) { '-' } else { ([math]::Round([double]$value, $digits)).ToString("F$digits", $inv) + $unit } }
function Get-Rate($part, $all) { if ($all -gt 0) { 100 * $part / $all } else { $null } }

function Get-Row($group, $label) {
    $n = $group.Count
    $sides = 2 * $n
    $noticed = @($group | ForEach-Object { $_.noticed[0][0]; $_.noticed[1][0] } | Where-Object { $_ -ge 0 })
    $noticedAt = @($group | ForEach-Object { foreach ($s in 0, 1) { if ($_.noticed[$s][0] -ge 0) { $_.noticed[$s][1] } } })
    $firstShots = @($group | ForEach-Object { $_.firstShot } | Where-Object { $_ -ge 0 })
    $shots = Get-Sum ($group | ForEach-Object { $_.shots })
    $hits = Get-Sum ($group | ForEach-Object { $_.hits })
    $out = Get-Sum ($group | ForEach-Object { $_.out })
    $rates = @($group | ForEach-Object { Get-Rate (Get-Sum $_.hits) (Get-Sum $_.shots) } | Where-Object { $null -ne $_ } | Sort-Object)
    $spread = if ($rates) { " ($(Format-Number $rates[0])-$(Format-Number $rates[-1]))" } else { '' }
    $west = @($group | Where-Object outcome -eq 'west').Count
    $east = @($group | Where-Object outcome -eq 'east').Count
    $undecided = @($group | Where-Object outcome -eq 'undecided').Count
    [pscustomobject][ordered]@{
        'Storm'          = $label
        'Battles'        = $n
        'West:East'      = "${west}:$east"
        'Undecided'      = $undecided
        'Duration'       = Format-Number (Get-Median ($group | ForEach-Object { $_.duration })) 0 ' s'
        'Noticed after'  = Format-Number (Get-Median $noticed) 0 ' s'
        'Noticed at'     = Format-Number (Get-Median $noticedAt) 0 ' m'
        'Sides noticed'  = "$($noticed.Count)/$sides"
        'First shot'     = Format-Number (Get-Median $firstShots) 0 ' s'
        'Shots'          = Format-Number ($shots / $n)
        'Hits'           = (Format-Number (Get-Rate $hits $shots) 1 ' %') + $spread
        'Out per side'   = Format-Number ($out / $sides) 1
        'Shots/out'      = if ($out) { Format-Number ($shots / $out) } else { '-' }
    }
}
function Get-DistanceRow($group, $label) {
    $row = [ordered]@{ 'Storm' = $label }
    for ($i = 0; $i -lt $classNames.Count; $i++) {
        $shots = Get-Sum ($group | ForEach-Object { $_.distances[$i][0] })
        $hits = Get-Sum ($group | ForEach-Object { $_.distances[$i][1] })
        $row[$classNames[$i]] = if ($shots) { "$(Format-Number (Get-Rate $hits $shots) 1 ' %') of $shots" } else { '-' }
    }
    [pscustomobject]$row
}
function Add-Table($md, $rows) {
    $names = @($rows[0].PSObject.Properties.Name)
    [void]$md.AppendLine("| $($names -join ' | ') |")
    [void]$md.AppendLine('|' + ('---|' * $names.Count))
    foreach ($row in $rows) { [void]$md.AppendLine("| $(($names | ForEach-Object { $row.$_ }) -join ' | ') |") }
    [void]$md.AppendLine()
}

$titles = [ordered]@{ clear = 'clear'; skill = 'skills only'; fog = 'fog only'; both = 'fog and skills' }
$rows = @()
$distanceRows = @()
foreach ($condition in $titles.Keys) {
    foreach ($group in @($list | Where-Object condition -eq $condition | Group-Object { [double]$_.intensity } | Sort-Object { [double]$_.Group[0].intensity })) {
        $label = if ($condition -eq 'clear') { 'clear (0 %)' } else { "$($titles[$condition]) $(Format-Number (100 * $group.Group[0].intensity)) %" }
        $rows += Get-Row $group.Group $label
        $distanceRows += Get-DistanceRow $group.Group $label
    }
}

# a condition that ran in several passes: how far apart are they? That is the spread of chance
$repeats = @(foreach ($group in ($list | Group-Object condition, { [double]$_.intensity })) {
    $passes = @($group.Group | Group-Object run, pass)
    if ($passes.Count -lt 2) { continue }
    foreach ($pass in $passes) {
        $first = $pass.Group[0]
        Get-Row $pass.Group "$($titles[$first.condition]) $(Format-Number (100 * $first.intensity)) %, pass $($first.pass)$(if (@($runs).Count -gt 1) { " of $($first.run)" })"
    }
})

# west starts in the south unless swapped
$south = @($list | Where-Object { ($_.outcome -eq 'west' -and -not $_.swapped) -or ($_.outcome -eq 'east' -and $_.swapped) }).Count
$north = @($list | Where-Object { ($_.outcome -eq 'east' -and -not $_.swapped) -or ($_.outcome -eq 'west' -and $_.swapped) }).Count
$fairness = "Won from the south: $south, from the north: $north. Hits on the own side: $(Get-Sum ($list | ForEach-Object { $_.friendlyHits }))."

$warnings = @($notes | Where-Object { $_.kind -eq 'warning' -and $runs -contains $_.run } | ForEach-Object { "$($_.run): $($_.text)" })
foreach ($r in $runs) { if (-not $finished[$r]) { $warnings += "${r}: the run did not finish, passes are missing" } }
foreach ($group in ($stopped | Group-Object run, pass)) {
    $first = $group.Group[0]
    $warnings += "$($first.run): pass $($first.pass) ($($titles[$first.condition]) $(Format-Number (100 * $first.intensity)) %) was stopped, its $($group.Count) finished battle(s) are left out"
}
# the skills and the fog of a pass come from the presets of the mod
foreach ($group in ($passInfo.Values | Where-Object { $_.finished -and $runs -contains $_.run } | Group-Object condition, intensity)) {
    $presets = @($group.Group | ForEach-Object { $_.preset } | Sort-Object -Unique)
    if ($presets.Count -gt 1) { $warnings += "$($titles[$group.Group[0].condition]) $(Format-Number (100 * $group.Group[0].intensity)) %: the presets have changed between the runs: $($presets -join ' / ')" }
}

# --- console
$rows | Format-Table -Property * -AutoSize | Out-String -Width 220 | Write-Host
Write-Host 'Hit rate by distance (of all shots at this distance)'
$distanceRows | Format-Table -Property * -AutoSize | Out-String -Width 220 | Write-Host
if ($repeats) { Write-Host 'The same condition in several passes'; $repeats | Format-Table -Property * -AutoSize | Out-String -Width 220 | Write-Host }
Write-Host $fairness
foreach ($w in $warnings) { Write-Warning $w }

# --- files
New-Item -ItemType Directory -Force $OutDir | Out-Null
$stamp = Get-Date -Format 'yyyy-MM-dd_HHmmss'
$md = New-Object System.Text.StringBuilder
[void]$md.AppendLine("# AI battles $stamp")
[void]$md.AppendLine()
[void]$md.AppendLine("$($list.Count) battles of the run(s) $($runs -join ', '). Rules: $($rules -join ' / ').")
[void]$md.AppendLine('Times and distances are medians. Hits: all battles together, in brackets the lowest and highest battle.')
[void]$md.AppendLine()
Add-Table $md $rows
[void]$md.AppendLine('## Hit rate by distance')
[void]$md.AppendLine()
Add-Table $md $distanceRows
if ($repeats) {
    [void]$md.AppendLine('## The same condition in several passes')
    [void]$md.AppendLine()
    Add-Table $md $repeats
}
[void]$md.AppendLine('## Checks')
[void]$md.AppendLine()
[void]$md.AppendLine("- $fairness")
foreach ($w in $warnings) { [void]$md.AppendLine("- Warning: $w") }
foreach ($p in ($notes | Where-Object { $_.kind -ne 'warning' -and $runs -contains $_.run })) { [void]$md.AppendLine("- $($p.run) $($p.kind): $($p.text -replace '\|', ', ')") }

$mdPath = Join-Path $OutDir "aibattle-$stamp.md"
[System.IO.File]::WriteAllText($mdPath, $md.ToString(), (New-Object System.Text.UTF8Encoding $false))

$csv = foreach ($b in $list) {
    $row = [ordered]@{
        run = $b.run; pass = $b.pass; condition = $b.condition; intensity = $b.intensity; battle = $b.battle; swapped = $b.swapped
        outcome = $b.outcome; reason = $b.reason; duration = $b.duration
    }
    foreach ($s in 0, 1) {
        $side = @('west', 'east')[$s]
        $row["${side}Men"] = $b.men[$s]
        # never: empty
        $row["${side}NoticedAfter"] = if ($b.noticed[$s][0] -ge 0) { $b.noticed[$s][0] }
        $row["${side}NoticedAt"] = if ($b.noticed[$s][0] -ge 0) { $b.noticed[$s][1] }
        $row["${side}FirstShot"] = if ($b.firstShot[$s] -ge 0) { $b.firstShot[$s] }
        $row["${side}Shots"] = $b.shots[$s]
        $row["${side}Hits"] = $b.hits[$s]
        $row["${side}Out"] = $b.out[$s]
    }
    $row['friendlyHits'] = $b.friendlyHits
    for ($i = 0; $i -lt $classNames.Count; $i++) {
        $row["shots $($classNames[$i])"] = $b.distances[$i][0]
        $row["hits $($classNames[$i])"] = $b.distances[$i][1]
    }
    [pscustomobject]$row
}
$csvPath = Join-Path $OutDir "aibattle-$stamp.csv"
$csv | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "Report: $mdPath"
Write-Host "CSV:    $csvPath"
if ($broken) { exit 1 }
exit 0
