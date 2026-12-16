<#
.SYNOPSIS
    Takes pictures of storms or single effects in game, without anyone at the PC.

.DESCRIPTION
    One script for all picture series:

    storms      complete storms: on foot, in a car and from the air, at day, dusk and night
    particles   every particle preset, standing still and on the move
    post        every post-processing preset, and a measurement that finds jumps in a transition
    fog         the fog presets at low and high altitude

    The missions are in tools\pictures\<series>. The script copies one to .hemtt\missions\pictures.<world>, starts it with
    `hemtt launch default pictures_<terrain>` and deletes the copy at the end. The build is the working folder as it is, so
    changes of presets don't have to be committed. They are saved as changes.patch next to the pictures.

    The mission sets up every picture and tells the script by the RPT when to take it from the game window. The screenshot
    command of the game leaves out colour corrections and film grain. It is only used as a backup, in case Windows returns a
    black window. The window may be covered by others. The mouse has no influence on the view.

    Output: .hemttout\pictures\<date>_<series>_<name>\
      *.png             the pictures
      overview_*.jpg    all pictures on a few sheets
      README.txt        what was made, what to look at, problems, and the values of every picture
      changes.patch     local changes of the addons

    Clouds need up to an hour to change, and STORM doesn't force them. So the series storms starts the game once for every
    intensity, with the clouds that the storm reaches from an overcast of -BaseOvercast. With -Overcast there is only one start
    with the same clouds for all intensities: faster, but not what players see at low intensity.

    Safe without anyone at the PC:
      - -TimeoutMinutes is the limit for everything together: build, all game starts and pictures. A timer that doesn't depend
        on the rest of the script closes the game and ends the script shortly after that, whatever blocks.
      - A game that doesn't make progress for some minutes, for example because of a popup, is closed.
      - It only closes the hemtt and the game that it started itself. If the script itself is closed, both go with it.
      - It doesn't start while another Arma runs or a local Ollama model holds the graphics card.

    Exit code: 0 all pictures taken, 1 something is missing or wrong, 2 not started, 3 time limit.

    Arma is one shared slot on this PC. Ask for it before every run.

.EXAMPLE
    .\tools\pictures.ps1 storms
    .\tools\pictures.ps1 storms -Storm SnowStorm,SnowStorm_Calm -Intensity 100 -Time day,dusk,night -Name snow_test1
    .\tools\pictures.ps1 storms -Storm all -View foot -Overcast 1 -Terrain livonia
    .\tools\pictures.ps1 particles -Preset Dust_35,Sandstorm
    .\tools\pictures.ps1 fog -Terrain altis,livonia,lythium
    .\tools\pictures.ps1 post

    Show what a run would do, and how long it takes, without starting anything:
    .\tools\pictures.ps1 storms -Storm all -Plan

    Test once if pictures work while the monitor is off:
    .\tools\pictures.ps1 storms -MonitorTest
#>
param(
    # storms, particles, post or fog
    [Parameter(Position = 0)]
    [string] $Series = 'storms',

    # --- what to take pictures of. Lists with commas
    # storms: names without "storm_presets_", or all
    [string[]] $Storm = @('Sandstorm', 'SnowStorm'),
    # storms: percent
    [string[]] $Intensity = @('25', '50', '100'),
    # storms: foot, car, air
    [string[]] $View = @('foot', 'car', 'air'),
    # storms: day, dusk, night
    [string[]] $Time = @('day'),
    # altis, stratis, livonia, lythium. One game start for each
    [string[]] $Terrain = @('altis'),
    # the other series: only these presets, for example Dust_35. Default: all
    [string[]] $Preset = @(),

    # storms: overcast before the storm, for the clouds at every intensity
    [double] $BaseOvercast = 0.3,
    # storms: the same clouds for all intensities, only one game start
    [double] $Overcast = -1,

    # --- the run
    # added to the name of the folder, for example what was changed
    [string] $Name = '',
    [string] $OutDir = '',
    # hemtt launch profiles before the one of the series
    [string[]] $Profiles = @('default'),
    # limit for everything together
    [int] $TimeoutMinutes = 25,
    # close a game without any progress
    [int] $StallMinutes = 3,
    # switch the monitor on and keep it on during the run
    [switch] $KeepDisplayOn,
    # take pictures with the monitor on, off and on again, and compare them
    [switch] $MonitorTest,
    # only show what would be done
    [switch] $Plan,
    # don't check for a loaded Ollama model
    [switch] $NoGpuCheck
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$missions = Join-Path $root '.hemtt\missions'
$rptDir = Join-Path $env:LOCALAPPDATA 'Arma 3'
$worlds = @{ altis = 'Altis'; stratis = 'Stratis'; livonia = 'Enoch'; lythium = 'lythium' }
$invariant = [Globalization.CultureInfo]::InvariantCulture

function Stop-BeforeStart([string] $reason) {
    Write-Host "Verdict: NOT STARTED - $reason" -ForegroundColor Red
    exit 2
}

# 'a,b' c -> a b c. With powershell -File a list arrives as one text
function Split-List([string[]] $list) { @($list | ForEach-Object { $_ -split '[,\s]+' } | Where-Object { $_ }) }

# the names as they are written in $known
function Select-Known([string[]] $list, [string[]] $known, [string] $what) {
    @(foreach ($item in (Split-List $list)) {
        $match = $known | Where-Object { $_ -eq $item } | Select-Object -First 1
        if (-not $match) { Stop-BeforeStart "no $what '$item'. There are: $($known -join ', ')" }
        $match
    }) | Select-Object -Unique
}

# ---------------------------------------------------------------- what to do
$Series = @(Select-Known @($Series) @('storms', 'particles', 'post', 'fog') 'series')[0]
$Terrain = @(Select-Known $Terrain @('altis', 'stratis', 'livonia', 'lythium') 'terrain')
$View = @(Select-Known $View @('foot', 'car', 'air') 'view')
$Time = @(Select-Known $Time @('day', 'dusk', 'night') 'time')
$Preset = @(Split-List $Preset)
$Profiles = @(Split-List $Profiles)
$knownStorms = @(Select-String -Path (Join-Path $root 'addons\presets\CfgStorm.hpp') -Pattern '^\s*class GVAR\((\w+)\)' |
    ForEach-Object { $_.Matches[0].Groups[1].Value } | Where-Object { $_ -ne 'base' })
$stormList = @(Split-List $Storm) -replace '^storm_presets_', ''
$Storm = if ($stormList -contains 'all') { $knownStorms } else { @(Select-Known $stormList $knownStorms 'storm') }
$percents = @(foreach ($text in (Split-List $Intensity)) {
    $value = 0
    if (-not [int]::TryParse($text, [ref] $value) -or $value -lt 1 -or $value -gt 100) { Stop-BeforeStart "intensity '$text' has to be a whole number from 1 to 100" }
    $value
}) | Sort-Object -Unique
if ($MonitorTest -and $Series -ne 'storms') { Stop-BeforeStart '-MonitorTest only works with the series storms' }
if ($Name -match '[^\w.-]') { Stop-BeforeStart '-Name can only have letters, numbers, _ . and -' }

# One game start each: terrain, intensities, overcast at the start, seconds of the mission (estimate)
function New-Round([string] $world, [int[]] $intensities, [double] $clouds) {
    $seconds = switch ($Series) {
        'storms' {
            $perView = 5.6 * $Time.Count
            $moving = @($View | Where-Object { $_ -ne 'foot' }).Count
            $foot = [int]($View -contains 'foot')
            $sum = 20 + $View.Count * ($perView + 3)
            foreach ($storm in $Storm) {
                $fill = if ($storm -like 'Snow*') { 15 } else { 35 }
                $sum += $intensities.Count * ($foot * ($fill + $perView) + $moving * (17 + $perView) + 2)
            }
            if ($MonitorTest) { 190 } else { $sum }
        }
        'particles' { if ($Preset) { 60 + 130 * $Preset.Count } else { 840 } }
        'post' { if ($Preset) { 40 + 9 * $Preset.Count } else { 360 } }
        'fog' { if ($Preset) { 60 + 25 * $Preset.Count } else { 180 } }
    }
    [pscustomobject]@{ Terrain = $world; Intensities = $intensities; Overcast = $clouds; Seconds = [int] $seconds }
}

$rounds = @(foreach ($world in $Terrain) {
    if ($Series -ne 'storms') { New-Round $world @() 0 }
    elseif ($MonitorTest) { New-Round $world @(100) 1 }
    elseif ($Overcast -ge 0) { New-Round $world $percents $Overcast }
    else { foreach ($percent in $percents) { New-Round $world @($percent) ($BaseOvercast + (1 - $BaseOvercast) * $percent / 100) } }
})

# a start of the game: build, loading, editor and preview
$startSeconds = 130
$estimate = [Math]::Ceiling((($rounds | Measure-Object Seconds -Sum).Sum + $rounds.Count * $startSeconds) / 60)
Write-Host "$Series`: $($rounds.Count) game start(s), about $estimate minutes, limit $TimeoutMinutes minutes"
foreach ($round in $rounds) {
    $detail = if ($Series -eq 'storms' -and -not $MonitorTest) { " - $($round.Intensities -join ', ') % - overcast $($round.Overcast.ToString('0.00', $invariant)) - $($Storm -join ', ') - $($View -join ', ') - $($Time -join ', ')" } else { '' }
    Write-Host "  $($round.Terrain), about $([Math]::Ceiling($round.Seconds / 60)) min in the mission$detail"
}
if ($estimate -gt $TimeoutMinutes) { Stop-BeforeStart "this takes about $estimate minutes, the limit is $TimeoutMinutes. Choose less, or a higher -TimeoutMinutes" }
if ($Plan) { exit 0 }

$other = Get-Process arma3_x64 -ErrorAction SilentlyContinue | Select-Object -First 1
if ($other) { Stop-BeforeStart "Arma 3 is running (pid $($other.Id))" }
if (-not $NoGpuCheck) {
    $models = try { @((Invoke-RestMethod 'http://127.0.0.1:11434/api/ps' -TimeoutSec 3).models | Where-Object { $_ }) } catch { @() }
    if ($models) { Stop-BeforeStart "a local Ollama model is loaded ($($models.name -join ', ')) and holds the graphics card" }
}

# ---------------------------------------------------------------- Windows
Add-Type -AssemblyName System.Drawing
if (-not ('Storm.Native' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Threading;

namespace Storm {
    public static class Native {
        [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
        [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr window, out RECT rect);
        [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr window, IntPtr target, uint flags);
        [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
        [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr window);
        [DllImport("user32.dll")] public static extern bool IsHungAppWindow(IntPtr window);
        [DllImport("user32.dll")] public static extern bool ShowWindowAsync(IntPtr window, int command);
        [DllImport("user32.dll")] static extern IntPtr SendMessageTimeout(IntPtr window, uint message, IntPtr w, IntPtr l, uint flags, uint milliseconds, out IntPtr result);
        [DllImport("user32.dll")] static extern void mouse_event(uint flags, int x, int y, uint data, UIntPtr extra);
        [DllImport("kernel32.dll")] static extern uint SetThreadExecutionState(uint flags);

        // the PC, and if wanted the monitor, stay on until this is called again or the script ends
        public static void StayAwake(bool display) { SetThreadExecutionState(0x80000000 | 0x1 | (display ? 0x2u : 0u)); }
        public static void DisplayOff() {
            IntPtr result;
            SendMessageTimeout((IntPtr)0xFFFF, 0x112, (IntPtr)0xF170, (IntPtr)2, 0x2, 1000, out result);
        }
        // Windows switches the monitor on when the mouse moves
        public static void DisplayOn() { mouse_event(1, 1, 0, 0, UIntPtr.Zero); mouse_event(1, -1, 0, 0, UIntPtr.Zero); SetThreadExecutionState(0x2); }
    }

    // Everything that is started in the job ends with this script, also if the script is closed by force
    public static class Job {
        [StructLayout(LayoutKind.Sequential)] struct BASIC {
            public long PerProcessUserTimeLimit, PerJobUserTimeLimit; public uint LimitFlags;
            public UIntPtr MinimumWorkingSetSize, MaximumWorkingSetSize; public uint ActiveProcessLimit;
            public UIntPtr Affinity; public uint PriorityClass, SchedulingClass;
        }
        [StructLayout(LayoutKind.Sequential)] struct EXTENDED {
            public BASIC Basic; public ulong R, W, O, RB, WB, OB;
            public UIntPtr ProcessMemoryLimit, JobMemoryLimit, PeakProcessMemoryUsed, PeakJobMemoryUsed;
        }
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode)] static extern IntPtr CreateJobObject(IntPtr attributes, string name);
        [DllImport("kernel32.dll")] static extern bool SetInformationJobObject(IntPtr job, int type, ref EXTENDED info, int length);
        [DllImport("kernel32.dll")] static extern bool AssignProcessToJobObject(IntPtr job, IntPtr process);
        static IntPtr job = IntPtr.Zero;
        public static bool Add(Process process) {
            if (job == IntPtr.Zero) {
                job = CreateJobObject(IntPtr.Zero, null);
                EXTENDED info = new EXTENDED();
                info.Basic.LimitFlags = 0x2000; // kill on close
                if (!SetInformationJobObject(job, 9, ref info, Marshal.SizeOf(typeof(EXTENDED)))) return false;
            }
            return AssignProcessToJobObject(job, process.Handle);
        }
    }

    // The hard limit. It runs on its own thread, so it also works while the script waits for something that never returns
    public static class Limit {
        static readonly List<Process> processes = new List<Process>();
        static Timer timer;
        static string file;
        public static void Start(int seconds, string verdictFile) {
            file = verdictFile;
            Cancel();
            timer = new Timer(End, null, seconds * 1000L, Timeout.Infinite);
        }
        public static void Watch(Process process) { IntPtr handle = process.Handle; lock (processes) processes.Add(process); }
        public static void Cancel() { if (timer != null) timer.Dispose(); }
        static void End(object state) {
            lock (processes) foreach (Process process in processes) try { if (!process.HasExited) process.Kill(); } catch { }
            string text = "Verdict: TIME LIMIT - the script was blocked, so the game was closed from outside";
            try { File.AppendAllText(file, "\r\n" + text + "\r\n"); } catch { }
            try { Native.DisplayOn(); } catch { }
            try { Console.WriteLine(text); } catch { }
            Environment.Exit(3);
        }
    }

    public static class Picture {
        // 0 to 765: the difference between the darkest and the brightest of 4096 points, and the brightest one
        public static int[] Range(System.Drawing.Bitmap bitmap) {
            int low = 765, high = 0;
            for (int x = 0; x < 64; x++) for (int y = 0; y < 64; y++) {
                System.Drawing.Color c = bitmap.GetPixel(x * bitmap.Width / 64, y * bitmap.Height / 64);
                int sum = c.R + c.G + c.B;
                if (sum < low) low = sum;
                if (sum > high) high = sum;
            }
            return new int[] { high - low, high };
        }
    }
}
'@ -ReferencedAssemblies System.Drawing
}
[void][Storm.Native]::SetProcessDPIAware()

# the content of the game window without its frame. $null if there is none
function Get-WindowPicture([Diagnostics.Process] $process) {
    $process.Refresh()
    $window = $process.MainWindowHandle
    if ($window -eq [IntPtr]::Zero -or [Storm.Native]::IsHungAppWindow($window)) { return $null }
    if ([Storm.Native]::IsIconic($window)) {
        # Windows can minimise windows when a monitor goes off. 4: show it without giving it the focus
        [void][Storm.Native]::ShowWindowAsync($window, 4)
        Start-Sleep -Milliseconds 500
    }
    $rect = New-Object Storm.Native+RECT
    [void][Storm.Native]::GetClientRect($window, [ref] $rect)
    if ($rect.Right -le 0 -or $rect.Bottom -le 0) { return $null }
    $bitmap = New-Object Drawing.Bitmap $rect.Right, $rect.Bottom
    $graphics = [Drawing.Graphics]::FromImage($bitmap)
    $target = $graphics.GetHdc()
    # 3: only the content, also for windows that are drawn by the graphics card
    [void][Storm.Native]::PrintWindow($window, $target, 3)
    $graphics.ReleaseHdc($target)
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

# The new lines of the mission since the last call. The game keeps the RPT open, so it is read with shared access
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
    foreach ($match in [regex]::Matches($text.Substring(0, $end), '\[storm\]\[pictures\] (\w+)\|([^\r\n]+)')) {
        [pscustomobject]@{ Kind = $match.Groups[1].Value; Text = $match.Groups[2].Value }
    }
}

# The backup pictures of the game, from all of its profiles. They are taken out during the run, the game stops at 250 MB
function Move-Backup([string] $target) {
    $documents = [Environment]::GetFolderPath('MyDocuments')
    $folders = @(Join-Path $documents 'Arma 3\Screenshots\storm_pictures') +
        @(Get-ChildItem (Join-Path $documents 'Arma 3 - Other Profiles') -Directory -ErrorAction SilentlyContinue | ForEach-Object { Join-Path $_.FullName 'Screenshots\storm_pictures' })
    foreach ($file in @(Get-ChildItem $folders -Filter '*.png' -ErrorAction SilentlyContinue)) {
        # a picture that is still being written is locked: next time
        try { Move-Item -LiteralPath $file.FullName -Destination (Join-Path $target $file.Name) -Force -ErrorAction Stop } catch { }
    }
}

# The game of this run: its command line has the mission of this folder. Never another one
function Get-OwnGame {
    $mission = (Join-Path $missions 'pictures.').ToLowerInvariant()
    $found = Get-CimInstance Win32_Process -Filter "Name='arma3_x64.exe'" -OperationTimeoutSec 10 -ErrorAction SilentlyContinue |
        Where-Object { $_.CommandLine -and $_.CommandLine.Replace('/', '\').ToLowerInvariant().Contains($mission) } | Select-Object -First 1
    if ($found) { Get-Process -Id $found.ProcessId -ErrorAction SilentlyContinue }
}

function Stop-Own([Diagnostics.Process] $process) {
    if ($process -and -not $process.HasExited) {
        try { $process.Kill(); [void]$process.WaitForExit(15000) } catch { }
    }
}

# pictures on sheets: the series storms has a column for every intensity, the others just fill the rows
function New-Overview([string] $folder) {
    $files = @(Get-ChildItem $folder -Filter '*.png' | Sort-Object Name)
    if (-not $files) { return }
    $rows = [ordered]@{}
    if ($Series -eq 'storms' -and -not $MonitorTest) {
        foreach ($file in $files) {
            $at = $file.BaseName.LastIndexOf('-')
            $key = $file.BaseName.Substring(0, $at)
            if (-not $rows.Contains($key)) { $rows[$key] = @() }
            $rows[$key] += $file
        }
        $columns = [Math]::Max(1, ($rows.Values | ForEach-Object { @($_).Count } | Measure-Object -Maximum).Maximum)
    } else {
        $columns = 4
        for ($i = 0; $i -lt $files.Count; $i += $columns) { $rows["$i"] = @($files[$i..([Math]::Min($i + $columns, $files.Count) - 1)]) }
    }

    $keys = @($rows.Keys)
    $width = 640
    $perSheet = 8
    $sheetNumber = 0
    $font = New-Object Drawing.Font 'Segoe UI', 14
    for ($start = 0; $start -lt $keys.Count; $start += $perSheet) {
        $part = @($keys[$start..([Math]::Min($start + $perSheet, $keys.Count) - 1)])
        $first = [Drawing.Image]::FromFile($files[0].FullName)
        $height = [int]($width * $first.Height / $first.Width)
        $first.Dispose()
        $sheet = New-Object Drawing.Bitmap ($columns * ($width + 6)), ($part.Count * ($height + 34))
        $graphics = [Drawing.Graphics]::FromImage($sheet)
        $graphics.Clear([Drawing.Color]::FromArgb(32, 32, 32))
        $graphics.InterpolationMode = 'HighQualityBicubic'
        for ($row = 0; $row -lt $part.Count; $row++) {
            $column = 0
            foreach ($file in @($rows[$part[$row]])) {
                $image = [Drawing.Image]::FromFile($file.FullName)
                $x = $column * ($width + 6)
                $y = $row * ($height + 34)
                $graphics.DrawImage($image, $x, $y + 28, $width, $height)
                $graphics.DrawString($file.BaseName, $font, [Drawing.Brushes]::White, [float] $x, [float] $y)
                $image.Dispose()
                $column++
            }
        }
        $graphics.Dispose()
        $sheetNumber++
        $sheet.Save((Join-Path $folder "overview_$sheetNumber.jpg"), [Drawing.Imaging.ImageFormat]::Jpeg)
        $sheet.Dispose()
    }
    $font.Dispose()
}

# ---------------------------------------------------------------- the folder of this run
$runStart = Get-Date
$label = if ($MonitorTest) { 'monitortest' } else { $Series }
if ($Name) { $label += "_$Name" }
if (-not $OutDir) { $OutDir = Join-Path $root '.hemttout\pictures' }
$out = Join-Path $OutDir "$($runStart.ToString('yyyy-MM-dd_HHmmss'))_$label"
$backup = Join-Path $out 'backup'
$readme = Join-Path $out 'README.txt'
New-Item -ItemType Directory -Force $backup | Out-Null
$out = (Resolve-Path $out).Path
Write-Host "Folder: $out"

# what was built, so a look can be found again. --output: Windows PowerShell would change the line ends and characters
# 'Continue': git writes warnings to stderr, which 'Stop' would make fatal when the output of this script is redirected
$ErrorActionPreference = 'Continue'
$commit = & git -C $root rev-parse --short HEAD
& git -C $root diff HEAD --binary "--output=$(Join-Path $out 'changes.patch')" -- addons ':(exclude)addons/main/script_version.hpp'
if ((Get-Item (Join-Path $out 'changes.patch')).Length -eq 0) { Remove-Item (Join-Path $out 'changes.patch') }
$newFiles = @(& git -C $root ls-files --others --exclude-standard -- addons)
$ErrorActionPreference = 'Stop'

# older backups of the game would be mixed up with this run
$old = Join-Path $backup 'old'
New-Item -ItemType Directory $old | Out-Null
Move-Backup $old
Remove-Item $old -Recurse

# ---------------------------------------------------------------- the run
$deadline = $runStart.AddMinutes($TimeoutMinutes)
[Storm.Limit]::Start($TimeoutMinutes * 60 + 60, $readme)
[Storm.Native]::StayAwake([bool] $KeepDisplayOn)
if ($KeepDisplayOn) { [Storm.Native]::DisplayOn() }

$problems = New-Object Collections.Generic.List[string]
$values = New-Object Collections.Generic.List[string]
$measured = New-Object Collections.Generic.List[object]
$pictures = [ordered]@{}        # name -> mean colour
$hashes = @{}
$timeUp = $false

function Add-Problem([string] $text) { $problems.Add($text); Write-Warning $text }

# Saves the picture of a shot. $false if it is empty: then the one of the game is used
function Save-Picture([string] $name, $bitmap) {
    if (-not $bitmap) { return $false }
    $file = Join-Path $out "$name.png"
    try {
        # one colour everywhere is no picture. A dark night still has some differences
        if ([Storm.Picture]::Range($bitmap)[0] -eq 0) { return $false }
        $script:pictures[$name] = @(Get-MeanColour $bitmap)
        $bitmap.Save($file, [Drawing.Imaging.ImageFormat]::Png)
    } finally { $bitmap.Dispose() }
    $hash = (Get-FileHash $file -Algorithm MD5).Hash
    if ($script:hashes.ContainsKey($hash)) { Add-Problem "$name is the same picture as $($script:hashes[$hash]): the window has stopped" }
    $script:hashes[$hash] = $name
    $true
}

function Start-Round($round, [bool] $quick) {
    $world = $worlds[$round.Terrain]
    $copy = Join-Path $missions "pictures.$world"
    $hemtt = $null
    $game = $null
    $roundName = "$($round.Terrain)$(if ($round.Intensities) { ' ' + ($round.Intensities -join '/') + ' %' })"

    if (Get-Process arma3_x64 -ErrorAction SilentlyContinue) { Add-Problem "$roundName`: not started, another Arma 3 is running"; return }
    try {
        # --- the mission
        if (Test-Path $copy) { Remove-Item -Recurse -Force $copy }
        New-Item -ItemType Directory $copy | Out-Null
        Copy-Item (Join-Path $PSScriptRoot 'pictures\*') $copy -Include '*.sqf', '*.sqm'
        Copy-Item (Join-Path $PSScriptRoot "pictures\$Series\*") $copy
        $clouds = $round.Overcast.ToString('0.###', $invariant)
        $sqm = Join-Path $copy 'mission.sqm'
        $text = [IO.File]::ReadAllText($sqm) -replace '(startWeather|forecastWeather)=[\d.]+;', "`$1=$clouds;"
        [IO.File]::WriteAllText($sqm, $text)
        $list = { param($items) '[' + (@($items | ForEach-Object { "`"$_`"" }) -join ',') + ']' }
        $intensityList = @($round.Intensities | ForEach-Object { ($_ / 100).ToString($invariant) }) -join ','
        $run = '[["storms",{0}],["intensities",[{1}]],["views",{2}],["times",{3}],["presets",{4}],["monitorTest",{5}]]' -f `
            (& $list $Storm), $intensityList, (& $list $View), (& $list $Time), (& $list $Preset), ([string][bool] $MonitorTest).ToLowerInvariant()
        [IO.File]::WriteAllText((Join-Path $copy 'run.sqf'), $run)

        # --- start. hemtt may only return when the game has quit, or never: it runs on the side and gets no input
        $start = Get-Date
        $log = Join-Path $out "hemtt_$($script:roundNumber).log"
        $nothing = Join-Path $out 'no_input.txt'
        [IO.File]::WriteAllText($nothing, '')
        $arguments = @('launch') + $Profiles + "pictures_$($round.Terrain)"
        if ($quick) { $arguments += '-Q' }
        Write-Host "$(Get-Date -Format HH:mm:ss) $roundName - hemtt $($arguments -join ' ')"
        $hemtt = Start-Process hemtt -ArgumentList $arguments -WorkingDirectory $root -NoNewWindow -PassThru `
            -RedirectStandardInput $nothing -RedirectStandardOutput $log -RedirectStandardError "$log.err"
        [Storm.Limit]::Watch($hemtt)
        if (-not [Storm.Job]::Add($hemtt)) { Write-Warning 'The game would stay open if this script is closed by force' }

        $startLimit = $start.AddMinutes(6)
        while (-not $game) {
            if ((Get-Date) -gt $deadline) { $script:timeUp = $true; Add-Problem "$roundName`: time limit before the game was there"; return }
            if ((Get-Date) -gt $startLimit) { Add-Problem "$roundName`: the game did not start within 6 minutes, see $(Split-Path $log -Leaf)"; return }
            if ($hemtt.HasExited -and $hemtt.ExitCode -gt 0) { Add-Problem "$roundName`: hemtt launch failed, see $(Split-Path $log -Leaf)"; return }
            Start-Sleep -Seconds 1
            $game = Get-OwnGame
        }
        [Storm.Limit]::Watch($game)
        Write-Host "$(Get-Date -Format HH:mm:ss) game running (pid $($game.Id))"

        # --- pictures
        $script:position = 0
        $script:rest = ''
        $rpt = $null
        $measuring = $false
        $mark = ''
        $done = $false
        $count = 0
        $pending = New-Object Collections.Generic.Queue[object]
        # loading takes longer than any step of a mission
        $stallLimit = (Get-Date).AddMinutes($StallMinutes + 4)
        $nextBackup = Get-Date

        while (-not $game.HasExited) {
            if ((Get-Date) -gt $deadline) { $script:timeUp = $true; Add-Problem "$roundName`: time limit of $TimeoutMinutes minutes, the game was closed"; break }
            if ((Get-Date) -gt $stallLimit) { Add-Problem "$roundName`: no progress for minutes, maybe a popup. The game was closed"; break }
            Start-Sleep -Milliseconds $(if ($measuring) { 20 } else { 100 })

            if (-not $rpt) {
                $rpt = Get-ChildItem $rptDir -Filter 'arma3_x64_*.rpt' | Where-Object { $_.CreationTime -ge $game.StartTime } |
                    Sort-Object CreationTime | Select-Object -First 1
                if (-not $rpt) { continue }
                Write-Host "         RPT: $($rpt.FullName)"
            }
            if (-not $measuring -and (Get-Date) -gt $nextBackup) { Move-Backup $backup; $nextBackup = (Get-Date).AddSeconds(5) }

            foreach ($line in @(Read-MissionLine $rpt.FullName)) { $pending.Enqueue($line) }
            while ($pending.Count) {
                $line = $pending.Dequeue()
                $stallLimit = (Get-Date).AddMinutes($StallMinutes)
                switch ($line.Kind) {
                    'mark' { $mark = $line.Text }
                    'series' { $measuring = $line.Text -eq 'begin'; $mark = '' }
                    'done' { $done = $true }
                    'check' { $values.Add("  $($line.Text)") }
                    'ERROR' { Add-Problem "$roundName`: $($line.Text)" }
                    'display' {
                        if ($MonitorTest) {
                            Write-Host "         monitor $($line.Text)"
                            if ($line.Text -eq 'off') { [Storm.Native]::DisplayOff() } else { [Storm.Native]::DisplayOn() }
                        }
                    }
                    'shot' {
                        $shot = $line.Text.Split('|')[0]
                        # rounds on several terrains have the same names
                        $name = if ($Series -ne 'fog' -and $Terrain.Count -gt 1) { "$($round.Terrain)-$shot" } else { $shot }
                        # without a storm, every round has other clouds
                        if ($Series -eq 'storms' -and $shot -like 'none-*') { $name = $name -replace '\d+$', ('{0:000}' -f $round.Intensities[0]) }
                        $bitmap = $null
                        try { $bitmap = Get-WindowPicture $game } catch { Write-Warning "$name`: $($_.Exception.Message)" }
                        # before saving, which takes about a second: has the mission moved on already?
                        foreach ($new in @(Read-MissionLine $rpt.FullName)) { $pending.Enqueue($new) }
                        if ($pending | Where-Object { $_.Kind -eq 'next' -and $_.Text -eq $shot }) {
                            Add-Problem "$name was taken too late and may show the next picture"
                        }
                        if (-not (Save-Picture $name $bitmap)) { $script:missing[$name] = $shot }
                        $count++
                        $values.Add("$name | $(@($line.Text.Split('|') | Select-Object -Skip 1) -join ' | ')")
                        Write-Host "         $name"
                    }
                }
            }

            if ($measuring) {
                $bitmap = Get-WindowPicture $game
                if (-not $bitmap) { continue }
                $colour = Get-MeanColour $bitmap
                $bitmap.Dispose()
                $step = 0
                if ($measured.Count) {
                    $last = $measured[$measured.Count - 1]
                    $step = [Math]::Max([Math]::Abs($colour[0] - $last.Red), [Math]::Max([Math]::Abs($colour[1] - $last.Green), [Math]::Abs($colour[2] - $last.Blue)))
                }
                $measured.Add([pscustomobject]@{
                    Seconds = [Math]::Round(((Get-Date) - $start).TotalSeconds, 2)
                    Red = $colour[0]; Green = $colour[1]; Blue = $colour[2]
                    Step = [Math]::Round($step, 2)
                    Mark = $mark
                })
            }
        }
        Stop-Own $game
        # the last lines: the game may have quit right after them
        if ($rpt) {
            foreach ($line in @(Read-MissionLine $rpt.FullName)) { if ($line.Kind -eq 'done') { $done = $true } }
            $errors = @(Select-String -Path $rpt.FullName -Pattern 'Error in expression', 'Warning Message:' -SimpleMatch)
            if ($errors) { Add-Problem "$roundName`: $($errors.Count) script errors or popups, the first: $($errors[0].Line.Trim())" }
            Copy-Item $rpt.FullName (Join-Path $out "game_$($script:roundNumber).rpt")
        } else { Add-Problem "$roundName`: no RPT" }
        if (-not $done) { Add-Problem "$roundName`: the mission did not finish" }
        if ($count -eq 0) { Add-Problem "$roundName`: no pictures" }
    } finally {
        Stop-Own $game
        # the game can have started in the very last moment
        if (-not $game) { $late = Get-OwnGame; if ($late) { Stop-Own $late } }
        if ($hemtt -and -not $hemtt.HasExited) { [void]$hemtt.WaitForExit(5000); Stop-Own $hemtt }
        Move-Backup $backup
        if (Test-Path $copy) { Remove-Item -Recurse -Force $copy -ErrorAction SilentlyContinue }

        # black windows: the picture of the game
        foreach ($name in @($script:missing.Keys)) {
            $file = Join-Path $backup "$($script:missing[$name]).png"
            if (Test-Path $file) { Copy-Item $file (Join-Path $out "$name.png"); $script:fromGame.Add($name) }
            else { Add-Problem "$name is missing" }
        }
        $script:missing = @{}
        Get-ChildItem $backup -Filter '*.png' | Remove-Item -Force -ErrorAction SilentlyContinue
    }
}

$roundNumber = 0
$missing = @{}
$fromGame = New-Object Collections.Generic.List[string]
try {
    foreach ($round in $rounds) {
        if ($timeUp) { break }
        $roundNumber++
        # later rounds use the same build, also if somebody changes a file during the run
        Start-Round $round ($roundNumber -gt 1)
    }
} catch {
    Add-Problem "The script stopped: $($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))"
} finally {
    if ($MonitorTest) { [Storm.Native]::DisplayOn() }
    [Storm.Native]::StayAwake($false)
}

# the game is closed, only the overview is left
[Storm.Limit]::Start(300, $readme)

if ($fromGame.Count) {
    $text = "$($fromGame.Count) pictures are from the screenshot command of the game, because the window was black"
    # it leaves out what these two series are about
    if ($Series -in 'storms', 'post') { Add-Problem "$text. They have no colour corrections and no film grain: $($fromGame -join ', ')" } else { Write-Host $text }
}

# ---------------------------------------------------------------- monitor test
if ($MonitorTest -and $pictures.Count) {
    $on = @($pictures.Keys | Where-Object { $_ -like 'monitor-on-*' } | ForEach-Object { , $pictures[$_] })
    $off = @($pictures.Keys | Where-Object { $_ -like 'monitor-off-*' })
    if ($off.Count -lt 8) { Add-Problem "only $($off.Count) of 8 pictures with the monitor off" }
    if ($on.Count) {
        foreach ($name in $off) {
            $difference = (0..2 | ForEach-Object { [Math]::Abs($pictures[$name][$_] - $on[0][$_]) } | Measure-Object -Maximum).Maximum
            if ($difference -gt 25) { Add-Problem "$name looks different from the picture with the monitor on (mean colour differs by $difference)" }
        }
    } else { Add-Problem 'no picture with the monitor on' }
}

# ---------------------------------------------------------------- result
if ($measured.Count) { $measured | Export-Csv (Join-Path $out 'series.csv') -NoTypeInformation -Encoding UTF8 }
try { New-Overview $out } catch { Add-Problem "no overview: $($_.Exception.Message)" }
Remove-Item (Join-Path $out 'no_input.txt') -ErrorAction SilentlyContinue
Remove-Item $backup -Recurse -Force -ErrorAction SilentlyContinue

$look = if ($MonitorTest) {
    '- Do the pictures monitor-off-1 to 8 look like monitor-on-1, with colours, grain and moving dust?',
    '- Verdict OK: series can run while the monitor is off. Otherwise use -KeepDisplayOn, which switches it on and keeps it on.'
} else { switch ($Series) {
    'storms' {
        '- The vehicles stand at 12, 40, 100 and 200 m. How far can you see at 25, 50 and 100 %? Is every step clearly stronger?',
        '- Do particles, fog, sky and colours fit together, or does one of them stand out?',
        '- foot: single particles should not look like dots or squares right in front of the camera.',
        '- car and air: are there particles ahead, or does the storm stay behind? From the air: the fog is the same at every altitude, can you still see anything?',
        '- Is the fog right? The storms use the simple fog 0.9 (SnowStorm_lessFog 0.7), and 0.9 was only an estimate. If not, which of the fog pictures fits better?',
        '- dusk and night: do dust and snow glow in the dark? Are the lamps visible through the storm?',
        '- none-...: the same view without the storm, with the clouds of that intensity.',
        "- Snow below an overcast of 0.5 doesn't fall, that is a limit of the game. The overcast of every picture is in the list."
    }
    'particles' {
        '- Is the amount at 25 and 50 % clearly less than at 100 %?',
        '- foot_Snow_100_06 to 42: the amount of snow has to stay the same over time.',
        '- car, heli, jet: are there particles ahead of the vehicle, and none inside?'
    }
    'post' {
        '- none_start and none_end have to look the same, except for the clouds.',
        '- 25 and 50 % of a colour correction look the same, because it has a minimum of 50 %.',
        '- series.csv: the colour has to move in straight lines. A step is only right at the mark "late joiner".'
    }
    'fog' {
        '- Static_90 is the fog of the storms, and an estimate. Is it too thin or too thick? Compare it with Static_70 and Dynamic_40.',
        '- Compare low and high of the same preset: they have to be similar.',
        '- air: with the dynamic fog, the sky should be clearer than at low.',
        '- The same preset on several terrains: is one of them much thicker? Livonia is much thinner, that is known (#63).'
    }
} }

$seconds = [int]((Get-Date) - $runStart).TotalSeconds
$taken = $pictures.Count + $fromGame.Count
$verdict = if ($timeUp) { 'TIME LIMIT' } elseif ($problems.Count) { 'FAILED' } else { 'OK' }
$verdictLine = "Verdict: $verdict - $taken pictures, $($problems.Count) problems, $([Math]::Floor($seconds / 60)) min $($seconds % 60) s"
$patch = if (Test-Path (Join-Path $out 'changes.patch')) { 'with local changes, see changes.patch' } else { 'without local changes' }

$lines = @(
    "$label, $($runStart.ToString('yyyy-MM-dd HH:mm'))", $verdictLine, '',
    "Built from commit $commit, $patch"
    if ($newFiles) { "New files that are not in changes.patch: $($newFiles -join ', ')" }
    "Terrain: $($Terrain -join ', ')"
    if ($Series -eq 'storms' -and -not $MonitorTest) { "Storms: $($Storm -join ', ') - intensity $($percents -join ', ') % - $($View -join ', ') - $($Time -join ', ')" }
    if ($Preset) { "Presets: $($Preset -join ', ')" }
    ''
    'What to look at'
    $look
    if ($problems.Count) { ''; 'Problems'; $problems | ForEach-Object { "- $_" } }
    ''
    'Values of every picture'
    $values
)
[IO.File]::WriteAllLines($readme, [string[]] $lines)
[Storm.Limit]::Cancel()

Write-Host "`nFolder: $out"
if ($measured.Count) {
    Write-Host 'Largest change between two measurements, per step of the mission:'
    $measured | Group-Object Mark | ForEach-Object {
        $largest = $_.Group | Sort-Object Step | Select-Object -Last 1
        '{0,6}  at {1,7} s  {2}' -f $largest.Step, $largest.Seconds, $_.Name
    }
}
$problems | ForEach-Object { Write-Host "- $_" }
Write-Host $verdictLine -ForegroundColor $(if ($verdict -eq 'OK') { 'Green' } else { 'Red' })
if ($timeUp) { exit 3 }
if ($problems.Count) { exit 1 }
exit 0
