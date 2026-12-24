<#
.SYNOPSIS
    Makes a table of the storm ratings of the feedback mission (.hemtt\missions\feedback.Altis) from the RPT.

.DESCRIPTION
    The mission writes one line per rating:
      [storm][feedback] rating|{"round":"R20261223T010203","preset":"storm_presets_Sandstorm","overall":3,...}
    This script reads every RPT given (default: all RPTs in %LOCALAPPDATA%\Arma 3), keeps the newest rating of each storm
    preset and prints them, the worst first. Storms that were skipped or never rated are listed below the table.
    Rounds of the self test (tools\autotest.ps1 -Mission feedback) are left out unless -IncludeSelfTest is given.

    Output: .hemttout\feedback\feedback-<date>.md (table, notes per storm) and feedback-<date>.csv (one row per effect).

.EXAMPLE
    .\tools\feedback-report.ps1
    .\tools\feedback-report.ps1 -Round R20261223T010203
    .\tools\feedback-report.ps1 -All                       every rating, not only the newest per storm
    .\tools\feedback-report.ps1 C:\rpts\arma3_x64_2026-12-23_01-02-03.rpt
#>
param(
    # RPT files or folders (all *.rpt inside). Default: %LOCALAPPDATA%\Arma 3.
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string[]] $Path = @(),
    # Only the ratings of these rounds (the id in the lines, e.g. R20261223T010203).
    [string[]] $Round = @(),
    # Every rating instead of the newest per storm.
    [switch] $All,
    # Also the ratings of self tests.
    [switch] $IncludeSelfTest,
    # Where to write the files. Default: .hemttout\feedback in the repository.
    [string] $OutDir = ''
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
if (-not $Path) { $Path = @(Join-Path $env:LOCALAPPDATA 'Arma 3') }
if (-not $OutDir) { $OutDir = Join-Path $repo '.hemttout\feedback' }

$files = foreach ($p in $Path) {
    if (Test-Path $p -PathType Container) { Get-ChildItem $p -Filter *.rpt | Sort-Object LastWriteTime }
    elseif (Test-Path $p) { Get-Item $p }
    else { Write-Warning "Not found: $p" }
}
if (-not $files) { Write-Host 'No RPT found.' -ForegroundColor Red; exit 1 }

$prefix = '[storm][feedback] '
$ratings = New-Object System.Collections.Generic.List[object]
$skipped = @{}
$selfTestRounds = @{}
$broken = 0

foreach ($file in $files) {
    foreach ($line in [System.IO.File]::ReadLines($file.FullName, [System.Text.Encoding]::UTF8)) {
        $at = $line.IndexOf($prefix)
        if ($at -lt 0) { continue }
        $parts = $line.Substring($at + $prefix.Length) -split '\|', 2
        switch ($parts[0]) {
            'start' {
                $values = $parts[1] -split '\|'
                if ($values -contains 'selftest true') { $selfTestRounds[$values[0]] = $true }
            }
            'skip' {
                $values = $parts[1] -split '\|'
                $skipped[$values[1].ToLower()] = $values[0]
            }
            'rating' {
                try {
                    $rating = $parts[1] | ConvertFrom-Json
                    $rating | Add-Member -NotePropertyName rpt -NotePropertyValue $file.Name
                    $ratings.Add($rating)
                } catch {
                    $broken++
                    Write-Warning "Unreadable rating in $($file.Name): $($_.Exception.Message)"
                }
            }
        }
    }
}

$list = @($ratings | Where-Object {
    ($IncludeSelfTest -or -not $selfTestRounds.ContainsKey($_.round)) -and (-not $Round -or $Round -contains $_.round)
})
if (-not $list) { Write-Host "No ratings found in $($files.Count) RPT(s)." -ForegroundColor Yellow; exit 1 }

if (-not $All) {
    $list = @($list | Group-Object { $_.preset.ToLower() } | ForEach-Object { $_.Group | Sort-Object time | Select-Object -Last 1 })
}
# the worst first, storms without an overall rating at the end
$list = @($list | Sort-Object @{ Expression = { if ($null -eq $_.overall) { 99 } else { $_.overall } } }, preset)

function Format-Value($value) { if ($null -eq $value) { '-' } else { "$value" } }
function Format-TooMuch($value) { if ($null -eq $value) { '-' } elseif ($value -eq 0) { 'never' } else { "$value %" } }
function Get-Effects($rating) { if ($rating.effects) { @($rating.effects.PSObject.Properties) } else { @() } }

# --- console
$table = $list | ForEach-Object {
    $rating = $_
    $effects = (Get-Effects $rating | ForEach-Object {
        $e = $_.Value
        $impression = if ($e.impression) { " $($e.impression)" } else { '' }
        if ($null -ne $e.rating -or $e.impression) { "$($_.Name) $(Format-Value $e.rating)$impression" }
    }) -join ', '
    [pscustomobject]@{
        Storm    = $rating.displayName
        Overall  = Format-Value $rating.overall
        TooMuch  = Format-TooMuch $rating.tooMuchFrom
        Effects  = $effects
        Notes    = $rating.notes
    }
}
$table | Format-Table -AutoSize -Wrap | Out-String -Width 220 | Write-Host

# --- files
New-Item -ItemType Directory -Force $OutDir | Out-Null
$stamp = Get-Date -Format 'yyyy-MM-dd_HHmmss'
$md = New-Object System.Text.StringBuilder
[void]$md.AppendLine("# Storm ratings $stamp")
[void]$md.AppendLine()
[void]$md.AppendLine("$($list.Count) ratings from $($files.Count) RPT(s)$(if ($All) { ', all of them' } else { ', the newest per storm' }). The worst first.")
[void]$md.AppendLine()
[void]$md.AppendLine('| Storm | Overall | Too much from | Effects (rating, impression) | Round |')
[void]$md.AppendLine('|---|---|---|---|---|')
foreach ($rating in $list) {
    $effects = (Get-Effects $rating | ForEach-Object {
        $e = $_.Value
        "$($_.Name) $(Format-Value $e.rating)$(if ($e.impression) { " $($e.impression)" })"
    }) -join '<br>'
    [void]$md.AppendLine("| $($rating.displayName) | $(Format-Value $rating.overall) | $(Format-TooMuch $rating.tooMuchFrom) | $effects | $($rating.round) |")
}
[void]$md.AppendLine()
[void]$md.AppendLine('## Notes')
foreach ($rating in $list) {
    $notes = @(Get-Effects $rating | Where-Object { $_.Value.note } | ForEach-Object { "- $($_.Name): $($_.Value.note)" })
    if ($rating.notes) { $notes = @("- $($rating.notes)") + $notes }
    if (-not $notes) { continue }
    [void]$md.AppendLine()
    [void]$md.AppendLine("### $($rating.displayName) (``$($rating.preset)``)")
    [void]$md.AppendLine()
    [void]$md.AppendLine("Reached $([math]::Round($rating.level * 100)) %, place $($rating.view), $($rating.hour):00, $($rating.world), version $($rating.version).")
    [void]$md.AppendLine()
    foreach ($n in $notes) { [void]$md.AppendLine($n) }
}

$rated = @{}
foreach ($rating in $list) { $rated[$rating.preset.ToLower()] = $true }
$onlySkipped = @($skipped.Keys | Where-Object { -not $rated.ContainsKey($_) } | Sort-Object)
if ($onlySkipped) {
    [void]$md.AppendLine()
    [void]$md.AppendLine('## Skipped, without a rating')
    [void]$md.AppendLine()
    foreach ($s in $onlySkipped) { [void]$md.AppendLine("- ``$s``") }
    Write-Host "Skipped without a rating: $($onlySkipped -join ', ')" -ForegroundColor Yellow
}

$mdPath = Join-Path $OutDir "feedback-$stamp.md"
[System.IO.File]::WriteAllText($mdPath, $md.ToString(), (New-Object System.Text.UTF8Encoding $false))

$rows = foreach ($rating in $list) {
    $effects = Get-Effects $rating
    if (-not $effects) { $effects = @([pscustomobject]@{ Name = ''; Value = [pscustomobject]@{} }) }
    foreach ($e in $effects) {
        [pscustomobject]@{
            round = $rating.round; time = $rating.time; preset = $rating.preset; displayName = $rating.displayName
            overall = $rating.overall; tooMuchFrom = $rating.tooMuchFrom; level = $rating.level; view = $rating.view
            hour = $rating.hour; clouds = $rating.clouds; world = $rating.world; version = $rating.version
            effect = $e.Name; effectRating = $e.Value.rating; impression = $e.Value.impression; effectNote = $e.Value.note
            notes = $rating.notes
        }
    }
}
$csvPath = Join-Path $OutDir "feedback-$stamp.csv"
$rows | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "Report: $mdPath"
Write-Host "CSV:    $csvPath"
if ($broken) { exit 1 }
exit 0
