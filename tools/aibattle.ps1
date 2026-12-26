<#
.SYNOPSIS
    Runs the AI battles (.hemtt\missions\aibattle.VR) without anyone at the PC and makes the table of the results.

.DESCRIPTION
    Writes the options of the run to the mission's options.txt, starts the game with tools\autotest.ps1 and deletes the file
    again. Then tools\aibattle-report.ps1 makes the table.

    The full run has 15 passes with 6 battles each: "clear" at the start and at the end, "skill", "fog" and "both" at 25, 50,
    75 and 100 %, and "both" at 100 % a second time. At 0 % all conditions are the same, that is "clear".
    With -Condition, -Intensity or -Pilot only some of them run, each -Repeat times.

.EXAMPLE
    .\tools\aibattle.ps1 -Pilot                               clear and both at 100 %, 4 battles each
    .\tools\aibattle.ps1                                      the full run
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

$options = [ordered]@{ battles = $Battles; timeLimit = $LimitMinutes * 60; silence = $SilenceMinutes * 60 }
$passCount = 15
if ($Pilot -or $Condition -or $Intensity -or $Repeat -gt 1) {
    if (-not $Condition) { $Condition = if ($Pilot) { 'clear', 'both' } else { 'clear', 'skill', 'fog', 'both' } }
    if (-not $Intensity) { $Intensity = if ($Pilot) { 100 } else { 25, 50, 75, 100 } }
    $passes = New-Object System.Collections.Generic.List[string]
    for ($i = 0; $i -lt $Repeat; $i++) {
        foreach ($c in $Condition) {
            if ($c -eq 'clear') { $passes.Add('["clear",0]'); continue }
            foreach ($p in $Intensity) {
                $value = ($p / 100).ToString([System.Globalization.CultureInfo]::InvariantCulture)
                $passes.Add("[`"$c`",$value]")
            }
        }
    }
    $passCount = $passes.Count
    Write-Host "Passes: $($passes -join ' ')"
} else {
    Write-Host 'Passes: the full run'
    $passes = $null
}

# per pass up to 45 s for the storm, the soldiers and the cleaning up, and 8 minutes for loading and quitting
$timeout = [int][math]::Ceiling($passCount * ($LimitMinutes + 0.75) + 8)
Write-Host "$passCount passes with $Battles battles each, at most $timeout minutes"
if ($List) { exit 0 }

$json = $options | ConvertTo-Json -Compress
if ($passes) { $json = $json.TrimEnd('}') + ',"passes":[' + ($passes -join ',') + ']}' }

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
if ($rpts) { & (Join-Path $PSScriptRoot 'aibattle-report.ps1') $rpts.FullName }
exit $verdict
