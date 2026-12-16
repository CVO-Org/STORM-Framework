<#
.SYNOPSIS
    Takes pictures of the fog presets on several terrains: one Arma start per terrain, each quits by itself.
.DESCRIPTION
    Copies .hemtt\missions\fogshots.Altis for each other terrain, launches it, waits for the game and deletes the copy again.
    The launch profiles are fogshots, fogshots_livonia and fogshots_lythium in .hemtt\launch.toml.
    The pictures go to <profile>\Screenshots\storm_fog. The values of each picture are in the RPT: [storm][fogshots].
.EXAMPLE
    .\tools\fogshots.ps1
    .\tools\fogshots.ps1 -Terrain altis,lythium
#>
param(
    [ValidateSet('altis', 'livonia', 'lythium')]
    [string[]] $Terrain = @('altis', 'livonia', 'lythium'),
    # Close the game after it has run this many minutes.
    [int] $TimeoutMinutes = 6
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$missions = Join-Path $root '.hemtt\missions'
$source = Join-Path $missions 'fogshots.Altis'
$rptDir = Join-Path $env:LOCALAPPDATA 'Arma 3'
$settings = @{
    altis   = @{ Profile = 'fogshots';         World = 'Altis' }
    livonia = @{ Profile = 'fogshots_livonia'; World = 'Enoch' }
    lythium = @{ Profile = 'fogshots_lythium'; World = 'lythium' }
}

$failed = @()
foreach ($name in $Terrain) {
    if (Get-Process arma3_x64 -ErrorAction SilentlyContinue) { throw 'Not starting: Arma 3 is running.' }
    $copy = Join-Path $missions "fogshots.$($settings[$name].World)"
    $isCopy = $copy -ne $source
    if ($isCopy) {
        if (Test-Path $copy) { Remove-Item -Recurse -Force $copy }
        Copy-Item -Recurse $source $copy
    }
    try {
        $start = Get-Date
        Write-Host "$(Get-Date -Format HH:mm:ss) $name"
        Push-Location $root
        # hemtt writes to stderr, which 'Stop' would make fatal when the output is redirected
        $ErrorActionPreference = 'Continue'
        try { & hemtt launch default $settings[$name].Profile | Out-Null; $code = $LASTEXITCODE }
        finally { Pop-Location; $ErrorActionPreference = 'Stop' }
        if ($code -ne 0) { throw "hemtt launch failed ($code)" }

        # hemtt may return before the game is up
        $wait = (Get-Date).AddMinutes(2)
        $game = $null
        while (-not $game -and (Get-Date) -lt $wait) { $game = Get-Process arma3_x64 -ErrorAction SilentlyContinue | Select-Object -First 1; if (-not $game) { Start-Sleep 2 } }
        if ($game -and -not $game.WaitForExit($TimeoutMinutes * 60000)) {
            Write-Warning 'Timeout - closing the game'
            Stop-Process -Id $game.Id -Force
        }
    } finally {
        if ($isCopy) { Remove-Item -Recurse -Force $copy }
    }

    $rpt = Get-ChildItem $rptDir -Filter 'arma3_x64_*.rpt' | Where-Object LastWriteTime -gt $start | Sort-Object LastWriteTime | Select-Object -Last 1
    if (-not $rpt) { Write-Warning 'No RPT'; $failed += $name; continue }
    Write-Host "RPT: $($rpt.FullName)"
    $lines = Get-Content $rpt.FullName
    $lines | Where-Object { $_.Contains('[storm][fogshots]') } | ForEach-Object { $_.Substring($_.IndexOf('[storm][fogshots]') + 18) }
    $errors = @($lines | Where-Object { $_ -match 'Error in expression|Warning Message:' })
    $errors
    $done = $lines | Where-Object { $_.Contains('[storm][fogshots] done|true') }
    if (-not $done -or $errors -or ($lines -match '\[fogshots\] ERROR')) { $failed += $name }
}
if ($failed) { Write-Host "Verdict: FAILED - $($failed -join ', ')" -ForegroundColor Red; exit 1 }
Write-Host 'Verdict: all pictures taken' -ForegroundColor Green
