<#
.SYNOPSIS
    Runs the AI battles (.hemtt\missions\aibattle.VR) without anyone at the PC and makes the table of the results.

.DESCRIPTION
    Writes the options of the run to the mission's options.txt, starts the game with tools\autotest.ps1 and deletes the file
    again. Then it saves the RPT in .hemttout\aibattle\rpt, because the game keeps only its 10 newest ones, and
    tools\aibattle-report.ps1 makes the table.

    The full run has 15 passes with 6 battles each: "skill", "fog" and "both" at 25, 50, 75 and 100 %, "clear" and a second
    "clear" and "both" at 100 %, which show how much is chance. At 0 % all conditions are the same, that is "clear".
    The passes that say the most come first. With -Condition, -Intensity or -Pilot only some of them run, each -Repeat times.

    The full run takes up to 170 minutes. -Missing runs only the passes that no saved run has finished, with -MaxMinutes as
    many as fit into that time, and the table puts all saved runs together. So several short runs make up a full one.
    To measure again after a change of the AI or the fog preset, move the folder .hemttout\aibattle\rpt away first.

.EXAMPLE
    .\tools\aibattle.ps1 -Pilot                               clear and both at 100 %, 4 battles each
    .\tools\aibattle.ps1                                      the full run
    .\tools\aibattle.ps1 -Missing -MaxMinutes 62              the next passes that are missing, for one hour
    .\tools\aibattle.ps1 -Condition fog,skill -Intensity 50   only these two
    .\tools\aibattle.ps1 -Condition clear -Repeat 3
    .\tools\aibattle.ps1 -Battles 10
#>
param(
    # Short run to see if the mission works.
    [switch] $Pilot,
    # Only these conditions: clear, skill, fog, both.
    [ValidateSet('clear', 'skill', 'fog', 'both')]
    [string[]] $Condition = @(),
    # Only these intensities in percent, 1..100. 0 is the condition clear.
    [ValidateRange(1, 100)]
    [int[]] $Intensity = @(),
    # How often each pass of a part runs.
    [ValidateRange(1, 20)]
    [int] $Repeat = 1,
    # Only the passes of the full run that are not in the saved RPTs yet.
    [switch] $Missing,
    # Only as many passes as surely fit into this time, with loading and quitting. 0: all.
    [ValidateRange(0, 600)]
    [int] $MaxMinutes = 0,
    # Battles at the same time. An even number, so both sides start equally often in the north. Default: 6, pilot 4.
    [ValidateRange(1, 16)]
    [int] $Battles = 0,
    # A battle is stopped after this many minutes, or after SilenceMinutes without a shot. It counts as undecided.
    [ValidateRange(1, 60)]
    [int] $LimitMinutes = 10,
    [ValidateRange(1, 60)]
    [int] $SilenceMinutes = 5,
    # Only show what would run.
    [switch] $List,
    # Passed on to tools\autotest.ps1.
    [switch] $Quick,
    [switch] $NoSound,
    [switch] $NoGpuCheck,
    [int] $WaitMinutes = 0
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$optionsFile = Join-Path $root '.hemtt\missions\aibattle.VR\options.txt'

if (-not $Battles) { $Battles = if ($Pilot) { 4 } else { 6 } }
if ($Battles % 2) { Write-Warning 'An odd number of battles: one side starts in the south more often.' }

$report = Join-Path $PSScriptRoot 'aibattle-report.ps1'
$saved = Join-Path $root '.hemttout\aibattle\rpt'
$options = [ordered]@{ battles = $Battles; timeLimit = $LimitMinutes * 60; silence = $SilenceMinutes * 60 }

# "condition percent"
if ($Pilot -or $Condition -or $Intensity -or $Repeat -gt 1) {
    if ($Missing) { throw '-Missing is for the full run, without -Pilot, -Condition, -Intensity and -Repeat' }
    if (-not $Condition) { $Condition = if ($Pilot) { 'clear', 'both' } else { 'clear', 'skill', 'fog', 'both' } }
    if (-not $Intensity) { $Intensity = if ($Pilot) { 100 } else { 25, 50, 75, 100 } }
    $passes = @(for ($i = 0; $i -lt $Repeat; $i++) {
        foreach ($c in $Condition) { if ($c -eq 'clear') { 'clear 0' } else { foreach ($p in $Intensity) { "$c $p" } } }
    })
} else {
    # the same passes as in functions\fn_options.sqf, the ones that say the most first: a run that is stopped is worth more then
    $passes = @('clear 0', 'both 100', 'both 50', 'skill 100', 'fog 100', 'both 25', 'both 75', 'skill 50', 'fog 50', 'skill 25', 'skill 75', 'fog 25', 'fog 75', 'both 100', 'clear 0')
}

if ($Missing) {
    $there = @()
    if (Get-ChildItem $saved -Filter *.rpt -ErrorAction SilentlyContinue) {
        # with fewer battles or other limits it isn't the same pass
        $there = @(& $report $saved -ListPasses | Where-Object { $_.battles -ge $Battles -and $_.rules -match "timeLimit $($options.timeLimit), silence $($options.silence)," } |
            ForEach-Object { "$($_.condition) $([int](100 * $_.intensity))" })
    }
    Write-Host "Already there: $(if ($there) { ($there | Sort-Object) -join ', ' } else { 'nothing' })"
    # a pass of the full run that is there once and planned twice is missing once
    $left = New-Object System.Collections.Generic.List[string]
    $there | ForEach-Object { $left.Add($_) }
    $passes = @($passes | Where-Object { -not $left.Remove($_) })
    if (-not $passes) {
        Write-Host 'No pass of the full run is missing.' -ForegroundColor Green
        if ($List) { exit 0 }
        & $report $saved -All
        exit $LASTEXITCODE
    }
}

# per pass up to 45 s for the storm, the soldiers and the cleaning up, and 8 minutes for loading and quitting
$perPass = $LimitMinutes + 0.75
$later = @()
if ($MaxMinutes) {
    $fit = [int][math]::Floor(($MaxMinutes - 8) / $perPass)
    if ($fit -lt 1) { throw "Not one pass fits into $MaxMinutes minutes: one alone takes up to $([math]::Ceiling($perPass + 8))" }
    $later = @($passes | Select-Object -Skip $fit)
    $passes = @($passes | Select-Object -First $fit)
}
$timeout = [int][math]::Ceiling($passes.Count * $perPass + 8)
Write-Host "Passes: $($passes -join ', ')"
if ($later) { Write-Host "Left for later: $($later -join ', ')" }
Write-Host "$($passes.Count) passes with $Battles battles each, at most $timeout minutes"
if ($List) { exit 0 }

$json = $options | ConvertTo-Json -Compress
$json = $json.TrimEnd('}') + ',"passes":[' + (($passes | ForEach-Object {
    $c, $p = $_ -split ' '
    "[`"$c`",$(([int]$p / 100).ToString([System.Globalization.CultureInfo]::InvariantCulture))]"
}) -join ',') + ']}'

$start = Get-Date
try {
    # no BOM: loadFile would read it
    [System.IO.File]::WriteAllText($optionsFile, $json)
    & (Join-Path $PSScriptRoot 'autotest.ps1') -Mission aibattle -TimeoutMinutes $timeout -Quick:$Quick -NoSound:$NoSound -NoGpuCheck:$NoGpuCheck -WaitMinutes $WaitMinutes
    $verdict = $LASTEXITCODE
} finally {
    if (Test-Path $optionsFile) { Remove-Item $optionsFile }
}

# also after a failed run: the battles until then are in the RPT
$rpts = @(Get-ChildItem (Join-Path $env:LOCALAPPDATA 'Arma 3') -Filter 'arma3_x64_*.rpt' | Where-Object LastWriteTime -gt $start)
if ($rpts) {
    New-Item -ItemType Directory -Force $saved | Out-Null
    $rpts | Copy-Item -Destination $saved
    $copies = @($rpts | ForEach-Object { Join-Path $saved $_.Name })
    if ($Missing) { & $report $saved -All } else { & $report @copies }
}
exit $verdict
