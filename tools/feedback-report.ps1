<#
.SYNOPSIS
    Makes a table of the storm ratings of the scenario STORM Feedback (addons\feedback) from the RPT or an exported text.

.DESCRIPTION
    The mission writes every rating as JSON, split into short parts because the game cuts long lines:
      [storm][feedback] part|R20261223T010203|storm_presets_Sandstorm 2026-12-23T01:05:06Z|1|4|{"round":"R20261223T010203",...|
    When it starts, the mission also writes all ratings saved in the profile. So the newest RPT is enough: the game deletes
    the older ones and keeps only 10. Each rating counts once, no matter how often it is in the files.
    The export of the scenario ("Copy ratings", for GitHub issues) has each rating in one line ("rating|{...}"). Copy the text
    of the issue into a file and give that file. Older versions wrote such lines to the RPT too. Where the game has cut one,
    only its end is lost.
    After "Reset ratings" in the mission only newer ratings count, except with -All.
    This script reads every RPT given (default: all RPTs in %LOCALAPPDATA%\Arma 3), keeps the newest rating of each storm
    preset and prints them, the worst first. Storms that were skipped or never rated are listed below the table.
    Rounds of the self test (tools\autotest.ps1 -Mission feedback) are left out unless -IncludeSelfTest is given.

    Output: .hemttout\feedback\feedback-<date>.md (table, notes per storm) and feedback-<date>.csv (one row per effect).

.EXAMPLE
    .\tools\feedback-report.ps1
    .\tools\feedback-report.ps1 -Round R20261223T010203
    .\tools\feedback-report.ps1 -All                       every rating, not only the newest per storm
    .\tools\feedback-report.ps1 C:\rpts\arma3_x64_2026-12-23_01-02-03.rpt
    .\tools\feedback-report.ps1 C:\rpts\issue.txt          the text of an issue with exported ratings
#>
param(
    # RPT files, files with exported ratings, or folders (all *.rpt inside). Default: %LOCALAPPDATA%\Arma 3.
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
$open = @{}

function Add-Rating([string] $json, [string] $fileName) {
    try { $rating = $json | ConvertFrom-Json }
    catch {
        # a self test writes long lines on purpose
        $id = [regex]::Match($json, '"round":"([^"]+)"').Groups[1].Value
        if ($id -and $selfTestRounds.ContainsKey($id)) { return }
        # cut by the game: without the last, incomplete value it can be read again
        $end = $json.LastIndexOf(',"')
        try { $rating = ($json.Substring(0, $end) + '}') | ConvertFrom-Json }
        catch {
            $script:broken++
            Write-Warning "Unreadable rating in ${fileName}: $($json.Substring(0, [math]::Min(120, $json.Length)))..."
            return
        }
        # the preset is one of the last values
        if (-not $rating.preset) {
            if (-not $script:current) { $script:broken++; Write-Warning "Rating without a storm in $fileName"; return }
            $rating | Add-Member -NotePropertyName preset -NotePropertyValue $script:current -Force
        }
    }
    $rating | Add-Member -NotePropertyName rpt -NotePropertyValue $fileName
    $ratings.Add($rating)
}

function Read-Lines([string] $file) {
    # the game may still be writing this file
    $stream = [System.IO.File]::Open($file, 'Open', 'Read', 'ReadWrite')
    $reader = New-Object System.IO.StreamReader($stream, [System.Text.Encoding]::UTF8)
    try { while ($null -ne ($line = $reader.ReadLine())) { $line } } finally { $reader.Dispose() }
}

foreach ($file in $files) {
    foreach ($line in (Read-Lines $file.FullName)) {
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
            'storm' { $current = ($parts[1] -split '\|')[1] }
            'rating' { Add-Rating $parts[1] $file.Name }
            'part' {
                $values = $parts[1] -split '\|', 5
                $key = $values[1]
                if ($values[2] -eq '1') { $open[$key] = '' }
                # without the mark at the end of the line
                $open[$key] += $values[4].Substring(0, $values[4].LastIndexOf('|'))
                if ($values[2] -eq $values[3]) { Add-Rating $open[$key] $file.Name; $open.Remove($key) }
            }
            'reset' {
                if (-not $All -and -not $selfTestRounds.ContainsKey($parts[1])) { $ratings.Clear(); $skipped.Clear() }
            }
        }
    }
}

$list = @($ratings | Where-Object {
    ($IncludeSelfTest -or -not $selfTestRounds.ContainsKey($_.round)) -and (-not $Round -or $Round -contains $_.round)
})
if (-not $list) { Write-Host "No ratings found in $($files.Count) RPT(s)." -ForegroundColor Yellow; exit 1 }

# the same rating is in every RPT since it was given
$list = @($list | Group-Object { "$($_.preset)|$($_.round)|$($_.time)" } | ForEach-Object { $_.Group[-1] })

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
    if ($rating.start) { $notes = @("- start of the storm: $($rating.start)") + $notes }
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
            startNote = $rating.start; notes = $rating.notes
        }
    }
}
$csvPath = Join-Path $OutDir "feedback-$stamp.csv"
$rows | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "Report: $mdPath"
Write-Host "CSV:    $csvPath"
if ($broken) { exit 1 }
exit 0
