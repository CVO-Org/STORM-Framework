<#
.SYNOPSIS
    Takes pictures of the post-processing presets in game, and measures if a transition jumps.

.DESCRIPTION
    Starts `hemtt launch <profiles> postshots`. The mission (.hemtt\missions\postshots.Stratis) sets up every picture and
    quits the game by itself. The screenshot command of the game leaves out colour corrections and film grain, so this
    script takes the pictures from the game window, each time the RPT says "[storm][postshots] shot|<name>".

    Between "series|begin" and "series|end" it measures the mean colour of the window all the time, and writes
    series.csv with the time, the colour, the change since the last line and what the mission did.

    Output: .hemttout\postshots\. A run takes about 6 minutes after the start of the game.

    The window may be covered by other windows, but not minimised. If Windows returns a black picture for a covered window,
    the script takes the pictures from the screen instead and says so: then the game has to stay in front.

    Arma is one shared slot on this PC: the script refuses to start while a game runs.

.EXAMPLE
    .\tools\postshots.ps1
#>
param(
    # hemtt launch profiles (the modset)
    [string[]] $Profiles = @('default'),
    # close the game after it has run this many minutes
    [int] $TimeoutMinutes = 15
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$outDir = Join-Path $root '.hemttout\postshots'
$rptDir = Join-Path $env:LOCALAPPDATA 'Arma 3'

if (Get-Process arma3_x64 -ErrorAction SilentlyContinue) { throw 'Not starting: Arma 3 is running.' }

Add-Type -AssemblyName System.Drawing
Add-Type -Namespace Storm -Name Window -MemberDefinition @'
[StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
[StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; }
[DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr window, out RECT rect);
[DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr window, ref POINT point);
[DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr window, IntPtr target, uint flags);
[DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
'@
[void][Storm.Window]::SetProcessDPIAware()

$script:fromScreen = $false

# the content of the window as a bitmap, without its frame
function Get-WindowPicture([IntPtr] $window) {
    $rect = New-Object Storm.Window+RECT
    [void][Storm.Window]::GetClientRect($window, [ref] $rect)
    if ($rect.Right -le 0 -or $rect.Bottom -le 0) { return $null }
    $bitmap = New-Object Drawing.Bitmap $rect.Right, $rect.Bottom
    $graphics = [Drawing.Graphics]::FromImage($bitmap)
    if ($script:fromScreen) {
        $point = New-Object Storm.Window+POINT
        [void][Storm.Window]::ClientToScreen($window, [ref] $point)
        $graphics.CopyFromScreen($point.X, $point.Y, 0, 0, $bitmap.Size)
    } else {
        $target = $graphics.GetHdc()
        # 3: only the content, also for windows that are drawn by the graphics card
        [void][Storm.Window]::PrintWindow($window, $target, 3)
        $graphics.ReleaseHdc($target)
    }
    $graphics.Dispose()
    $bitmap
}

# mean red, green and blue, 0 to 255
function Get-MeanColour([Drawing.Bitmap] $bitmap) {
    $size = 16
    $small = New-Object Drawing.Bitmap $size, $size
    $graphics = [Drawing.Graphics]::FromImage($small)
    $graphics.InterpolationMode = 'HighQualityBilinear'
    $graphics.DrawImage($bitmap, 0, 0, $size, $size)
    $graphics.Dispose()
    $sum = 0, 0, 0
    for ($x = 0; $x -lt $size; $x++) {
        for ($y = 0; $y -lt $size; $y++) {
            $pixel = $small.GetPixel($x, $y)
            $sum[0] += $pixel.R; $sum[1] += $pixel.G; $sum[2] += $pixel.B
        }
    }
    $small.Dispose()
    $sum | ForEach-Object { [Math]::Round($_ / ($size * $size), 2) }
}

# the new lines of the mission since the last call. The game keeps the RPT open, so it is read with shared access
$script:position = 0
$script:rest = ''
function Read-MissionLine([string] $file) {
    $stream = [IO.File]::Open($file, 'Open', 'Read', 'ReadWrite')
    try {
        [void]$stream.Seek($script:position, 'Begin')
        $reader = New-Object IO.StreamReader $stream
        $text = $script:rest + $reader.ReadToEnd()
        $script:position = $stream.Position
    } finally { $stream.Dispose() }
    $end = $text.LastIndexOf("`n") + 1
    $script:rest = $text.Substring($end)
    foreach ($match in [regex]::Matches($text.Substring(0, $end), '\[storm\]\[postshots\] (\w+)\|([^\r\n]+)')) {
        [pscustomobject]@{ Kind = $match.Groups[1].Value; Text = $match.Groups[2].Value }
    }
}

if (Test-Path $outDir) { Remove-Item (Join-Path $outDir '*') -Include '*.png', '*.csv' }
New-Item -ItemType Directory -Force $outDir | Out-Null

# hemtt launch may only return when the game has quit: it runs on the side
$start = Get-Date
$hemttLog = Join-Path $outDir 'hemtt.log'
$hemtt = Start-Process hemtt -ArgumentList (@('launch') + $Profiles + 'postshots') -WorkingDirectory $root -NoNewWindow -PassThru `
    -RedirectStandardOutput $hemttLog -RedirectStandardError "$hemttLog.err"
Write-Host "hemtt launch $($Profiles -join ' ') postshots"

$game = $null
$deadline = $start.AddMinutes(8)
while (-not $game) {
    if ((Get-Date) -gt $deadline) { throw "The game did not start - see $hemttLog" }
    if ($hemtt.HasExited -and $hemtt.ExitCode -gt 0) { throw "hemtt launch failed - see $hemttLog" }
    Start-Sleep -Seconds 1
    $game = Get-Process arma3_x64 -ErrorAction SilentlyContinue | Select-Object -First 1
}
Write-Host "Game running (pid $($game.Id))"

$deadline = (Get-Date).AddMinutes($TimeoutMinutes)
$rpt = $null
$pending = New-Object Collections.Generic.Queue[object]
$series = New-Object Collections.Generic.List[object]
$measuring = $false
$mark = ''
$pictures = 0
$late = 0
$done = $false

while (-not $game.HasExited) {
    if ((Get-Date) -gt $deadline) {
        Write-Warning 'Timeout - closing the game'
        Stop-Process -Id $game.Id -Force
        break
    }
    Start-Sleep -Milliseconds $(if ($measuring) { 20 } else { 100 })

    if (-not $rpt) {
        $rpt = Get-ChildItem $rptDir -Filter 'arma3_x64_*.rpt' | Where-Object { $_.CreationTime -gt $start } |
            Sort-Object CreationTime | Select-Object -Last 1
        if (-not $rpt) { continue }
        Write-Host "RPT: $($rpt.FullName)"
    }

    foreach ($line in @(Read-MissionLine $rpt.FullName)) { $pending.Enqueue($line) }

    while ($pending.Count) {
        $line = $pending.Dequeue()
        switch ($line.Kind) {
            'mark' { $mark = $line.Text }
            'series' { $measuring = $line.Text -eq 'begin'; $mark = '' }
            'done' { $done = $true }
            'shot' {
                $game.Refresh()
                $bitmap = Get-WindowPicture $game.MainWindowHandle
                if (-not $bitmap) { Write-Warning "$($line.Text): the window is minimised"; break }
                if ($pictures -eq 0 -and -not $script:fromScreen -and ((Get-MeanColour $bitmap) | Measure-Object -Sum).Sum -lt 3) {
                    Write-Warning 'The window gives a black picture: taking the pictures from the screen. Keep the game in front.'
                    $script:fromScreen = $true
                    $bitmap.Dispose()
                    $bitmap = Get-WindowPicture $game.MainWindowHandle
                }
                # the mission has moved on already: this may be the next picture
                foreach ($new in @(Read-MissionLine $rpt.FullName)) { $pending.Enqueue($new) }
                if ($pending | Where-Object { $_.Kind -eq 'next' -and $_.Text -eq $line.Text }) {
                    Write-Warning "$($line.Text): taken too late"
                    $late++
                }
                $bitmap.Save((Join-Path $outDir "$($line.Text).png"), [Drawing.Imaging.ImageFormat]::Png)
                $bitmap.Dispose()
                $pictures++
            }
        }
    }

    if ($measuring) {
        $bitmap = Get-WindowPicture $game.MainWindowHandle
        if (-not $bitmap) { continue }
        $time = (Get-Date) - $start
        $colour = Get-MeanColour $bitmap
        $bitmap.Dispose()
        $step = 0
        if ($series.Count) {
            $last = $series[$series.Count - 1]
            $step = [Math]::Max([Math]::Abs($colour[0] - $last.Red), [Math]::Max([Math]::Abs($colour[1] - $last.Green), [Math]::Abs($colour[2] - $last.Blue)))
        }
        $series.Add([pscustomobject]@{
            Seconds = [Math]::Round($time.TotalSeconds, 2)
            Red = $colour[0]; Green = $colour[1]; Blue = $colour[2]
            Step = [Math]::Round($step, 2)
            Mark = $mark
        })
    }
}

$csv = Join-Path $outDir 'series.csv'
$series | Export-Csv $csv -NoTypeInformation -Encoding UTF8

Write-Host "`n$pictures pictures in $outDir, $late of them taken too late"
Write-Host "$($series.Count) measurements in $csv. Largest change between two of them, per step of the mission:"
$series | Group-Object Mark | ForEach-Object {
    $largest = $_.Group | Sort-Object Step | Select-Object -Last 1
    '{0,6}  at {1,7} s  {2}' -f $largest.Step, $largest.Seconds, $_.Name
}

$errors = @(if ($rpt) { Select-String -Path $rpt.FullName -Pattern 'Error in expression' -SimpleMatch })
if ($errors.Count) { Write-Warning "$($errors.Count) script errors in the RPT" }
if (-not $done) { Write-Warning 'The mission did not finish'; exit 1 }
if ($errors.Count -or $late) { exit 1 }
exit 0
