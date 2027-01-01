# Claude Code status line for Windows (PowerShell 5.1+ compatible, ASCII-only source)
$ErrorActionPreference = 'SilentlyContinue'

try {
    $stdin = [Console]::OpenStandardInput()
    $reader = New-Object System.IO.StreamReader($stdin, [System.Text.Encoding]::UTF8)
    $raw = $reader.ReadToEnd()
} catch { $raw = '' }
if ([string]::IsNullOrWhiteSpace($raw)) { exit 0 }
try { $j = $raw | ConvertFrom-Json } catch { exit 0 }

$model = [string]$j.model.display_name
$cwd = [string]$j.workspace.current_dir
if (-not $cwd) { $cwd = [string]$j.cwd }

$cost = 0.0
if ($null -ne $j.cost -and $null -ne $j.cost.total_cost_usd) { $cost = [double]$j.cost.total_cost_usd }
$ms = 0.0
if ($null -ne $j.cost -and $null -ne $j.cost.total_duration_ms) { $ms = [double]$j.cost.total_duration_ms }
$pctD = 0.0
if ($null -ne $j.context_window -and $null -ne $j.context_window.used_percentage) { $pctD = [double]$j.context_window.used_percentage }

$pct = [int][math]::Floor($pctD)
if ($pct -lt 0) { $pct = 0 }
if ($pct -gt 100) { $pct = 100 }

$esc = [char]27
$cyan = "$esc[36m"
$green = "$esc[32m"
$yellow = "$esc[33m"
$red = "$esc[31m"
$reset = "$esc[0m"

if ($pct -ge 90) { $barColor = $red }
elseif ($pct -ge 70) { $barColor = $yellow }
else { $barColor = $green }

$filled = [int][math]::Floor($pct / 10)
$empty = 10 - $filled
$block = [char]::ConvertFromUtf32(0x2588)
$light = [char]::ConvertFromUtf32(0x2591)
$bar = ($block * $filled) + ($light * $empty)

$mins = [int][math]::Floor($ms / 60000)
$secs = [int][math]::Floor(($ms % 60000) / 1000)
$costFmt = '$' + $cost.ToString('0.00', [System.Globalization.CultureInfo]::InvariantCulture)

$dirName = ''
if ($cwd) {
    $parts = @($cwd -split '[\\/]' | Where-Object { $_ -ne '' })
    if ($parts.Count -gt 0) { $dirName = $parts[$parts.Count - 1] }
}

$folder = [char]::ConvertFromUtf32(0x1F4C1)
$leaf = [char]::ConvertFromUtf32(0x1F33F)
$timer = [char]::ConvertFromUtf32(0x23F1) + [char]0xFE0F

$branch = ''
$gitCmd = $null
$gc = Get-Command git -ErrorAction SilentlyContinue | Select-Object -First 1
if ($gc) { $gitCmd = $gc.Source }
if (-not $gitCmd -and (Test-Path 'C:\Program Files\Git\cmd\git.exe')) {
    $gitCmd = 'C:\Program Files\Git\cmd\git.exe'
}
if ($gitCmd -and $cwd) {
    $null = & $gitCmd -C $cwd rev-parse --git-dir 2>$null
    if ($LASTEXITCODE -eq 0) {
        $b = (& $gitCmd -C $cwd branch --show-current 2>$null | Out-String).Trim()
        if ($b) { $branch = " | $leaf $b" }
    }
}

$line1 = "${cyan}[$model]${reset} $folder $dirName$branch"
$line2 = "${barColor}${bar}${reset} ${pct}% | ${yellow}${costFmt}${reset} | ${timer} ${mins}m ${secs}s"

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
[Console]::Out.WriteLine($line1)
[Console]::Out.WriteLine($line2)
