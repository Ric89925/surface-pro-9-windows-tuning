& {
# Surface Pro 9 routine check v3.33 (9 Dec; new in v3.33: expects full rebuild v1.29: chassiscap v3.6 (the file is checked by SHA-256; battery boost since boot with the process that started each one; how many engagements began by the new slow-climb test) and bt-standby v8 as that rebuild installs it; new section 8: Wi-Fi power saving on battery, the browser switch on every Chromium shortcut and command, and dwm graphics memory against the time since dwm started. v3.32: expected the bt-standby v8 patch of 9 Dec (off is also sent by the helper inside the screen-off signal; SearchHost restart after a wake) and reports what the helper did at each screen-off; rebuild 1.28 still installed bt-standby v5 and plain chassiscap v3.5. v3.31: named rebuild 1.28 (battery refresh rate 100 Hz; the check reads both rates from the task, so nothing else changed). v3.30: expects bt-standby v5 again; fixes the test for a real Bluetooth miss, which read the result with its comma ("Already,") and so never matched since v3.23; a late "Bluetooth off" line is no longer called harmless; a busy dwm at idle is reported. v3.25 to v3.29 belonged to the withdrawn bt-standby v6 and v7. v3.24: expected chassiscap v3.5 and rebuild 1.28, and the battery speed line says it is the boosted speed; v3.23: a late "Bluetooth off" log line is INFO, not WARN, unless the next wake found Bluetooth still on; the idle line lists the busiest processes, not only dwm; v3.22 added asleep means asleep (bt-standby v5, rebuild 1.28): its script(s), tasks and running watcher, Bluetooth off at each recent screen-off, wake timers; v3.20 added panel self-refresh (PSR2Disable and PsrDisableInAc); v3.19 added the refresh rate by power source (task sp9-refresh), the graphics driver version, and the idle check now also flags high idle power while the CPU is quiet; expects the fan gear the rebuild sets (5 / 6); battery health now comes from the Windows battery report; checks that Windows background throttling is off; the speed test's load is exempted from it either way; v3.15 added memory, battery health, tablet mode, fan gear and an idle check for the stuck display power state; updates manual or notify-only; both modes Recommended; plugged in = p3, or the p2 / p1 fallbacks; battery = tuning v5.8 with chassiscap v3.6 boost, or the v5.7 / v5.6 / v5.5 / v5.4 / v4 fallbacks). Read-only except one 8-second single-thread speed test.
$rcLevels = New-Object System.Collections.Generic.List[string]
function Write-RcLine([string]$level, [string]$text) {
  $palette = @{PASS='Green';FAIL='Red';WARN='Yellow';INFO='Gray';HEAD='Cyan'}
  if ($level -eq 'HEAD') { Write-Host "`n=== $text ===" -ForegroundColor Cyan; return }
  $rcLevels.Add($level)
  Write-Host "[$level] $text" -ForegroundColor $palette[$level]
}
function Get-RcPair([string]$store, [string]$name) {
  $pair = @{AC=$null; DC=$null}
  $text = powercfg /qh $store SUB_PROCESSOR $name 2>$null
  foreach ($source in 'AC', 'DC') {
    $hit = $text | Select-String "Current $source Power Setting Index" | Select-Object -First 1
    if ($hit -and ($hit.Line -match '0x([0-9a-fA-F]+)')) { $pair[$source] = [Convert]::ToInt32($Matches[1], 16) }
  }
  return $pair
}
function Get-RcLogTime([string]$line) {
  try { return [datetime]::ParseExact($line.Substring(0, 14), 'MM-dd HH:mm:ss', [Globalization.CultureInfo]::InvariantCulture) } catch { return [datetime]::MinValue }
}

Write-RcLine 'HEAD' '1. State'
Add-Type -Namespace Sp9Check -Name Native -ErrorAction SilentlyContinue -MemberDefinition '[DllImport("kernel32.dll")] public static extern bool GetSystemPowerStatus(out SPS s); public struct SPS{public byte AC;public byte Flag;public byte Pct;public byte Saver;public int Life;public int Full;}'
$power = New-Object 'Sp9Check.Native+SPS'
[void][Sp9Check.Native]::GetSystemPowerStatus([ref]$power)
$sourceWord = 'on battery'
if ($power.AC -eq 1) { $sourceWord = 'plugged in' }
$boot = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
Write-RcLine 'INFO' ('{0:yyyy-MM-dd HH:mm} | {1}, battery {2}% | last boot {3:MM-dd HH:mm}' -f (Get-Date), $sourceWord, $power.Pct, $boot)
if ($power.Saver -eq 1) { Write-RcLine 'WARN' 'Energy saver is ON: Windows slows everything while it is' } else { Write-RcLine 'PASS' 'Energy saver is off' }
try {
  $osNow = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
  $memPct = [int](100 - 100 * $osNow.FreePhysicalMemory / $osNow.TotalVisibleMemorySize)
  if ($memPct -ge 90) { Write-RcLine 'INFO' "Memory is $memPct% full: that alone can cause scroll lag and stutter (close browser tabs or apps)" } else { Write-RcLine 'INFO' "Memory in use: $memPct%" }
} catch { Write-RcLine 'INFO' 'Memory use could not be read' }
try {
  # v3.15 to v3.17 asked the WMI battery classes, which did not answer on this Surface; the Windows battery report does.
  $reportFile = Join-Path $env:TEMP 'sp9-battery-report.xml'
  Remove-Item -LiteralPath $reportFile -Force -ErrorAction SilentlyContinue
  & powercfg /batteryreport /xml /output $reportFile 2>$null | Out-Null
  [xml]$reportXml = Get-Content -LiteralPath $reportFile -Raw -ErrorAction Stop
  Remove-Item -LiteralPath $reportFile -Force -ErrorAction SilentlyContinue
  $batteryNode = @($reportXml.BatteryReport.Batteries.Battery)[0]
  $designMwh = [double]$batteryNode.DesignCapacity; $fullMwh = [double]$batteryNode.FullChargeCapacity
  if ($designMwh -gt 0 -and $fullMwh -gt 0) { Write-RcLine 'INFO' ('Battery holds {0:N1} Wh of its original {1:N1} Wh ({2:N0}% health)' -f ($fullMwh / 1000), ($designMwh / 1000), ($fullMwh / $designMwh * 100)) }
  else { Write-RcLine 'INFO' 'Battery health: the Windows battery report holds no capacity figures' }
} catch { Write-RcLine 'INFO' "Battery health could not be read: $($_.Exception.Message)" }
$modeKey = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes'
$acMode = [string]$modeKey.ActiveOverlayAcPowerScheme
$dcMode = [string]$modeKey.ActiveOverlayDcPowerScheme
$betterGuid = '3af9b8d9-7c97-431d-ad78-34a8bfea439f'
if (-not $acMode -or $acMode -eq '00000000-0000-0000-0000-000000000000') { Write-RcLine 'PASS' 'Plugged-in power mode: Recommended' } else { Write-RcLine 'WARN' "Plugged-in power mode is not Recommended ($acMode); its own copies override the plan" }
if (-not $dcMode -or $dcMode -eq '00000000-0000-0000-0000-000000000000') { Write-RcLine 'PASS' 'Battery power mode: Recommended' } else { Write-RcLine 'WARN' "Battery power mode is not Recommended ($dcMode)" }

Write-RcLine 'HEAD' '2. ThrottleStop and chassiscap'
$tsTask = Get-ScheduledTask -TaskName ThrottleStop -ErrorAction SilentlyContinue
if (-not $tsTask) { Write-RcLine 'FAIL' 'No scheduled task named ThrottleStop' }
elseif ($tsTask.State -eq 'Disabled' -or @($tsTask.Triggers | Where-Object { $_.Enabled }).Count -eq 0) { Write-RcLine 'FAIL' "ThrottleStop autostart is off (task state $($tsTask.State))" }
else { Write-RcLine 'PASS' "ThrottleStop autostart is on (task state $($tsTask.State))" }
if (Get-Process ThrottleStop -ErrorAction SilentlyContinue) { Write-RcLine 'PASS' 'ThrottleStop is running (100 W limits active)' } else { Write-RcLine 'FAIL' 'ThrottleStop is not running: the Surface is on its own lower power limits' }
$ccTask = Get-ScheduledTask -TaskName chassiscap -ErrorAction SilentlyContinue
if ($ccTask -and $ccTask.State -eq 'Running') { Write-RcLine 'PASS' 'chassiscap task is running' } else { Write-RcLine 'FAIL' 'chassiscap task is not running' }
if (Test-Path 'C:\ProgramData\chassiscap\chassiscap.ps1') { Write-RcLine 'PASS' 'chassiscap script file is present' } else { Write-RcLine 'FAIL' 'C:\ProgramData\chassiscap\chassiscap.ps1 is missing' }
# The governor file itself (new in v3.33): full rebuild v1.29 installs chassiscap v3.6, checked here by SHA-256.
$ccWant = '8386c7dab719866088035818c75b0800e16b36b0efe2c325a1359b17c5986d69'
try {
  $ccText = [IO.File]::ReadAllText('C:\ProgramData\chassiscap\chassiscap.ps1')
  if ($ccText.Length -gt 0 -and $ccText[0] -eq [char]0xFEFF) { $ccText = $ccText.Substring(1) }
  $ccText = $ccText.Replace("`r`n", "`n").TrimEnd([char]13, [char]10)
  $ccSha = [Security.Cryptography.SHA256]::Create()
  try { $ccHash = ([BitConverter]::ToString($ccSha.ComputeHash([Text.Encoding]::UTF8.GetBytes($ccText))) -replace '-', '').ToLowerInvariant() } finally { $ccSha.Dispose() }
  if ($ccHash -eq $ccWant) { Write-RcLine 'PASS' 'chassiscap.ps1 is v3.6 (SHA-256 match): boost by process rule and P-core level 1.6, earlier start on a slow climb' }
  else { Write-RcLine 'FAIL' 'chassiscap.ps1 is not the v3.6 file that full rebuild v1.29 installs (SHA-256 differs). Run the full rebuild v1.29' }
} catch { Write-RcLine 'INFO' "chassiscap.ps1 could not be read for its SHA-256 check: $($_.Exception.Message)" }
$logFile = 'C:\ProgramData\chassiscap\log.txt'
$logLines = @(Get-Content $logFile -ErrorAction SilentlyContinue)
$throttlingNow = $false
$boostNow = $false
if ($logLines.Count -eq 0) { Write-RcLine 'FAIL' 'chassiscap log is missing or empty' }
else {
  $bootLines = @($logLines | Where-Object { $_.Length -ge 14 -and (Get-RcLogTime $_) -ge $boot.AddMinutes(-1) })
  $startCount = @($bootLines | Where-Object { $_ -match 'start v3\.6' }).Count
  if ($startCount -ge 1) { Write-RcLine 'PASS' "chassiscap v3.6 started after this boot ($startCount start line(s))" } else { Write-RcLine 'FAIL' 'No "start v3.6" line since this boot (run the full rebuild v1.29 if chassiscap is older)' }
  if ($startCount -gt 3) { Write-RcLine 'WARN' "chassiscap started $startCount times since boot: it may be crashing and being restarted by its watchdog" }
  $engages = @($bootLines | Where-Object { $_ -match 'engage on' }).Count
  $errorLines = @($bootLines | Where-Object { $_ -match ' error \d+:' }).Count
  $resumes = @($bootLines | Where-Object { $_ -match 'resumed after error' }).Count
  $gaveUp = @($bootLines | Where-Object { $_ -match 'five errors' }).Count
  $meterLost = @($bootLines | Where-Object { $_ -match 'power meter cannot' }).Count
  $clamps = @($bootLines | Where-Object { $_ -match 'possible clamp' }).Count
  $brakes = @($bootLines | Where-Object { $_ -match 'emergency brake' }).Count
  $fallbacks = @($bootLines | Where-Object { $_ -match 'not holding' }).Count
  Write-RcLine 'INFO' "Since boot: $engages engagement(s), $errorLines error line(s), $resumes resume(s), $meterLost power-meter dropout(s)"
  # New in v3.33: which test began each engagement (v3.6 writes it at the end of the line), and the battery boost since boot.
  $slowStarts = @($bootLines | Where-Object { $_ -match 'engage on .* test: slow climb' }).Count
  if ($engages -gt 0) { Write-RcLine 'INFO' "Of the $engages engagement(s) since boot, $slowStarts began by the slow-climb test that is new in v3.6 (it steps in from 47.0 C when 90 s ahead reaches 49.5 C)" }
  $boostOnAt = $null; $boostSec = 0.0; $boostCount = 0; $boostLong = 0.0; $boostWho = @{}
  foreach ($boostLine in $bootLines) {
    if ($boostLine -match 'boost on:') {
      $boostOnAt = Get-RcLogTime $boostLine; $boostCount++
      $boostName = 'not named'
      if ($boostLine -match 'busiest process (\S+) \d') { $boostName = [string]$Matches[1] }
      if ($boostWho.ContainsKey($boostName)) { $boostWho[$boostName]++ } else { $boostWho[$boostName] = 1 }
    }
    elseif ($null -ne $boostOnAt -and $boostLine -match 'boost off|boost restored|start v3') {
      $boostOne = ((Get-RcLogTime $boostLine) - $boostOnAt).TotalSeconds
      if ($boostOne -gt 0 -and $boostOne -lt 86400) { $boostSec += $boostOne; if ($boostOne -gt $boostLong) { $boostLong = $boostOne } }
      $boostOnAt = $null
    }
  }
  if ($null -ne $boostOnAt) {
    $boostOne = ((Get-Date) - $boostOnAt).TotalSeconds
    if ($boostOne -gt 0 -and $boostOne -lt 86400) { $boostSec += $boostOne; if ($boostOne -gt $boostLong) { $boostLong = $boostOne } }
  }
  $boostUpMin = [math]::Max(1.0, ((Get-Date) - $boot).TotalMinutes)
  if ($boostCount -eq 0) { Write-RcLine 'INFO' 'Battery boost: not started since boot' }
  else {
    $boostWhoText = (@($boostWho.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 6 | ForEach-Object { '{0} {1}' -f $_.Key, $_.Value }) -join ', ')
    $boostPct = 100.0 * $boostSec / ($boostUpMin * 60)
    $boostText = ('Battery boost since boot: {0} time(s), {1:N0} s in all (longest {2:N0} s), {3:N0}% of the {4:N0} min since boot; time asleep or plugged in is part of those minutes, so the share of battery use is higher. Busiest process at each start: {5}' -f $boostCount, $boostSec, $boostLong, $boostPct, $boostUpMin, $boostWhoText)
    if ($boostUpMin -ge 20 -and $boostPct -ge 50) { Write-RcLine 'WARN' "$boostText. The boost is on most of the time, which is what the levels of 9 Dec were set to stop (it was about 70% with the P-core level at 0.8, about 7% after). Open an issue on GitHub with this output" }
    else { Write-RcLine 'INFO' $boostText }
  }
  if ($gaveUp -gt 0) { Write-RcLine 'FAIL' "chassiscap gave up and released its limit $gaveUp time(s) after repeated errors" }
  elseif ($errorLines -gt 0) { Write-RcLine 'WARN' "chassiscap logged $errorLines error line(s) since boot; it kept its limit and carried on" }
  else { Write-RcLine 'PASS' 'No chassiscap errors since boot' }
  if ($clamps -gt 0) { Write-RcLine 'WARN' "$clamps possible 400 MHz clamp(s) since boot (CPU 0 under 700 MHz while it was busy); see the possible clamp lines in the log for tz04 and power" } else { Write-RcLine 'PASS' 'No clamp seen since boot' }
  if ($brakes -gt 0) { Write-RcLine 'WARN' "$brakes emergency brake(s) since boot (tz04 reached 49.6 C)" }
  if ($fallbacks -gt 0) { Write-RcLine 'WARN' "Frequency cap was not obeyed $fallbacks time(s); the coarse lever took over" }
  $lastEngage = -1; $lastRest = -1
  for ($index = 0; $index -lt $logLines.Count; $index++) {
    if ($logLines[$index] -match 'engage on') { $lastEngage = $index }
    if ($logLines[$index] -match 'release at|levers released|start v3') { $lastRest = $index }
  }
  $throttlingNow = ($lastEngage -gt $lastRest)
  $lastBoostOn = -1; $lastBoostOff = -1
  for ($index = 0; $index -lt $logLines.Count; $index++) {
    if ($logLines[$index] -match 'boost on:') { $lastBoostOn = $index }
    if ($logLines[$index] -match 'boost off|boost restored|start v3') { $lastBoostOff = $index }
  }
  $boostNow = ($lastBoostOn -gt $lastBoostOff)
  if ($boostNow) { Write-RcLine 'INFO' 'chassiscap battery boost is on right now (sustained load): battery EPP is temporarily 40 or lower' }
  if ($throttlingNow) { Write-RcLine 'INFO' 'chassiscap is throttling right now (chassis is hot)' } else { Write-RcLine 'INFO' 'chassiscap is idle right now (no limit applied)' }
  Write-Host "  last log line: $($logLines[$logLines.Count - 1])"
}

Write-RcLine 'HEAD' '3. Tuning values (read back from the power plan)'
$batterySets = [ordered]@{
  'v5.8' = [ordered]@{CPMINCORES1=0;CPMINCORES=0;SCHEDPOLICY=4;SHORTSCHEDPOLICY=4;PERFEPP1=60;PERFEPP=70;PERFBOOSTMODE=2;LATENCYHINTPERF1=50;LATENCYHINTUNPARK1=100;LATENCYHINTPERF=50;LATENCYHINTUNPARK=50;SYSCOOLPOL=1;HETEROCLASS1INITIALPERF=50}
  'v5.7 (previous: touch does not raise the P-cores)' = [ordered]@{CPMINCORES1=0;CPMINCORES=0;SCHEDPOLICY=4;SHORTSCHEDPOLICY=4;PERFEPP1=60;PERFEPP=70;PERFBOOSTMODE=2;LATENCYHINTPERF1=0;LATENCYHINTUNPARK1=100;LATENCYHINTPERF=50;LATENCYHINTUNPARK=50;SYSCOOLPOL=1;HETEROCLASS1INITIALPERF=50}
  'v5.6 (previous: eagerness 20 / 40)' = [ordered]@{CPMINCORES1=0;CPMINCORES=0;SCHEDPOLICY=4;SHORTSCHEDPOLICY=4;PERFEPP1=20;PERFEPP=40;PERFBOOSTMODE=2;LATENCYHINTPERF1=0;LATENCYHINTUNPARK1=100;LATENCYHINTPERF=50;LATENCYHINTUNPARK=50;SYSCOOLPOL=1;HETEROCLASS1INITIALPERF=50}
  'v5.5 (previous: eagerness 40 / 10, E-cores full speed on touch)' = [ordered]@{CPMINCORES1=0;CPMINCORES=0;SCHEDPOLICY=4;SHORTSCHEDPOLICY=4;PERFEPP1=40;PERFEPP=10;PERFBOOSTMODE=2;LATENCYHINTPERF1=0;LATENCYHINTUNPARK1=100;LATENCYHINTPERF=100;LATENCYHINTUNPARK=50;SYSCOOLPOL=1;HETEROCLASS1INITIALPERF=50}
  'v5.4 (P-cores wake at full speed)' = [ordered]@{CPMINCORES1=0;CPMINCORES=0;SCHEDPOLICY=4;SHORTSCHEDPOLICY=4;PERFEPP1=40;PERFEPP=10;PERFBOOSTMODE=2;LATENCYHINTPERF1=0;LATENCYHINTUNPARK1=100;LATENCYHINTPERF=100;LATENCYHINTUNPARK=50;SYSCOOLPOL=1;HETEROCLASS1INITIALPERF=100}
  'v4 (P-cores-first fallback)' = [ordered]@{CPMINCORES1=100;CPMINCORES=50;SCHEDPOLICY=5;SHORTSCHEDPOLICY=2;PERFEPP1=20;PERFEPP=40;PERFBOOSTMODE=2;LATENCYHINTPERF1=100;LATENCYHINTUNPARK1=100;LATENCYHINTPERF=100;LATENCYHINTUNPARK=50;SYSCOOLPOL=1;HETEROCLASS1INITIALPERF=100}
}
$pluggedSets = [ordered]@{
  'p3' = [ordered]@{CPMINCORES1=100;CPMINCORES=0;SCHEDPOLICY=4;SHORTSCHEDPOLICY=2;PERFEPP1=20;PERFEPP=20;PERFBOOSTMODE=2;LATENCYHINTPERF1=100;LATENCYHINTUNPARK1=100;LATENCYHINTPERF=100;LATENCYHINTUNPARK=100;SYSCOOLPOL=1;HETEROCLASS1INITIALPERF=100}
  'p2 (previous: long-running work prefers P-cores)' = [ordered]@{CPMINCORES1=100;CPMINCORES=0;SCHEDPOLICY=2;SHORTSCHEDPOLICY=2;PERFEPP1=20;PERFEPP=20;PERFBOOSTMODE=2;LATENCYHINTPERF1=100;LATENCYHINTUNPARK1=100;LATENCYHINTPERF=100;LATENCYHINTUNPARK=100;SYSCOOLPOL=1;HETEROCLASS1INITIALPERF=100}
  'p1 (previous: eagerness 0 / 0, nothing parked)' = [ordered]@{CPMINCORES1=100;CPMINCORES=100;SCHEDPOLICY=2;SHORTSCHEDPOLICY=2;PERFEPP1=0;PERFEPP=0;PERFBOOSTMODE=2;LATENCYHINTPERF1=100;LATENCYHINTUNPARK1=100;LATENCYHINTPERF=100;LATENCYHINTUNPARK=100;SYSCOOLPOL=1;HETEROCLASS1INITIALPERF=100}
}
$planNow = @{}
foreach ($name in $pluggedSets['p3'].Keys) { $planNow[$name] = Get-RcPair 'SCHEME_CURRENT' $name }
$bestPlug = ''; $bestPlugWrong = $null
foreach ($setName in $pluggedSets.Keys) {
  $setWrong = @()
  foreach ($name in $pluggedSets[$setName].Keys) { if ($planNow[$name]['AC'] -ne $pluggedSets[$setName][$name]) { $setWrong += "$name plugged in = $($planNow[$name]['AC']) (should be $($pluggedSets[$setName][$name]) for $setName)" } }
  if ($null -eq $bestPlugWrong -or $setWrong.Count -lt $bestPlugWrong.Count) { $bestPlug = $setName; $bestPlugWrong = $setWrong }
}
$wrong = @($bestPlugWrong)
$bestSet = ''; $bestWrong = $null
foreach ($setName in $batterySets.Keys) {
  $setWrong = @()
  foreach ($name in $batterySets[$setName].Keys) { if (($planNow[$name]['DC'] -ne $batterySets[$setName][$name]) -and -not ($boostNow -and ($name -eq 'PERFEPP1' -or $name -eq 'PERFEPP') -and $planNow[$name]['DC'] -le 40)) { $setWrong += "$name battery = $($planNow[$name]['DC']) (should be $($batterySets[$setName][$name]) for $setName)" } }
  if ($null -eq $bestWrong -or $setWrong.Count -lt $bestWrong.Count) { $bestSet = $setName; $bestWrong = $setWrong }
}
$wrong += $bestWrong
$valueCount = $pluggedSets[$bestPlug].Count + $batterySets[$bestSet].Count
if ($wrong.Count -eq 0) {
  Write-RcLine 'PASS' "All $valueCount tuning values match (plugged in $bestPlug, battery $bestSet)"
  if ($bestPlug -ne 'p3' -or $bestSet -ne 'v5.8') { Write-RcLine 'INFO' 'A fallback set is in use; the full rebuild restores p3 / v5.8 unless you set $PluggedProfile or $BatteryProfile' }
} else { Write-RcLine 'FAIL' "$($wrong.Count) tuning value(s) changed: paste the full rebuild command to restore"; $wrong | ForEach-Object { Write-Host "  $_" } }
$acRecommended = (-not $acMode -or $acMode -eq '00000000-0000-0000-0000-000000000000')
if ($acRecommended) { Write-RcLine 'PASS' "Plugged-in eagerness in effect: P $($planNow['PERFEPP1']['AC']) / E $($planNow['PERFEPP']['AC']), from the plan" } else { Write-RcLine 'WARN' 'Plugged-in mode is not Recommended, so its own eagerness copy overrides the plan' }
$leverRest = [ordered]@{PROCFREQMAX1=0;PROCFREQMAX=0;PROCTHROTTLEMAX1=100;PROCTHROTTLEMAX=100}
$stores = [ordered]@{'plan'='SCHEME_CURRENT';'Best power efficiency mode'='961cc777-2547-4f9d-8174-7d86181b8a7a';'Better performance mode'=$betterGuid;'Best performance mode'='ded574b5-45a0-4f42-8737-46345c09c238'}
$capsFound = @()
foreach ($storeName in $stores.Keys) {
  foreach ($name in $leverRest.Keys) {
    $pair = Get-RcPair $stores[$storeName] $name
    foreach ($source in 'AC', 'DC') {
      if ($null -ne $pair[$source] -and $pair[$source] -ne $leverRest[$name]) { $capsFound += "$name = $($pair[$source]) in the $storeName ($source)" }
    }
  }
}
if ($capsFound.Count -eq 0) { Write-RcLine 'PASS' 'No speed cap is stored anywhere (frequency caps 0, max processor state 100)' }
elseif ($throttlingNow) { Write-RcLine 'INFO' "A speed cap is in place because chassiscap is throttling: $($capsFound -join '; ')" }
else { Write-RcLine 'FAIL' "Leftover speed cap while chassiscap is idle: $($capsFound -join '; '). Paste the full rebuild command to clear it" }

Write-RcLine 'HEAD' '4. Drivers and updates'
$thermalDriver = Get-CimInstance Win32_SystemDriver -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'SurfaceThermalPolicy*' } | Select-Object -First 1
if (-not $thermalDriver) { Write-RcLine 'INFO' 'SurfaceThermalPolicy driver was not found' }
elseif ($thermalDriver.StartMode -eq 'Disabled') { Write-RcLine 'PASS' 'SurfaceThermalPolicy driver is still disabled' }
else { Write-RcLine 'FAIL' "SurfaceThermalPolicy driver is enabled again (start mode $($thermalDriver.StartMode)); it must stay disabled" }
$gfxNow = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object { [string]$_.Name -match 'Intel' })
if ($gfxNow.Count -eq 0) { Write-RcLine 'INFO' 'Graphics driver version could not be read' }
elseif ([string]$gfxNow[0].DriverVersion -eq '32.0.101.7085') { Write-RcLine 'PASS' 'Graphics driver is the Surface build 32.0.101.7085 (installed 2 Dec; it ended the high idle power after a wake)' }
else { Write-RcLine 'INFO' "Graphics driver is $([string]$gfxNow[0].DriverVersion), not the Surface build 32.0.101.7085 installed on 2 Dec. If idle power stays near 3 W after a wake, that build was the fix" }
$policyNow = (Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' -ErrorAction SilentlyContinue).ExcludeWUDriversInQualityUpdate
$searchNow = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching' -ErrorAction SilentlyContinue).SearchOrderConfig
if ($policyNow -eq 1) { Write-RcLine 'PASS' 'Windows Update driver exclusion is set' } else { Write-RcLine 'FAIL' "Windows Update driver exclusion is not set (value '$policyNow')" }
$auPolicy = Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' -ErrorAction SilentlyContinue
$noAuto = $auPolicy.NoAutoUpdate; $auOpt = $auPolicy.AUOptions
$quietBad = @(); $updateWord = ''
if ($noAuto -eq 1) { $updateWord = 'manual (automatic updates off)' }
elseif ($noAuto -eq 0 -and $auOpt -eq 2) { $updateWord = 'notify-only' }
else { $quietBad += "NoAutoUpdate = '$noAuto', AUOptions = '$auOpt' (should be 1 for manual, or 0 with AUOptions 2 for notify-only)" }
$quietWant = @(
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization', 'DODownloadMode', 0),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection', 'AllowTelemetry', 0),
  @('HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore', 'AutoDownload', 2)
)
foreach ($q in $quietWant) {
  $qv = (Get-ItemProperty -Path $q[0] -Name $q[1] -ErrorAction SilentlyContinue).($q[1])
  if ($qv -ne $q[2]) { $quietBad += "$($q[1]) = '$qv' (should be $($q[2]))" }
}
if ($quietBad.Count -eq 0) { Write-RcLine 'PASS' "Quiet updates: Windows Update is $updateWord, downloads from Microsoft only, minimum telemetry, no Store auto-updates" } else { Write-RcLine 'FAIL' "Quiet updates changed: $($quietBad -join '; '). Paste the full rebuild to fix" }
try {
  $sigAge = (Get-MpComputerStatus -ErrorAction Stop).AntivirusSignatureAge
  if ($sigAge -le 7) { Write-RcLine 'PASS' "Defender virus definitions are $sigAge day(s) old" } else { Write-RcLine 'WARN' "Defender virus definitions are $sigAge days old: Windows Security > Virus & threat protection > Protection updates > Check for updates" }
} catch { Write-RcLine 'INFO' 'Defender definitions age could not be read' }
$throttleOff = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling' -Name PowerThrottlingOff -ErrorAction SilentlyContinue).PowerThrottlingOff
if ($throttleOff -eq 1) { Write-RcLine 'PASS' 'Windows background throttling (EcoQoS) is off (takes effect from the restart after it was set)' }
else { Write-RcLine 'WARN' "Windows background throttling is on (PowerThrottlingOff '$throttleOff'): on battery, background processes can be held at about 1.5 GHz. The full rebuild v1.29 turns it off" }
if ($searchNow -eq 0) { Write-RcLine 'WARN' 'Plug-and-play driver lookup is OFF (SearchOrderConfig 0); I keep it on' } else { Write-RcLine 'PASS' "Plug-and-play driver lookup is on (SearchOrderConfig '$searchNow')" }

$netText = (powercfg /qh SCHEME_CURRENT fea3413e-7e05-4911-9a71-700331f1c294 f15576e8-98b7-4186-b944-eafa664402d9 | Out-String)
if ($netText -match 'Current DC Power Setting Index:\s*0x([0-9a-fA-F]+)') {
  $netDc = [Convert]::ToInt32($Matches[1], 16)
  if ($netDc -eq 0) { Write-RcLine 'PASS' 'Network while asleep on battery is off' } else { Write-RcLine 'WARN' "Network while asleep on battery is $netDc (should be 0); paste the full rebuild to fix" }
} else { Write-RcLine 'WARN' 'Network-while-asleep setting could not be read' }

Write-RcLine 'HEAD' '5. Tablet mode, fan gear, refresh rate and panel self-refresh'
$slateNow = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl' -ErrorAction SilentlyContinue).ConvertibleSlateMode
if ($slateNow -eq 0) { Write-RcLine 'PASS' 'Tablet mode is on (ConvertibleSlateMode 0), so rotation lock works' }
else { Write-RcLine 'WARN' "Windows is in laptop mode (ConvertibleSlateMode '$slateNow'), so rotation lock is greyed out. Fix, in this window: Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl' ConvertibleSlateMode 0 -Type DWord" }
$gearSub = 'bfeba2e4-fdcc-41d9-93f4-3f6991c1f730'; $gearSet = 'a4a0ab02-11f1-4584-bc52-cbb98eabdb0b'
$gearText = (powercfg /qh SCHEME_CURRENT $gearSub $gearSet 2>$null | Out-String)
$gearAc = $null; $gearDc = $null
if ($gearText -match 'Current AC Power Setting Index:\s*0x([0-9a-fA-F]+)') { $gearAc = [Convert]::ToInt32($Matches[1], 16) }
if ($gearText -match 'Current DC Power Setting Index:\s*0x([0-9a-fA-F]+)') { $gearDc = [Convert]::ToInt32($Matches[1], 16) }
if ($null -eq $gearAc -or $null -eq $gearDc) { Write-RcLine 'INFO' 'Surface fan gear could not be read' }
elseif ($gearAc -eq 5 -and $gearDc -eq 6) { Write-RcLine 'PASS' 'Surface fan gear is at maximum (plugged in 5, battery 6), as the full rebuild sets it' }
elseif ($gearAc -eq 1 -and $gearDc -eq 2) { Write-RcLine 'INFO' "Surface fan gear is stock (plugged in 1, battery 2); the full rebuild v1.29 sets 5 and 6 unless its `$FanGear is 'stock'" }
else { Write-RcLine 'WARN' "Surface fan gear is plugged in $gearAc, battery $gearDc (the full rebuild v1.29 sets 5 and 6; stock is 1 and 2)" }
# Refresh rate by power source (full rebuild v1.29): the task sp9-refresh sets the built-in screen's rate at sign-in, on every
# power source change, after every wake and at every unlock. Read-only here: the script is asked for its report and changes nothing.
$rrTask = Get-ScheduledTask -TaskName 'sp9-refresh' -ErrorAction SilentlyContinue
$rrFile = 'C:\ProgramData\chassiscap\sp9-refresh.ps1'
if (-not $rrTask) { Write-RcLine 'INFO' "Refresh-rate task is not installed (the full rebuild v1.29 installs it unless its `$RefreshSwitch is 'off')" }
elseif (-not (Test-Path -LiteralPath $rrFile)) { Write-RcLine 'FAIL' "Refresh-rate task exists but its script $rrFile is missing; run the full rebuild v1.29 to fix" }
elseif ([string]$rrTask.State -eq 'Disabled') { Write-RcLine 'WARN' 'Refresh-rate task is disabled, so the refresh rate no longer follows the power source' }
else {
  $rrArgs = [string](@($rrTask.Actions)[0].Arguments)
  $rrBattery = 0; $rrPlugged = 0; $rrLine = ''
  if ($rrArgs -match '-Battery (\d+) -Plugged (\d+)') {
    $rrBattery = [int]$Matches[1]; $rrPlugged = [int]$Matches[2]
    try { $rrLine = [string](@(& powershell -NoProfile -ExecutionPolicy Bypass -File $rrFile -Battery $rrBattery -Plugged $rrPlugged -Report) | ForEach-Object { [string]$_ } | Where-Object { $_ -like 'REPORT|*' } | Select-Object -First 1) } catch { $rrLine = '' }
  }
  $rrPart = $rrLine.Split('|')
  if ($rrPart.Count -lt 9) { Write-RcLine 'WARN' "Refresh-rate task is installed but its script gave no report (task arguments: $rrArgs)" }
  else {
    $rrWide = [int]$rrPart[2]; $rrHigh = [int]$rrPart[3]; $rrHz = [int]$rrPart[4]; $rrWant = [int]$rrPart[5]
    $rrPanel = (($rrWide -eq 2880 -and $rrHigh -eq 1920) -or ($rrWide -eq 1920 -and $rrHigh -eq 2880))
    $rrSet = "$rrBattery Hz on battery, $rrPlugged Hz plugged in"
    if (-not $rrPanel) { Write-RcLine 'INFO' "Refresh rate: the main screen is $rrWide x $rrHigh at $rrHz Hz, not the built-in panel, so the task leaves it alone (set for $rrSet)" }
    elseif ($rrPart[1] -eq 'unknown') { Write-RcLine 'INFO' "Refresh rate is $rrHz Hz; Windows does not report the power source right now (set for $rrSet)" }
    elseif ($rrHz -eq $rrWant) { Write-RcLine 'PASS' "Refresh rate is $rrHz Hz on $($rrPart[1]), as set ($rrSet); task state $($rrTask.State)" }
    else { Write-RcLine 'WARN' "Refresh rate is $rrHz Hz on $($rrPart[1]), but the task is set for $rrSet. It follows within about 10 s of plugging in or unplugging, after a wake and at an unlock; a rate picked by hand in Settings stays until then. If it never follows, run the full rebuild v1.29" }
  }
}
# Panel self-refresh (full rebuild v1.29): two values of the Intel graphics driver, both wanted at 0. Read-only here. On 3 Dec
# both were found at 1 (set by something other than the Surface driver); with a blinking cursor on battery that cost 1.4 W.
$psrFound = @()
try {
  foreach ($psrSub in @(Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}' -ErrorAction SilentlyContinue)) {
    $psrProps = Get-ItemProperty -Path $psrSub.PSPath -ErrorAction SilentlyContinue
    if ($psrProps -and ([string]$psrProps.DriverDesc -match 'Iris') -and ($null -ne $psrProps.PSR2Disable)) { $psrFound += $psrProps }
  }
} catch { $psrFound = @() }
if ($psrFound.Count -ne 1) { Write-RcLine 'INFO' "Panel self-refresh: found $($psrFound.Count) Intel graphics registry key(s) holding PSR2Disable (expected 1), so it was not judged" }
else {
  $psr2Off = $psrFound[0].PSR2Disable; $psrAcOff = $psrFound[0].PsrDisableInAc
  if ($psr2Off -eq 0 -and $psrAcOff -eq 0) { Write-RcLine 'PASS' 'Panel self-refresh: PSR2 allowed (PSR2Disable 0) and self-refresh allowed on the charger (PsrDisableInAc 0)' }
  else { Write-RcLine 'WARN' "Panel self-refresh is held back: PSR2Disable '$psr2Off', PsrDisableInAc '$psrAcOff' (both should be 0). Measured 3 Dec: a blinking cursor on battery costs 2.2 W instead of 0.8 W with PSR2 off, and plugged-in idle is about 1.8 W instead of 0.9-1.5 W. Run the full rebuild v1.29, then restart Windows" }
}

Write-RcLine 'HEAD' '6. Asleep means asleep (bt-standby)'
# bt-standby v8 (installed by full rebuild v1.29; first as a hand patch on 9 Dec): the Bluetooth radio goes off the moment the screen goes off, so nothing but the power
# button or the charger wakes the Surface in the bag. Read-only here. The real proof is the last block: every recent
# screen-off in the Windows log (Kernel-Power 506) must have a "Bluetooth off" line from the watcher within 10 s.
$btDir = 'C:\ProgramData\bt-standby'
$btLogFile = Join-Path $btDir 'user\log.txt'
$btWantFiles = [ordered]@{ 'bt-standby.ps1' = 'fe0b04b03807d642d55cf548961878e7f36fa876633b988c6aecf1c1f7963c98' }
$btWantTasks = @('bt-standby-watch', 'bt-standby-unlock')
$btOtherTasks = @('bt-standby-off', 'bt-standby-on', 'bt-standby-logon', 'bt-standby-resleep')
$btFound = @(Get-ScheduledTask -TaskName 'bt-standby-*' -ErrorAction SilentlyContinue)
if ($btFound.Count -eq 0 -and -not (Test-Path -LiteralPath $btDir)) { Write-RcLine 'INFO' "bt-standby is not installed, so a Bluetooth key can wake the Surface in the bag (the full rebuild v1.29 installs it unless its `$BtStandby is 'off')" }
else {
  $btBad = @()
  foreach ($btName in @($btWantFiles.Keys)) {
    $btPath = Join-Path $btDir $btName
    if (-not (Test-Path -LiteralPath $btPath)) { $btBad += "$btName is missing"; continue }
    $btText = [IO.File]::ReadAllText($btPath)
    if ($btText.Length -gt 0 -and $btText[0] -eq [char]0xFEFF) { $btText = $btText.Substring(1) }
    $btText = $btText.Replace("`r`n", "`n").TrimEnd([char]13, [char]10)
    $btSha = [Security.Cryptography.SHA256]::Create()
    try { $btHash = ([BitConverter]::ToString($btSha.ComputeHash([Text.Encoding]::UTF8.GetBytes($btText))) -replace '-', '').ToLowerInvariant() } finally { $btSha.Dispose() }
    if ($btHash -ne $btWantFiles[$btName]) { $btBad += "$btName differs from v8" }
  }
  foreach ($btName in $btWantTasks) {
    $btTask = @($btFound | Where-Object { $_.TaskName -eq $btName })
    if ($btTask.Count -eq 0) { $btBad += "task $btName is missing" } elseif ([string]$btTask[0].State -eq 'Disabled') { $btBad += "task $btName is disabled" }
  }
  $btLeft = @($btFound | Where-Object { $btOtherTasks -contains $_.TaskName } | ForEach-Object { [string]$_.TaskName })
  if ($btLeft.Count -gt 0) { $btBad += "tasks of another bt-standby version are installed ($($btLeft -join ', '))" }
  if ($btBad.Count -eq 0) { Write-RcLine 'PASS' "bt-standby v8: script(s) intact (SHA-256 match), all $($btWantTasks.Count) tasks present and enabled" }
  else { Write-RcLine 'FAIL' "bt-standby is not v8 as full rebuild v1.29 installs it: $($btBad -join '; '). Run the full rebuild v1.29 (v1.28 and older put v5 back). If that does not clear it, open an issue on GitHub with this output" }
  $btWatch = @($btFound | Where-Object { $_.TaskName -eq 'bt-standby-watch' })
  if ($btWatch.Count -gt 0 -and [string]$btWatch[0].State -eq 'Running') { Write-RcLine 'PASS' 'bt-standby watcher is running (it switches Bluetooth off when the screen goes off)' }
  else { Write-RcLine 'FAIL' 'bt-standby watcher is not running, so Bluetooth stays on while asleep and a Bluetooth key can wake the Surface in the bag. Run the full rebuild v1.29' }
  if (Test-Path -LiteralPath (Join-Path $btDir 'user\pause')) { Write-RcLine 'WARN' 'bt-standby is paused: the file C:\ProgramData\bt-standby\user\pause exists. Delete it to resume' }
  $btAll = @(Get-Content -LiteralPath $btLogFile -ErrorAction SilentlyContinue | Where-Object { $_.Length -ge 14 })
  $btLines = @($btAll | Where-Object { $_ -match ' watch: ' })
  if ($btLines.Count -eq 0) { Write-RcLine 'WARN' 'bt-standby: the watcher has written nothing to its log yet, so "Bluetooth off at screen-off" cannot be judged' }
  else {
    $btFailLines = @($btLines | Where-Object { $_ -match ' watch: FAIL' -and (Get-RcLogTime $_) -ge $boot })
    if ($btFailLines.Count -gt 0) { Write-RcLine 'WARN' "bt-standby watcher logged $($btFailLines.Count) error(s) since this boot; latest: $($btFailLines[$btFailLines.Count - 1])" }
    # The radio state after every logged switch, in time order (the last "radio now ..." in a line is the state it ended in).
    $btStates = @()
    foreach ($btLine in $btAll) {
      $btHits = [regex]::Matches($btLine, 'radio now (On|Off)')
      if ($btHits.Count -gt 0) { $btStates += [pscustomobject]@{ At = (Get-RcLogTime $btLine); State = $btHits[$btHits.Count - 1].Groups[1].Value } }
    }
    $btFirst = Get-RcLogTime $btLines[0]
    $btEvents = @(Get-WinEvent -LogName System -FilterXPath "*[System[Provider[@Name='Microsoft-Windows-Kernel-Power'] and EventID=506]]" -MaxEvents 6 -ErrorAction SilentlyContinue | Where-Object { $_.TimeCreated -gt $btFirst.AddSeconds(5) })
    if ($btEvents.Count -eq 0) { Write-RcLine 'INFO' 'bt-standby: no screen-off in the Windows log since the watcher first ran, so "Bluetooth off at screen-off" is not judged yet' }
    else {
      # A screen-off is good when a line within 10 s of it ends with the radio Off, or when no switch was logged around it and
      # the radio was already Off. A line written late (the watcher was frozen first) falls outside the 10 s and does not count.
      $btMissed = @()
      foreach ($btEvent in $btEvents) {
        $btAt = $btEvent.TimeCreated
        $btNear = @($btStates | Where-Object { $_.At -ge $btAt.AddSeconds(-3) -and $_.At -le $btAt.AddSeconds(10) })
        $btEarlier = @($btStates | Where-Object { $_.At -lt $btAt.AddSeconds(-3) })
        $btGood = (@($btNear | Where-Object { $_.State -eq 'Off' }).Count -gt 0) -or ($btNear.Count -eq 0 -and $btEarlier.Count -gt 0 -and $btEarlier[$btEarlier.Count - 1].State -eq 'Off')
        if (-not $btGood) { $btMissed += $btAt.ToString('MM-dd HH:mm:ss') }
      }
      $btOffLines = @($btLines | Where-Object { $_ -match 'screen off, BT off' })
      # A miss is only real when the first "BT on:" line after that screen-off (the next wake or unlock) says Already, meaning the
      # radio was still on. "Allowed" means it was off: the off command went out, and Windows froze the watcher before it logged.
      $btOnLines = @()
      foreach ($btLine in $btLines) {
        if ($btLine -notmatch ' watch: started' -and $btLine -match 'BT on: (\w+)') { $btOnLines += [pscustomobject]@{ At = (Get-RcLogTime $btLine); Result = $Matches[1] } }
      }
      $btReal = @(); $btLate = @(); $btOpen = @()
      foreach ($btMiss in $btMissed) {
        $btMissAt = [datetime]::ParseExact($btMiss, 'MM-dd HH:mm:ss', [Globalization.CultureInfo]::InvariantCulture)
        $btNext = @($btOnLines | Where-Object { $_.At -gt $btMissAt })
        if ($btNext.Count -eq 0) { $btOpen += $btMiss }
        elseif ($btNext[0].Result -eq 'Already') { $btReal += $btMiss }
        else { $btLate += $btMiss }
      }
      if ($btReal.Count -gt 0) { Write-RcLine 'WARN' "Bluetooth stayed on through $($btReal.Count) of the last $($btEvents.Count) screen-off(s) (at $($btReal -join ', ')): the next wake found it already on. The watcher was paused, not running, or frozen by Windows before it sent the off command. Open an issue on GitHub with this output" }
      if ($btLate.Count -gt 0) { Write-RcLine 'INFO' "Bluetooth off was logged late at $($btLate.Count) screen-off(s) (at $($btLate -join ', ')), and the next wake found it off. Windows paused the watcher about a second after the screen went off; the off command went out either just before that pause or only at the wake, and this log cannot tell which. Known limit of the watcher's 1 s race" }
      if ($btOpen.Count -gt 0) { Write-RcLine 'INFO' "No Bluetooth off line within 10 s at $($btOpen.Count) screen-off(s) (at $($btOpen -join ', ')), and no wake logged since, so it cannot be judged yet" }
      if ($btMissed.Count -eq 0) { Write-RcLine 'PASS' "Bluetooth was off within 10 s at each of the last $($btEvents.Count) screen-off(s). Latest watcher line: $([string]$btOffLines[$btOffLines.Count - 1])" }
    }
  }
  # v8 helper: what the compiled helper did at each screen-off since the v8 watcher last started ("helper: off sent N ms
  # after the signal" in the watcher's screen-off lines). This is the proof the 6 Dec watcher could not give.
  $btV8Start = -1
  for ($btIndex = 0; $btIndex -lt $btLines.Count; $btIndex++) { if ($btLines[$btIndex] -match ' watch: started v8') { $btV8Start = $btIndex } }
  if ($btV8Start -lt 0) { Write-RcLine 'INFO' 'bt-standby v8: no "started v8" line in the watcher log yet, so the helper is not judged' }
  else {
    $btV8Lines = @($btLines[$btV8Start..($btLines.Count - 1)] | Where-Object { $_ -match ' watch: screen off' -and $_ -match 'helper: ' })
    $btV8Sent = @(); $btV8Bad = @()
    foreach ($btLine in $btV8Lines) {
      if ($btLine -match 'helper: off sent (\d+) ms') { $btV8Sent += [int]$Matches[1] }
      elseif ($btLine -notmatch 'helper: paused') { $btV8Bad += $btLine }
    }
    $btV8Unseen = @($btV8Lines | Where-Object { $_ -match 'screen off not seen in time' }).Count
    if ($btV8Lines.Count -eq 0) { Write-RcLine 'INFO' 'bt-standby v8: no screen-off since the v8 watcher started, so the helper has not been used yet' }
    else {
      if ($btV8Bad.Count -gt 0) { Write-RcLine 'WARN' "The helper did not send Bluetooth off at $($btV8Bad.Count) of $($btV8Lines.Count) screen-off(s) since the v8 watcher started (the 6 Dec path still ran); latest: $([string]$btV8Bad[$btV8Bad.Count - 1]). Open an issue on GitHub with this output" }
      if ($btV8Sent.Count -gt 0) {
        $btV8Max = ($btV8Sent | Measure-Object -Maximum).Maximum
        $btV8Level = 'PASS'
        if ($btV8Max -gt 500) { $btV8Level = 'WARN' }
        Write-RcLine $btV8Level "The helper sent Bluetooth off at $($btV8Sent.Count) of $($btV8Lines.Count) screen-off(s) since the v8 watcher started, at most $btV8Max ms after the screen-off signal"
      }
      if ($btV8Unseen -gt 0) { Write-RcLine 'INFO' "At $btV8Unseen of those screen-off(s) the screen was on again before the watcher loop looked, so only the helper acted" }
    }
  }
  # SearchHost: the watcher restarts it after each wake, so that dwm does not stay busy (see section 7 for dwm itself).
  $btTidy = @($btLines | Where-Object { $_ -match ' watch: SearchHost ' })
  $btTidyBad = @($btTidy | Where-Object { $_ -match 'could NOT be ended' -and (Get-RcLogTime $_) -ge $boot })
  if (-not (Test-Path -LiteralPath (Join-Path $btDir 'user\end-searchhost'))) { Write-RcLine 'INFO' 'SearchHost step is off (the file user\end-searchhost does not exist), so SearchHost is left alone and dwm can stay busy after a wake' }
  elseif ($btTidyBad.Count -gt 0) { Write-RcLine 'WARN' "SearchHost could not be ended $($btTidyBad.Count) time(s) since this boot, so dwm may stay busy after a wake; latest: $([string]$btTidyBad[$btTidyBad.Count - 1])" }
  elseif ($btTidy.Count -gt 0) { Write-RcLine 'PASS' "SearchHost step ran after a wake ($($btTidy.Count) line(s) in the log); latest: $([string]$btTidy[$btTidy.Count - 1])" }
  else { Write-RcLine 'INFO' 'SearchHost step is on, but no wake has been handled since it was installed, so it has not run yet' }
  $btTimerText = (powercfg /qh SCHEME_CURRENT SUB_SLEEP RTCWAKE 2>$null | Out-String)
  if ($btTimerText -match 'Current DC Power Setting Index:\s*0x([0-9a-fA-F]+)') {
    if ([Convert]::ToInt32($Matches[1], 16) -eq 0) { Write-RcLine 'PASS' 'Wake timers on battery are off' } else { Write-RcLine 'WARN' 'Wake timers on battery are on, so a scheduled job can wake the Surface in the bag; the full rebuild v1.29 turns them off' }
  }
  $btArmed = @(powercfg /devicequery wake_armed 2>$null | ForEach-Object { ([string]$_).Trim() } | Where-Object { $_ -and $_ -ne 'NONE' })
  if ($btArmed.Count -eq 0) { Write-RcLine 'PASS' 'No device is allowed to wake the Surface (wake_armed: none)' }
  else { Write-RcLine 'INFO' "Allowed to wake the Surface: $($btArmed -join ', '). A Bluetooth device gets this back each time it reconnects; harmless while the watcher runs, because Bluetooth is off while asleep and any other wake is sent back" }
  $btDay = (Get-Date).AddHours(-24)
  $btReasons = @()
  foreach ($btEvent in @(Get-WinEvent -LogName System -FilterXPath "*[System[Provider[@Name='Microsoft-Windows-Kernel-Power'] and EventID=507]]" -MaxEvents 80 -ErrorAction SilentlyContinue | Where-Object { $_.TimeCreated -gt $btDay })) {
    $btReasons += [string](([xml]$btEvent.ToXml()).Event.EventData.Data | Where-Object { $_.Name -eq 'Reason' }).'#text'
  }
  if ($btReasons.Count -gt 0) {
    $btButton = @($btReasons | Where-Object { $_ -eq '1' }).Count
    $btCharger = @($btReasons | Where-Object { $_ -eq '5' -or $_ -eq '16' }).Count
    $btRest = @($btReasons | Where-Object { $_ -ne '1' -and $_ -ne '5' -and $_ -ne '16' } | Group-Object | ForEach-Object { "reason $($_.Name) x $($_.Count)" })
    $btRestWord = ''
    if ($btRest.Count -gt 0) { $btRestWord = "; other: $($btRest -join ', ') (bt-standby sends those back to standby, except 55, the battery-drain safety)" }
    Write-RcLine 'INFO' "Wakes in the last 24 h: $($btReasons.Count) (power button $btButton, charger $btCharger$btRestWord)"
  }
}

Write-RcLine 'HEAD' '7. Sensors, idle and speed'
$chassisTemp = $null
try {
  $zoneName = (New-Object Diagnostics.PerformanceCounterCategory('Thermal Zone Information')).GetInstanceNames() | Where-Object { $_ -match 'tz04$' } | Select-Object -First 1
  $pkgName = (New-Object Diagnostics.PerformanceCounterCategory('Energy Meter')).GetInstanceNames() | Where-Object { $_ -match 'PKG$' } | Select-Object -First 1
  $zoneMeter = New-Object Diagnostics.PerformanceCounter('Thermal Zone Information', 'High Precision Temperature', $zoneName, $true)
  $pkgMeter = New-Object Diagnostics.PerformanceCounter('Energy Meter', 'Power', $pkgName, $true)
  [void]$pkgMeter.NextValue()
  Start-Sleep -Seconds 1
  $chassisTemp = $zoneMeter.NextValue() / 10 - 273.15
  $pkgWatts = $pkgMeter.NextValue() / 1000
  if ($chassisTemp -gt 5 -and $chassisTemp -lt 110) { Write-RcLine 'PASS' ('Both governor sensors read: tz04 {0:N1} C (limit 50), package {1:N1} W' -f $chassisTemp, $pkgWatts) } else { Write-RcLine 'FAIL' ('tz04 reads {0:N1} C, which is not believable' -f $chassisTemp) }
} catch { Write-RcLine 'FAIL' "A governor sensor could not be read: $_" }
# Idle check: on 1 Dec the graphics driver's display power state got stuck; Windows (dwm) then redrew an unchanging screen all the
# time and idle package power went from about 1 W to about 3 W. Thresholds come from that day's readings (stuck: dwm 13-24% of
# one thread at about 3 W; healthy: 0.9-1.8 W). Judged on battery only; plugged in it only reports the numbers.
# Since then: the Surface graphics driver 32.0.101.7085 (2 Dec) ended the stuck state after a wake, and on 3 Dec a 3.1 W idle
# with a quiet CPU and a quiet dwm turned out to be one open app (Samsung Notes, about 2 W). v3.19 flags that case too.
try {
  Start-Sleep -Seconds 3
  $totalMeter = New-Object Diagnostics.PerformanceCounter('Processor Information', '% Processor Time', '_Total', $true)
  $dwmProcs = @(Get-Process -Name dwm -ErrorAction SilentlyContinue)
  $dwmReadable = ($dwmProcs.Count -gt 0) -and (@($dwmProcs | Where-Object { $null -eq $_.CPU }).Count -eq 0)
  $dwmBefore = 0.0
  if ($dwmReadable) { foreach ($dwmProc in $dwmProcs) { $dwmBefore += [double]$dwmProc.CPU } }
  $cpuBefore = @{}
  foreach ($cpuProc in @(Get-Process -ErrorAction SilentlyContinue)) { if ($null -ne $cpuProc.CPU) { $cpuBefore[$cpuProc.Id] = [double]$cpuProc.CPU } }
  [void]$totalMeter.NextValue(); [void]$pkgMeter.NextValue()
  $idleWatts = 0.0; $idleBusy = 0.0
  for ($tick = 0; $tick -lt 5; $tick++) { Start-Sleep -Seconds 2; $idleWatts += $pkgMeter.NextValue() / 1000; $idleBusy += $totalMeter.NextValue() }
  $idleWatts = $idleWatts / 5; $idleBusy = $idleBusy / 5
  $dwmPct = 0.0
  if ($dwmReadable) { $dwmAfter = 0.0; foreach ($dwmProc in $dwmProcs) { $dwmProc.Refresh(); $dwmAfter += [double]$dwmProc.CPU }; $dwmPct = ($dwmAfter - $dwmBefore) / 10 * 100 }
  # Busiest processes over the same 10 s, summed by name, in % of one thread (this check's own PowerShell left out).
  $cpuUse = @{}
  foreach ($cpuProc in @(Get-Process -ErrorAction SilentlyContinue)) {
    if ($cpuProc.Id -eq $PID -or $null -eq $cpuProc.CPU -or -not $cpuBefore.ContainsKey($cpuProc.Id)) { continue }
    $cpuPct = ([double]$cpuProc.CPU - $cpuBefore[$cpuProc.Id]) / 10 * 100
    if ($cpuPct -le 0) { continue }
    if ($cpuUse.ContainsKey($cpuProc.ProcessName)) { $cpuUse[$cpuProc.ProcessName] += $cpuPct } else { $cpuUse[$cpuProc.ProcessName] = $cpuPct }
  }
  $cpuTop = @($cpuUse.GetEnumerator() | Where-Object { $_.Value -ge 0.05 } | Sort-Object Value -Descending | Select-Object -First 6 | ForEach-Object { '{0} {1:N1}%' -f $_.Key, $_.Value })
  $cpuTopText = 'no process above 0.1%'
  if ($cpuTop.Count -gt 0) { $cpuTopText = $cpuTop -join ', ' }
  $idleText = ('package {0:N1} W, all CPUs {1:N0}% busy, dwm {2:N1}% of one thread over 10 s; busiest (% of one thread): {3}' -f $idleWatts, $idleBusy, $dwmPct, $cpuTopText)
  if (-not $dwmReadable) { Write-RcLine 'INFO' ('Idle check: dwm could not be read (package {0:N1} W, all CPUs {1:N0}% busy)' -f $idleWatts, $idleBusy) }
  elseif ($idleBusy -gt 10) { Write-RcLine 'INFO' "Idle check skipped: the Surface is busy right now ($idleText)" }
  elseif ($power.AC -eq 1) { Write-RcLine 'INFO' "Idle while plugged in: $idleText (the stuck-display check only judges on battery)" }
  elseif ($dwmPct -ge 10 -and $idleWatts -ge 2.5) { Write-RcLine 'WARN' "Windows keeps redrawing the screen at idle: $idleText. If nothing on screen is moving (no video, no animation), either an open app keeps redrawing (close apps one at a time and run this check again; on 3 Dec it was Samsung Notes) or the graphics driver's display power state is stuck as on 1 Dec (the Surface driver 32.0.101.7085 fixed that on 2 Dec; see the graphics driver line in section 4; a restart clears it)" }
  elseif ($idleWatts -ge 2.5 -and $idleBusy -le 5) { Write-RcLine 'WARN' "Idle power is high while the CPU is quiet: $idleText. Healthy is 0.8 to 1.8 W. Something keeps the graphics side awake: on 3 Dec it was one open app (Samsung Notes, about 2 W). Close apps one at a time and run this check again; if nothing is open, see the graphics driver line in section 4" }
  elseif ($idleWatts -ge 2.5) { Write-RcLine 'INFO' "Idle reading is high but the CPU is not fully quiet, so it is not judged: $idleText. Run the check again with nothing moving on screen" }
  elseif ($dwmPct -ge 5) { Write-RcLine 'WARN' "dwm is busy although nothing should be moving on screen: $idleText. On 8 Dec this was SearchHost.exe holding an animation after a sleep (dwm 6 to 9%; ending SearchHost gave 0.3%). bt-standby v8 restarts SearchHost after each wake while the file user\end-searchhost exists; see the SearchHost line in section 6. If a video or animation was on screen, run the check again without it. Otherwise open an issue on GitHub with this output" }
  else { Write-RcLine 'PASS' "Idle looks healthy: $idleText" }
} catch { Write-RcLine 'INFO' "Idle check could not run: $_" }
if ($throttlingNow -or ($null -ne $chassisTemp -and $chassisTemp -ge 46)) { Write-RcLine 'INFO' 'Speed test skipped: the chassis is hot, so a limit may be active by design' }
else {
  # On battery the load runs longer, so chassiscap's sustained-load boost (v3.3+) engages before the reading.
  $spinSec = 8; $warmSec = 2
  if ($power.AC -ne 1) { $spinSec = 26; $warmSec = 20; Write-RcLine 'INFO' 'Battery speed test runs 26 s so chassiscap''s sustained-load boost can engage first (it can take up to about 19 s from a quiet start)' }
  # On battery Windows may run a windowless background process at efficiency clocks (about 1.5 GHz) however the plan is tuned.
  # The test load is a hidden process, so it is marked "never throttle"; the reading then shows what the tuning allows.
  try { if (-not ('Sp9Qos' -as [type])) { Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public static class Sp9Qos { [StructLayout(LayoutKind.Sequential)] struct PPT { public uint Version; public uint ControlMask; public uint StateMask; } [DllImport("kernel32.dll", SetLastError = true)] static extern bool SetProcessInformation(IntPtr h, int infoClass, ref PPT info, uint size); public static int Set(IntPtr h, int mode) { PPT p = new PPT(); p.Version = 1; p.ControlMask = 1; p.StateMask = (mode == 1) ? 1u : 0u; return SetProcessInformation(h, 4, ref p, 12) ? 0 : Marshal.GetLastWin32Error(); } }' } } catch { }
  function Measure-RcSpeed([int]$spin, [int]$warm) {
    $child = Start-Process powershell -WindowStyle Hidden -PassThru -ArgumentList ('-NoProfile -Command "$w=[Diagnostics.Stopwatch]::StartNew();while($w.Elapsed.TotalSeconds -lt SPIN){}"').Replace('SPIN', "$spin")
    $pinned = $false; $alive = $false; $exempt = $false
    try { $exempt = ([Sp9Qos]::Set($child.Handle, 0) -eq 0) } catch { }
    try { $child.ProcessorAffinity = [IntPtr]1; $child.Refresh(); $pinned = ([int64]$child.ProcessorAffinity -eq 1) } catch { }
    $got = @()
    try {
      $speedMeter = New-Object Diagnostics.PerformanceCounter('Processor Information', '% Processor Performance', '0,0', $true)
      $busyMeter = New-Object Diagnostics.PerformanceCounter('Processor Information', '% Processor Time', '0,0', $true)
      [void]$speedMeter.NextValue(); [void]$busyMeter.NextValue()
      Start-Sleep -Seconds $warm
      [void]$speedMeter.NextValue(); [void]$busyMeter.NextValue()
      for ($second = 0; $second -lt 4; $second++) { Start-Sleep -Seconds 1; $got += [pscustomobject]@{ Mhz = [int]($speedMeter.NextValue() * 25); Busy = [int]$busyMeter.NextValue() } }
      $alive = -not $child.HasExited
    } catch { } finally { $child | Stop-Process -Force -ErrorAction SilentlyContinue }
    $valid = @($got | Where-Object { $_.Busy -ge 90 } | ForEach-Object { $_.Mhz } | Sort-Object)
    $mid = $null
    if ($valid.Count -ge 3) { $mid = $valid[[int][math]::Floor($valid.Count / 2)] }
    return [pscustomobject]@{ Typical = $mid; Text = ((@($got | ForEach-Object { '{0} MHz at {1}% busy' -f $_.Mhz, $_.Busy }) -join ', ') + ('; load pinned to CPU 0: {0}; load still running at the end: {1}; exempt from background throttling: {2}' -f $pinned, $alive, $exempt)) }
  }
  # A reading only counts while CPU 0 is really busy; a low or invalid first try is repeated once before anything is flagged.
  $try1 = Measure-RcSpeed $spinSec $warmSec
  $final = $try1; $retried = $false
  if ($null -eq $try1.Typical -or $try1.Typical -lt 3800) { Start-Sleep -Seconds 3; $final = Measure-RcSpeed $spinSec $warmSec; $retried = $true }
  $retryNote = ''
  if ($retried) { $retryNote = " (second try; first try read $($try1.Text))" }
  if ($null -ne $final.Typical -and $final.Typical -ge 3800) { $boostNote = ''; if ($power.AC -ne 1) { $boostNote = '; this is with chassiscap boost on. The first seconds of a load, and light work, run at about 3200 MHz by design (battery EPP 60)' }; Write-RcLine 'PASS' "Single-thread speed on a P-core, ${sourceWord}: $($final.Typical) MHz (normal is about 4350$boostNote)$retryNote" }
  elseif ($null -eq $final.Typical) { Write-RcLine 'WARN' "Speed test could not keep CPU 0 busy on two tries, so it measured nothing (a test problem, not a CPU fault). Try 1: $($try1.Text). Try 2: $($final.Text)" }
  else {
    $eppNow = Get-RcPair 'SCHEME_CURRENT' 'PERFEPP1'
    Write-RcLine 'FAIL' "Single-thread speed on a P-core, ${sourceWord}: only $($final.Typical) MHz on both tries (normal is about 4350; battery P-core EPP now $($eppNow['DC'])). Try 1: $($try1.Text). Try 2: $($final.Text)"
  }
}

Write-RcLine 'HEAD' '8. Wi-Fi power saving, browser switch and dwm graphics memory'
# New in v3.33. Read-only. Full rebuild v1.29 sets the first two ($WifiPowerSaving, $BrowserSwitch); the third shows whether
# the dwm graphics-memory leak of 9 Dec is growing (each closed Chromium window leaves memory in dwm until dwm restarts).
try {
  $wifiHit = [regex]::Match((& powercfg /qh SCHEME_CURRENT 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 2>$null | Out-String), 'Current DC Power Setting Index:\s*0x([0-9a-fA-F]+)')
  if (-not $wifiHit.Success) { Write-RcLine 'INFO' 'Wi-Fi power saving on battery could not be read' }
  else {
    $wifiNow = [Convert]::ToInt32($wifiHit.Groups[1].Value, 16)
    if ($wifiNow -eq 3) { Write-RcLine 'PASS' 'Wi-Fi power saving on battery: maximum (3)' }
    else { Write-RcLine 'WARN' "Wi-Fi power saving on battery is $wifiNow (0 = off, 1 = low, 2 = medium, 3 = maximum). The full rebuild v1.29 sets 3 unless its `$WifiPowerSaving is 'leave'" }
  }
} catch { Write-RcLine 'INFO' "Wi-Fi power saving could not be read: $($_.Exception.Message)" }
try {
  # Same list and same places as the full rebuild v1.29 ($BrowserExes there). The switch counts only as a whole word.
  $bsExes = @('thorium.exe', 'chrome.exe', 'msedge.exe', 'brave.exe', 'vivaldi.exe', 'chromium.exe')
  $bsExeRx = '(?:' + ((@($bsExes) | ForEach-Object { [regex]::Escape([string]$_) }) -join '|') + ')'
  $bsFlagRx = '(?<!\S)' + [regex]::Escape('--disable-direct-composition') + '(?!\S)'
  $bsAll = @(); $bsSeen = @{}
  $bsShell = New-Object -ComObject WScript.Shell
  foreach ($bsPlace in @((Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'), (Join-Path $env:APPDATA 'Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar'), (Join-Path $env:APPDATA 'Microsoft\Internet Explorer\Quick Launch\User Pinned\StartMenu'), [Environment]::GetFolderPath('Desktop'), (Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs'), (Join-Path $env:PUBLIC 'Desktop'))) {
    if (-not $bsPlace -or -not (Test-Path -LiteralPath $bsPlace)) { continue }
    foreach ($bsFile in @(Get-ChildItem -LiteralPath $bsPlace -Filter '*.lnk' -Recurse -ErrorAction SilentlyContinue)) {
      try {
        $bsLink = $bsShell.CreateShortcut($bsFile.FullName)
        if ([string]$bsLink.TargetPath -notmatch ('(?i)\\' + $bsExeRx + '$')) { continue }
        $bsId = 'shortcut|' + ([string]$bsFile.FullName).ToLowerInvariant()
        if ($bsSeen.ContainsKey($bsId)) { continue }
        $bsSeen[$bsId] = $true
        $bsAll += [pscustomobject]@{ Where = [string]$bsFile.FullName; Has = ([string]$bsLink.Arguments -match $bsFlagRx) }
      } catch { }
    }
  }
  foreach ($bsRoot in @('HKCU:\Software\Classes', 'HKLM:\Software\Classes', 'HKCU:\Software\Clients\StartMenuInternet', 'HKLM:\Software\Clients\StartMenuInternet')) {
    $bsRootKey = Get-Item -LiteralPath $bsRoot -ErrorAction SilentlyContinue
    if (-not $bsRootKey) { continue }
    $bsTops = @($bsRootKey.GetSubKeyNames() | Where-Object { $_ -match '(?i)thorium|chrom|brave|vivaldi|edge' } | ForEach-Object { $bsRoot + '\' + $_ })
    foreach ($bsExe in $bsExes) { $bsTops += ($bsRoot + '\Applications\' + $bsExe) }
    foreach ($bsTop in $bsTops) {
      if (-not (Test-Path -LiteralPath $bsTop)) { continue }
      foreach ($bsKey in @(Get-ChildItem -LiteralPath $bsTop -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -eq 'command' })) {
        try {
          $bsValue = [string]$bsKey.GetValue('', '', [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
          if ($bsValue -notmatch ('(?i)\\' + $bsExeRx + '(?:"|\s|$)')) { continue }
          $bsId = 'command|' + ([string]$bsKey.Name).ToLowerInvariant()
          if ($bsSeen.ContainsKey($bsId)) { continue }
          $bsSeen[$bsId] = $true
          $bsAll += [pscustomobject]@{ Where = [string]$bsKey.Name; Has = ($bsValue -match $bsFlagRx) }
        } catch { }
      }
    }
  }
  $bsMissing = @($bsAll | Where-Object { -not $_.Has })
  if ($bsAll.Count -eq 0) { Write-RcLine 'INFO' 'Browser switch: no shortcut or command of a Chromium browser was found (Thorium, Chrome, Edge, Brave, Vivaldi, Chromium)' }
  elseif ($bsMissing.Count -eq 0) { Write-RcLine 'PASS' "Browser switch: all $($bsAll.Count) browser shortcut(s) and command(s) carry --disable-direct-composition" }
  elseif ($bsMissing.Count -eq $bsAll.Count) { Write-RcLine 'INFO' "Browser switch is not in use: none of the $($bsAll.Count) browser shortcut(s) and command(s) carries --disable-direct-composition (the full rebuild's `$BrowserSwitch is 'off' or 'leave', or v1.29 has not run). Without it each closed browser window leaves graphics memory in dwm; see the next line" }
  else { Write-RcLine 'WARN' "Browser switch is missing on $($bsMissing.Count) of $($bsAll.Count) browser shortcut(s) and command(s): $(@($bsMissing | Select-Object -First 5 | ForEach-Object { [string]$_.Where }) -join '; ')$(if ($bsMissing.Count -gt 5) { ' and more' }). A browser update or a new shortcut can cause this; run the full rebuild v1.29 to put it back" }
} catch { Write-RcLine 'INFO' "Browser switch could not be read: $($_.Exception.Message)" }
try {
  $gmProc = @(Get-Process dwm -ErrorAction Stop | Select-Object -First 1)[0]
  $gmRows = @((Get-Counter '\GPU Process Memory(*)\Shared Usage' -ErrorAction SilentlyContinue).CounterSamples | Where-Object { $_.InstanceName -match ('^pid_{0}_' -f $gmProc.Id) })
  if ($gmRows.Count -eq 0) { Write-RcLine 'INFO' 'dwm graphics memory could not be read (no counter for the dwm process)' }
  else {
    $gmGb = ($gmRows | Measure-Object CookedValue -Sum).Sum / 1GB
    $gmSince = $null
    try { $gmSince = $gmProc.StartTime } catch { $gmSince = $null }
    $gmAge = 'dwm start time not readable from this window'
    $gmRate = ''
    if ($null -ne $gmSince) {
      $gmHours = [math]::Max(0.05, ((Get-Date) - $gmSince).TotalHours)
      $gmAge = ('{0:N1} h after dwm started' -f $gmHours)
      if ($gmHours -ge 1) { $gmRate = (', about {0:N0} MB per hour above a fresh dwm' -f ([math]::Max(0.0, ($gmGb - 0.52) * 1024 / $gmHours))) }
    }
    $gmText = ('dwm graphics memory: {0:N2} GB, {1}{2} (a fresh dwm held 0.52 GB on 9 Dec)' -f $gmGb, $gmAge, $gmRate)
    if ($gmGb -ge 2.0) { Write-RcLine 'WARN' "$gmText. It grows each time a Chromium window closes (9 Dec, per open and close: Thorium 42 MB, Chrome 70 to 75 MB, WhatsApp 15 to 16 MB; 5.37 GB after 16 h) and is given back only when dwm restarts: sign out and in again, or restart Windows. The browser switch above stops the browsers' part" }
    else { Write-RcLine 'PASS' $gmText }
  }
} catch { Write-RcLine 'INFO' "dwm graphics memory could not be read: $($_.Exception.Message)" }

$failCount = @($rcLevels | Where-Object { $_ -eq 'FAIL' }).Count
$warnCount = @($rcLevels | Where-Object { $_ -eq 'WARN' }).Count
Write-Host ''
if ($failCount -eq 0 -and $warnCount -eq 0) { Write-Host 'RESULT: everything is working.' -ForegroundColor Green }
elseif ($failCount -eq 0) { Write-Host "RESULT: working, with $warnCount warning(s) to read." -ForegroundColor Yellow }
else { Write-Host "RESULT: $failCount failure(s), $warnCount warning(s). Open an issue on GitHub with this output." -ForegroundColor Red }
}