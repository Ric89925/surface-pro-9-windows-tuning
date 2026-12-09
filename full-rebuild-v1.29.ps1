& {
# SP9 full rebuild v1.29 (9 Dec; folds in what ran as hand patches on 9 Dec and adds three things. Folded in: bt-standby v8 (off is also sent inside the screen-off signal) with the SearchHost restart, $SearchHostFix; chassiscap boost by process rule and P-core level 1.6. New: chassiscap v3.6 steps in earlier on a slow climb; Wi-Fi power saving on battery at maximum, $WifiPowerSaving; --disable-direct-composition on every Chromium browser shortcut and command, $BrowserSwitch. v1.28: refresh rate on battery is 100 Hz instead of 75, $RefreshBattery, my choice of 8 Dec. v1.27: bt-standby is the 6 Dec watcher v5 again, the same script as in v1.22; the plan read-back no longer fails while chassiscap boost is on; the watcher script is self-tested from a side file before it replaces the installed one. v1.23 to v1.26 are withdrawn, see the bt-standby note below. v1.22: chassiscap v3.5). One command for every Windows tunable on this Surface Pro 9. Safe to
# paste at any time: it reads everything first, changes only what differs, and re-running it on a
# correct machine changes nothing.
#   - Power plan, both sources (both power modes on Recommended, so the plan values apply):
#       battery = tuning v5.8 (E-first, eagerness P 60 / E 70 so light work runs at low clocks; chassiscap v3.6 drops both to 40
#       for full boost while a sustained load runs; core parking on, short threads prefer E-cores, touch and pen raise both
#       the P-cores and the E-cores to at least 50% for a moment (about 2.2 GHz on the P-cores), woken P-cores start at 50%,
#       fan first); $BatteryProfile below: 'v5.7' (previous: touch and pen do not raise the P-cores), 'v5.6' (eagerness
#       20 / 40), 'v5.5' (eagerness 40 / 10, touch and pen force the E-cores to full speed), 'v5.4' (v5.5 but woken P-cores
#       start at full speed) or 'v4' (P-cores-first fallback)
#       plugged in = p3 (full speed on demand: P-cores never parked, eagerness 20 / 20 so light work does not sit at top clocks,
#       long-running work starts on the E-cores so background jobs do not heat the chassis, short bursts prefer the P-cores,
#       idle E-cores may park); $PluggedProfile below: 'p2' (previous: long-running work prefers the P-cores) or 'p1'
#       (eagerness 0 / 0, nothing parked)
#   - chassiscap v3.6 (SHA-256 checked) with its task, folder permissions and self-test. v3.6 is the file that ran on
#       9 Dec (v3.5 with the two boost patches of that day) plus one thermal test:
#       boost on battery starts when one process uses 0.85 of a thread, or the P-core CPUs carry 1.6 threads, or 3 threads
#       of work run in total, or one CPU is 85% busy; it ends after 10 s of calm. From its log of 9 Dec, 14:25 to 16:07:
#       19 boosts, 437 s in all, about 7% of those 102 minutes (under the old P-core level of 0.8 it was about 70%).
#       New in v3.6: it steps in earlier on a slow climb of the chassis sensor (from 47.0 C when 90 s ahead reaches
#       49.5 C). Why: three times it stepped in at 48.7 to 49.0 C and the controller's 400 MHz clamp fired 5 to 8 s later
#       (29 Nov 15:26 and 7 Dec 21:47; also 29 Nov 15:23, 43 s after the governor had been restarted on a hot chassis).
#       Not measured yet: whether that is early enough on a graphics-heavy load.
#   - Defender scheduled and catch-up scans off, Windows Update driver exclusion, SurfaceThermalPolicy off, Compatibility Appraiser off
#   - Battery only: no network while asleep (so it does not wake up for downloads in the bag)
#   - Asleep means asleep (bt-standby v8; new in v1.21, v8 in v1.29): Bluetooth off while the screen is off, so only the power
#       button or the charger wakes it; $BtStandby below. It also restarts SearchHost after each wake; $SearchHostFix below
#   - Wi-Fi power saving on battery at maximum (new in v1.29); $WifiPowerSaving below
#   - Browser switch against the dwm graphics-memory leak (new in v1.29); $BrowserSwitch below
#   - Quiet updates (policies): $UpdateMode below: 'manual' (default since 1 Dec: automatic updates off, you check for
#       updates yourself in Settings) or 'notify' (Windows Update notifies before download and install); both: update
#       downloads from Microsoft only (no peer uploads), diagnostic data at the minimum, no automatic Store app updates
#   - Windows background throttling (EcoQoS): $BackgroundThrottling below: 'off' (default since 1 Dec: Windows no longer runs
#       background processes at about 1.5 GHz on battery; measured that day: 1478 MHz throttled, 4390 MHz not; needs a
#       restart to take effect) or 'on' (Windows default)
#   - Surface fan gear (the hidden "Surface Overlay Power Setting" of the Balanced plan): $FanGear below: 'max' (default since
#       1 Dec: plugged in 5, battery 6, the values Windows itself uses for Best performance, so the fan may run faster
#       under load) or 'stock' (plugged in 1, battery 2)
#   - Checks only: ThrottleStop autostart, power modes, Memory integrity, UTF-8 beta, chassiscap leftover caps
# Never touched: battery protection, the controller's 400 MHz clamp, ThrottleStop's own settings.
$BatteryProfile = 'v5.8'
$PluggedProfile = 'p3'
$UpdateMode = 'manual'
$BackgroundThrottling = 'off'
$FanGear = 'max'
# Refresh rate by power source (new in v1.18, 3 Dec): $RefreshSwitch 'on' installs the task "sp9-refresh", which sets the built-in
#   screen to $RefreshBattery Hz on battery and $RefreshPlugged Hz plugged in (at sign-in, on every power source change, after
#   every wake and at every unlock); 'off' removes the task and leaves the refresh rate as it is. The panel offers 120, 100, 75, 60, 48 and 30 Hz.
#   My readings of 3 Dec, package power: 120 Hz 2.8 W, 100 Hz 2.2 W, 75 Hz 1.8 W. Nothing else about the display is touched.
#   Battery rate: 100 since v1.28 (8 Dec, my choice; it was 75 from v1.18 to v1.27).
$RefreshSwitch = 'on'
$RefreshBattery = 100
$RefreshPlugged = 120
# Panel self-refresh (new in v1.19, 3 Dec): $PanelSelfRefresh 'on' sets two values of the Intel graphics driver to 0: PSR2Disable
#   (so PSR2 is allowed: only the changed part of the screen is sent) and PsrDisableInAc (so self-refresh also works on the
#   charger); 'leave' touches neither. Both had been set to 1 by something other than the Surface driver. My readings of
#   3 Dec: battery, blinking cursor, 2.2 W with PSR2 off and 0.8 W with it on; plugged-in idle 1.8 W before, 0.9-1.5 W after.
#   A change needs a restart. If the screen ever flickers or the cursor leaves a trail, set 'leave' and paste the undo lines.
$PanelSelfRefresh = 'on'
# Asleep means asleep (new in v1.21, 6 Dec): $BtStandby 'on' installs bt-standby v8: one resident watcher switches the
#   Bluetooth radio off the moment the screen goes off, so the Bluetooth keyboard cannot wake the Surface in the bag (it had,
#   21 times). The power button, or plugging in the charger, wakes it and turns Bluetooth back on; any other wake is sent back
#   to standby after 6 s unless you unlock (except Windows' own battery-drain safety). Also: no device may wake it, and wake
#   timers are off on battery. 'off' removes all of it and turns Bluetooth on. To pause without removing, create the file
#   C:\ProgramData\bt-standby\user\pause (delete it to resume).
#   Compared with v4 (full rebuild v1.20: six tasks, two scripts, a new PowerShell for every wake, screen-off and unlock):
#   two tasks, one script, one log, and the watcher itself decides at wake, so nothing waits on Task Scheduler.
#   Why v5 again (8 Dec): v6 (v1.25) and v7 (v1.26) were withdrawn the day they were installed. Facts from the watcher log:
#   v6 sent no off command at its only screen-off (18:18:07; its line was written 8 s later, with the screen on again). v7,
#   whose Bluetooth and sleep lines were those of v5 plus a SearchHost step after a wake, handled three: off once (18:27; the
#   line was written at the wake), first try failed and the screen was on again before the second (18:46:38), and one screen-off that fell into
#   its SearchHost step got no off attempt at all (18:46:53). After each of the failed ones the wake counted as "you
#   unlocked", so the Surface stayed awake. Not known: why. v5 itself logged the same failure before (7 Dec 18:15: nothing
#   sent, screen on again, wake reason 31, unlocked), and 16 of its 27 "off" lines from 6 to 8 Dec sit 1.2 to 1.6 s before
#   the next wake line, so they were written at the wake; the log cannot tell whether "off" went out before Windows
#   paused the watcher or only then. Open, not fixed here.
#   v8 (in the rebuild since v1.29; installed by hand on 9 Dec 10:32) = the v5 code kept as it is, plus a small compiled
#   helper that sends "off" from inside Windows' screen-off signal itself, through the radio object kept from the last
#   "on". The v5 code still runs after it. From the watcher log of 9 Dec, 10:52 to 16:07: five screen-offs; the helper sent
#   "off" 18 to 131 ms after the signal each time, and the v5 code then found the radio already off. Four of the five
#   wakes were the power button; one (16:07:48, reason 25, 37 s after the screen-off) counted as unlocked. Not seen yet
#   under v8: a wake within seconds of the screen-off (reasons 31 and 32 on 7 and 8 Dec), the case v8 was written for.
$BtStandby = 'on'
# SearchHost after a wake (in the rebuild since v1.29, 9 Dec; installed by hand on 9 Dec 10:32): $SearchHostFix 'on' lets the
#   bt-standby watcher restart SearchHost.exe (Windows' own search panel) 3 s after each unlock, or 20 s after the screen
#   comes on when no unlock is seen. After a sleep SearchHost can hold an animation that never ends, which kept dwm at 6 to
#   9% of one thread (found 8 Dec; ending it gave 0.3%). 'off' leaves SearchHost alone. Open point from 8 Dec: the Start
#   menu stopped opening some time after the probes had ended SearchHost, StartMenuExperienceHost and ShellExperienceHost
#   by hand, and which of the three caused that is not known. If the Start menu closes by itself again, set 'off' and run
#   the rebuild. The switch is the file C:\ProgramData\bt-standby\user\end-searchhost, which this rebuild creates or removes.
$SearchHostFix = 'on'
# Wi-Fi power saving on battery (new in v1.29, 9 Dec): $WifiPowerSaving 'max' sets the Wi-Fi adapter's power saving mode on
#   battery to Maximum (3). It was Medium (2); I set 3 by hand on 9 Dec and it helps. Plugged in is not touched.
#   'leave' touches nothing. Possible cost, not measured: a little more delay on the first packet after a pause. On a large campus network
#   the access points do not offer the power save this relies on (energy trace of 8 Dec), so it matters on other networks.
$WifiPowerSaving = 'max'
# Browser switch (new in v1.29, 9 Dec): $BrowserSwitch 'on' adds --disable-direct-composition to every shortcut and every
#   "open with" command of the Chromium browsers named in $BrowserExes; 'off' takes it out again everywhere; 'leave' touches
#   nothing. Why: each time a Chromium window closes, dwm keeps graphics memory that it gives back only when dwm restarts
#   (measured 9 Dec, per open and close: Thorium 42 MB, Chrome 70 to 75 MB, Thorium with the switch about 0; after 16 h dwm
#   held 5.37 GB). Only Thorium was measured with the switch. Possible cost, not measured: the browser no longer hands
#   Windows separate layers, so video in the browser may use somewhat more power. Not covered: apps that embed Chromium
#   (WhatsApp left 15 to 16 MB per open and close). A browser update can write its own
#   shortcuts and commands again without the switch; the routine check lists any that lack it. A browser that is open
#   picks the change up at its next start.
$BrowserSwitch = 'off'
$BrowserExes = @('thorium.exe', 'chrome.exe', 'msedge.exe', 'brave.exe', 'vivaldi.exe', 'chromium.exe')
$ErrorActionPreference = 'Stop'
$lv = New-Object System.Collections.Generic.List[string]
function Write-Ok([string]$m)  { Write-Host "PASS  $m" -ForegroundColor Green; $lv.Add('PASS') }
function Write-Bad([string]$m) { Write-Host "FAIL  $m" -ForegroundColor Red; $lv.Add('FAIL') }
function Write-Wrn([string]$m) { Write-Host "WARN  $m" -ForegroundColor Yellow; $lv.Add('WARN') }
function Write-Inf([string]$m) { Write-Host "INFO  $m" -ForegroundColor Cyan }
function Write-Head([string]$m) { Write-Host "`n=== $m ===" -ForegroundColor White }
function Format-PlanValue([string]$alias, $value) {
  $labels = @{
    SCHEDPOLICY = @('all cores', 'P-cores only', 'prefer P-cores', 'E-cores only', 'prefer E-cores', 'automatic')
    PERFBOOSTMODE = @('off', 'on', 'aggressive', 'efficient', 'efficient aggressive', 'aggressive at guaranteed', 'efficient aggressive at guaranteed')
    SYSCOOLPOL = @('passive: slow the CPU first', 'active: fan first')
  }
  $labels['SHORTSCHEDPOLICY'] = $labels['SCHEDPOLICY']
  if ($null -eq $value) { return '?' }
  $index = [int]$value
  if ($labels.ContainsKey($alias) -and $index -ge 0 -and $index -lt $labels[$alias].Count) { return "$index ($($labels[$alias][$index]))" }
  return [string]$value
}
function Get-PlanSetting([string]$alias) {
  $text = (& powercfg /qh SCHEME_CURRENT SUB_PROCESSOR $alias | Out-String)
  $acHit = [regex]::Match($text, 'Current AC Power Setting Index:\s*0x([0-9a-fA-F]+)')
  $dcHit = [regex]::Match($text, 'Current DC Power Setting Index:\s*0x([0-9a-fA-F]+)')
  if (-not $acHit.Success -or -not $dcHit.Success) { return $null }
  return [pscustomobject]@{ Alias = $alias; Ac = [Convert]::ToInt32($acHit.Groups[1].Value, 16); Dc = [Convert]::ToInt32($dcHit.Groups[1].Value, 16); Text = $text }
}
function Get-OptionName([string]$text, [int]$index) {
  $hit = [regex]::Match($text, "Possible Setting Index:\s*0*$index\s*[\r\n]+\s*Possible Setting Friendly Name:\s*([^\r\n]+)")
  if ($hit.Success) { return $hit.Groups[1].Value.Trim() } else { return '' }
}
function Set-PlanValue([string]$side, [string]$alias, [int]$value) {
  if ($side -eq 'AC') { & powercfg /setacvalueindex SCHEME_CURRENT SUB_PROCESSOR $alias $value | Out-Null }
  else { & powercfg /setdcvalueindex SCHEME_CURRENT SUB_PROCESSOR $alias $value | Out-Null }
  return $LASTEXITCODE
}
# Power-mode stores may have no copy of a setting; powercfg then complains on stderr, so this
# function alone runs with errors non-fatal.
function Get-StorePair([string]$store, [string]$alias) {
  $ErrorActionPreference = 'Continue'
  $pair = @{ AC = $null; DC = $null }
  $text = (& powercfg /qh $store SUB_PROCESSOR $alias 2>$null | Out-String)
  foreach ($side in 'AC', 'DC') {
    $hit = [regex]::Match($text, "Current $side Power Setting Index:\s*0x([0-9a-fA-F]+)")
    if ($hit.Success) { $pair[$side] = [Convert]::ToInt32($hit.Groups[1].Value, 16) }
  }
  return $pair
}
function Get-TextHash([string]$text) {
  $clean = $text
  if ($clean.Length -gt 0 -and $clean[0] -eq [char]0xFEFF) { $clean = $clean.Substring(1) }
  $clean = $clean.Replace("`r`n", "`n").TrimEnd([char]13, [char]10)
  $sha = [Security.Cryptography.SHA256]::Create()
  try { $bytes = $sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($clean)) } finally { $sha.Dispose() }
  return ([BitConverter]::ToString($bytes) -replace '-', '').ToLowerInvariant()
}
function Get-LogTime([string]$line) {
  try { return [datetime]::ParseExact($line.Substring(0, 14), 'MM-dd HH:mm:ss', [Globalization.CultureInfo]::InvariantCulture) } catch { return [datetime]::MinValue }
}
function Test-GovernorBusy([string]$logPath) {
  $lines = @(Get-Content -LiteralPath $logPath -ErrorAction SilentlyContinue)
  $lastEngage = -1; $lastRest = -1
  for ($index = 0; $index -lt $lines.Count; $index++) {
    if ($lines[$index] -match 'engage on') { $lastEngage = $index }
    if ($lines[$index] -match 'release at|levers released|start v3') { $lastRest = $index }
  }
  return ($lastEngage -gt $lastRest)
}
function Wait-GovernorStart([string]$logPath, [datetime]$since) {
  for ($attempt = 0; $attempt -lt 40; $attempt++) {
    Start-Sleep -Seconds 1
    $hit = @(Get-Content -LiteralPath $logPath -ErrorAction SilentlyContinue | Where-Object { $_ -match 'start v3\.6' -and (Get-LogTime $_) -ge $since.AddSeconds(-5) })
    if ($hit.Count -gt 0) { return $hit[$hit.Count - 1] }
  }
  return ''
}
function Get-TaskProblems($task, [string]$file) {
  $problems = @()
  if ($null -eq $task) { return @('task "chassiscap" does not exist') }
  if ($task.State -eq 'Disabled') { $problems += 'task is disabled' }
  if (@('SYSTEM', 'NT AUTHORITY\SYSTEM', 'S-1-5-18') -notcontains [string]$task.Principal.UserId) { $problems += "task runs as '$($task.Principal.UserId)', not SYSTEM" }
  if ([string]$task.Principal.RunLevel -ne 'Highest') { $problems += 'task does not run with highest privileges' }
  $action = @($task.Actions)[0]
  if ($null -eq $action -or $action.Execute -ne 'powershell.exe' -or ([string]$action.Arguments) -notlike "*-File `"$file`"*") { $problems += 'task action does not start chassiscap.ps1' }
  $triggers = @($task.Triggers)
  if (@($triggers | Where-Object { $_.CimClass.CimClassName -eq 'MSFT_TaskBootTrigger' -and $_.Enabled }).Count -ne 1) { $problems += 'no enabled at-startup trigger' }
  if (@($triggers | Where-Object { $_.Repetition -and $_.Repetition.Interval -eq 'PT5M' -and $_.Enabled }).Count -ne 1) { $problems += 'no 5-minute watchdog trigger' }
  $settings = $task.Settings
  if ($settings.RestartCount -ne 999 -or [string]$settings.RestartInterval -ne 'PT1M') { $problems += 'restart-on-failure is not 999 x 1 min' }
  if ([string]$settings.MultipleInstances -ne 'IgnoreNew') { $problems += "multiple instances = $($settings.MultipleInstances), not IgnoreNew" }
  if ([string]$settings.ExecutionTimeLimit -ne 'PT0S') { $problems += "time limit = $($settings.ExecutionTimeLimit), not unlimited" }
  if ($settings.DisallowStartIfOnBatteries -or $settings.StopIfGoingOnBatteries) { $problems += 'task stops or will not start on battery' }
  return $problems
}
function Test-FolderLocked([string]$folder) {
  try { $acl = Get-Acl -LiteralPath $folder } catch { return $false }
  if (-not $acl.AreAccessRulesProtected) { return $false }
  $writeMask = 0x500D0156
  foreach ($rule in $acl.Access) {
    if ([string]$rule.AccessControlType -ne 'Allow') { continue }
    try { $sid = $rule.IdentityReference.Translate([Security.Principal.SecurityIdentifier]).Value } catch { $sid = [string]$rule.IdentityReference }
    if (@('S-1-5-32-545', 'S-1-1-0', 'S-1-5-11') -contains $sid -and (([int64]$rule.FileSystemRights -band $writeMask) -ne 0)) { return $false }
  }
  return $true
}
function Get-LeverLeftovers {
  $rest = [ordered]@{ PROCFREQMAX1 = 0; PROCFREQMAX = 0; PROCTHROTTLEMAX1 = 100; PROCTHROTTLEMAX = 100 }
  $stores = [ordered]@{ 'plan' = 'SCHEME_CURRENT'; 'Best power efficiency mode' = '961cc777-2547-4f9d-8174-7d86181b8a7a'; 'Better performance mode' = '3af9b8d9-7c97-431d-ad78-34a8bfea439f'; 'Best performance mode' = 'ded574b5-45a0-4f42-8737-46345c09c238' }
  $found = @()
  foreach ($storeName in $stores.Keys) {
    foreach ($alias in $rest.Keys) {
      $pair = Get-StorePair $stores[$storeName] $alias
      foreach ($side in 'AC', 'DC') { if ($null -ne $pair[$side] -and $pair[$side] -ne $rest[$alias]) { $found += "$alias = $($pair[$side]) in the $storeName ($side)" } }
    }
  }
  return $found
}

$governorText = @'
param([switch]$SelfTest)
# chassiscap v3.6: holds chassis sensor tz04 at 48-49 C by trimming CPU clock speed, so the
# controller's 50 C clamp (400 MHz) never fires. Does nothing below 46 C.
# Measured 25 Nov: frequency cap works on battery and on Better performance (P value = MHz,
# E value x 0.36 = MHz) and is ignored on Best performance; max state is a percentage of
# 2500 MHz (P) or 900 MHz (E) and works in every mode, but is coarse.
# Control: power target = learned holding power + Gain x (48.5 - tz04 predicted 20 s ahead);
# the learned value drifts slowly toward whatever power keeps tz04 at 48.5 C.
# v3.1: a sensor that fails to read no longer drops the limits. The last good value is used, the
# sensor is reopened, and the levers are only released after repeated failures.
# v3.2: logs any 400 MHz clamp (CPU 0 under 700 MHz while CPU 0 itself is at least 50% busy) at any tz04,
# not only at 49 C and above. Logging only; control is unchanged from v3.1.
# v3.3 (battery only): sustained-load boost. When one logical CPU is at least 85% busy, or at least 3 threads' worth of
# work is running, for two polls in a row (polls every 2 s on battery), both battery EPP values drop to at most 40 for
# full boost; after three calm polls they go back to the values in force before. Light work keeps the profile's lazier
# EPP. The values in force before a boost are kept in boost.txt, so a crash or restart puts them back.
# v3.4: on battery it checks every 2 s only while something is running; when the machine is quiet (busiest CPU under
# 25% and under half a thread of work) it waits 15 s as in v3.2, so idle and sleep behave as before. A loop that wakes
# much later than planned logs it, which shows whether the task was paused during sleep.
# v3.5 (7 Dec): boost also starts when the P-core logical CPUs (0 to 3 on the i5-1235U) together carry at least 0.8 of a
# thread: one heavy thread that Windows moves between P-cores never made any single CPU 85% busy, so v3.4 missed it
# (ThrottleStop's 1-thread bench stayed at 3.2 GHz). A poll that already covers 4 to 20 s of load starts the boost at
# once. Boost ends after five calm polls (10 s) instead of three, and at once when the loop wakes after a sleep.
# Patch of 9 Dec on v3.5 ("P-core level 1.6", by request): the P-core rule starts the boost at 1.6 threads of work on the
# P-core CPUs (was 0.8) and counts as calm below 1.1 (was 0.5). Why: with 0.8 the boost was on for about 70% of ordinary
# work on 9 Dec (nearly every start showed 0.8 to 1.2 threads on the P-cores). Cost: one heavy thread that Windows moves
# between P-cores (1.0 thread) no longer starts the boost by this rule and runs at about 3.2 GHz; the other two rules
# (one CPU 85% busy, or 3 threads of work in total) are unchanged. Timing is plain v3.5 (the 7 s patch is not in here).
# Second patch of 9 Dec ("process rule", by request): the boost also starts when one process alone used at least
# $BoostOnProc = 0.85 of a thread over the poll, and it counts as calm only when the busiest process is below
# $BoostOffProc = 0.6. This is what tells one heavy task (a single-thread benchmark: one process near 1.0, wherever
# Windows moves its thread) from ordinary work (several processes, each a fraction), which CPU busy figures cannot.
# It is the nearest thing here to a phone scheduler that tracks each task's demand. Read on battery only, once per poll,
# from the process list (CPU time used since the last poll). A process with several half-busy threads also counts.
# The two levels are a first setting, not measured; each "boost on" line names the busiest process and its share.
# v3.6 (9 Dec) = v3.5 with the two patches of 9 Dec above, plus an earlier start on a slow climb. Why, from this governor's
# own log: on a slow climb it stepped in only at tz04 48.6 to 49.0, and three times the controller's 400 MHz clamp fired
# 5 to 8 s after that (29 Nov 15:26 and 7 Dec 21:47; also 29 Nov 15:23, which came 43 s after this governor had been
# restarted on a hot chassis; climbs of 0.020 to 0.026 C/s at 32 to 34 W, on the charger). A climb that slow passes none
# of the early tests: package power stays under 1.3 x the learned holding power, and the 20 s and 45 s look-aheads reach
# their marks only in the last half degree. No start at 47.9 C or lower in that log has a clamp line after it, and while
# the governor was already holding 49.0 to 49.3 C at 21 to 27 W no clamp was logged either, so the clamp does not simply
# follow this reading; what it follows is not known.
# New test ("slow climb"): from $SlowFrom = 47.0 C, with tz04 rising at $SlowSlope = 0.012 C/s or more (about three
# rising readings in a row), step in when tz04 extended $SlowAheadSec = 90 s ahead reaches $SlowMark = 49.5 C. At a
# steady 0.026 C/s that is 47.2 C instead of 48.5 C, about 50 s earlier; at 0.018 C/s, 47.9 instead of 48.7 C.
# Nothing else changed: same levers, same targets, same release under 46 C; the controller's own clamp is not touched.
# Cost: on a climb that would have levelled off by itself the 3200 MHz starting cap comes on for some seconds, and the
# governor then stays in charge (raising the cap as power allows) until tz04 is back under 46 C. The "engage" line now
# ends with the test that started it. Not measured yet: whether this is early enough when the heat comes mostly from the
# graphics side, which these CPU levers reach only in part.
$Setpoint = 48.5; $BandHigh = 49.0; $Emergency = 49.6; $ReleaseBelow = 46.0
$Gain = 6.0; $IntegralSec = 300.0; $LookaheadSec = 20.0; $HotGain = 3.0
$FloorMhz = 1600; $MaxMhz = 4400; $EngageMhz = 3200; $AllCoreMhz = 3500
$EcoreRawPerPcoreMhz = 2.083
$StartWatts = 30.0; $LowBatteryPct = 25; $LowBatteryWatts = 25.0
$SlowFrom = 47.0; $SlowSlope = 0.012; $SlowAheadSec = 90.0; $SlowMark = 49.5
$StateLevels = @(@(100, 100), @(99, 100), @(80, 100), @(64, 100), @(64, 99))
$BoostEpp = 40; $BoostOnPct = 85; $BoostOnThreads = 3.0; $BoostOffPct = 60; $BoostOffThreads = 2.0
$BoostOnPolls = 2; $BoostOffPolls = 5; $DcPollMs = 2000
$PcoreCpus = 4; $BoostOnPcore = 1.6; $BoostOffPcore = 1.1
$BoostOnProc = 0.85; $BoostOffProc = 0.6
$IdleMaxPct = 25; $IdleThreads = 0.5; $SleepGapSec = 60
$BoostFile = 'C:\ProgramData\chassiscap\boost.txt'
$LogFile = 'C:\ProgramData\chassiscap\log.txt'
$TestFlag = 'C:\ProgramData\chassiscap\test.flag'
$BestModeText = 'ded574b5-45a0-4f42-8737-46345c09c238'
$SubProcessor = [Guid]'54533251-82be-4824-96c1-47b60b740d00'
$BestMode = [Guid]$BestModeText
$GuidFreqE = [Guid]'75b0ae3f-bce0-45a7-8c89-c9611c25e100'
$GuidFreqP = [Guid]'75b0ae3f-bce0-45a7-8c89-c9611c25e101'
$GuidStateE = [Guid]'bc5038f7-23e0-4960-96da-33abaf5935ec'
$GuidStateP = [Guid]'bc5038f7-23e0-4960-96da-33abaf5935ed'
$GuidEppE = [Guid]'36687f9e-e3a5-4dbf-b1dc-15eb381c6863'
$GuidEppP = [Guid]'36687f9e-e3a5-4dbf-b1dc-15eb381c6864'

function Write-CcLog([string]$message) {
  try {
    if ((Test-Path $LogFile) -and (Get-Item $LogFile).Length -gt 204800) { Move-Item $LogFile "$LogFile.old" -Force }
    Add-Content $LogFile ('{0:MM-dd HH:mm:ss} {1}' -f (Get-Date), $message)
  } catch { }
}
Add-Type -Namespace ChassisCap -Name Power -MemberDefinition ('[DllImport("powrprof.dll")] public static extern uint PowerGetActiveScheme(IntPtr root, out IntPtr scheme);' + '[DllImport("powrprof.dll")] public static extern uint PowerWriteACValueIndex(IntPtr root, ref Guid scheme, ref Guid sub, ref Guid setting, uint value);' + '[DllImport("powrprof.dll")] public static extern uint PowerWriteDCValueIndex(IntPtr root, ref Guid scheme, ref Guid sub, ref Guid setting, uint value);' + '[DllImport("powrprof.dll")] public static extern uint PowerReadDCValueIndex(IntPtr root, ref Guid scheme, ref Guid sub, ref Guid setting, out uint value);' + '[DllImport("powrprof.dll")] public static extern uint PowerSetActiveScheme(IntPtr root, ref Guid scheme);' + '[DllImport("kernel32.dll")] public static extern IntPtr LocalFree(IntPtr mem);' + '[DllImport("kernel32.dll")] public static extern bool GetSystemPowerStatus(out SPS status);' + 'public struct SPS{public byte AC;public byte Flag;public byte Pct;public byte Saver;public int Life;public int Full;}')

function Get-CcScheme {
  $pointer = [IntPtr]::Zero
  if ([ChassisCap.Power]::PowerGetActiveScheme([IntPtr]::Zero, [ref]$pointer) -ne 0) { throw 'no active power scheme' }
  $scheme = [Runtime.InteropServices.Marshal]::PtrToStructure($pointer, [type][Guid])
  [void][ChassisCap.Power]::LocalFree($pointer)
  return $scheme
}
# Writes one setting for plugged in and battery. $withBestMode also writes the Best performance
# mode's own copy, which exists for these settings and would otherwise win over the plan.
function Set-CcValue([Guid]$setting, [int]$value, [bool]$withBestMode) {
  [Guid]$scheme = Get-CcScheme
  [Guid]$sub = $SubProcessor
  [Guid]$overlay = $BestMode
  [Guid]$target = $setting
  [uint32]$raw = $value
  $code = [ChassisCap.Power]::PowerWriteACValueIndex([IntPtr]::Zero, [ref]$scheme, [ref]$sub, [ref]$target, $raw)
  $code += [ChassisCap.Power]::PowerWriteDCValueIndex([IntPtr]::Zero, [ref]$scheme, [ref]$sub, [ref]$target, $raw)
  if ($withBestMode) {
    [void][ChassisCap.Power]::PowerWriteACValueIndex([IntPtr]::Zero, [ref]$overlay, [ref]$sub, [ref]$target, $raw)
    [void][ChassisCap.Power]::PowerWriteDCValueIndex([IntPtr]::Zero, [ref]$overlay, [ref]$sub, [ref]$target, $raw)
  }
  if ($code -ne 0) { throw "power write failed ($code)" }
}
function Publish-CcChanges {
  [Guid]$scheme = Get-CcScheme
  if ([ChassisCap.Power]::PowerSetActiveScheme([IntPtr]::Zero, [ref]$scheme) -ne 0) { throw 'could not apply power scheme' }
}
# P-cores get the cap in MHz; E-cores get 75% of it (their top speed is 75% of the P-cores').
function Set-CcFreqCap([int]$pMhz) {
  $eRaw = 0
  if ($pMhz -gt 0) { $eRaw = [int]($pMhz * $EcoreRawPerPcoreMhz) }
  Set-CcValue $GuidFreqP $pMhz $false
  Set-CcValue $GuidFreqE $eRaw $false
  Publish-CcChanges
}
function Set-CcStateLevel([int]$level) {
  $pair = $StateLevels[$level]
  $pPercent = [int]$pair[0]
  $ePercent = [int]$pair[1]
  Set-CcValue $GuidStateP $pPercent $true
  Set-CcValue $GuidStateE $ePercent $true
  Publish-CcChanges
}
function Reset-CcLevers {
  Set-CcValue $GuidFreqP 0 $true
  Set-CcValue $GuidFreqE 0 $true
  Set-CcValue $GuidStateP 100 $true
  Set-CcValue $GuidStateE 100 $true
  Publish-CcChanges
}
function Get-CcDcValue([Guid]$setting) {
  [Guid]$scheme = Get-CcScheme
  [Guid]$sub = $SubProcessor
  [Guid]$target = $setting
  [uint32]$value = 0
  if ([ChassisCap.Power]::PowerReadDCValueIndex([IntPtr]::Zero, [ref]$scheme, [ref]$sub, [ref]$target, [ref]$value) -ne 0) { throw 'power read failed (EPP)' }
  return [int]$value
}
function Set-CcDcValue([Guid]$setting, [int]$value) {
  [Guid]$scheme = Get-CcScheme
  [Guid]$sub = $SubProcessor
  [Guid]$target = $setting
  [uint32]$raw = $value
  if ([ChassisCap.Power]::PowerWriteDCValueIndex([IntPtr]::Zero, [ref]$scheme, [ref]$sub, [ref]$target, $raw) -ne 0) { throw 'power write failed (EPP)' }
}
# Boost: both battery EPP values to at most $BoostEpp; the values in force before are kept in boost.txt.
function Start-CcBoost {
  $savedP = Get-CcDcValue $GuidEppP
  $savedE = Get-CcDcValue $GuidEppE
  Set-Content -Path $BoostFile -Value "$savedP,$savedE" -Encoding ASCII
  $script:boostP = [math]::Min($savedP, $BoostEpp)
  $script:boostE = [math]::Min($savedE, $BoostEpp)
  $script:boostSaved = @($savedP, $savedE)
  $script:boosting = $true
  Set-CcDcValue $GuidEppP $script:boostP
  Set-CcDcValue $GuidEppE $script:boostE
  Publish-CcChanges
}
# Puts the saved values back, unless something else (the full rebuild) changed EPP during the boost.
function Stop-CcBoost {
  if ($script:boostSaved.Count -eq 2) {
    $nowP = Get-CcDcValue $GuidEppP
    $nowE = Get-CcDcValue $GuidEppE
    if ($nowP -eq $script:boostP) { Set-CcDcValue $GuidEppP $script:boostSaved[0] }
    if ($nowE -eq $script:boostE) { Set-CcDcValue $GuidEppE $script:boostSaved[1] }
    Publish-CcChanges
  }
  Remove-Item -LiteralPath $BoostFile -Force -ErrorAction SilentlyContinue
  $script:boostSaved = @()
  $script:boosting = $false
}
# After a crash or restart during a boost: put the saved values back if EPP still holds the boost values.
function Restore-CcBoostFile {
  if (-not (Test-Path -LiteralPath $BoostFile)) { return }
  $parts = @(([string](Get-Content -LiteralPath $BoostFile -TotalCount 1)).Split(','))
  if ($parts.Count -eq 2 -and $parts[0] -match '^\d{1,3}$' -and $parts[1] -match '^\d{1,3}$' -and [int]$parts[0] -le 100 -and [int]$parts[1] -le 100) {
    $savedP = [int]$parts[0]; $savedE = [int]$parts[1]
    $nowP = Get-CcDcValue $GuidEppP
    $nowE = Get-CcDcValue $GuidEppE
    if (($nowP -eq [math]::Min($savedP, $BoostEpp)) -and ($nowE -eq [math]::Min($savedE, $BoostEpp))) {
      Set-CcDcValue $GuidEppP $savedP
      Set-CcDcValue $GuidEppE $savedE
      Publish-CcChanges
      Write-CcLog "boost restored after restart: battery EPP P $savedP / E $savedE"
    }
    else { Write-CcLog "boost.txt found but battery EPP is P $nowP / E $nowE (changed since): left as is" }
  }
  else { Write-CcLog 'boost.txt unreadable: battery EPP left as is (the full rebuild resets it)' }
  Remove-Item -LiteralPath $BoostFile -Force -ErrorAction SilentlyContinue
}
function Get-CcActiveMode([string]$powerSource) {
  $modeKey = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes' -ErrorAction SilentlyContinue
  if (-not $modeKey) { return '' }
  if ($powerSource -eq 'AC') { return [string]$modeKey.ActiveOverlayAcPowerScheme }
  return [string]$modeKey.ActiveOverlayDcPowerScheme
}
function Initialize-CcSensors {
  $zoneName = (New-Object Diagnostics.PerformanceCounterCategory('Thermal Zone Information')).GetInstanceNames() | Where-Object { $_ -match 'tz04$' } | Select-Object -First 1
  $pkgName = (New-Object Diagnostics.PerformanceCounterCategory('Energy Meter')).GetInstanceNames() | Where-Object { $_ -match 'PKG$' } | Select-Object -First 1
  if (-not $zoneName -or -not $pkgName) { return $false }
  foreach ($old in $script:zoneCounter, $script:pkgCounter, $script:cpuCounter, $script:busyCounter) { if ($old) { try { $old.Dispose() } catch { } } }
  $script:zoneInstance = $zoneName
  $script:zoneCounter = New-Object Diagnostics.PerformanceCounter('Thermal Zone Information', 'High Precision Temperature', $zoneName, $true)
  $script:pkgCounter = New-Object Diagnostics.PerformanceCounter('Energy Meter', 'Power', $pkgName, $true)
  $script:cpuCounter = New-Object Diagnostics.PerformanceCounter('Processor Information', '% Processor Performance', '0,0', $true)
  [void]$script:pkgCounter.NextValue()
  [void]$script:cpuCounter.NextValue()
  # Busy counter is optional (clamp logging only): if it cannot open, the governor runs as v3.1.
  $script:busyCounter = $null
  try { $script:busyCounter = New-Object Diagnostics.PerformanceCounter('Processor Information', '% Processor Time', '0,0', $true); [void]$script:busyCounter.NextValue() } catch { $script:busyCounter = $null }
  # Per-CPU busy counters are optional (battery boost only): if they cannot open, boost stays off.
  foreach ($old in @($script:coreBusy)) { if ($old) { try { $old.Dispose() } catch { } } }
  $script:coreBusy = @()
  try {
    foreach ($i in 0..([Environment]::ProcessorCount - 1)) {
      $one = New-Object Diagnostics.PerformanceCounter('Processor Information', '% Processor Time', "0,$i", $true)
      [void]$one.NextValue()
      $script:coreBusy += $one
    }
  } catch { $script:coreBusy = @() }
  return $true
}
# Busiest logical CPU (%), total work in threads (sum of busy % / 100) and the work on the P-core CPUs in threads, since the last call; $null when unavailable.
# The busiest process since the last call: @(threads it used, its name). $null on the first call after a gap or on
# failure. CPU time per process id is kept between calls; every process object is released again.
$script:procTimes = @{}; $script:procAt = $null
function Get-CcTopProcess {
  try {
    $at = Get-Date
    $had = ($null -ne $script:procAt) -and ($script:procTimes.Count -gt 0)
    $span = 0.0
    if ($had) { $span = ($at - $script:procAt).TotalSeconds }
    if ($span -lt 0.5 -or $span -gt 30) { $had = $false }
    $nowTimes = @{}; $best = 0.0; $bestName = ''
    foreach ($p in [Diagnostics.Process]::GetProcesses()) {
      try {
        $id = $p.Id
        if ($id -ne 0 -and $id -ne $PID) {
          $used = $p.TotalProcessorTime.TotalSeconds
          $nowTimes[$id] = $used
          if ($had -and $script:procTimes.ContainsKey($id)) {
            $share = ($used - $script:procTimes[$id]) / $span
            if ($share -gt $best) { $best = $share; $bestName = $p.ProcessName }
          }
        }
      } catch { } finally { $p.Dispose() }
    }
    $script:procTimes = $nowTimes; $script:procAt = $at
    if (-not $had) { return $null }
    return ,@($best, $bestName)
  } catch { $script:procTimes = @{}; $script:procAt = $null; return $null }
}
function Get-CcLoad {
  if (@($script:coreBusy).Count -eq 0) { return $null }
  try {
    $max = 0.0; $sum = 0.0; $pSum = 0.0; $at = 0
    foreach ($one in $script:coreBusy) { $v = [double]$one.NextValue(); $sum += $v; if ($at -lt $PcoreCpus) { $pSum += $v }; if ($v -gt $max) { $max = $v }; $at++ }
    return ,@($max, ($sum / 100), ($pSum / 100))
  } catch { return $null }
}
# CPU 0 busy % for clamp logging (a busy core is never parked, so this cannot misfire on E-core-only load); $null when unavailable. Never reopens the other sensors.
function Get-CcBusy {
  if ($null -eq $script:busyCounter) { return $null }
  try { return [double]$script:busyCounter.NextValue() } catch { return $null }
}
# Returns $null when the sensor cannot be read this time; the sensors are reopened for the next try.
function Get-CcReading([string]$sensor) {
  try {
    if ($sensor -eq 'temp') { return ($zoneCounter.NextValue() / 10 - 273.15) }
    if ($sensor -eq 'watts') { return ($pkgCounter.NextValue() / 1000) }
    return [int]($cpuCounter.NextValue() * 25)
  } catch {
    $script:sensorsReopened = $true
    try { [void](Initialize-CcSensors) } catch { }
    return $null
  }
}
function Get-CcPower {
  $status = New-Object 'ChassisCap.Power+SPS'
  [void][ChassisCap.Power]::GetSystemPowerStatus([ref]$status)
  return $status
}

if ($SelfTest) {
  try { if (-not (Initialize-CcSensors)) { '[FAIL] tz04 or package power sensor not found'; exit 1 } } catch { "[FAIL] Sensors: $_"; exit 1 }
  Start-Sleep -Seconds 1
  $testTemp = Get-CcReading 'temp'; $testWatts = Get-CcReading 'watts'; $testMhz = Get-CcReading 'cpu'
  if ($null -eq $testTemp -or $null -eq $testWatts -or $null -eq $testMhz) { '[FAIL] A sensor could not be read'; exit 1 }
  '[PASS] tz04 {0:N1} C, package {1:N1} W, CPU 0 at {2} MHz' -f $testTemp, $testWatts, $testMhz
  $checks = @(@('PROCFREQMAX1', $GuidFreqP, 3100, 0), @('PROCFREQMAX', $GuidFreqE, 6200, 0), @('PROCTHROTTLEMAX1', $GuidStateP, 97, 100), @('PROCTHROTTLEMAX', $GuidStateE, 98, 100))
  $failed = 0
  foreach ($check in $checks) {
    $checkName = [string]$check[0]
    $checkGuid = [Guid]$check[1]
    $probeValue = [int]$check[2]
    $restValue = [int]$check[3]
    try {
      Set-CcValue $checkGuid $probeValue $false
      $during = [string](powercfg /qh SCHEME_CURRENT SUB_PROCESSOR $checkName | Select-String 'Current AC Power Setting Index' | Select-Object -First 1).Line
      Set-CcValue $checkGuid $restValue $false
      $after = [string](powercfg /qh SCHEME_CURRENT SUB_PROCESSOR $checkName | Select-String 'Current AC Power Setting Index' | Select-Object -First 1).Line
      $wantDuring = '0x{0:x8}' -f $probeValue
      $wantAfter = '0x{0:x8}' -f $restValue
      if (($during -like "*$wantDuring*") -and ($after -like "*$wantAfter*")) { "[PASS] $checkName write and read-back" } else { $failed++; "[FAIL] $checkName read-back: '$during' then '$after'" }
    } catch { $failed++; "[FAIL] ${checkName}: $_" }
  }
  foreach ($eppCheck in @(@('PERFEPP1', $GuidEppP), @('PERFEPP', $GuidEppE))) {
    $eppName = [string]$eppCheck[0]
    $eppGuid = [Guid]$eppCheck[1]
    try {
      $original = Get-CcDcValue $eppGuid
      $probe = 37
      if ($original -eq 37) { $probe = 38 }
      Set-CcDcValue $eppGuid $probe
      $during = [string](powercfg /qh SCHEME_CURRENT SUB_PROCESSOR $eppName | Select-String 'Current DC Power Setting Index' | Select-Object -First 1).Line
      Set-CcDcValue $eppGuid $original
      $after = Get-CcDcValue $eppGuid
      if (($during -like ('*0x{0:x8}*' -f $probe)) -and ($after -eq $original)) { "[PASS] $eppName (battery) write and read-back" } else { $failed++; "[FAIL] $eppName read-back: '$during', then $after (wanted $original)" }
    } catch { $failed++; "[FAIL] ${eppName}: $_" }
  }
  if ($failed) { exit 1 }
  exit 0
}

$mutex = New-Object Threading.Mutex($false, 'Global\chassiscap')
try { $gotMutex = $mutex.WaitOne(0) } catch { $gotMutex = $true }
if (-not $gotMutex) { exit 0 }
$script:boosting = $false; $script:boostSaved = @(); $script:boostP = 0; $script:boostE = 0; $script:coreBusy = @()
$hotPolls = 0; $calmPolls = 0; $boostSince = Get-Date; $lastSleepMs = 15000
try { Restore-CcBoostFile } catch { Write-CcLog "boost.txt restore failed: $_" }

# Controller state lives outside the retry loop so a recovered error resumes where it was.
$throttling = $false; $lever = 'freq'; $capMhz = 0; $stateLevel = 0; $overCount = 0
$targetWatts = 0.0; $learnedWatts = $StartWatts; $fastWatts = 0.0; $slowWatts = 0.0
$temp = $null; $watts = 0.0; $lastTemp = $null; $lastTempTime = Get-Date; $slope = 0.0; $gapSec = 0.0; $source = ''
$lastMove = [datetime]::MinValue; $lastLogTime = [datetime]::MinValue; $lastRelease = [datetime]::MinValue
$lastClampLog = [datetime]::MinValue; $floorSince = $null
$failCount = 0; $firstStart = $true; $meterWarned = $false

try {
  while ($true) {
    try {
      if (-not (Initialize-CcSensors)) { throw 'tz04 or package power sensor not found' }
      if (-not $throttling) { Reset-CcLevers }
      if ($firstStart) { Write-CcLog "start v3.6 ($zoneInstance)"; $firstStart = $false }
      else { Write-CcLog ('resumed after error: throttling {0}, cap {1}, level {2}' -f $throttling, $capMhz, $stateLevel) }
      $lastTick = Get-Date; $lastTempOk = Get-Date; $lastWattsOk = Get-Date
      while ($true) {
        $now = Get-Date
        $deltaSec = [math]::Max(0.2, ($now - $lastTick).TotalSeconds)
        $lastTick = $now
        if ($deltaSec -gt ($lastSleepMs / 1000 + $SleepGapSec)) {
          Write-CcLog ('loop woke after {0:N0} s instead of {1:N0} s: the system was asleep or this task was paused' -f $deltaSec, ($lastSleepMs / 1000))
          $hotPolls = 0; $calmPolls = 0
          if ($script:boosting) { Stop-CcBoost; Write-CcLog 'boost off: the system slept during a boost' }
        }
        $script:sensorsReopened = $false
        $tempRead = Get-CcReading 'temp'
        $wattsRead = Get-CcReading 'watts'
        $cpuRead = Get-CcReading 'cpu'
        $busyRead = Get-CcBusy
        $loadRead = Get-CcLoad
        # A counter that was just reopened gives a meaningless first value: skip power and speed this round.
        if ($script:sensorsReopened) { $wattsRead = $null; $cpuRead = $null; $busyRead = $null; $loadRead = $null }
        if (($null -ne $tempRead) -and ($tempRead -ge 5) -and ($tempRead -le 110)) { $temp = [double]$tempRead; $lastTempOk = $now }
        if ($null -eq $temp) { throw 'no tz04 reading' }
        if (($now - $lastTempOk).TotalSeconds -gt 20) { throw 'tz04 could not be read for 20 s' }
        $wattsFresh = ($null -ne $wattsRead) -and ($wattsRead -ge 0) -and ($wattsRead -lt 200)
        if ($wattsFresh) { $watts = [double]$wattsRead; $lastWattsOk = $now }
        $wattsStale = (($now - $lastWattsOk).TotalSeconds -gt 5)
        if ($wattsStale -and (-not $meterWarned)) { Write-CcLog 'power meter cannot be read: steering on temperature alone until it returns'; $meterWarned = $true }
        if ((-not $wattsStale) -and $meterWarned) { Write-CcLog 'power meter is back'; $meterWarned = $false }
        $cpu0Mhz = 0
        if ($null -ne $cpuRead) { $cpu0Mhz = [int]$cpuRead }
        if ($wattsFresh) {
          $fastWatts += (1 - [math]::Exp(-$deltaSec / 1.5)) * ($watts - $fastWatts)
          $slowWatts += (1 - [math]::Exp(-$deltaSec / 10)) * ($watts - $slowWatts)
        }

        # tz04 refreshes about every 6 s. "fresh" = a new reading, or 7 s with the same reading.
        $fresh = $false
        if ($null -eq $lastTemp) { $lastTemp = $temp; $lastTempTime = $now }
        elseif ($temp -ne $lastTemp) {
          $gapSec = [math]::Max(1.0, ($now - $lastTempTime).TotalSeconds)
          $slope = 0.6 * $slope + 0.4 * ($temp - $lastTemp) / $gapSec
          $lastTemp = $temp; $lastTempTime = $now; $fresh = $true
        }
        elseif (($now - $lastTempTime).TotalSeconds -ge 7) {
          $gapSec = ($now - $lastTempTime).TotalSeconds
          $slope = 0.6 * $slope
          $lastTempTime = $now; $fresh = $true
        }
        $predicted = $temp + $LookaheadSec * $slope

        $power = Get-CcPower
        $sourceNow = 'DC'
        if ($power.AC -eq 1) { $sourceNow = 'AC' }
        if ($throttling -and $sourceNow -ne $source) {
          Reset-CcLevers; $throttling = $false; $capMhz = 0; $stateLevel = 0; $lastRelease = $now
          Write-CcLog "power source changed to $sourceNow, levers released"
        }
        $source = $sourceNow
        $lowBattery = ($power.AC -eq 1) -and (-not ($power.Flag -band 8)) -and ($power.Pct -le $LowBatteryPct)
        $busyHigh = ($null -ne $busyRead) -and ($busyRead -ge 50)
        if ($cpu0Mhz -gt 0 -and $cpu0Mhz -lt 700 -and ($temp -ge 49 -or $busyHigh) -and ($now - $lastClampLog).TotalSeconds -ge 30) {
          $busyText = 'n/a'; if ($null -ne $busyRead) { $busyText = '{0:N0}%' -f $busyRead }
          Write-CcLog ('possible clamp: CPU 0 at {0} MHz, busy {1}, tz04 {2:N1}, pkg {3:N1}W, target {4:N1}W, on {5}' -f $cpu0Mhz, $busyText, $temp, $fastWatts, $targetWatts, $source)
          $lastClampLog = $now
        }

        # v3.3 battery boost (see header). Independent of the thermal levers, which keep working during a boost.
        if (($source -eq 'DC') -and ($power.Saver -ne 1)) {
          if ($null -ne $loadRead) {
            $topShare = 0.0; $topName = 'not read'
            $topRead = Get-CcTopProcess
            if ($null -ne $topRead) { $topShare = [double]$topRead[0]; $topName = [string]$topRead[1] }
            $hotNow = ($loadRead[0] -ge $BoostOnPct) -or ($loadRead[1] -ge $BoostOnThreads) -or ($loadRead[2] -ge $BoostOnPcore) -or ($topShare -ge $BoostOnProc)
            $calmNow = ($loadRead[0] -lt $BoostOffPct) -and ($loadRead[1] -lt $BoostOffThreads) -and ($loadRead[2] -lt $BoostOffPcore) -and ($topShare -lt $BoostOffProc)
            if ($script:boosting) {
              if ($calmNow) { $calmPolls++ } else { $calmPolls = 0 }
              if ($calmPolls -ge $BoostOffPolls) {
                Stop-CcBoost; $calmPolls = 0
                Write-CcLog ('boost off after {0:N0} s' -f ($now - $boostSince).TotalSeconds)
              }
            }
            else {
              if ($hotNow) { $hotPolls++ } else { $hotPolls = 0 }
              if (($hotPolls -ge $BoostOnPolls) -or ($hotNow -and $deltaSec -ge 4 -and $deltaSec -le 20)) {
                Start-CcBoost; $hotPolls = 0; $calmPolls = 0; $boostSince = $now
                Write-CcLog ('boost on: busiest CPU {0:N0}%, {1:N1} threads of work ({6:N1} on P-cores), busiest process {7} {8:N2}; battery EPP P {2}->{3}, E {4}->{5}' -f $loadRead[0], $loadRead[1], $script:boostSaved[0], $script:boostP, $script:boostSaved[1], $script:boostE, $loadRead[2], $topName, $topShare)
              }
            }
          }
        }
        elseif ($script:boosting) { Stop-CcBoost; $hotPolls = 0; $calmPolls = 0; Write-CcLog "boost off: now on $source or Energy saver" }
        else { $hotPolls = 0; $script:procAt = $null }

        if ((-not $throttling) -and (Test-Path $TestFlag)) {
          # Lever test asked for by the verify command: prove both levers change clock speed, then release.
          Remove-Item $TestFlag -Force -ErrorAction SilentlyContinue
          if (-not (Test-Path $TestFlag)) {
            Write-CcLog 'lever test requested: 3000 MHz cap for 6 s, then max state 80% for 6 s, then release'
            Set-CcFreqCap 3000
            Start-Sleep -Seconds 6
            Set-CcStateLevel 2
            Set-CcFreqCap 0
            Start-Sleep -Seconds 6
            Reset-CcLevers
            Write-CcLog 'lever test finished, levers released'
            $lastTick = Get-Date; $lastTempOk = Get-Date; $lastWattsOk = Get-Date
          }
        }
        elseif (-not $throttling) {
          # The first four tests are those of v3.5, in the same order; the fifth is new in v3.6.
          $engageWhy = ''
          if ($temp -ge $BandHigh) { $engageWhy = 'at the band' }
          elseif (($temp -ge 47.5) -and ($predicted -ge $BandHigh)) { $engageWhy = '20 s ahead' }
          elseif (($temp -ge 46.5) -and ($slowWatts -gt 1.3 * $learnedWatts)) { $engageWhy = 'power' }
          elseif (($temp -ge 44) -and ($slope -gt 0) -and (($temp + 45 * $slope) -ge 50)) { $engageWhy = '45 s ahead' }
          elseif (($temp -ge $SlowFrom) -and ($slope -ge $SlowSlope) -and (($temp + $SlowAheadSec * $slope) -ge $SlowMark)) { $engageWhy = 'slow climb' }
          $thermalEngage = ($engageWhy -ne '')
          if ((-not $thermalEngage) -and $lowBattery) { $engageWhy = 'low battery' }
          if ($thermalEngage -or $lowBattery) {
            $throttling = $true; $lastMove = $now; $lastLogTime = $now; $floorSince = $null; $overCount = 0
            # A learned value older than 10 minutes may be from different cooling (fan on the back): do not trust it above the default.
            if (($now - $lastRelease).TotalMinutes -gt 10) { $learnedWatts = [math]::Min($learnedWatts, $StartWatts) }
            $learnedWatts = [math]::Min($learnedWatts, [math]::Max($StartWatts, 0.85 * $slowWatts))
            $targetWatts = [math]::Max(6.0, [math]::Min(60.0, $learnedWatts + $Gain * ($Setpoint - $predicted)))
            if ($lowBattery) { $targetWatts = [math]::Min($targetWatts, $LowBatteryWatts) }
            $lever = 'freq'
            if ((Get-CcActiveMode $source) -eq $BestModeText) { $lever = 'state' }
            if ($lever -eq 'state') { $capMhz = 0; $stateLevel = 1; Set-CcStateLevel $stateLevel }
            else { $stateLevel = 0; $capMhz = $EngageMhz; Set-CcFreqCap $capMhz }
            Write-CcLog ('engage on {0} tz04 {1:N1} slope {2:N3}/s pkg {3:N1}W target {4:N1}W lever {5}, test: {6}' -f $source, $temp, $slope, $slowWatts, $targetWatts, $lever, $engageWhy)
          }
        }
        else {
          # Outer loop, once per fresh tz04 reading: set the power target.
          if ($fresh) {
            $tempError = $Setpoint - $temp
            $binding = ($fastWatts -ge 0.85 * $targetWatts)
            if ((-not $lowBattery) -and (-not $wattsStale) -and (($tempError -lt 0) -or $binding)) {
              $integralStep = $Gain / $IntegralSec * $tempError * [math]::Min($gapSec, 15.0)
              if ($temp -gt $BandHigh) { $integralStep *= $HotGain }
              $learnedWatts += $integralStep
            }
            if (($temp -ge $Emergency) -and ($slope -ge 0)) { $learnedWatts -= 1 }
            $learnedWatts = [math]::Min(55.0, [math]::Max(8.0, $learnedWatts))
            $targetWatts = [math]::Max(6.0, [math]::Min(60.0, $learnedWatts + $Gain * ($Setpoint - $predicted)))
            if ($lowBattery) { $targetWatts = [math]::Min($targetWatts, $LowBatteryWatts) }
          }
          $sinceMove = ($now - $lastMove).TotalSeconds
          if ($wattsStale) {
            # No power reading: move the lever on temperature alone, one small step per fresh tz04 reading.
            if ($fresh) {
              $tighten = ($temp -ge $BandHigh)
              $loosen = ($temp -lt 48.0) -and ($slope -le 0)
              if ($lever -eq 'freq') {
                $newCap = $capMhz
                if ($temp -ge $Emergency) { $newCap = $FloorMhz } elseif ($tighten) { $newCap = [math]::Max($FloorMhz, $capMhz - 200) } elseif ($loosen) { $newCap = [math]::Min($MaxMhz, $capMhz + 100) }
                if ($newCap -ne $capMhz) { $capMhz = $newCap; Set-CcFreqCap $capMhz; $lastMove = $now }
              }
              else {
                $newLevel = $stateLevel
                if ($tighten) { $newLevel = [math]::Min($StateLevels.Count - 1, $stateLevel + 1) } elseif ($loosen) { $newLevel = [math]::Max(0, $stateLevel - 1) }
                if ($newLevel -ne $stateLevel) { $stateLevel = $newLevel; Set-CcStateLevel $stateLevel; $lastMove = $now }
              }
            }
          }
          elseif ($lever -eq 'freq') {
            # Inner loop, every second: move the cap so package power follows the target.
            $excess = $fastWatts - $targetWatts
            $newCap = $capMhz
            if (($temp -ge $Emergency) -and ($slope -ge 0) -and ($excess -gt 0) -and ($capMhz -gt $FloorMhz)) {
              $newCap = $FloorMhz
              Write-CcLog ('emergency brake at tz04 {0:N1}: cap {1} -> {2} MHz' -f $temp, $capMhz, $FloorMhz)
            }
            elseif (($excess -gt 0.05 * $targetWatts) -and ($sinceMove -ge 2)) {
              $newCap = $capMhz - 100
              if ($excess -gt 0.3 * $targetWatts) {
                # Far over target: jump straight to the estimated cap (power falls roughly with speed cubed).
                $jumpCap = [int]([math]::Floor([math]::Min($capMhz, $AllCoreMhz) * [math]::Pow($targetWatts / $fastWatts, 0.35) / 100) * 100)
                $newCap = [math]::Min($capMhz - 300, $jumpCap)
              }
              $newCap = [math]::Max($FloorMhz, $newCap)
            }
            elseif (($excess -lt -0.4 * $targetWatts) -and ($sinceMove -ge 2)) { $newCap = [math]::Min($MaxMhz, $capMhz + 300) }
            elseif (($excess -lt -0.1 * $targetWatts) -and ($sinceMove -ge 4)) { $newCap = [math]::Min($MaxMhz, $capMhz + 100) }
            if ($newCap -ne $capMhz) { $capMhz = $newCap; Set-CcFreqCap $capMhz; $lastMove = $now }
            # Two signs that the cap is not being obeyed: CPU 0 runs well above it, or power stays high at the floor.
            if (($capMhz -le 3100) -and ($cpu0Mhz -gt ($capMhz + 350)) -and ($excess -gt 0)) { $overCount++ } else { $overCount = 0 }
            $stuckHigh = ($fastWatts -gt 1.15 * $targetWatts)
            if (($capMhz -le $FloorMhz) -and $stuckHigh) { if ($null -eq $floorSince) { $floorSince = $now } } else { $floorSince = $null }
            $floorPatience = 8
            if ($temp -ge $Emergency) { $floorPatience = 4 }
            $floorTooLong = ($null -ne $floorSince) -and (($now - $floorSince).TotalSeconds -ge $floorPatience)
            if ($floorTooLong -or ($overCount -ge 3)) {
              Write-CcLog ('frequency cap is not holding (cap {0}, CPU 0 at {1} MHz, pkg {2:N1}W, target {3:N1}W, tz04 {4:N1}): switching to max-state lever' -f $capMhz, $cpu0Mhz, $fastWatts, $targetWatts, $temp)
              $lever = 'state'; $capMhz = 0; $stateLevel = $StateLevels.Count - 1; $floorSince = $null; $overCount = 0
              Set-CcStateLevel $stateLevel
              Set-CcFreqCap 0
              $lastMove = $now
            }
          }
          else {
            # Max state is coarse (E-cores are either full speed or 900 MHz), so steer on the 10 s average.
            $excess = $slowWatts - $targetWatts
            $newLevel = $stateLevel
            if (($excess -gt 0.05 * $targetWatts) -and ($sinceMove -ge 2)) {
              $newLevel = $stateLevel + 1
              if ($fastWatts -gt 1.3 * $targetWatts) { $newLevel = $stateLevel + 2 }
              $newLevel = [math]::Min($StateLevels.Count - 1, $newLevel)
            }
            elseif (($excess -lt -0.05 * $targetWatts) -and ($sinceMove -ge 2)) { $newLevel = [math]::Max(0, $stateLevel - 1) }
            if ($newLevel -ne $stateLevel) { $stateLevel = $newLevel; Set-CcStateLevel $stateLevel; $lastMove = $now }
          }
          $logGapSec = 30
          if (($lever -eq 'freq') -and ($capMhz -ge $MaxMhz)) { $logGapSec = 300 }
          if (($temp -lt $ReleaseBelow) -and (-not $lowBattery)) {
            Reset-CcLevers; $throttling = $false; $capMhz = 0; $stateLevel = 0; $lastRelease = $now
            Write-CcLog ('release at tz04 {0:N1}, learned hold {1:N1}W' -f $temp, $learnedWatts)
          }
          elseif (($now - $lastLogTime).TotalSeconds -ge $logGapSec) {
            Write-CcLog ('tz04 {0:N1} slope {1:N3}/s pkg {2:N1}W target {3:N1}W learned {4:N1}W lever {5} cap {6} level {7}' -f $temp, $slope, $fastWatts, $targetWatts, $learnedWatts, $lever, $capMhz, $stateLevel)
            $lastLogTime = $now
          }
        }
        $failCount = 0
        $sleepMs = 15000
        if ($throttling) { $sleepMs = 1000 } elseif ($temp -ge 46) { $sleepMs = 2000 } elseif ($temp -ge 44) { $sleepMs = 5000 }
        if (($source -eq 'DC') -and (@($script:coreBusy).Count -gt 0) -and ($sleepMs -gt $DcPollMs)) {
          # Quiet machine: keep the v3.2 pace (15 s when cool). Anything running: check every 2 s so a sustained load is caught.
          $quiet = ($null -ne $loadRead) -and ($loadRead[0] -lt $IdleMaxPct) -and ($loadRead[1] -lt $IdleThreads) -and (-not $script:boosting) -and ($hotPolls -eq 0)
          if (-not $quiet) { $sleepMs = $DcPollMs }
        }
        $lastSleepMs = $sleepMs
        Start-Sleep -Milliseconds $sleepMs
      }
    } catch {
      $failCount++
      Write-CcLog "error ${failCount}: $_"
      if ($throttling -and ($failCount -lt 5)) {
        # Keep the current limit in place and try again shortly; dropping it here is what let tz04 run up in v3.
        Start-Sleep -Seconds 3
      }
      else {
        try { Reset-CcLevers } catch { }
        try { if ($script:boosting) { Stop-CcBoost; Write-CcLog 'boost off after errors' } } catch { }
        if ($throttling) { Write-CcLog 'five errors in a row: levers released' }
        $throttling = $false; $capMhz = 0; $stateLevel = 0; $overCount = 0; $floorSince = $null
        $temp = $null; $lastTemp = $null; $slope = 0.0; $failCount = 0
        Start-Sleep -Seconds 30
      }
    }
  }
} finally { try { Reset-CcLevers } catch { }; try { if ($script:boosting) { Stop-CcBoost } } catch { } }
'@
$governorHash = '8386c7dab719866088035818c75b0800e16b36b0efe2c325a1359b17c5986d69'
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$bakDir = 'C:\SP9-backup'
$ccFolder = 'C:\ProgramData\chassiscap'
$ccFile = Join-Path $ccFolder 'chassiscap.ps1'
$ccLog = Join-Path $ccFolder 'log.txt'
# Refresh rate by power source: the script below is what the task "sp9-refresh" runs (exact source, SHA-256 checked).
$refreshText = @'
# sp9-refresh v1 (3 Dec 2026). Sets the refresh rate of the Surface Pro 9's built-in screen by power source.
# The scheduled task "sp9-refresh" starts it at sign-in, at unlock, on every power source change and after every wake.
# It runs as the signed-in user without admin rights and changes nothing except the refresh rate.
#   -Battery / -Plugged : the two rates in Hz
#   -Report             : prints one line with the current state and changes nothing
# Flags used with ChangeDisplaySettings: 2 = test only, 1 = apply and save for this user, 0 = apply without saving.
param([int]$Battery = 75, [int]$Plugged = 120, [switch]$Report)
$ErrorActionPreference = 'Stop'
$dir = 'C:\SP9-backup\refresh-rate'
$logFile = Join-Path $dir 'log.txt'
$lastFile = Join-Path $dir 'last-run.txt'
$flagFile = Join-Path $dir 'test.flag'
$helper = @(
  'using System;',
  'using System.Runtime.InteropServices;',
  'public static class Sp9Refresh {',
  '  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]',
  '  struct DEVMODE {',
  '    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;',
  '    public short dmSpecVersion; public short dmDriverVersion; public short dmSize; public short dmDriverExtra; public int dmFields;',
  '    public int dmPositionX; public int dmPositionY; public int dmDisplayOrientation; public int dmDisplayFixedOutput;',
  '    public short dmColor; public short dmDuplex; public short dmYResolution; public short dmTTOption; public short dmCollate;',
  '    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;',
  '    public short dmLogPixels; public int dmBitsPerPel; public int dmPelsWidth; public int dmPelsHeight; public int dmDisplayFlags; public int dmDisplayFrequency;',
  '    public int dmICMMethod; public int dmICMIntent; public int dmMediaType; public int dmDitherType; public int dmReserved1; public int dmReserved2; public int dmPanningWidth; public int dmPanningHeight;',
  '  }',
  '  [StructLayout(LayoutKind.Sequential)]',
  '  struct SPS { public byte AC; public byte Flag; public byte Pct; public byte Saver; public int Life; public int Full; }',
  '  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettings(string dev, int mode, ref DEVMODE dm);',
  '  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettings(ref DEVMODE dm, int flags);',
  '  [DllImport("kernel32.dll")] static extern bool GetSystemPowerStatus(out SPS s);',
  '  static bool Current(out DEVMODE dm) { dm = new DEVMODE(); dm.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE)); return EnumDisplaySettings(null, -1, ref dm); }',
  '  public static int StructSize() { return Marshal.SizeOf(typeof(DEVMODE)); }',
  '  public static int Width() { DEVMODE dm; if (!Current(out dm)) return -1; return dm.dmPelsWidth; }',
  '  public static int Height() { DEVMODE dm; if (!Current(out dm)) return -1; return dm.dmPelsHeight; }',
  '  public static int Hz() { DEVMODE dm; if (!Current(out dm)) return -1; return dm.dmDisplayFrequency; }',
  '  public static int Source() { SPS s; if (!GetSystemPowerStatus(out s)) return -1; return s.AC; }',
  '  public static int SetHz(int hz, int flags) { DEVMODE dm; if (!Current(out dm)) return -99; dm.dmDriverExtra = 0; dm.dmDisplayFrequency = hz; dm.dmFields = 0x400000; return ChangeDisplaySettings(ref dm, flags); }',
  '}'
) -join "`n"
$helpError = ''
try { if (-not ('Sp9Refresh' -as [type])) { Add-Type -TypeDefinition $helper } } catch { $helpError = [string]$_.Exception.Message }
function Get-RrSource {
  $ac = [Sp9Refresh]::Source()
  if ($ac -eq 0) { return 'battery' }
  if ($ac -eq 1) { return 'plugged in' }
  return 'unknown'
}
function Get-RrWant([string]$name) {
  if ($name -eq 'battery') { return $Battery }
  if ($name -eq 'plugged in') { return $Plugged }
  return 0
}
function Test-RrPanel {
  $wide = [Sp9Refresh]::Width()
  $high = [Sp9Refresh]::Height()
  return (($wide -eq 2880 -and $high -eq 1920) -or ($wide -eq 1920 -and $high -eq 2880))
}
if ($Report) {
  if ($helpError) { Write-Output ('REPORT-ERROR|' + $helpError); exit 1 }
  $nowFrom = Get-RrSource
  $nowWant = Get-RrWant $nowFrom
  $nowWide = [Sp9Refresh]::Width()
  $nowHigh = [Sp9Refresh]::Height()
  $nowRate = [Sp9Refresh]::Hz()
  $nowSize = [Sp9Refresh]::StructSize()
  $probeBattery = [Sp9Refresh]::SetHz($Battery, 2)
  $probePlugged = [Sp9Refresh]::SetHz($Plugged, 2)
  Write-Output ('REPORT|{0}|{1}|{2}|{3}|{4}|{5}|{6}|{7}' -f $nowFrom, $nowWide, $nowHigh, $nowRate, $nowWant, $nowSize, $probeBattery, $probePlugged)
  exit 0
}
$token = ''
$applied = 0
$state = 'failed: the power source kept changing'
$detail = ''
$src = 'unknown'
$want = 0
# The log folder and the test flag must never stand in the way of the refresh rate itself: a problem with either is ignored,
# and a flag that cannot be removed does not count as a test (otherwise every run would repeat the test).
try { if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null } } catch { }
try {
  if (Test-Path -LiteralPath $flagFile) {
    $token = ([string](Get-Content -LiteralPath $flagFile -TotalCount 1)) -replace '[^A-Za-z0-9]', ''
    Remove-Item -LiteralPath $flagFile -Force
    if (-not $token) { $token = 'test' }
  }
} catch { $token = '' }
try {
  if ($helpError) { throw ('the display helper did not compile: ' + $helpError) }
  if ([Sp9Refresh]::StructSize() -ne 220) { throw 'the display mode structure is not 220 bytes' }
  if (-not $token) { Start-Sleep -Seconds 2 }
  # Install test only (the full rebuild leaves test.flag): if the rate is already right, move to the other rate first,
  # without saving it, so that the loop below has a real change to make.
  if ($token -and (Test-RrPanel)) {
    $src = Get-RrSource
    $want = Get-RrWant $src
    $other = $Battery
    if ($want -eq $Battery) { $other = $Plugged }
    if ($src -ne 'unknown' -and $other -ne $want -and ([Sp9Refresh]::Hz() -eq $want)) {
      $probe = [Sp9Refresh]::SetHz($other, 2)
      if ($probe -ne 0) { $detail += "test: $other Hz is not offered (test code $probe); " }
      else {
        $code = [Sp9Refresh]::SetHz($other, 0)
        $detail += "test: moved to $other Hz first (code $code); "
        Start-Sleep -Seconds 2
      }
    }
  }
  for ($round = 1; $round -le 6; $round++) {
    $src = Get-RrSource
    if ($src -eq 'unknown') { $state = 'skipped: the power source could not be read'; break }
    if (-not (Test-RrPanel)) { $state = 'skipped: the main screen is not the built-in 2880 x 1920 panel'; break }
    $want = Get-RrWant $src
    $rate = [Sp9Refresh]::Hz()
    if ($rate -eq $want) { $state = 'ok'; break }
    if ($applied -ge 2) { $state = "failed: still $rate Hz after two attempts"; break }
    # A charger that is being plugged in can drop out for a moment: wait, and start over if the source changed.
    if (-not $token) {
      Start-Sleep -Seconds 3
      if ((Get-RrSource) -ne $src) { continue }
    }
    $probe = [Sp9Refresh]::SetHz($want, 2)
    if ($probe -ne 0) { $state = "refused: this screen mode does not offer $want Hz (test code $probe)"; break }
    $code = [Sp9Refresh]::SetHz($want, 1)
    $codes = [string]$code
    if ($code -ne 0) {
      $code = [Sp9Refresh]::SetHz($want, 0)
      $codes += ", then $code without saving"
    }
    $applied++
    $detail += "$rate -> $want Hz on $src (code $codes); "
    Start-Sleep -Seconds 2
  }
  # If the last round still made a change, read the result once more before reporting.
  if ($state -like 'failed: the power source*' -and $want -gt 0 -and ([Sp9Refresh]::Hz() -eq $want)) { $state = 'ok' }
} catch { $state = 'error: ' + [string]$_.Exception.Message }
$screen = 'unreadable'
try {
  if (-not $helpError) {
    $endWide = [Sp9Refresh]::Width()
    $endHigh = [Sp9Refresh]::Height()
    $endRate = [Sp9Refresh]::Hz()
    $screen = '{0} x {1} at {2} Hz' -f $endWide, $endHigh, $endRate
  }
} catch { $screen = 'unreadable' }
$state = $state.Replace('|', '/')
$detail = $detail.Trim().Replace('|', '/')
$line = '{0:yyyy-MM-dd HH:mm:ss}|{1}|{2}|want {3} Hz|changes {4}|{5}|{6}|token={7}' -f (Get-Date), $src, $screen, $want, $applied, $state, $detail, $token
try {
  Set-Content -LiteralPath $lastFile -Value $line -Encoding ASCII
  if ($applied -gt 0 -or $state -ne 'ok' -or $token) {
    Add-Content -LiteralPath $logFile -Value $line -Encoding ASCII
    $all = @(Get-Content -LiteralPath $logFile)
    if ($all.Count -gt 300) { Set-Content -LiteralPath $logFile -Value ($all | Select-Object -Last 200) -Encoding ASCII }
  }
} catch { }
exit 0
'@
$refreshHash = '4ea0fe21fe10c8221d71f02ed465e996b3d890ccc5421084cb670b10e3280e5a'
$refreshTask = 'sp9-refresh'
$refreshFile = Join-Path $ccFolder 'sp9-refresh.ps1'
$refreshDir = Join-Path $bakDir 'refresh-rate'
$refreshXml = @'
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.2" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo>
    <Description>__MARK__</Description>
  </RegistrationInfo>
  <Triggers>
    <LogonTrigger>
      <Enabled>true</Enabled>
      <UserId>__USER__</UserId>
      <Delay>PT15S</Delay>
    </LogonTrigger>
    <SessionStateChangeTrigger>
      <Enabled>true</Enabled>
      <StateChange>SessionUnlock</StateChange>
    </SessionStateChangeTrigger>
    <EventTrigger>
      <Enabled>true</Enabled>
      <Subscription>__QUERY1__</Subscription>
    </EventTrigger>
    <EventTrigger>
      <Enabled>true</Enabled>
      <Subscription>__QUERY2__</Subscription>
      <Delay>PT5S</Delay>
    </EventTrigger>
    <EventTrigger>
      <Enabled>true</Enabled>
      <Subscription>__QUERY3__</Subscription>
      <Delay>PT5S</Delay>
    </EventTrigger>
  </Triggers>
  <Principals>
    <Principal id="Author">
      <UserId>__USER__</UserId>
      <LogonType>InteractiveToken</LogonType>
      <RunLevel>LeastPrivilege</RunLevel>
    </Principal>
  </Principals>
  <Settings>
    <MultipleInstancesPolicy>Queue</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <AllowHardTerminate>true</AllowHardTerminate>
    <StartWhenAvailable>false</StartWhenAvailable>
    <RunOnlyIfNetworkAvailable>false</RunOnlyIfNetworkAvailable>
    <IdleSettings>
      <StopOnIdleEnd>false</StopOnIdleEnd>
      <RestartOnIdle>false</RestartOnIdle>
    </IdleSettings>
    <AllowStartOnDemand>true</AllowStartOnDemand>
    <Enabled>true</Enabled>
    <Hidden>false</Hidden>
    <RunOnlyIfIdle>false</RunOnlyIfIdle>
    <WakeToRun>false</WakeToRun>
    <ExecutionTimeLimit>PT2M</ExecutionTimeLimit>
    <Priority>4</Priority>
  </Settings>
  <Actions Context="Author">
    <Exec>
      <Command>__COMMAND__</Command>
      <Arguments>__ARGUMENTS__</Arguments>
    </Exec>
  </Actions>
</Task>
'@
# Asleep means asleep: bt-standby v8. The script below is what its two tasks run (exact source, SHA-256 checked).
$btMainText = @'
# bt-standby v8 (9 Dec 2026) = v5 of 6 Dec with its Bluetooth and sleep code kept, plus two things:
#   (1) "Off" is also sent from inside Windows' screen-off signal itself, by the small compiled helper, in the same
#       millisecond the signal arrives. Why: the PowerShell part below needs 1.3 s or more to switch the radio, and the
#       log of 6 to 9 Dec shows cases where it never got that far before the screen was on again (7 Dec 18:15, 8 Dec
#       18:18 and 18:46, each followed by a wake that was not the power button and that then counted as "unlocked").
#       The helper uses the radio object kept from the last "on". If that send fails or nothing is kept, nothing is
#       lost: the PowerShell part still runs exactly as in v5. Each screen-off line says what the helper did and when.
#   (2) The SearchHost restart after a wake (see "screen on" below).
# v6 (8 Dec) is withdrawn: its off command did not go out at screen-off. It asked Windows for a keep-running request
# inside the signal; v8 does not use that.
# Asleep means asleep: only the power button or plugging in the charger wakes the Surface Pro 9.
# One resident watcher does everything, as the signed-in user without admin rights. It waits on Windows' own screen on/off
# signal and uses no CPU in between:
#   screen off -> Bluetooth radio off, so no Bluetooth key, mouse or pen can wake it in the bag
#   screen on  -> reads why Windows woke (Kernel-Power 507 in the System log):
#                   power button, or charger while on power -> Bluetooth on (a charger wake also holds the screen on 60 s)
#                   battery-drain safety (55), or no reason logged -> left alone; Bluetooth comes on when you unlock
#                   anything else -> screen off again after 6 s, unless you unlock in that time
#                 only while the file user\end-searchhost exists (the full rebuild's $SearchHostFix switch): 3 s after
#                 you unlock (or 20 s after the screen came on when no unlock is seen) it restarts SearchHost.exe,
#                 Windows' own search panel. After a sleep SearchHost can hold an animation that never ends, which
#                 keeps dwm at 6 to 9% of one thread (found 8 Dec; ending it gave 0.3%).
# Tasks: "bt-standby-watch" starts this script with -Mode watch at sign-in and at every unlock (ignored while it is already
# running, so a watcher that died comes back at the next unlock). "bt-standby-unlock" only stamps user\unlocked.txt at
# every unlock; the watcher reads that file's time.
#   -Mode test : checks the screen signal and the wake-reason reading, switches the radio off and on, sends "off" once
#                through the helper from another thread (as the signal does) and switches back on, restarts SearchHost
#                if that step is on, prints one line
#   -Mode on   : radio on (used when bt-standby is removed)
# Pause: create C:\ProgramData\bt-standby\user\pause (delete it to resume). Log: C:\ProgramData\bt-standby\user\log.txt
param([string]$Mode = '')
$dir = 'C:\ProgramData\bt-standby\user'
$log = Join-Path $dir 'log.txt'
$unlockFile = Join-Path $dir 'unlocked.txt'
$pauseFile = Join-Path $dir 'pause'
$tidyFile = Join-Path $dir 'end-searchhost'
function Write-Log([string]$text) {
  try {
    Add-Content -LiteralPath $log -Value ('{0:MM-dd HH:mm:ss.fff} {1}: {2}' -f (Get-Date), $Mode, $text) -Encoding ASCII
    if ((Get-Item -LiteralPath $log).Length -gt 200KB) { Set-Content -LiteralPath $log -Value (Get-Content -LiteralPath $log -Tail 400) -Encoding ASCII }
  } catch { }
}
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$asTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
function Wait-WinRt($op, [Type]$rt) { $t = $asTask.MakeGenericMethod($rt).Invoke($null, @($op)); if (-not $t.Wait(8000)) { throw 'WinRT call timed out' }; $t.Result }
[Windows.Devices.Radios.Radio,Windows.System.Devices,ContentType=WindowsRuntime] | Out-Null
[Windows.Devices.Radios.RadioAccessStatus,Windows.System.Devices,ContentType=WindowsRuntime] | Out-Null
[Windows.Devices.Radios.RadioState,Windows.System.Devices,ContentType=WindowsRuntime] | Out-Null
# For the helper: the method it calls on the kept radio object ($null if Windows does not hand it out; then v5 path only).
$setState = $null
try { $setState = [Windows.Devices.Radios.Radio].GetMethod('SetStateAsync') } catch { $setState = $null }
# Hands the helper the radio object of a successful "on", so that the next screen-off signal can send "off" through it.
function Set-NativeArm($radio) {
  try { [BtStandby]::Arm($radio.PSObject.BaseObject, $setState, [Windows.Devices.Radios.RadioState]::Off, $pauseFile) } catch { }
}
# What the helper did at the last screen-off signal, as the end of a log line.
function Get-NativeNote {
  try {
    $ms = [BtStandby]::NativeMs
    $text = "; helper: $([BtStandby]::NativeNote)"
    if ($ms -ge 0) { $text += " $ms ms after the signal" }
    $text + ", signal $([BtStandby]::OffTime().ToLocalTime().ToString('HH:mm:ss.fff', [Globalization.CultureInfo]::InvariantCulture))"
  } catch { '; helper: state not readable' }
}
function Get-BtRadio {
  [void](Wait-WinRt ([Windows.Devices.Radios.Radio]::RequestAccessAsync()) ([Windows.Devices.Radios.RadioAccessStatus]))
  $all = Wait-WinRt ([Windows.Devices.Radios.Radio]::GetRadiosAsync()) ([System.Collections.Generic.IReadOnlyList[Windows.Devices.Radios.Radio]])
  $b = @($all | Where-Object { $_.Kind -eq 'Bluetooth' })[0]
  if (-not $b) { throw 'no Bluetooth radio found' }
  $b
}
# Sets the radio and reads it back, up to 5 tries. With $whileScreenOff it gives up as soon as the screen is on again, so a
# retry that Windows froze in standby can never switch Bluetooth off after you have woken the Surface.
function Set-BtRadio([string]$state, [bool]$whileScreenOff = $false) {
  $res = ''; $now = '?'; $tries = 0; $b = $null
  for ($i = 1; $i -le 5; $i++) {
    if ($whileScreenOff -and [BtStandby]::Screen -ne 0) { return "stopped because the screen is on again, radio now $now (tries $tries)" }
    $tries = $i
    try {
      $b = Get-BtRadio
      $now = "$($b.State)"
      if ($now -eq $state) { if (-not $res) { $res = 'Already' }; break }
      $res = Wait-WinRt ($b.SetStateAsync([Windows.Devices.Radios.RadioState]::$state)) ([Windows.Devices.Radios.RadioAccessStatus])
      Start-Sleep -Milliseconds 800
      $now = "$((Get-BtRadio).State)"
      if ($now -eq $state) { break }
    } catch { $res = "try $i error: $($_.Exception.Message)" }
    Start-Sleep -Seconds 2
  }
  if ($state -eq 'On' -and $now -eq 'On' -and $b) { Set-NativeArm $b }
  "$res, radio now $now (tries $tries)"
}
# The Kernel-Power 507 events ("leaving standby") since the last 506 ("entering standby"): one wake can log several.
# Fresh = the newest of them is under 30 s old, so it belongs to the wake that is happening now.
function Get-LastWake {
  $out = [pscustomobject]@{ Reason = ''; Power = $false; Charger = $false; Drain = $false; Fresh = $false; Start = (Get-Date) }
  $query = "*[System[Provider[@Name='Microsoft-Windows-Kernel-Power'] and (EventID=506 or EventID=507)]]"
  $evs = @(Get-WinEvent -LogName System -FilterXPath $query -MaxEvents 20 -ErrorAction SilentlyContinue)
  if ($evs.Count -eq 0) { $evs = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-Kernel-Power'; Id = 506, 507 } -MaxEvents 20 -ErrorAction SilentlyContinue) }
  $sess = @(foreach ($e in $evs) { if ($e.Id -eq 506) { break }; $e })
  if ($sess.Count -eq 0) { return $out }
  $rs = @(foreach ($e in $sess) { [string](([xml]$e.ToXml()).Event.EventData.Data | Where-Object { $_.Name -eq 'Reason' }).'#text' })
  [array]::Reverse($rs)
  $out.Reason = $rs -join '+'
  $out.Power = $rs -contains '1'
  $out.Charger = [BtStandby]::OnAc() -and (($rs -contains '5') -or ($rs -contains '16'))
  $out.Drain = $rs -contains '55'
  $out.Fresh = ((Get-Date) - $sess[0].TimeCreated).TotalSeconds -lt 30
  $out.Start = $sess[-1].TimeCreated
  $out
}
function Test-Unlocked([datetime]$since) {
  $item = Get-Item -LiteralPath $unlockFile -ErrorAction SilentlyContinue
  return ($null -ne $item -and $item.LastWriteTime -gt $since)
}
# Compiles the small helper (screen on/off signal, power source, screen off/on message, hold-the-screen-on) and registers
# for the signal. Returns Windows' error code (0 = registered); by then the current screen state has arrived.
function Start-Signal {
  Add-Type -TypeDefinition @"
using System;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Threading;
public static class BtStandby {
  [UnmanagedFunctionPointer(CallingConvention.StdCall)]
  public delegate uint Cb(IntPtr ctx, uint type, IntPtr setting);
  [StructLayout(LayoutKind.Sequential)]
  public struct SubParams { public Cb Callback; public IntPtr Context; }
  [StructLayout(LayoutKind.Sequential)]
  public struct Pbs { public Guid PowerSetting; public uint DataLength; public uint Data; }
  [StructLayout(LayoutKind.Sequential)]
  public struct Sps { public byte Ac; public byte Flag; public byte Pct; public byte Saver; public int Life; public int Full; }
  [DllImport("powrprof.dll")]
  static extern uint PowerSettingRegisterNotification(ref Guid g, uint flags, ref SubParams p, out IntPtr h);
  [DllImport("kernel32.dll")]
  static extern bool GetSystemPowerStatus(out Sps s);
  [DllImport("kernel32.dll")]
  static extern uint SetThreadExecutionState(uint f);
  [DllImport("user32.dll")]
  static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  static Cb keep;
  static SubParams sp;
  static IntPtr handle;
  static readonly object gate = new object();
  public static int Screen = -1;
  public static int Offs = 0;
  public static int Wakes = 0;
  public static AutoResetEvent Ev = new AutoResetEvent(false);
  // The helper's own "off": the radio object, method and value handed over by Arm(), called by reflection.
  static object armRadio;
  static MethodInfo armMethod;
  static object armOff;
  public static object LastOp;
  static string pausePath = "";
  static DateTime offAt = DateTime.UtcNow;
  public static long NativeMs = -1;
  public static string NativeNote = "no screen-off yet";
  public static void Arm(object radio, MethodInfo method, object off, string pause) {
    lock (gate) { armRadio = radio; armMethod = method; armOff = off; pausePath = (pause == null ? "" : pause); }
  }
  public static DateTime OffTime() { lock (gate) { return offAt; } }
  static void NativeOff() {
    object r; MethodInfo m; object v; string pp; DateTime t0;
    lock (gate) { r = armRadio; m = armMethod; v = armOff; pp = pausePath; t0 = offAt; }
    long ms = -1;
    string note;
    try {
      if (r == null || m == null || v == null) { note = "nothing kept to send with"; }
      else if (pp.Length > 0 && File.Exists(pp)) { note = "paused, not sent"; }
      else {
        object op = m.Invoke(r, new object[] { v });
        ms = (long)(DateTime.UtcNow - t0).TotalMilliseconds;
        note = "off sent";
        lock (gate) { LastOp = op; }
      }
    } catch (Exception e) {
      Exception x = (e.InnerException != null ? e.InnerException : e);
      note = "send failed (" + x.Message + ")";
    }
    lock (gate) { NativeMs = ms; NativeNote = note; }
  }
  // Self-test: the same send from a thread-pool thread, as the signal does it. Waits up to 5 s for it.
  public static string TestNative() {
    ManualResetEvent done = new ManualResetEvent(false);
    lock (gate) { offAt = DateTime.UtcNow; NativeMs = -1; NativeNote = "pending"; }
    ThreadPool.QueueUserWorkItem(delegate(object o) { try { NativeOff(); } finally { done.Set(); } });
    if (!done.WaitOne(5000)) { return "no answer within 5 s"; }
    lock (gate) { return NativeNote + (NativeMs >= 0 ? " in " + NativeMs + " ms" : ""); }
  }
  static uint OnCb(IntPtr ctx, uint type, IntPtr setting) {
    if (type == 0x8013 && setting != IntPtr.Zero) {
      Pbs p = (Pbs)Marshal.PtrToStructure(setting, typeof(Pbs));
      int now = (int)p.Data;
      bool fire = false;
      lock (gate) {
        if (now == 0 && Screen != 0) { Offs++; offAt = DateTime.UtcNow; NativeMs = -1; NativeNote = "pending"; fire = true; }
        if (now != 0 && Screen == 0) { Wakes++; }
        Screen = now;
      }
      // The watcher loop is woken first, so the v5 path never waits for the helper's send.
      Ev.Set();
      if (fire) { NativeOff(); }
    }
    return 0;
  }
  public static uint Start() {
    Guid g = new Guid("6FE69556-704A-47A0-8F24-C28D936FDA47");
    keep = new Cb(OnCb);
    sp.Callback = keep;
    sp.Context = IntPtr.Zero;
    return PowerSettingRegisterNotification(ref g, 2, ref sp, out handle);
  }
  public static bool OnAc() { Sps s; return GetSystemPowerStatus(out s) && s.Ac == 1; }
  public static bool ScreenOff() { return PostMessage((IntPtr)0xffff, 0x0112, (IntPtr)0xF170, (IntPtr)2); }
  public static bool ScreenOn() { return PostMessage((IntPtr)0xffff, 0x0112, (IntPtr)0xF170, (IntPtr)(-1)); }
  public static void Hold(bool on) { SetThreadExecutionState(on ? 0x80000003u : 0x80000000u); }
}
"@
  $code = [BtStandby]::Start()
  # Windows answers the registration with the current screen state; wait for it (2 s at most).
  for ($n = 0; $n -lt 20 -and $code -eq 0 -and [BtStandby]::Screen -eq -1; $n++) { Start-Sleep -Milliseconds 100 }
  $code
}
# Restarts Windows' own search panel (see the top of this file): ends it and looks whether Windows started a fresh one.
# Returns one line for the log. $offs = the watcher's screen-off count when it calls: the waits below then stop within
# 0.1 s of a screen-off, so the Bluetooth-off command is not held up by this step. The self-test passes nothing.
function Wait-Tidy([int]$ms, [int]$offs) {
  for ($s = 0; $s -lt $ms; $s += 100) {
    Start-Sleep -Milliseconds 100
    if ($offs -ge 0 -and [BtStandby]::Offs -ne $offs) { return $true }
  }
  $false
}
function Stop-SearchHost([string]$why, [int]$offs = -1) {
  try {
    $found = @(Get-Process -Name SearchHost -ErrorAction SilentlyContinue)
    if ($found.Count -eq 0) { return "SearchHost not running, nothing to end ($why)" }
    $found | Stop-Process -Force -ErrorAction SilentlyContinue
    $ids = @($found | ForEach-Object { $_.Id })
    $left = $found.Count
    for ($n = 0; $n -lt 5 -and $left -gt 0; $n++) {
      if (Wait-Tidy 400 $offs) { return "SearchHost end command sent ($why); result not checked because the screen went off" }
      $left = @(Get-Process -Name SearchHost -ErrorAction SilentlyContinue | Where-Object { $ids -contains $_.Id }).Count
    }
    if ($left -eq 0) {
      # Windows normally starts a fresh SearchHost by itself; look for it for up to 3 s so the log says whether it did.
      for ($n = 0; $n -lt 6; $n++) {
        if (Wait-Tidy 500 $offs) { return "SearchHost ended ($why); stopped looking for a fresh one because the screen went off" }
        $fresh = @(Get-Process -Name SearchHost -ErrorAction SilentlyContinue | Where-Object { $ids -notcontains $_.Id }).Count
        if ($fresh -gt 0) { return "SearchHost restarted ($why): the old one was ended and Windows started a fresh one" }
      }
      return "SearchHost ended ($why); Windows had not started a fresh one after 3 s (normally it starts when search is next used)"
    }
    "SearchHost could NOT be ended ($why): $left of $($found.Count) still running"
  } catch { "SearchHost could NOT be ended ($why): $($_.Exception.Message)" }
}
function Start-Watch {
  # One watcher only: a second start (by hand, or a task that slipped through) leaves at once.
  $isFirst = $false
  $single = New-Object System.Threading.Mutex($true, 'Local\bt-standby-watch', [ref]$isFirst)
  if (-not $isFirst) { return }
  $code = Start-Signal
  if ($code -ne 0) { Write-Log "FAIL could not register for the screen on/off signal (error $code)"; exit 1 }
  $offs = [BtStandby]::Offs; $wakes = [BtStandby]::Wakes
  $pending = $false; $wakeAt = Get-Date; $holdUntil = $null; $guard = $false; $resleeps = @()
  # SearchHost: $tidyEnd = stop looking for an unlock, $tidyBy = restart it anyway when no unlock is seen, $tidyAt = restart it now.
  $tidyEnd = $null; $tidyBy = $null; $tidyAt = $null
  if (Test-Path -LiteralPath $pauseFile) { Write-Log 'started v8, paused (delete user\pause to resume)' }
  elseif ([BtStandby]::Screen -eq 0) { Write-Log ('started v8 with the screen off, BT off: ' + (Set-BtRadio 'Off' $true)) }
  else { Write-Log ('started v8, BT on: ' + (Set-BtRadio 'On')) }
  while ($true) {
    $waitMs = 600000
    if ($pending -or $holdUntil -or $tidyEnd) { $waitMs = 1000 }
    [void][BtStandby]::Ev.WaitOne($waitMs)
    try {
      $o = [BtStandby]::Offs; $w = [BtStandby]::Wakes; $screen = [BtStandby]::Screen
      if ($holdUntil -and ($screen -eq 0 -or (Get-Date) -ge $holdUntil)) { [BtStandby]::Hold($false); $holdUntil = $null }
      $paused = Test-Path -LiteralPath $pauseFile
      if ($screen -eq 0) {
        if ($o -ne $offs) {
          $offs = $o; $wakes = $w; $pending = $false
          if ($paused) { Write-Log 'screen off, paused, BT left alone' }
          else { Write-Log ('screen off, BT off: ' + (Set-BtRadio 'Off' $true) + (Get-NativeNote)) }
        }
        $tidyEnd = $null; $tidyBy = $null; $tidyAt = $null
        continue
      }
      if ($w -ne $wakes) {
        # A screen-off this loop never saw as "off" (the screen was on again first): only the helper could act on it.
        if ($o -ne $offs -and -not $paused) { Write-Log ('screen off not seen in time, the screen is on again' + (Get-NativeNote)) }
        $offs = $o; $wakes = $w; $pending = $false
        $seenAt = Get-Date; $wakeAt = $seenAt.AddSeconds(-3)
        if ($paused) { Write-Log 'screen on, paused, nothing done'; continue }
        if (Test-Path -LiteralPath $tidyFile) { $tidyBy = $seenAt.AddSeconds(20); $tidyEnd = $seenAt.AddSeconds(180); $tidyAt = $null }
        # The 507 event reaches the System log a moment after the screen comes on: look for up to 5 s.
        $wake = Get-LastWake
        for ($n = 0; $n -lt 20 -and -not $wake.Fresh -and [BtStandby]::Screen -ne 0; $n++) { Start-Sleep -Milliseconds 250; $wake = Get-LastWake }
        if ([BtStandby]::Screen -eq 0) { continue }
        if ($wake.Fresh) { $wakeAt = $wake.Start.AddSeconds(-1) }
        if ($wake.Fresh -and ($wake.Power -or $wake.Charger)) {
          $guard = $false; $resleeps = @()
          $result = Set-BtRadio 'On'
          if ($result -notmatch 'radio now On') { $pending = $true }
          if ($wake.Power) { Write-Log "wake by power button (reason $($wake.Reason)), BT on: $result" }
          else {
            [void][BtStandby]::ScreenOn(); [BtStandby]::Hold($true); $holdUntil = (Get-Date).AddSeconds(60)
            Write-Log "wake by charger (reason $($wake.Reason)), screen held on 60 s, BT on: $result"
          }
        }
        elseif (-not $wake.Fresh) { $pending = $true; Write-Log 'screen on, no wake reason in the Windows log; not sent back, BT comes on when you unlock' }
        elseif ($wake.Drain) { $pending = $true; Write-Log "wake reason $($wake.Reason) is the battery-drain safety, left to Windows" }
        elseif ($guard) { Write-Log ("wake reason $($wake.Reason), loop guard active, not sent back, BT on: " + (Set-BtRadio 'On')) }
        else {
          # Not the power button and not the charger: back to standby 6 s after it was seen, unless you unlock first.
          $unlocked = Test-Unlocked $wakeAt
          while (-not $unlocked -and ((Get-Date) - $seenAt).TotalSeconds -lt 6 -and [BtStandby]::Screen -ne 0) { Start-Sleep -Milliseconds 250; $unlocked = Test-Unlocked $wakeAt }
          if ([BtStandby]::Screen -eq 0) { continue }
          if ($unlocked) { Write-Log ("wake reason $($wake.Reason), but you unlocked, BT on: " + (Set-BtRadio 'On')) }
          else {
            $cut = (Get-Date).AddMinutes(-3)
            $resleeps = @($resleeps | Where-Object { $_ -gt $cut })
            if ($resleeps.Count -ge 5) {
              $guard = $true
              Write-Log ("LOOP GUARD: wake reason $($wake.Reason), 5 times sent back in 3 min; it now stays awake until the next power-button or charger wake, BT on: " + (Set-BtRadio 'On'))
            }
            else {
              $resleeps += (Get-Date)
              $posted = [BtStandby]::ScreenOff()
              Write-Log "wake reason $($wake.Reason) is not the power button or charger, sent back to standby (posted $posted)"
            }
          }
        }
        continue
      }
      if ($pending -and -not $paused -and (Test-Unlocked $wakeAt)) {
        $pending = $false
        Write-Log ('unlocked, BT on: ' + (Set-BtRadio 'On'))
      }
      if ($tidyEnd) {
        $tick = Get-Date
        if ($paused -or (-not $tidyAt -and $tick -ge $tidyEnd)) { $tidyEnd = $null; $tidyBy = $null; $tidyAt = $null }
        else {
          if (-not $tidyAt -and (Test-Unlocked $wakeAt)) { $tidyAt = $tick.AddSeconds(3); $tidyBy = $null }
          if ($tidyAt -and $tick -ge $tidyAt) { $tidyEnd = $null; $tidyBy = $null; $tidyAt = $null; Write-Log (Stop-SearchHost '3 s after the unlock' $o) }
          elseif ($tidyBy -and $tick -ge $tidyBy) { $tidyBy = $null; Write-Log (Stop-SearchHost '20 s after the screen came on, no unlock seen yet' $o) }
        }
      }
    } catch { Write-Log "FAIL $($_.Exception.Message)" }
  }
}
try {
  switch ($Mode) {
    'watch' { Start-Watch }
    'test' {
      # Everything the watcher depends on, in one line: the helper compiles and gets the screen signal, the wake reason
      # can be read from the System log, and the radio switches off and back on.
      $code = Start-Signal
      $wake = Get-LastWake
      $a = Set-BtRadio 'Off'
      $b = Set-BtRadio 'On'
      # The helper's send, from another thread as at a real screen-off; then the state it left, then back on.
      $helper = 'not tried'; $helperState = '?'; $helperBack = 'not needed'
      try {
        $helper = [BtStandby]::TestNative()
        Start-Sleep -Milliseconds 1200
        $helperState = "$((Get-BtRadio).State)"
      } catch { $helper = "error: $($_.Exception.Message)" }
      $helperBack = Set-BtRadio 'On'
      $tidy = 'SearchHost step is off (no user\end-searchhost file), SearchHost left alone'
      if (Test-Path -LiteralPath $tidyFile) { $tidy = Stop-SearchHost 'self-test' }
      $line = "TEST off -> $a | on -> $b | screen signal: registered ($code), screen state $([BtStandby]::Screen), on power $([BtStandby]::OnAc()), last wake reason '$($wake.Reason)' | helper from another thread: $helper, radio then $helperState, back on: $helperBack | $tidy"
      Write-Log $line
      $line
    }
    'on' {
      $result = Set-BtRadio 'On'
      Write-Log "BT on: $result"
      "BT on: $result"
    }
    default { "bt-standby v8: unknown mode '$Mode' (watch, test or on)" }
  }
} catch { Write-Log "FAIL $($_.Exception.Message)"; "FAIL $($_.Exception.Message)"; exit 1 }
'@
$btMainHash = 'fe0b04b03807d642d55cf548961878e7f36fa876633b988c6aecf1c1f7963c98'
$btVersion = 'v8'
$btFiles = @([pscustomobject]@{ Name = 'bt-standby.ps1'; Text = $btMainText; Hash = $btMainHash })
$btMain = 'bt-standby.ps1'
# The self-test line must show the radio going off and on, and the screen signal registered (code 0) with the screen on or dimmed.
$btTestGood = 'radio now Off \(tries \d\) \| on -> \w+, radio now On \(tries \d\) \| screen signal: registered \(0\), screen state [12]'
$btTestWord = 'Bluetooth switched off and back on, and the watcher''s screen on/off signal registers'
# State files of v4 that v5 and v8 no longer use (they keep one log and count re-sleeps in memory).
$btStale = @('resleep-log.txt', 'resleep-times.txt', 'guard-tripped')
$btStampRun = '/c echo unlock>"C:\ProgramData\bt-standby\user\unlocked.txt"'
# The two tasks of v5 and v8: the resident watcher (also started at every unlock, which is ignored while it runs, so a watcher that
# died comes back), and the unlock stamp, which needs no PowerShell at all.
$btTasks = @(
  [pscustomobject]@{ Name = 'bt-standby-watch'; Resident = $true; Priority = 4; Stamp = $false; Triggers = @('logon', 'unlock'); Match = 'bt-standby.ps1" -Mode watch'; Runs = @([pscustomobject]@{ Command = 'powershell.exe'; Arguments = '-NoProfile -NonInteractive -ExecutionPolicy Bypass -WindowStyle Hidden -File "C:\ProgramData\bt-standby\bt-standby.ps1" -Mode watch'; Word = 'hidden PowerShell window' }) },
  [pscustomobject]@{ Name = 'bt-standby-unlock'; Resident = $false; Priority = 4; Stamp = $true; Triggers = @('unlock'); Match = $btStampRun; Runs = @([pscustomobject]@{ Command = 'conhost.exe'; Arguments = ('--headless cmd.exe ' + $btStampRun); Word = 'no window (conhost --headless)' }, [pscustomobject]@{ Command = 'cmd.exe'; Arguments = $btStampRun; Word = 'console window (may flash for a moment)' }) }
)
$btDir = 'C:\ProgramData\bt-standby'
$btUserDir = Join-Path $btDir 'user'
$btLog = Join-Path $btUserDir 'log.txt'
$btStamp = Join-Path $btUserDir 'unlocked.txt'
$btArmedFile = Join-Path $btDir 'armed-before.txt'
$btMark = "Surface Pro 9 tuning (bt-standby $btVersion): Bluetooth off while the screen is off; only the power button or the charger wakes it. Log: $btLog"
# Every script and task name any bt-standby version has used, so that leftovers of another version are found and removed.
$btKnownFiles = @('bt-standby.ps1', 'radio.ps1', 'resleep.ps1', 'off.ps1', 'on.ps1')
$btKnownTasks = @('bt-standby-watch', 'bt-standby-unlock', 'bt-standby-off', 'bt-standby-on', 'bt-standby-logon', 'bt-standby-resleep')
$btXml = @'
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.2" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo>
    <Description>__MARK__</Description>
  </RegistrationInfo>
  <Triggers>
__TRIGGERS__
  </Triggers>
  <Principals>
    <Principal id="Author">
      <UserId>__USER__</UserId>
      <LogonType>InteractiveToken</LogonType>
      <RunLevel>LeastPrivilege</RunLevel>
    </Principal>
  </Principals>
  <Settings>
    <MultipleInstancesPolicy>__POLICY__</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <AllowHardTerminate>true</AllowHardTerminate>
    <StartWhenAvailable>false</StartWhenAvailable>
    <RunOnlyIfNetworkAvailable>false</RunOnlyIfNetworkAvailable>
    <IdleSettings>
      <StopOnIdleEnd>false</StopOnIdleEnd>
      <RestartOnIdle>false</RestartOnIdle>
    </IdleSettings>
    <AllowStartOnDemand>true</AllowStartOnDemand>
    <Enabled>true</Enabled>
    <Hidden>false</Hidden>
    <RunOnlyIfIdle>false</RunOnlyIfIdle>
    <WakeToRun>false</WakeToRun>
    <ExecutionTimeLimit>__LIMIT__</ExecutionTimeLimit>
    <Priority>__PRIORITY__</Priority>__RESTART__
  </Settings>
  <Actions Context="Author">
    <Exec>
      <Command>__COMMAND__</Command>
      <Arguments>__ARGUMENTS__</Arguments>
    </Exec>
  </Actions>
</Task>
'@
# What is wrong with the installed tasks, compared with the list above (nothing returned = all correct).
function Get-BtTaskProblems([string]$user) {
  $problems = @()
  $names = @($btTasks | ForEach-Object { [string]$_.Name })
  foreach ($spec in $btTasks) {
    $task = Get-ScheduledTask -TaskName $spec.Name -ErrorAction SilentlyContinue
    if ($null -eq $task) { $problems += "task $($spec.Name) does not exist"; continue }
    if ([string]$task.State -eq 'Disabled') { $problems += "task $($spec.Name) is disabled" }
    if ([string]$task.Description -ne $btMark) { $problems += "task $($spec.Name) was registered by another version" }
    $taskUser = [string]$task.Principal.UserId
    if (-not $taskUser -or -not $user.EndsWith($taskUser, [StringComparison]::OrdinalIgnoreCase)) { $problems += "task $($spec.Name) runs as '$taskUser', not as $user" }
    if ([string]$task.Principal.RunLevel -ne 'Limited') { $problems += "task $($spec.Name) runs with admin rights" }
    $action = @($task.Actions)[0]
    if ($null -eq $action -or ([string]$action.Arguments).IndexOf([string]$spec.Match, [StringComparison]::OrdinalIgnoreCase) -lt 0) { $problems += "task $($spec.Name) does not run what bt-standby $btVersion expects" }
    if (@($task.Triggers).Count -ne @($spec.Triggers).Count) { $problems += "task $($spec.Name) has $(@($task.Triggers).Count) trigger(s), not $(@($spec.Triggers).Count)" }
    if ($task.Settings.DisallowStartIfOnBatteries -or $task.Settings.StopIfGoingOnBatteries) { $problems += "task $($spec.Name) stops or will not start on battery" }
  }
  foreach ($name in $btKnownTasks) {
    if ($names -notcontains $name -and (Get-ScheduledTask -TaskName $name -ErrorAction SilentlyContinue)) { $problems += "task $name of another bt-standby version is installed" }
  }
  return $problems
}
# Registers one task for the signed-in user, without admin rights. Triggers: 'logon', 'unlock', or an event query on the
# System log. A resident task (the watcher) has no time limit, ignores a second start and is restarted if it fails.
function Register-BtTask($spec, $run, [string]$user) {
  $esc = { param($t) [Security.SecurityElement]::Escape([string]$t) }
  $parts = @()
  foreach ($trigger in @($spec.Triggers)) {
    if ($trigger -eq 'logon') { $parts += "    <LogonTrigger>`n      <Enabled>true</Enabled>`n      <UserId>" + (& $esc $user) + "</UserId>`n    </LogonTrigger>" }
    elseif ($trigger -eq 'unlock') { $parts += "    <SessionStateChangeTrigger>`n      <Enabled>true</Enabled>`n      <StateChange>SessionUnlock</StateChange>`n    </SessionStateChangeTrigger>" }
    else {
      $query = "<QueryList><Query Id=`"0`" Path=`"System`"><Select Path=`"System`">$trigger</Select></Query></QueryList>"
      $parts += "    <EventTrigger>`n      <Enabled>true</Enabled>`n      <Subscription>" + (& $esc $query) + "</Subscription>`n    </EventTrigger>"
    }
  }
  $policy = 'Queue'; $limit = 'PT2M'; $restart = ''
  if ($spec.Resident) { $policy = 'IgnoreNew'; $limit = 'PT0S'; $restart = "`n    <RestartOnFailure>`n      <Interval>PT1M</Interval>`n      <Count>3</Count>`n    </RestartOnFailure>" }
  $xml = $btXml.Replace('__MARK__', (& $esc $btMark)).Replace('__USER__', (& $esc $user)).Replace('__TRIGGERS__', ($parts -join "`n")).Replace('__POLICY__', $policy).Replace('__LIMIT__', $limit).Replace('__PRIORITY__', [string][int]$spec.Priority).Replace('__RESTART__', $restart).Replace('__COMMAND__', (& $esc $run.Command)).Replace('__ARGUMENTS__', (& $esc $run.Arguments))
  Register-ScheduledTask -TaskName $spec.Name -Xml $xml -Force -ErrorAction Stop | Out-Null
}
# chassiscap's battery boost lowers both battery EPP values (to its $BoostEpp, 40) while a sustained load runs, and this
# rebuild counts as one since chassiscap v3.5. It keeps the values in force before in boost.txt ("P,E") and puts them back
# when the load ends. A plan read-back that shows exactly that is correct, not a mismatch (it failed v1.23's step 3 on
# 8 Dec). Up to 3 looks, because a boost can start or end between reading the plan and reading boost.txt.
# Returns Ok, the reading to show, and a word for the line.
function Get-BoostReading([string]$alias, [int]$want, $seen) {
  $out = [pscustomobject]@{ Ok = $false; After = $seen; Word = '' }
  $index = 0
  if ($alias -eq 'PERFEPP') { $index = 1 }
  $cap = 40
  $capHit = [regex]::Match([string]$governorText, '\$BoostEpp = (\d+)')
  if ($capHit.Success) { $cap = [int]$capHit.Groups[1].Value }
  for ($look = 0; $look -lt 3; $look++) {
    $reading = Get-PlanSetting $alias
    if ($null -eq $reading) { return $out }
    $out.After = $reading
    if ($reading.Dc -eq $want) { $out.Ok = $true; return $out }
    $saved = $null
    try {
      $parts = @(([string](Get-Content -LiteralPath 'C:\ProgramData\chassiscap\boost.txt' -TotalCount 1 -ErrorAction Stop)).Split(','))
      if ($parts.Count -eq 2) { $saved = [int]$parts[$index] }
    } catch { $saved = $null }
    if ($null -ne $saved -and $saved -eq $want -and $reading.Dc -eq [math]::Min($want, $cap)) {
      $out.Ok = $true
      $out.Word = " (battery reads $($reading.Dc) right now: chassiscap's sustained-load boost is on, and it puts $want back when the load ends)"
      return $out
    }
    Start-Sleep -Milliseconds 700
  }
  $out
}
# The watcher restarts SearchHost after a wake only while the file user\end-searchhost exists ($SearchHostFix at the top).
# Creates or removes that file and returns 'on' or 'off' as read back.
function Set-BtSearchFlag([string]$want) {
  $flag = Join-Path $btUserDir 'end-searchhost'
  if ($want -eq 'on') { if (-not (Test-Path -LiteralPath $flag)) { Set-Content -LiteralPath $flag -Value 'on' -Encoding ASCII } }
  else { Remove-Item -LiteralPath $flag -Force -ErrorAction SilentlyContinue }
  if (Test-Path -LiteralPath $flag) { return 'on' }
  return 'off'
}
# Browser switch ($BrowserSwitch at the top). The switch counts only as a whole word, so a longer switch that merely
# begins the same way (--disable-direct-composition-video-overlays) is neither taken for it nor cut.
$browserFlag = '--disable-direct-composition'
$browserFlagRx = '(?<!\S)' + [regex]::Escape($browserFlag) + '(?!\S)'
function Get-BrowserExeRx { return ('(?:' + ((@($BrowserExes) | ForEach-Object { [regex]::Escape([string]$_) }) -join '|') + ')') }
# Every way Windows starts one of the browsers in $BrowserExes: shortcuts (Start menu, taskbar and Start pins, desktop;
# yours and the all-users ones) and the registry commands Windows uses when another app opens a link or a file with the
# browser. Reads only. Each entry: Kind, Where, Value (shortcut arguments or the command), Has (switch present), ValueKind.
function Get-BrowserEntries {
  $found = @(); $seen = @{}
  $exeRx = Get-BrowserExeRx
  $places = @(
    (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'),
    (Join-Path $env:APPDATA 'Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar'),
    (Join-Path $env:APPDATA 'Microsoft\Internet Explorer\Quick Launch\User Pinned\StartMenu'),
    [Environment]::GetFolderPath('Desktop'),
    (Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs'),
    (Join-Path $env:PUBLIC 'Desktop')
  )
  $shell = New-Object -ComObject WScript.Shell
  foreach ($place in $places) {
    if (-not $place -or -not (Test-Path -LiteralPath $place)) { continue }
    foreach ($file in @(Get-ChildItem -LiteralPath $place -Filter '*.lnk' -Recurse -ErrorAction SilentlyContinue)) {
      try {
        $link = $shell.CreateShortcut($file.FullName)
        if ([string]$link.TargetPath -notmatch ('(?i)\\' + $exeRx + '$')) { continue }
        $id = 'shortcut|' + ([string]$file.FullName).ToLowerInvariant()
        if ($seen.ContainsKey($id)) { continue }
        $seen[$id] = $true
        $value = [string]$link.Arguments
        $found += [pscustomobject]@{ Kind = 'shortcut'; Where = [string]$file.FullName; Value = $value; Has = ($value -match $browserFlagRx); ValueKind = '' }
      } catch { }
    }
  }
  $nameRx = '(?i)thorium|chrom|brave|vivaldi|edge'
  foreach ($root in @('HKCU:\Software\Classes', 'HKLM:\Software\Classes', 'HKCU:\Software\Clients\StartMenuInternet', 'HKLM:\Software\Clients\StartMenuInternet')) {
    $rootKey = Get-Item -LiteralPath $root -ErrorAction SilentlyContinue
    if (-not $rootKey) { continue }
    $tops = @($rootKey.GetSubKeyNames() | Where-Object { $_ -match $nameRx } | ForEach-Object { $root + '\' + $_ })
    foreach ($exe in @($BrowserExes)) { $tops += ($root + '\Applications\' + [string]$exe) }
    foreach ($top in $tops) {
      if (-not (Test-Path -LiteralPath $top)) { continue }
      foreach ($key in @(Get-ChildItem -LiteralPath $top -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -eq 'command' })) {
        try {
          $value = [string]$key.GetValue('', '', [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
          if ($value -notmatch ('(?i)\\' + $exeRx + '(?:"|\s|$)')) { continue }
          $id = 'command|' + ([string]$key.Name).ToLowerInvariant()
          if ($seen.ContainsKey($id)) { continue }
          $seen[$id] = $true
          $kind = 'String'
          try { $kind = [string]$key.GetValueKind('') } catch { $kind = 'String' }
          $found += [pscustomobject]@{ Kind = 'command'; Where = [string]$key.Name; Value = $value; Has = ($value -match $browserFlagRx); ValueKind = $kind }
        } catch { }
      }
    }
  }
  return $found
}
# The value an entry should have with the switch in ($want true) or out. Returns the old value unchanged when a command
# does not begin with the browser's path the way Windows writes it, so that nothing is guessed.
function Get-BrowserNewValue($entry, [bool]$want) {
  $old = [string]$entry.Value
  if ($want) {
    if ($old -match $browserFlagRx) { return $old }
    if ($entry.Kind -eq 'shortcut') { return ("$browserFlag $old").Trim() }
    $exeRx = Get-BrowserExeRx
    return [regex]::Replace($old, ('(?i)^("[^"]*\\' + $exeRx + '"|\S*\\' + $exeRx + ')'), ('$1 ' + $browserFlag))
  }
  if ($old -notmatch $browserFlagRx) { return $old }
  return ([regex]::Replace($old, ($browserFlagRx + '\s?'), '')).TrimEnd()
}
# Writes one entry and reads it back. Returns $true when it reads back as written.
function Set-BrowserEntry($entry, [string]$new) {
  if ($entry.Kind -eq 'shortcut') {
    $shell = New-Object -ComObject WScript.Shell
    $link = $shell.CreateShortcut([string]$entry.Where)
    $link.Arguments = $new
    $link.Save()
    return ([string]$shell.CreateShortcut([string]$entry.Where).Arguments -eq $new)
  }
  $path = 'Registry::' + [string]$entry.Where
  $kind = [string]$entry.ValueKind
  if ($kind -ne 'ExpandString') { $kind = 'String' }
  Set-ItemProperty -LiteralPath $path -Name '(default)' -Value $new -Type $kind -ErrorAction Stop
  $back = [string](Get-Item -LiteralPath $path).GetValue('', '', [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
  return ($back -eq $new)
}
# Runs the main bt-standby script in this window with one mode and returns what it printed, as one line.
function Invoke-BtMain([string]$file, [string]$mode) {
  return ((@(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $file -Mode $mode) | ForEach-Object { [string]$_ }) -join ' ').Trim()
}
# Waits up to 30 s for the watcher task to be Running with a fresh "started" line in its log. Returns that line, or ''.
function Wait-BtWatcher([datetime]$since) {
  for ($attempt = 0; $attempt -lt 15; $attempt++) {
    Start-Sleep -Seconds 2
    $task = Get-ScheduledTask -TaskName 'bt-standby-watch' -ErrorAction SilentlyContinue
    $hit = @(Get-Content -LiteralPath $btLog -Tail 12 -ErrorAction SilentlyContinue | Where-Object { $_ -match ' watch: started' -and (Get-LogTime $_) -ge $since.AddSeconds(-3) })
    if ($task -and [string]$task.State -eq 'Running' -and $hit.Count -gt 0) { return [string]$hit[$hit.Count - 1] }
  }
  return ''
}
# Starts a task whose whole job is to stamp a file, and waits up to 10 s for the stamp.
function Test-BtStamp([string]$taskName, [string]$file) {
  $since = Get-Date
  Start-ScheduledTask -TaskName $taskName
  for ($attempt = 0; $attempt -lt 10; $attempt++) {
    Start-Sleep -Seconds 1
    $item = Get-Item -LiteralPath $file -ErrorAction SilentlyContinue
    if ($item -and $item.LastWriteTime -ge $since.AddSeconds(-1)) { return $true }
  }
  return $false
}
# Devices that Windows currently allows to wake the Surface, and the battery value of "Allow wake timers" (0 = off).
function Get-BtArmed {
  return @(& powercfg /devicequery wake_armed | ForEach-Object { ([string]$_).Trim() } | Where-Object { $_ -and $_ -ne 'NONE' })
}
function Get-BtWakeTimers {
  $hit = [regex]::Match((& powercfg /qh SCHEME_CURRENT SUB_SLEEP RTCWAKE | Out-String), 'Current DC Power Setting Index:\s*0x([0-9a-fA-F]+)')
  if ($hit.Success) { return [Convert]::ToInt32($hit.Groups[1].Value, 16) }
  return $null
}
# Panel self-refresh: the Intel graphics driver's own registry key (the display class key whose driver is the Iris Xe and
# that holds PSR2Disable). Same search as the command that ran on 3 Dec. Returns the matching key paths.
function Get-PsrKey {
  $found = @()
  try {
    foreach ($sub in @(Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}' -ErrorAction SilentlyContinue)) {
      $props = Get-ItemProperty -Path $sub.PSPath -ErrorAction SilentlyContinue
      if ($props -and ([string]$props.DriverDesc -match 'Iris') -and ($null -ne $props.PSR2Disable)) { $found += ('Registry::' + $sub.Name) }
    }
  } catch { $found = @() }
  return $found
}
# Asks the installed script for the current state (it changes nothing with -Report).
function Get-RefreshReport {
  $lines = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $refreshFile -Battery ([int]$RefreshBattery) -Plugged ([int]$RefreshPlugged) -Report)
  $texts = @($lines | ForEach-Object { [string]$_ })
  $hit = @($texts | Where-Object { $_ -like 'REPORT|*' })
  $part = @()
  if ($hit.Count -gt 0) { $part = $hit[0].Split('|') }
  if ($part.Count -lt 9) { return [pscustomobject]@{ Ok = $false; Text = (($texts -join ' ').Trim()) } }
  $wide = [int]$part[2]; $high = [int]$part[3]
  $isPanel = (($wide -eq 2880 -and $high -eq 1920) -or ($wide -eq 1920 -and $high -eq 2880))
  return [pscustomobject]@{ Ok = $true; Source = $part[1]; Wide = $wide; High = $high; Panel = $isPanel; Hz = [int]$part[4]; Want = [int]$part[5]; Size = [int]$part[6]; TestBattery = [int]$part[7]; TestPlugged = [int]$part[8]; Text = $hit[0] }
}
function Get-RefreshProblems($task, [string]$user, [string]$mark) {
  if ($null -eq $task) { return @('task "sp9-refresh" does not exist') }
  $problems = @()
  if ([string]$task.State -eq 'Disabled') { $problems += 'task is disabled' }
  if ([string]$task.Description -ne $mark) { $problems += 'task was registered with other rates or by another version' }
  $taskUser = [string]$task.Principal.UserId
  if (-not $taskUser -or -not $user.EndsWith($taskUser, [StringComparison]::OrdinalIgnoreCase)) { $problems += "task runs as '$taskUser', not as $user" }
  if ([string]$task.Principal.RunLevel -ne 'Limited') { $problems += 'task runs with admin rights' }
  $action = @($task.Actions)[0]
  if ($null -eq $action -or ([string]$action.Arguments) -notlike "*-File `"$refreshFile`" -Battery $([int]$RefreshBattery) -Plugged $([int]$RefreshPlugged)*") { $problems += 'task action does not start sp9-refresh.ps1 with these rates' }
  $triggerCount = @($task.Triggers).Count
  if ($triggerCount -ne 5) { $problems += "task has $triggerCount trigger(s), not 5" }
  if ($task.Settings.DisallowStartIfOnBatteries -or $task.Settings.StopIfGoingOnBatteries) { $problems += 'task stops or will not start on battery' }
  return $problems
}
# Registers the task for the signed-in user, without admin rights. Triggers: sign-in, unlock, power source change
# (Kernel-Power 105), wake from sleep (Kernel-Power 507), wake from hibernate (Power-Troubleshooter 1).
function Register-RefreshTask([bool]$headless, [string]$user, [string]$mark) {
  $psArgs = '-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' + $refreshFile + '" -Battery ' + [int]$RefreshBattery + ' -Plugged ' + [int]$RefreshPlugged
  $command = 'powershell.exe'; $cmdArgs = '-WindowStyle Hidden ' + $psArgs
  if ($headless) { $command = 'conhost.exe'; $cmdArgs = '--headless powershell.exe ' + $psArgs }
  $query1 = "<QueryList><Query Id=`"0`" Path=`"System`"><Select Path=`"System`">*[System[Provider[@Name='Microsoft-Windows-Kernel-Power'] and EventID=105]]</Select></Query></QueryList>"
  $query2 = "<QueryList><Query Id=`"0`" Path=`"System`"><Select Path=`"System`">*[System[Provider[@Name='Microsoft-Windows-Kernel-Power'] and EventID=507]]</Select></Query></QueryList>"
  $query3 = "<QueryList><Query Id=`"0`" Path=`"System`"><Select Path=`"System`">*[System[Provider[@Name='Microsoft-Windows-Power-Troubleshooter'] and EventID=1]]</Select></Query></QueryList>"
  $esc = { param($t) [Security.SecurityElement]::Escape([string]$t) }
  $xml = $refreshXml.Replace('__MARK__', (& $esc $mark)).Replace('__USER__', (& $esc $user)).Replace('__QUERY1__', (& $esc $query1)).Replace('__QUERY2__', (& $esc $query2)).Replace('__QUERY3__', (& $esc $query3)).Replace('__COMMAND__', (& $esc $command)).Replace('__ARGUMENTS__', (& $esc $cmdArgs))
  Register-ScheduledTask -TaskName $refreshTask -Xml $xml -Force -ErrorAction Stop | Out-Null
}
# Runs the task once with a test flag: the script then makes one real refresh-rate change (to the other rate and back if the
# rate is already right) and writes its result, with the flag's token, to last-run.txt. Returns that line, or '' after 60 s.
function Test-RefreshTask {
  $flag = Join-Path $refreshDir 'test.flag'
  $lastRun = Join-Path $refreshDir 'last-run.txt'
  $token = 'T' + [Guid]::NewGuid().ToString('N').Substring(0, 12)
  Set-Content -LiteralPath $flag -Value $token -Encoding ASCII
  Start-ScheduledTask -TaskName $refreshTask
  $found = ''
  for ($wait = 0; $wait -lt 30; $wait++) {
    Start-Sleep -Seconds 2
    $seen = [string](Get-Content -LiteralPath $lastRun -TotalCount 1 -ErrorAction SilentlyContinue)
    if ($seen -and $seen.EndsWith("token=$token")) { $found = $seen; break }
  }
  Remove-Item -LiteralPath $flag -Force -ErrorAction SilentlyContinue
  return $found
}
$profiles = @{
  'v5.8' = [ordered]@{ CPMINCORES1 = 0; CPMINCORES = 0; SCHEDPOLICY = 4; SHORTSCHEDPOLICY = 4; PERFEPP1 = 60; PERFEPP = 70; PERFBOOSTMODE = 2; LATENCYHINTPERF1 = 50; LATENCYHINTUNPARK1 = 100; LATENCYHINTPERF = 50; LATENCYHINTUNPARK = 50; SYSCOOLPOL = 1; HETEROCLASS1INITIALPERF = 50 }
  'v5.7' = [ordered]@{ CPMINCORES1 = 0; CPMINCORES = 0; SCHEDPOLICY = 4; SHORTSCHEDPOLICY = 4; PERFEPP1 = 60; PERFEPP = 70; PERFBOOSTMODE = 2; LATENCYHINTPERF1 = 0; LATENCYHINTUNPARK1 = 100; LATENCYHINTPERF = 50; LATENCYHINTUNPARK = 50; SYSCOOLPOL = 1; HETEROCLASS1INITIALPERF = 50 }
  'v5.6' = [ordered]@{ CPMINCORES1 = 0; CPMINCORES = 0; SCHEDPOLICY = 4; SHORTSCHEDPOLICY = 4; PERFEPP1 = 20; PERFEPP = 40; PERFBOOSTMODE = 2; LATENCYHINTPERF1 = 0; LATENCYHINTUNPARK1 = 100; LATENCYHINTPERF = 50; LATENCYHINTUNPARK = 50; SYSCOOLPOL = 1; HETEROCLASS1INITIALPERF = 50 }
  'v5.5' = [ordered]@{ CPMINCORES1 = 0; CPMINCORES = 0; SCHEDPOLICY = 4; SHORTSCHEDPOLICY = 4; PERFEPP1 = 40; PERFEPP = 10; PERFBOOSTMODE = 2; LATENCYHINTPERF1 = 0; LATENCYHINTUNPARK1 = 100; LATENCYHINTPERF = 100; LATENCYHINTUNPARK = 50; SYSCOOLPOL = 1; HETEROCLASS1INITIALPERF = 50 }
  'v5.4' = [ordered]@{ CPMINCORES1 = 0; CPMINCORES = 0; SCHEDPOLICY = 4; SHORTSCHEDPOLICY = 4; PERFEPP1 = 40; PERFEPP = 10; PERFBOOSTMODE = 2; LATENCYHINTPERF1 = 0; LATENCYHINTUNPARK1 = 100; LATENCYHINTPERF = 100; LATENCYHINTUNPARK = 50; SYSCOOLPOL = 1; HETEROCLASS1INITIALPERF = 100 }
  v4 = [ordered]@{ CPMINCORES1 = 100; CPMINCORES = 50; SCHEDPOLICY = 5; SHORTSCHEDPOLICY = 2; PERFEPP1 = 20; PERFEPP = 40; PERFBOOSTMODE = 2; LATENCYHINTPERF1 = 100; LATENCYHINTUNPARK1 = 100; LATENCYHINTPERF = 100; LATENCYHINTUNPARK = 50; SYSCOOLPOL = 1; HETEROCLASS1INITIALPERF = 100 }
}
$acProfiles = @{
  p3 = [ordered]@{ CPMINCORES1 = 100; CPMINCORES = 0; SCHEDPOLICY = 4; SHORTSCHEDPOLICY = 2; PERFEPP1 = 20; PERFEPP = 20; PERFBOOSTMODE = 2; LATENCYHINTPERF1 = 100; LATENCYHINTUNPARK1 = 100; LATENCYHINTPERF = 100; LATENCYHINTUNPARK = 100; SYSCOOLPOL = 1; HETEROCLASS1INITIALPERF = 100 }
  p2 = [ordered]@{ CPMINCORES1 = 100; CPMINCORES = 0; SCHEDPOLICY = 2; SHORTSCHEDPOLICY = 2; PERFEPP1 = 20; PERFEPP = 20; PERFBOOSTMODE = 2; LATENCYHINTPERF1 = 100; LATENCYHINTUNPARK1 = 100; LATENCYHINTPERF = 100; LATENCYHINTUNPARK = 100; SYSCOOLPOL = 1; HETEROCLASS1INITIALPERF = 100 }
  p1 = [ordered]@{ CPMINCORES1 = 100; CPMINCORES = 100; SCHEDPOLICY = 2; SHORTSCHEDPOLICY = 2; PERFEPP1 = 0; PERFEPP = 0; PERFBOOSTMODE = 2; LATENCYHINTPERF1 = 100; LATENCYHINTUNPARK1 = 100; LATENCYHINTPERF = 100; LATENCYHINTUNPARK = 100; SYSCOOLPOL = 1; HETEROCLASS1INITIALPERF = 100 }
}
$acTarget = $acProfiles[$PluggedProfile]
$planInfo = @{
  CPMINCORES1 = 'P-cores kept awake, %; 0 = Windows may park idle P-cores (deeper package sleep), 100 = never parked'
  CPMINCORES = 'E-cores kept awake, %; same scale'
  SCHEDPOLICY = 'where long-running threads go first'
  SHORTSCHEDPOLICY = 'where short bursts (taps, typing, UI events) go first'
  PERFEPP1 = 'P-core eagerness; 0 = full speed at once, 100 = laziest'
  PERFEPP = 'E-core eagerness, same scale'
  PERFBOOSTMODE = 'turbo boost behaviour'
  LATENCYHINTPERF1 = 'P-core speed, %, forced during touch and input; 0 = none forced'
  LATENCYHINTUNPARK1 = 'P-cores woken during touch and input, %; 0 = touches leave parked P-cores asleep'
  LATENCYHINTPERF = 'E-core speed, %, forced during touch and input'
  LATENCYHINTUNPARK = 'E-cores woken during touch and input, %'
  SYSCOOLPOL = 'cooling policy; fan first on both sources (the fan costs almost nothing)'
  HETEROCLASS1INITIALPERF = 'starting speed of a P-core when Windows wakes it, %; below 100 = no jump to full speed on every wake'
}
$mpTarget = [ordered]@{ DisableRealtimeMonitoring = $false; DisableBehaviorMonitoring = $false; DisableIOAVProtection = $false; DisableScriptScanning = $false; DisableCatchupQuickScan = $true; DisableCatchupFullScan = $true; ScanScheduleDay = 8; ScanAvgCPULoadFactor = 50; EnableLowCpuPriority = $true; DisableCpuThrottleOnIdleScans = $true; ThrottleForScheduledScanOnly = $true }
$wuKey = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
$quietPolicies = New-Object System.Collections.Generic.List[object]
if ($UpdateMode -eq 'notify') {
  $quietPolicies.Add(@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU', 'NoAutoUpdate', 0, 'Windows Update stays on'))
  $quietPolicies.Add(@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU', 'AUOptions', 2, 'updates wait for you (notify before download and install)'))
} else {
  $quietPolicies.Add(@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU', 'NoAutoUpdate', 1, 'automatic updates off: you check for updates yourself in Settings > Windows Update'))
}
$quietPolicies.Add(@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization', 'DODownloadMode', 0, 'update downloads from Microsoft only, no peer uploads'))
$quietPolicies.Add(@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection', 'AllowTelemetry', 0, 'diagnostic data at the minimum (Security level on LTSC)'))
$quietPolicies.Add(@('HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore', 'AutoDownload', 2, 'no automatic Store app updates'))
$throttleKey = 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling'
$gearSub = 'bfeba2e4-fdcc-41d9-93f4-3f6991c1f730'; $gearSet = 'a4a0ab02-11f1-4584-bc52-cbb98eabdb0b'
$gearTargets = @{ max = @(5, 6); stock = @(1, 2) }
function Get-FanGear {
  $text = (& powercfg /qh SCHEME_CURRENT $gearSub $gearSet | Out-String)
  $acHit = [regex]::Match($text, 'Current AC Power Setting Index:\s*0x([0-9a-fA-F]+)')
  $dcHit = [regex]::Match($text, 'Current DC Power Setting Index:\s*0x([0-9a-fA-F]+)')
  if (-not $acHit.Success -or -not $dcHit.Success) { return $null }
  return @([Convert]::ToInt32($acHit.Groups[1].Value, 16), [Convert]::ToInt32($dcHit.Groups[1].Value, 16))
}
$defTaskPath = '\Microsoft\Windows\Windows Defender\'
$defTaskName = 'Windows Defender Scheduled Scan'
$appraiserPath = '\Microsoft\Windows\Application Experience\'
$startWord = @{ Boot = 'boot'; System = 'system'; Auto = 'auto'; Manual = 'demand'; Disabled = 'disabled' }

$planChanges = @(); $before = @{}; $planApplied = $false
$mpChanges = @(); $mp = $null
$defTask = $null; $appraisers = @(); $wuBefore = $null; $thermalDriver = $null
$needInstall = $false; $needAcl = $false; $needStart = $false; $ccTask = $null; $installedHash = ''
$needRefresh = $false; $refreshTaskNow = $null; $refreshInstalled = ''; $refreshUser = ''; $refreshMark = ''
$psrKey = ''; $psrChanges = @()
$wifiSub = '19cbb8fa-5279-450e-9fac-8a3d5fedd0c1'; $wifiSet = '12bbebe6-58d6-4636-95bb-3217ef867c1a'; $wifiBefore = $null
$browserSameUser = $false; $browserTodo = @(); $browserUndoFile = Join-Path $bakDir "browser-switch-undo-$stamp.txt"
$needBt = $false; $btUser = ''; $btArmedNow = @(); $btTimersNow = $null; $btTasksFound = @(); $btFilesFound = @()
$revert = New-Object System.Collections.Generic.List[string]
$revertFile = ''
try {
  Write-Head '1. Pre-flight (nothing is changed in this step)'
  $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
  if (-not $isAdmin) { Write-Bad 'Not an admin window. Open PowerShell as administrator and paste again'; throw 'stop' }
  Write-Ok 'Admin window'
  if (-not $gearTargets.ContainsKey($FanGear)) { Write-Bad "`$FanGear at the top is '$FanGear'; it must be 'max' or 'stock'. Nothing changed"; throw 'stop' }
  if ($RefreshSwitch -ne 'on' -and $RefreshSwitch -ne 'off') { Write-Bad "`$RefreshSwitch at the top is '$RefreshSwitch'; it must be 'on' or 'off'. Nothing changed"; throw 'stop' }
  if ($PanelSelfRefresh -ne 'on' -and $PanelSelfRefresh -ne 'leave') { Write-Bad "`$PanelSelfRefresh at the top is '$PanelSelfRefresh'; it must be 'on' or 'leave'. Nothing changed"; throw 'stop' }
  if ($SearchHostFix -ne 'on' -and $SearchHostFix -ne 'off') { Write-Bad "`$SearchHostFix at the top is '$SearchHostFix'; it must be 'on' or 'off'. Nothing changed"; throw 'stop' }
  if ($WifiPowerSaving -ne 'max' -and $WifiPowerSaving -ne 'leave') { Write-Bad "`$WifiPowerSaving at the top is '$WifiPowerSaving'; it must be 'max' or 'leave'. Nothing changed"; throw 'stop' }
  if ($BrowserSwitch -ne 'on' -and $BrowserSwitch -ne 'off' -and $BrowserSwitch -ne 'leave') { Write-Bad "`$BrowserSwitch at the top is '$BrowserSwitch'; it must be 'on', 'off' or 'leave'. Nothing changed"; throw 'stop' }
  if (@($BrowserExes).Count -eq 0 -or @($BrowserExes | Where-Object { [string]$_ -notmatch '^[A-Za-z0-9_.-]+\.exe$' }).Count -gt 0) { Write-Bad "`$BrowserExes at the top must be a list of program file names such as 'thorium.exe'. Nothing changed"; throw 'stop' }
  if ($BtStandby -ne 'on' -and $BtStandby -ne 'off') { Write-Bad "`$BtStandby at the top is '$BtStandby'; it must be 'on' or 'off'. Nothing changed"; throw 'stop' }
  $refreshRates = @(120, 100, 75, 60, 48, 30)
  if (($refreshRates -notcontains $RefreshBattery) -or ($refreshRates -notcontains $RefreshPlugged)) { Write-Bad "`$RefreshBattery and `$RefreshPlugged at the top are '$RefreshBattery' and '$RefreshPlugged'; each must be 120, 100, 75, 60, 48 or 30. Nothing changed"; throw 'stop' }
  if ($BackgroundThrottling -ne 'off' -and $BackgroundThrottling -ne 'on') { Write-Bad "`$BackgroundThrottling at the top is '$BackgroundThrottling'; it must be 'off' or 'on'. Nothing changed"; throw 'stop' }
  if ($UpdateMode -ne 'manual' -and $UpdateMode -ne 'notify') { Write-Bad "`$UpdateMode at the top is '$UpdateMode'; it must be 'manual' or 'notify'. Nothing changed"; throw 'stop' }
  if (-not $profiles.ContainsKey($BatteryProfile)) { Write-Bad "`$BatteryProfile at the top is '$BatteryProfile'; it must be 'v5.8', 'v5.7', 'v5.6', 'v5.5', 'v5.4' or 'v4'. Nothing changed"; throw 'stop' }
  $dcTarget = $profiles[$BatteryProfile]
  if (-not $acProfiles.ContainsKey($PluggedProfile)) { Write-Bad "`$PluggedProfile at the top is '$PluggedProfile'; it must be 'p3', 'p2' or 'p1'. Nothing changed"; throw 'stop' }
  Write-Inf "Battery profile: $BatteryProfile; plugged-in profile: $PluggedProfile"
  $activeText = (& powercfg /getactivescheme | Out-String)
  $schemeHit = [regex]::Match($activeText, '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})\s*\(([^)]*)\)')
  if (-not $schemeHit.Success) { Write-Bad "Could not read the active plan: $($activeText.Trim())"; throw 'stop' }
  $schemeGuid = $schemeHit.Groups[1].Value
  if ($schemeGuid -ne '381b4222-f694-41f0-9685-ff5bb260df2e') { Write-Bad "Active plan is $($schemeHit.Groups[2].Value) ($schemeGuid), not Balanced. Switch back to Balanced and paste again"; throw 'stop' }
  Write-Ok 'Active plan is Balanced'
  foreach ($alias in @($acTarget.Keys)) {
    $cur = Get-PlanSetting $alias
    if ($null -eq $cur) { Write-Bad "Could not read $alias from powercfg. Nothing changed"; throw 'stop' }
    $before[$alias] = $cur
  }
  Write-Ok "Read $($acTarget.Count) processor settings"
  $schedText = $before['SCHEDPOLICY'].Text
  $opt2 = Get-OptionName $schedText 2; $opt4 = Get-OptionName $schedText 4; $opt5 = Get-OptionName $schedText 5
  if ($opt2 -notmatch '(?i)prefer' -or $opt2 -notmatch '(?i)performant') { Write-Bad "SCHEDPOLICY option 2 is '$opt2', not 'Prefer performant processors'. Nothing changed"; throw 'stop' }
  $shortOpt4 = Get-OptionName $before['SHORTSCHEDPOLICY'].Text 4
  if (($dcTarget['SCHEDPOLICY'] -eq 4 -or $acTarget['SCHEDPOLICY'] -eq 4) -and ($opt4 -notmatch '(?i)prefer' -or $opt4 -notmatch '(?i)efficient')) { Write-Bad "SCHEDPOLICY option 4 is '$opt4', not 'Prefer efficient processors'. Nothing changed"; throw 'stop' }
  if ($dcTarget['SHORTSCHEDPOLICY'] -eq 4 -and ($shortOpt4 -notmatch '(?i)prefer' -or $shortOpt4 -notmatch '(?i)efficient')) { Write-Bad "SHORTSCHEDPOLICY option 4 is '$shortOpt4', not 'Prefer efficient processors'. Nothing changed"; throw 'stop' }
  if (($dcTarget['SCHEDPOLICY'] -eq 5 -or $acTarget['SCHEDPOLICY'] -eq 5) -and $opt5 -ne 'Automatic') { Write-Bad "SCHEDPOLICY option 5 is '$opt5', not 'Automatic'. Nothing changed"; throw 'stop' }
  Write-Ok "Scheduler options as expected (2 = $opt2, 4 = $opt4, 5 = $opt5; short threads 4 = $shortOpt4)"
  foreach ($alias in @($acTarget.Keys)) {
    if ($before[$alias].Ac -ne $acTarget[$alias]) { $planChanges += [pscustomobject]@{ Side = 'AC'; Alias = $alias; From = $before[$alias].Ac; To = $acTarget[$alias] } }
    if ($dcTarget.Contains($alias) -and $before[$alias].Dc -ne $dcTarget[$alias]) { $planChanges += [pscustomobject]@{ Side = 'DC'; Alias = $alias; From = $before[$alias].Dc; To = $dcTarget[$alias] } }
  }
  if ($planChanges.Count -eq 0) { Write-Inf "Plan: all $($acTarget.Count + $dcTarget.Count) values already correct" }
  foreach ($change in $planChanges) { Write-Inf ("Plan: {0} {1} {2} -> {3}" -f $change.Alias, $(if ($change.Side -eq 'AC') { 'plugged in' } else { 'battery' }), $change.From, $change.To) }

  if ((Get-TextHash $governorText) -ne $governorHash) { Write-Bad 'The embedded chassiscap source does not match its SHA-256 (the paste was damaged). Nothing changed; copy the whole command again'; throw 'stop' }
  Write-Ok 'Embedded chassiscap v3.6 source is intact (SHA-256 match)'
  if (Test-Path -LiteralPath $ccFile) { $installedHash = Get-TextHash ([IO.File]::ReadAllText($ccFile)) }
  $ccTask = Get-ScheduledTask -TaskName chassiscap -ErrorAction SilentlyContinue
  $taskProblems = @(Get-TaskProblems $ccTask $ccFile)
  if ($installedHash -ne $governorHash) { $needInstall = $true; Write-Inf $(if ($installedHash) { 'chassiscap: installed file differs from v3.6; it will be reinstalled' } else { 'chassiscap: not installed; it will be installed' }) }
  foreach ($problem in $taskProblems) { $needInstall = $true; Write-Inf "chassiscap: $problem; the task will be registered again" }
  if (-not $needInstall) {
    if (-not (Test-FolderLocked $ccFolder)) { $needAcl = $true; Write-Inf 'chassiscap: folder is writable by ordinary users; permissions will be reset' }
    if ($ccTask.State -ne 'Running') { $needStart = $true; Write-Inf "chassiscap: task is $($ccTask.State); it will be started" }
    if (-not $needAcl -and -not $needStart) { Write-Inf 'chassiscap: v3.6 installed, task correct and running; not touched' }
  }

  if ((Get-TextHash $refreshText) -ne $refreshHash) { Write-Bad 'The embedded sp9-refresh source does not match its SHA-256 (the file was damaged). Nothing changed; save the rebuild file again'; throw 'stop' }
  Write-Ok 'Embedded sp9-refresh v1 source is intact (SHA-256 match)'
  # The task belongs to whoever is signed in at the screen: the owner of the Windows shell, else the user of this window.
  try {
    foreach ($shellProc in @(Get-CimInstance Win32_Process -Filter "Name = 'explorer.exe'" -ErrorAction SilentlyContinue)) {
      $shellOwner = Invoke-CimMethod -InputObject $shellProc -MethodName GetOwner -ErrorAction SilentlyContinue
      if ($shellOwner -and $shellOwner.ReturnValue -eq 0 -and $shellOwner.User) { $refreshUser = [string]$shellOwner.Domain + '\' + [string]$shellOwner.User; break }
    }
  } catch { $refreshUser = '' }
  if (-not $refreshUser) { $refreshUser = [Security.Principal.WindowsIdentity]::GetCurrent().Name }
  $refreshMark = "Surface Pro 9 tuning (sp9-refresh v1): built-in screen at $([int]$RefreshBattery) Hz on battery and $([int]$RefreshPlugged) Hz plugged in. Log: $refreshDir\log.txt"
  $refreshTaskNow = Get-ScheduledTask -TaskName $refreshTask -ErrorAction SilentlyContinue
  if (Test-Path -LiteralPath $refreshFile) { $refreshInstalled = Get-TextHash ([IO.File]::ReadAllText($refreshFile)) }
  if ($RefreshSwitch -eq 'on') {
    if (-not $refreshInstalled) { $needRefresh = $true; Write-Inf "Refresh rate: not installed; the task sp9-refresh will be installed for $refreshUser and tested ($RefreshBattery Hz on battery, $RefreshPlugged Hz plugged in). The screen flickers once or twice during the test" }
    elseif ($refreshInstalled -ne $refreshHash) { $needRefresh = $true; Write-Inf 'Refresh rate: the installed script differs from v1; it will be reinstalled and tested' }
    else { foreach ($problem in @(Get-RefreshProblems $refreshTaskNow $refreshUser $refreshMark)) { $needRefresh = $true; Write-Inf "Refresh rate: $problem; the task will be registered again and tested" } }
    if (-not $needRefresh) { Write-Inf "Refresh rate: task installed and correct ($RefreshBattery Hz on battery, $RefreshPlugged Hz plugged in); not touched" }
    $sourceEvents = @()
    try { $sourceEvents = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-Kernel-Power'; Id = 105 } -MaxEvents 1 -ErrorAction Stop) } catch { $sourceEvents = @() }
    if ($sourceEvents.Count -eq 0) { Write-Inf 'Refresh rate: no "power source change" event (Kernel-Power 105) could be read from the System log; the task relies on that event when you plug in or unplug' }
  }
  elseif ($refreshTaskNow -or $refreshInstalled) { Write-Inf "Refresh rate: `$RefreshSwitch is 'off'; the task and its script will be removed (the refresh rate stays as it is)" }
  if ($PanelSelfRefresh -eq 'on') {
    $psrKeys = @(Get-PsrKey)
    if ($psrKeys.Count -ne 1) { Write-Inf "Panel self-refresh: found $($psrKeys.Count) Intel graphics registry key(s) holding PSR2Disable, expected exactly 1; that part will be skipped" }
    else {
      $psrKey = $psrKeys[0]
      try {
        $psrProps = Get-ItemProperty -Path $psrKey -ErrorAction Stop
        foreach ($psrName in 'PSR2Disable', 'PsrDisableInAc') {
          $psrOld = $psrProps.$psrName
          if ($null -eq $psrOld -or [int]$psrOld -ne 0) { $psrChanges += [pscustomobject]@{ Name = $psrName; From = $psrOld }; Write-Inf "Panel self-refresh: $psrName is '$psrOld'; it will be set to 0 (takes effect after a restart)" }
        }
        if ($psrChanges.Count -eq 0) { Write-Inf 'Panel self-refresh: PSR2Disable and PsrDisableInAc are already 0; not touched' }
      } catch { Write-Inf "Panel self-refresh: the registry key could not be read ($($_.Exception.Message)); that part will be skipped"; $psrKey = ''; $psrChanges = @() }
    }
  }
  foreach ($btFile in $btFiles) {
    if ((Get-TextHash $btFile.Text) -ne $btFile.Hash) { Write-Bad "The embedded bt-standby source $($btFile.Name) does not match its SHA-256 (the file was damaged). Nothing changed; save the rebuild file again"; throw 'stop' }
  }
  Write-Ok "Embedded bt-standby $btVersion source is intact (SHA-256 match)"
  $btUser = $refreshUser
  $btArmedNow = @(Get-BtArmed)
  $btTimersNow = Get-BtWakeTimers
  $btTasksFound = @($btKnownTasks | Where-Object { Get-ScheduledTask -TaskName $_ -ErrorAction SilentlyContinue })
  $btFilesFound = @($btKnownFiles | Where-Object { Test-Path -LiteralPath (Join-Path $btDir $_) })
  if ($BtStandby -eq 'on') {
    $btWhy = @()
    foreach ($btFile in $btFiles) {
      $btPath = Join-Path $btDir $btFile.Name
      if (-not (Test-Path -LiteralPath $btPath)) { $btWhy += "$($btFile.Name) is not installed" }
      elseif ((Get-TextHash ([IO.File]::ReadAllText($btPath))) -ne $btFile.Hash) { $btWhy += "the installed $($btFile.Name) differs from $btVersion" }
    }
    $btWhy += @(Get-BtTaskProblems $btUser)
    if ($btWhy.Count -gt 0) {
      $needBt = $true
      Write-Inf "Asleep means asleep: $($btWhy.Count) difference(s) from bt-standby $btVersion (first: $($btWhy[0])); it will be installed for $btUser and tested. Bluetooth drops for a few seconds during the test"
    }
    else { Write-Inf "Asleep means asleep: bt-standby $btVersion installed and its tasks correct; not touched" }
    if ($btArmedNow.Count -gt 0) { Write-Inf "Asleep means asleep: allowed to wake the Surface now: $($btArmedNow -join ', '); that permission will be removed" }
    if ($null -eq $btTimersNow) { Write-Inf 'Asleep means asleep: the wake-timer setting could not be read; it will be left alone' }
    elseif ($btTimersNow -ne 0) { Write-Inf "Asleep means asleep: wake timers on battery are $btTimersNow; they will be set to 0 (off)" }
  }
  elseif ($btTasksFound.Count -gt 0 -or (Test-Path -LiteralPath $btDir)) { Write-Inf "Asleep means asleep: `$BtStandby is 'off'; bt-standby will be removed, Bluetooth turned on, and the wake devices and wake timers put back" }

  $wifiHit = [regex]::Match((& powercfg /qh SCHEME_CURRENT $wifiSub $wifiSet | Out-String), 'Current DC Power Setting Index:\s*0x([0-9a-fA-F]+)')
  $wifiBefore = if ($wifiHit.Success) { [Convert]::ToInt32($wifiHit.Groups[1].Value, 16) } else { $null }
  if ($WifiPowerSaving -eq 'max') {
    if ($null -eq $wifiBefore) { Write-Inf 'Wi-Fi power saving on battery could not be read; that step will be skipped' }
    elseif ($wifiBefore -ne 3) { Write-Inf "Wi-Fi power saving on battery is $wifiBefore (0 = off, 1 = low, 2 = medium, 3 = maximum); it will be set to 3" }
  }
  $browserSameUser = ([string]$refreshUser -ieq [Security.Principal.WindowsIdentity]::GetCurrent().Name)
  if ($BrowserSwitch -ne 'leave') {
    if (-not $browserSameUser) { Write-Inf "Browser switch: this admin window belongs to $([Security.Principal.WindowsIdentity]::GetCurrent().Name) and the desktop to $refreshUser, so that user's shortcuts cannot be reached from here; that step will be skipped" }
    else {
      try {
        $browserSeen = @(Get-BrowserEntries)
        $browserTodo = @($browserSeen | Where-Object { $_.Has -ne ($BrowserSwitch -eq 'on') })
        if ($browserSeen.Count -eq 0) { Write-Inf 'Browser switch: no shortcut or command of a browser in $BrowserExes was found' }
        elseif ($browserTodo.Count -eq 0) { Write-Inf "Browser switch: all $($browserSeen.Count) browser shortcut(s) and command(s) already have the switch $(if ($BrowserSwitch -eq 'on') { 'in' } else { 'out' }); not touched" }
        else { Write-Inf "Browser switch: $($browserTodo.Count) of $($browserSeen.Count) browser shortcut(s) and command(s) will get the switch $(if ($BrowserSwitch -eq 'on') { 'added' } else { 'taken out' })" }
      } catch { Write-Inf "Browser switch: the shortcuts and commands could not be read ($($_.Exception.Message)); step 14 tries again"; $browserTodo = @() }
    }
  }
  try {
    $mp = Get-MpPreference
    foreach ($name in @($mpTarget.Keys)) {
      if ($null -eq $mp.PSObject.Properties[$name]) { Write-Inf "Defender: $name does not exist on this Defender version; skipped"; continue }
      $now = $mp.$name
      $isMatch = if ($mpTarget[$name] -is [bool]) { [bool]$now -eq $mpTarget[$name] } else { [int]$now -eq [int]$mpTarget[$name] }
      if (-not $isMatch) { $mpChanges += [pscustomobject]@{ Name = $name; From = $now; To = $mpTarget[$name] }; Write-Inf "Defender: $name $now -> $($mpTarget[$name])" }
    }
    if ($mpChanges.Count -eq 0) { Write-Inf 'Defender: all scan settings already correct' }
  } catch { Write-Wrn "Defender settings could not be read ($($_.Exception.Message)); that part will be skipped"; $mp = $null }
  $defTask = Get-ScheduledTask -TaskPath $defTaskPath -TaskName $defTaskName -ErrorAction SilentlyContinue
  if ($defTask -and $defTask.State -ne 'Disabled') { Write-Inf 'Defender: scheduled-scan task is enabled; it will be disabled' }
  $appraisers = @(Get-ScheduledTask -TaskPath $appraiserPath -ErrorAction SilentlyContinue | Where-Object { $_.TaskName -like 'Microsoft Compatibility Appraiser*' })
  foreach ($task in @($appraisers | Where-Object { $_.State -ne 'Disabled' })) { Write-Inf "Telemetry: $($task.TaskName) is enabled; it will be disabled" }
  $wuBefore = (Get-ItemProperty -Path $wuKey -ErrorAction SilentlyContinue).ExcludeWUDriversInQualityUpdate
  if ($wuBefore -ne 1) { Write-Inf "Windows Update driver exclusion is '$wuBefore'; it will be set to 1" }
  $quietBefore = @{}
  foreach ($q in $quietPolicies) {
    $qv = (Get-ItemProperty -Path $q[0] -Name $q[1] -ErrorAction SilentlyContinue).($q[1])
    $quietBefore["$($q[0])|$($q[1])"] = $qv
    if ($qv -ne $q[2]) { Write-Inf "Quiet updates: $($q[1]) is '$qv'; it will be set to $($q[2])" }
  }
  $throttleBefore = (Get-ItemProperty -Path $throttleKey -Name PowerThrottlingOff -ErrorAction SilentlyContinue).PowerThrottlingOff
  if ($BackgroundThrottling -eq 'off' -and $throttleBefore -ne 1) { Write-Inf "Background throttling: PowerThrottlingOff is '$throttleBefore'; it will be set to 1 (takes effect after a restart)" }
  if ($BackgroundThrottling -eq 'on' -and $null -ne $throttleBefore) { Write-Inf "Background throttling: PowerThrottlingOff is '$throttleBefore'; it will be removed (Windows default, takes effect after a restart)" }
  $gearBefore = Get-FanGear
  $gearAcWant = $gearTargets[$FanGear][0]; $gearDcWant = $gearTargets[$FanGear][1]
  $gearDiffers = ($null -ne $gearBefore) -and ($gearBefore[0] -ne $gearAcWant -or $gearBefore[1] -ne $gearDcWant)
  if ($null -eq $gearBefore) { Write-Inf 'Surface fan gear could not be read; it will be left alone' }
  elseif ($gearDiffers) { Write-Inf "Surface fan gear: plugged in $($gearBefore[0]) -> $gearAcWant, battery $($gearBefore[1]) -> $gearDcWant" }
  $thermalDriver = Get-CimInstance Win32_SystemDriver -Filter "Name='SurfaceThermalPolicy'" -ErrorAction SilentlyContinue
  if ($thermalDriver -and $thermalDriver.StartMode -ne 'Disabled') { Write-Inf "SurfaceThermalPolicy start mode is $($thermalDriver.StartMode); it will be disabled" }
  $subNoneGuid = 'fea3413e-7e05-4911-9a71-700331f1c294'; $netStandbyGuid = 'f15576e8-98b7-4186-b944-eafa664402d9'
  $netHit = [regex]::Match((& powercfg /qh SCHEME_CURRENT $subNoneGuid $netStandbyGuid | Out-String), 'Current DC Power Setting Index:\s*0x([0-9a-fA-F]+)')
  $netBefore = if ($netHit.Success) { [Convert]::ToInt32($netHit.Groups[1].Value, 16) } else { $null }
  if ($null -eq $netBefore) { Write-Wrn 'Network-while-asleep setting could not be read; that step will be skipped' } elseif ($netBefore -ne 0) { Write-Inf "Network while asleep on battery is $netBefore; it will be set to 0 (off)" }

  Write-Head '2. Backup and revert file'
  if (-not (Test-Path -LiteralPath $bakDir)) { New-Item -ItemType Directory -Path $bakDir | Out-Null }
  $powFile = Join-Path $bakDir "plan-before-rebuild-$stamp.pow"
  & powercfg /export $powFile $schemeGuid | Out-Null
  if ((Test-Path -LiteralPath $powFile) -and (Get-Item -LiteralPath $powFile).Length -gt 0) { Write-Ok "Plan exported to $powFile" } else { Write-Bad 'Plan export failed. Nothing changed'; throw 'stop' }
  $revert.Add('# Paste the lines you need into an admin PowerShell to undo the full rebuild of ' + $stamp)
  if ($planChanges.Count -gt 0) {
    $revert.Add('# Power plan')
    foreach ($change in $planChanges) { $revert.Add("powercfg /set$($change.Side.ToLower())valueindex SCHEME_CURRENT SUB_PROCESSOR $($change.Alias) $($change.From)") }
    $revert.Add('powercfg /setactive SCHEME_CURRENT')
  }
  if ($needInstall -and $installedHash) {
    $oldCopy = Join-Path $bakDir "chassiscap-before-$stamp.ps1"
    Copy-Item -LiteralPath $ccFile -Destination $oldCopy -Force
    if (Test-Path -LiteralPath $oldCopy) { Write-Ok "Previous chassiscap.ps1 saved to $oldCopy" } else { Write-Bad 'Could not back up the installed chassiscap.ps1. Nothing changed'; throw 'stop' }
    $revert.Add('# chassiscap file')
    $revert.Add("Stop-ScheduledTask chassiscap; Copy-Item '$oldCopy' '$ccFile' -Force; Start-ScheduledTask chassiscap")
  }
  if ($mpChanges.Count -gt 0) {
    $revert.Add('# Defender')
    foreach ($change in $mpChanges) {
      $old = if ($change.From -is [bool]) { '$' + ([string]$change.From).ToLower() } else { [string][int]$change.From }
      $revert.Add("Set-MpPreference -$($change.Name) $old")
    }
  }
  if ($defTask -and $defTask.State -ne 'Disabled') { $revert.Add("Enable-ScheduledTask -TaskPath '$defTaskPath' -TaskName '$defTaskName' | Out-Null") }
  foreach ($task in @($appraisers | Where-Object { $_.State -ne 'Disabled' })) { $revert.Add("Enable-ScheduledTask -TaskPath '$appraiserPath' -TaskName '$($task.TaskName)' | Out-Null") }
  if ($wuBefore -ne 1) {
    if ($null -eq $wuBefore) { $revert.Add("Remove-ItemProperty -Path '$wuKey' -Name ExcludeWUDriversInQualityUpdate") } else { $revert.Add("Set-ItemProperty -Path '$wuKey' -Name ExcludeWUDriversInQualityUpdate -Value $wuBefore -Type DWord") }
  }
  foreach ($q in $quietPolicies) {
    $qOld = $quietBefore["$($q[0])|$($q[1])"]
    if ($qOld -ne $q[2]) {
      if ($null -eq $qOld) { $revert.Add("Remove-ItemProperty -Path '$($q[0])' -Name '$($q[1])' -ErrorAction SilentlyContinue") } else { $revert.Add("Set-ItemProperty -Path '$($q[0])' -Name '$($q[1])' -Value $qOld -Type DWord") }
    }
  }
  if ($BackgroundThrottling -eq 'off' -and $throttleBefore -ne 1) {
    if ($null -eq $throttleBefore) { $revert.Add("Remove-ItemProperty -Path '$throttleKey' -Name PowerThrottlingOff -ErrorAction SilentlyContinue") } else { $revert.Add("Set-ItemProperty -Path '$throttleKey' -Name PowerThrottlingOff -Value $throttleBefore -Type DWord") }
  }
  if ($BackgroundThrottling -eq 'on' -and $null -ne $throttleBefore) { $revert.Add("New-ItemProperty -Path '$throttleKey' -Name PowerThrottlingOff -Value $throttleBefore -PropertyType DWord -Force | Out-Null") }
  if ($gearDiffers) {
    $revert.Add("powercfg /setacvalueindex SCHEME_CURRENT $gearSub $gearSet $($gearBefore[0])")
    $revert.Add("powercfg /setdcvalueindex SCHEME_CURRENT $gearSub $gearSet $($gearBefore[1])")
    $revert.Add('powercfg /setactive SCHEME_CURRENT')
  }
  if ($thermalDriver -and $thermalDriver.StartMode -ne 'Disabled') {
    $modeName = [string]$thermalDriver.StartMode
    if ($startWord.ContainsKey($modeName)) { $revert.Add('sc.exe config SurfaceThermalPolicy start= ' + $startWord[$modeName] + '   # then restart Windows') }
  }
  if ($null -ne $netBefore -and $netBefore -ne 0) {
    $revert.Add('# Network while asleep (battery)')
    $revert.Add("powercfg /setdcvalueindex SCHEME_CURRENT $subNoneGuid $netStandbyGuid $netBefore")
    $revert.Add('powercfg /setactive SCHEME_CURRENT')
  }
  if ($RefreshSwitch -eq 'on' -and $needRefresh) {
    $revert.Add('# Refresh-rate task (removing it leaves the refresh rate as it is at that moment; Settings > System > Display > Advanced display sets it by hand)')
    $revert.Add("Unregister-ScheduledTask -TaskName '$refreshTask' -Confirm:`$false; Remove-Item -LiteralPath '$refreshFile' -Force")
    if ($refreshTaskNow) { $revert.Add("# before this run the task was registered as: $([string]$refreshTaskNow.Description)") }
  }
  if ($RefreshSwitch -eq 'off' -and ($refreshTaskNow -or $refreshInstalled)) { $revert.Add("# Refresh-rate task removed by this run; to get it back set `$RefreshSwitch = 'on' at the top of the rebuild and run it again") }
  if ($psrChanges.Count -gt 0) {
    $revert.Add('# Panel self-refresh (Intel graphics driver values; restart Windows afterwards)')
    foreach ($change in $psrChanges) {
      if ($null -eq $change.From) { $revert.Add("Remove-ItemProperty -Path '$psrKey' -Name $($change.Name)") } else { $revert.Add("Set-ItemProperty -Path '$psrKey' -Name $($change.Name) -Value $([int]$change.From) -Type DWord") }
    }
  }
  if ($BtStandby -eq 'on' -and ($needBt -or $btArmedNow.Count -gt 0 -or ($null -ne $btTimersNow -and $btTimersNow -ne 0))) {
    $revert.Add("# Asleep means asleep (bt-standby): to remove it completely, set `$BtStandby = 'off' at the top of the rebuild and run it again (that also turns Bluetooth on)")
    foreach ($device in $btArmedNow) { $revert.Add("powercfg /deviceenablewake `"$device`"") }
    if ($null -ne $btTimersNow -and $btTimersNow -ne 0) {
      $revert.Add("powercfg /setdcvalueindex SCHEME_CURRENT SUB_SLEEP RTCWAKE $btTimersNow")
      $revert.Add('powercfg /setactive SCHEME_CURRENT')
    }
    if ($needBt -and $btFilesFound.Count -gt 0) {
      $btOld = Join-Path $bakDir "bt-standby-before-$stamp"
      New-Item -ItemType Directory -Path $btOld -Force | Out-Null
      foreach ($name in $btFilesFound) { Copy-Item -LiteralPath (Join-Path $btDir $name) -Destination $btOld -Force }
      if (@(Get-ChildItem -LiteralPath $btOld -File).Count -eq $btFilesFound.Count) { Write-Ok "Previous bt-standby script(s) saved to $btOld" } else { Write-Bad 'Could not back up the installed bt-standby scripts. Nothing changed'; throw 'stop' }
      $revert.Add("# the bt-standby scripts from before this run are in $btOld")
    }
  }
  if ($BtStandby -eq 'off' -and ($btTasksFound.Count -gt 0 -or (Test-Path -LiteralPath $btDir))) { $revert.Add("# bt-standby removed by this run; to get it back set `$BtStandby = 'on' at the top of the rebuild and run it again") }
  if ($WifiPowerSaving -eq 'max' -and $null -ne $wifiBefore -and $wifiBefore -ne 3) {
    $revert.Add('# Wi-Fi power saving on battery')
    $revert.Add("powercfg /setdcvalueindex SCHEME_CURRENT $wifiSub $wifiSet $wifiBefore")
    $revert.Add('powercfg /setactive SCHEME_CURRENT')
  }
  if ($browserTodo.Count -gt 0) {
    $revert.Add("# Browser switch: step 14 saves each value from before this run in $browserUndoFile (one line per shortcut or command)")
    $revert.Add("# to take the switch out everywhere: set `$BrowserSwitch = 'off' at the top of the rebuild and run it again; to put it in: 'on'")
  }
  $revert.Add("# Full plan restore if ever needed: powercfg /import `"$powFile`" then powercfg /setactive with the GUID it prints")
  $revertFile = Join-Path $bakDir "rebuild-revert-$stamp.txt"
  Set-Content -LiteralPath $revertFile -Value $revert.ToArray() -Encoding UTF8
  if (Test-Path -LiteralPath $revertFile) { Write-Ok "Undo commands saved to $revertFile" } else { Write-Bad 'Could not write the revert file. Nothing changed'; throw 'stop' }

  Write-Head "3. Power plan (plugged in $PluggedProfile + battery $BatteryProfile)"
  Write-Inf 'Processor settings of the Balanced plan; with both power modes on Recommended these are exactly what the CPU runs with'
  if ($planChanges.Count -gt 0) {
    $planApplied = $true
    foreach ($change in $planChanges) {
      $exit = Set-PlanValue $change.Side $change.Alias $change.To
      if ($exit -ne 0) { throw "powercfg refused $($change.Alias) $($change.Side) (exit $exit)" }
    }
    & powercfg /setactive SCHEME_CURRENT | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "powercfg /setactive failed (exit $LASTEXITCODE)" }
    Write-Inf "$($planChanges.Count) value(s) written and plan re-activated"
  }
  $mismatch = 0
  foreach ($alias in @($acTarget.Keys)) {
    $after = Get-PlanSetting $alias
    if ($null -eq $after) { Write-Bad "Could not re-read $alias"; $mismatch++; continue }
    $wantDc = if ($dcTarget.Contains($alias)) { $dcTarget[$alias] } else { $before[$alias].Dc }
    $dcOk = ($after.Dc -eq $wantDc)
    $boostWord = ''
    if (-not $dcOk -and ($alias -eq 'PERFEPP1' -or $alias -eq 'PERFEPP')) {
      $boostSeen = Get-BoostReading $alias ([int]$wantDc) $after
      $after = $boostSeen.After
      if ($boostSeen.Ok) { $dcOk = $true; $boostWord = $boostSeen.Word }
    }
    $line = '{0,-18} plugged in {1}, battery {2}. {3}' -f $alias, (Format-PlanValue $alias $after.Ac), (Format-PlanValue $alias $after.Dc), $planInfo[$alias]
    if ($after.Ac -eq $acTarget[$alias] -and $dcOk) { Write-Ok ($line + $boostWord) } else { Write-Bad "$line (expected plugged in $($acTarget[$alias]), battery $wantDc)"; $mismatch++ }
  }
  if ($mismatch -gt 0) { throw "$mismatch plan read-back mismatch(es)" }
  $planApplied = $false
} catch {
  if ($_.Exception.Message -ne 'stop') { Write-Bad "Error: $($_.Exception.Message)" }
  if ($planApplied) {
    Write-Wrn 'Restoring the previous plan values...'
    foreach ($change in $planChanges) { Set-PlanValue $change.Side $change.Alias $change.From | Out-Null }
    & powercfg /setactive SCHEME_CURRENT | Out-Null
    $restored = @($planChanges | Where-Object { $chk = Get-PlanSetting $_.Alias; $chk -and $(if ($_.Side -eq 'AC') { $chk.Ac } else { $chk.Dc }) -eq $_.From })
    if ($restored.Count -eq $planChanges.Count) { Write-Ok 'Previous plan values restored' } else { Write-Bad "Automatic restore did not read back. Paste the power plan lines from $revertFile" }
  }
  Write-Wrn 'Stopped before chassiscap, Defender and the other parts; nothing else was changed'
  $revertFile = "STOPPED|$revertFile"
}

if (-not $revertFile.StartsWith('STOPPED|')) {
  Write-Head '4. chassiscap v3.6'
  Write-Inf 'Governor: holds tz04 at 48 to 49 C by trimming clock speed so the controller''s 400 MHz clamp at 50 C never fires; idle below 46 C. On battery it also lowers both EPP values to 40 while a sustained load runs (boost: one process at 0.85 of a thread, 1.6 threads on the P-cores, 3 threads in all, or one CPU 85% busy), then puts the profile values back. New in v3.6: it steps in earlier on a slow climb (from 47.0 C when 90 s ahead reaches 49.5 C)'
  try {
    if ($needInstall) {
      if ($ccTask) { Stop-ScheduledTask -TaskName chassiscap -ErrorAction SilentlyContinue; Start-Sleep -Seconds 2 }
      New-Item -Path $ccFolder -ItemType Directory -Force | Out-Null
      & icacls $ccFolder /inheritance:r /grant:r '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-32-545:(OI)(CI)RX' | Out-Null
      if ($LASTEXITCODE -ne 0) { throw "icacls failed (exit $LASTEXITCODE)" }
      Set-Content -Path $ccFile -Value $governorText -Encoding UTF8
      if ((Get-TextHash ([IO.File]::ReadAllText($ccFile))) -ne $governorHash) { throw 'chassiscap.ps1 did not read back identical after writing' }
      Write-Ok 'chassiscap.ps1 written and read back identical (SHA-256)'
      & powershell -NoProfile -ExecutionPolicy Bypass -File $ccFile -SelfTest | ForEach-Object { Write-Host "      $_" }
      if ($LASTEXITCODE -ne 0) {
        Write-Bad 'chassiscap self-test failed'
        if ($installedHash) {
          Copy-Item -LiteralPath (Join-Path $bakDir "chassiscap-before-$stamp.ps1") -Destination $ccFile -Force
          if ($ccTask) { Start-ScheduledTask -TaskName chassiscap -ErrorAction SilentlyContinue }
          Write-Wrn 'Previous chassiscap.ps1 put back and its task restarted'
        }
        throw 'stop'
      }
      Write-Ok 'chassiscap self-test passed (sensors, write + read-back of all four levers and of both battery EPP values)'
      $action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$ccFile`""
      $principal = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
      $options = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -ExecutionTimeLimit ([TimeSpan]::Zero) -RestartCount 999 -RestartInterval (New-TimeSpan -Minutes 1) -MultipleInstances IgnoreNew
      $atBoot = New-ScheduledTaskTrigger -AtStartup
      $watchdog = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) -RepetitionInterval (New-TimeSpan -Minutes 5)
      Register-ScheduledTask -TaskName 'chassiscap' -Action $action -Trigger @($atBoot, $watchdog) -Principal $principal -Settings $options -Force | Out-Null
      $needStart = $true
    }
    elseif ($needAcl) {
      & icacls $ccFolder /inheritance:r /grant:r '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-32-545:(OI)(CI)RX' | Out-Null
      if ($LASTEXITCODE -ne 0) { throw "icacls failed (exit $LASTEXITCODE)" }
    }
    if (-not $needStart) {
      $lastStart = @(Get-Content -LiteralPath $ccLog -ErrorAction SilentlyContinue | Where-Object { $_ -match 'start v3\.6' } | Select-Object -Last 1)
      if ($lastStart.Count -gt 0) { Write-Inf "Governor left running; last start: $($lastStart[0])" }
    }
    if ($needStart) {
      $startedAt = Get-Date
      Start-ScheduledTask -TaskName chassiscap
      $startLine = Wait-GovernorStart $ccLog $startedAt
      if ($startLine) { Write-Ok "Governor started: $startLine" } else { Write-Bad 'No "start v3.6" log line within 40 s of starting the task. Last log lines:'; Get-Content -LiteralPath $ccLog -Tail 3 -ErrorAction SilentlyContinue | ForEach-Object { Write-Host "      $_" } }
    }
    $ccTask = Get-ScheduledTask -TaskName chassiscap -ErrorAction SilentlyContinue
    $taskProblems = @(Get-TaskProblems $ccTask $ccFile)
    if ($taskProblems.Count -eq 0) { Write-Ok 'Task: SYSTEM, at startup + 5-minute watchdog, restarts 999 x 1 min, one instance, runs on battery' } else { Write-Bad "Task: $($taskProblems -join '; ')" }
    if ($ccTask -and $ccTask.State -eq 'Running') { Write-Ok 'Task is running' } else { Write-Bad "Task state is $(if ($ccTask) { $ccTask.State } else { 'missing' })" }
    if ((Get-TextHash ([IO.File]::ReadAllText($ccFile))) -eq $governorHash) { Write-Ok 'Installed chassiscap.ps1 is v3.6 (SHA-256 match)' } else { Write-Bad 'Installed chassiscap.ps1 does not match v3.6' }
    if (Test-FolderLocked $ccFolder) { Write-Ok 'Folder writable only by SYSTEM and administrators' } else { Write-Bad 'chassiscap folder is writable by ordinary users' }
    $leftovers = @(Get-LeverLeftovers)
    if ($leftovers.Count -gt 0 -and (Test-GovernorBusy $ccLog)) { Write-Inf "Speed cap in place because chassiscap is throttling now (chassis hot): $($leftovers -join '; ')" }
    elseif ($leftovers.Count -gt 0) {
      Write-Wrn "Leftover speed cap while chassiscap is idle: $($leftovers -join '; '). Restarting the governor once so it resets its levers"
      $restartAt = Get-Date
      Stop-ScheduledTask -TaskName chassiscap -ErrorAction SilentlyContinue; Start-Sleep -Seconds 2
      Start-ScheduledTask -TaskName chassiscap
      [void](Wait-GovernorStart $ccLog $restartAt)
      $leftovers = @(Get-LeverLeftovers)
      if ($leftovers.Count -eq 0) { Write-Ok 'Leftover cap cleared by the governor restart' } else { Write-Bad "Cap still stored after the restart: $($leftovers -join '; ')" }
    }
    else { Write-Ok 'No speed cap stored anywhere (frequency caps 0, max processor state 100)' }
  } catch {
    if ($_.Exception.Message -ne 'stop') { Write-Bad "chassiscap: $($_.Exception.Message)" }
  }

  Write-Head '5. ThrottleStop (check only)'
  Write-Inf 'ThrottleStop lifts the power limits to 100 W at sign-in; chassiscap, not the limits, decides sustained power'
  $tsTask = Get-ScheduledTask -TaskName ThrottleStop -ErrorAction SilentlyContinue
  if (-not $tsTask) { Write-Bad 'No scheduled task named ThrottleStop: recreate autostart from ThrottleStop (Options) so it starts at sign-in' }
  elseif ($tsTask.State -eq 'Disabled' -or @($tsTask.Triggers | Where-Object { $_.Enabled }).Count -eq 0) { Write-Bad "ThrottleStop autostart is off (task state $($tsTask.State))" }
  else {
    $tsExe = [Environment]::ExpandEnvironmentVariables([string](@($tsTask.Actions)[0].Execute)).Trim('"')
    if ($tsExe -and (Test-Path -LiteralPath $tsExe)) { Write-Ok "ThrottleStop autostart is on ($tsExe)" } else { Write-Wrn "ThrottleStop autostart is on, but its program path could not be confirmed: '$tsExe'" }
  }
  if (Get-Process -Name ThrottleStop -ErrorAction SilentlyContinue) { Write-Ok 'ThrottleStop is running' } else { Write-Wrn 'ThrottleStop is not running now (it starts at sign-in); the Surface is on its own lower power limits until it does' }
  $hvci = (Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity' -ErrorAction SilentlyContinue).Enabled
  if ($hvci -eq 1) { Write-Wrn 'Memory integrity is ON: ThrottleStop needs it off (Windows Security > Device security > Core isolation)' } else { Write-Ok 'Memory integrity is off (needed for ThrottleStop)' }
  Write-Inf 'Keep in ThrottleStop: PL1 / PL2 100 W, MMIO lock on, PROCHOT Offset 0, Speed Shift unticked'

  Write-Head '6. Defender'
  Write-Inf 'Real-time protection stays on; scheduled and catch-up scans are off, so Defender never starts a scheduled scan on its own; scans you start run uncapped at low priority'
  if ($mp) {
    foreach ($change in $mpChanges) {
      try { $mpSplat = @{}; $mpSplat[$change.Name] = $change.To; Set-MpPreference @mpSplat } catch { Write-Wrn "Defender refused $($change.Name): $($_.Exception.Message)" }
    }
    try {
      $mpNow = Get-MpPreference
      $mpWrong = @()
      foreach ($name in @($mpTarget.Keys)) {
        if ($null -eq $mpNow.PSObject.Properties[$name]) { continue }
        $isMatch = if ($mpTarget[$name] -is [bool]) { [bool]$mpNow.$name -eq $mpTarget[$name] } else { [int]$mpNow.$name -eq [int]$mpTarget[$name] }
        if (-not $isMatch) { $mpWrong += "$name = $($mpNow.$name) (want $($mpTarget[$name]))" }
      }
      if ($mpWrong.Count -eq 0) { Write-Ok 'Protection on; scheduled and catch-up scans off; no CPU cap (Windows defaults), low priority' }
      else {
        $tamper = $null; try { $tamper = (Get-MpComputerStatus).IsTamperProtected } catch { }
        if ($tamper) { Write-Wrn "Not applied: $($mpWrong -join '; '). Tamper Protection blocks these: turn it off in Windows Security, paste again, then turn it back on" } else { Write-Bad "Not applied: $($mpWrong -join '; ')" }
      }
      $exclusions = @(@($mpNow.ExclusionPath) + @($mpNow.ExclusionProcess) + @($mpNow.ExclusionExtension) | Where-Object { $_ })
      if ($exclusions.Count -eq 0) { Write-Inf 'No Defender exclusions' } else { Write-Inf "Defender exclusions (yours, intentional, left alone): $($exclusions -join ', ')" }
      if ([int]$mpNow.MAPSReporting -eq 0) { Write-Wrn 'Cloud protection is off (MAPSReporting 0); turn it on in Windows Security' }
      try { if ((Get-MpComputerStatus).IsTamperProtected) { Write-Ok 'Tamper Protection is on' } else { Write-Wrn 'Tamper Protection is off; turn it back on in Windows Security' } } catch { Write-Inf 'Tamper Protection state could not be read' }
    } catch { Write-Wrn "Defender read-back failed: $($_.Exception.Message)" }
  }
  else { Write-Wrn 'Defender part skipped (settings could not be read)' }
  if ($defTask) {
    if ($defTask.State -ne 'Disabled') { try { Disable-ScheduledTask -TaskPath $defTaskPath -TaskName $defTaskName -ErrorAction Stop | Out-Null } catch { Write-Wrn "Scheduled-scan task could not be disabled: $($_.Exception.Message)" } }
    $defState = (Get-ScheduledTask -TaskPath $defTaskPath -TaskName $defTaskName).State
    if ($defState -eq 'Disabled') { Write-Ok 'Defender scheduled-scan task is disabled' } else { Write-Wrn "Defender scheduled-scan task is $defState" }
  }
  else { Write-Inf 'Defender scheduled-scan task not found on this build' }

  Write-Head '7. Drivers, updates and telemetry'
  Write-Inf "Windows Update may not replace drivers and is $(if ($UpdateMode -eq 'notify') { 'notify-only (waits for you before downloading or installing)' } else { 'manual (automatic updates off)' }); SurfaceThermalPolicy (switches half the cores off near 50 C) stays off; telemetry minimum, appraiser off"
  try {
    if ($wuBefore -ne 1) {
      if (-not (Test-Path -Path $wuKey)) { New-Item -Path $wuKey -Force | Out-Null }
      New-ItemProperty -Path $wuKey -Name ExcludeWUDriversInQualityUpdate -Value 1 -PropertyType DWord -Force | Out-Null
    }
    if ((Get-ItemProperty -Path $wuKey -ErrorAction SilentlyContinue).ExcludeWUDriversInQualityUpdate -eq 1) { Write-Ok 'Windows Update driver exclusion is set' } else { Write-Bad 'Windows Update driver exclusion did not read back' }
  } catch { Write-Bad "Windows Update driver exclusion: $($_.Exception.Message)" }
  try {
    foreach ($q in $quietPolicies) {
      $qNow = (Get-ItemProperty -Path $q[0] -Name $q[1] -ErrorAction SilentlyContinue).($q[1])
      if ($qNow -ne $q[2]) {
        if (-not (Test-Path -Path $q[0])) { New-Item -Path $q[0] -Force | Out-Null }
        New-ItemProperty -Path $q[0] -Name $q[1] -Value $q[2] -PropertyType DWord -Force | Out-Null
      }
      $qRead = (Get-ItemProperty -Path $q[0] -Name $q[1] -ErrorAction SilentlyContinue).($q[1])
      if ($qRead -eq $q[2]) { Write-Ok "Quiet updates: $($q[3]) ($($q[1]) = $qRead)" } else { Write-Bad "Quiet updates: $($q[1]) read back '$qRead', wanted $($q[2])" }
    }
  } catch { Write-Bad "Quiet updates: $($_.Exception.Message)" }
  try {
    $throttleNow = (Get-ItemProperty -Path $throttleKey -Name PowerThrottlingOff -ErrorAction SilentlyContinue).PowerThrottlingOff
    if ($BackgroundThrottling -eq 'off') {
      if ($throttleNow -ne 1) {
        if (-not (Test-Path -Path $throttleKey)) { New-Item -Path $throttleKey -Force | Out-Null }
        New-ItemProperty -Path $throttleKey -Name PowerThrottlingOff -Value 1 -PropertyType DWord -Force | Out-Null
      }
      $throttleRead = (Get-ItemProperty -Path $throttleKey -Name PowerThrottlingOff -ErrorAction SilentlyContinue).PowerThrottlingOff
      if ($throttleRead -ne 1) { Write-Bad "Background throttling: PowerThrottlingOff read back '$throttleRead', wanted 1" }
      elseif ($throttleNow -eq 1) { Write-Ok 'Windows background throttling (EcoQoS) is off (PowerThrottlingOff = 1)' }
      else { Write-Ok 'Windows background throttling (EcoQoS) switched off (PowerThrottlingOff = 1). RESTART for it to take effect' }
    } else {
      if ($null -ne $throttleNow) { Remove-ItemProperty -Path $throttleKey -Name PowerThrottlingOff -ErrorAction Stop }
      $throttleRead = (Get-ItemProperty -Path $throttleKey -Name PowerThrottlingOff -ErrorAction SilentlyContinue).PowerThrottlingOff
      if ($null -ne $throttleRead) { Write-Bad "Background throttling: PowerThrottlingOff is still '$throttleRead'" }
      elseif ($null -eq $throttleNow) { Write-Ok 'Windows background throttling is on (Windows default)' }
      else { Write-Ok 'Windows background throttling back on (Windows default). RESTART for it to take effect' }
    }
  } catch { Write-Bad "Background throttling: $($_.Exception.Message)" }
  try {
    if ($null -eq $gearBefore) { Write-Inf 'Surface fan gear: not readable, left alone' }
    else {
      if ($gearDiffers) {
        & powercfg /setacvalueindex SCHEME_CURRENT $gearSub $gearSet $gearAcWant | Out-Null
        & powercfg /setdcvalueindex SCHEME_CURRENT $gearSub $gearSet $gearDcWant | Out-Null
        & powercfg /setactive SCHEME_CURRENT | Out-Null
      }
      $gearRead = Get-FanGear
      if ($null -ne $gearRead -and $gearRead[0] -eq $gearAcWant -and $gearRead[1] -eq $gearDcWant) { Write-Ok "Surface fan gear: $FanGear (plugged in $($gearRead[0]), battery $($gearRead[1]))" }
      else { Write-Bad "Surface fan gear did not read back (wanted plugged in $gearAcWant, battery $gearDcWant)" }
    }
  } catch { Write-Bad "Surface fan gear: $($_.Exception.Message)" }
  $searchNow = (Get-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching' -ErrorAction SilentlyContinue).SearchOrderConfig
  if ($searchNow -eq 0) { Write-Wrn 'Plug-and-play driver lookup is OFF (SearchOrderConfig 0); I keep it on' } else { Write-Ok "Plug-and-play driver lookup is on (SearchOrderConfig '$searchNow')" }
  if (-not $thermalDriver) { Write-Inf 'SurfaceThermalPolicy driver not found' }
  else {
    if ($thermalDriver.StartMode -ne 'Disabled') {
      & sc.exe config SurfaceThermalPolicy start= disabled | Out-Null
      if ($LASTEXITCODE -ne 0) { Write-Bad "sc.exe could not disable SurfaceThermalPolicy (exit $LASTEXITCODE)" }
    }
    $thermalNow = Get-CimInstance Win32_SystemDriver -Filter "Name='SurfaceThermalPolicy'" -ErrorAction SilentlyContinue
    if ($thermalNow.StartMode -eq 'Disabled') {
      if ($thermalDriver.StartMode -ne 'Disabled') { Write-Wrn 'SurfaceThermalPolicy set to disabled; restart Windows so it unloads' }
      elseif ($thermalNow.State -eq 'Running') { Write-Wrn 'SurfaceThermalPolicy is disabled but still loaded; restart Windows' }
      else { Write-Ok 'SurfaceThermalPolicy driver is disabled and not loaded' }
    }
    else { Write-Bad "SurfaceThermalPolicy start mode is $($thermalNow.StartMode)" }
  }
  if ($appraisers.Count -eq 0) { Write-Inf 'Compatibility Appraiser task not present on this build' }
  foreach ($task in $appraisers) {
    if ($task.State -ne 'Disabled') { try { Disable-ScheduledTask -TaskPath $appraiserPath -TaskName $task.TaskName -ErrorAction Stop | Out-Null } catch { Write-Wrn "$($task.TaskName) could not be disabled: $($_.Exception.Message)"; continue } }
    $state = (Get-ScheduledTask -TaskPath $appraiserPath -TaskName $task.TaskName).State
    if ($state -eq 'Disabled') { Write-Ok "$($task.TaskName) is disabled" } else { Write-Wrn "$($task.TaskName) is $state" }
  }

  Write-Head '8. Network while asleep (battery)'
  Write-Inf 'On battery the SP9 drops Wi-Fi while asleep, so it does not wake up for downloads in the bag; messages arrive seconds after waking'
  if ($null -ne $netBefore) {
    $netOff = 0
    if ($netBefore -ne 0) { & powercfg /setdcvalueindex SCHEME_CURRENT $subNoneGuid $netStandbyGuid $netOff | Out-Null; & powercfg /setactive SCHEME_CURRENT | Out-Null }
    $netAfterHit = [regex]::Match((& powercfg /qh SCHEME_CURRENT $subNoneGuid $netStandbyGuid | Out-String), 'Current DC Power Setting Index:\s*0x([0-9a-fA-F]+)')
    if ($netAfterHit.Success -and [Convert]::ToInt32($netAfterHit.Groups[1].Value, 16) -eq 0) { Write-Ok 'Network while asleep on battery: off' } else { Write-Bad 'Network while asleep on battery did not read back as off' }
  }

  Write-Head '9. Power modes and console (check only)'
  $modeKey = Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes' -ErrorAction SilentlyContinue
  $acMode = [string]$modeKey.ActiveOverlayAcPowerScheme
  $dcMode = [string]$modeKey.ActiveOverlayDcPowerScheme
  if (-not $acMode -or $acMode -eq '00000000-0000-0000-0000-000000000000') { Write-Ok 'Plugged-in power mode: Recommended (the plan values in step 3 apply directly)' } else { Write-Wrn "Plugged-in power mode is not Recommended ($acMode): its own copies override the plan (Better performance forces eagerness 45 / 45). Settings > System > Power, while plugged in" }
  if (-not $dcMode -or $dcMode -eq '00000000-0000-0000-0000-000000000000') { Write-Ok 'Battery power mode: Recommended' } else { Write-Wrn "Battery power mode is not Recommended ($dcMode): Settings > System > Power, on battery" }
  $acp = (Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Nls\CodePage' -ErrorAction SilentlyContinue).ACP
  if ($acp -eq '65001') { Write-Wrn 'The UTF-8 beta option is ON; it breaks the console font. Turn it off in Region settings (Administrative > Change system locale)' } else { Write-Ok "UTF-8 beta option is off (code page $acp)" }

  Write-Head '10. Refresh rate by power source'
  try {
    if ($RefreshSwitch -eq 'off') {
      if ($refreshTaskNow) { Unregister-ScheduledTask -TaskName $refreshTask -Confirm:$false }
      if (Test-Path -LiteralPath $refreshFile) { Remove-Item -LiteralPath $refreshFile -Force }
      if ((Get-ScheduledTask -TaskName $refreshTask -ErrorAction SilentlyContinue) -or (Test-Path -LiteralPath $refreshFile)) { Write-Bad 'The refresh-rate task or its script could not be removed' }
      else { Write-Ok "Refresh-rate task: off, as `$RefreshSwitch says (not installed; the refresh rate stays as it is)" }
    }
    else {
      Write-Inf "The task sp9-refresh sets the built-in screen to $RefreshBattery Hz on battery and $RefreshPlugged Hz plugged in: at sign-in, within about 10 s of plugging in or unplugging, after every wake and at every unlock. It runs as $refreshUser without admin rights and touches nothing but the refresh rate; its log is $refreshDir\log.txt"
      $refreshFail = ''
      if ($needRefresh) {
        if (-not (Test-Path -LiteralPath $ccFolder)) { throw "$ccFolder does not exist" }
        New-Item -ItemType Directory -Path $refreshDir -Force | Out-Null
        & icacls.exe $refreshDir /grant ($refreshUser + ':(OI)(CI)M') | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "icacls could not make $refreshDir writable for $refreshUser (exit $LASTEXITCODE)" }
        Set-Content -LiteralPath $refreshFile -Value $refreshText -Encoding UTF8
        if ((Get-TextHash ([IO.File]::ReadAllText($refreshFile))) -ne $refreshHash) { throw 'sp9-refresh.ps1 did not read back identical after writing' }
        Write-Ok 'sp9-refresh.ps1 written and read back identical (SHA-256)'
        $firstLook = Get-RefreshReport
        if (-not $firstLook.Ok) { $refreshFail = "its script gave no report ($($firstLook.Text))" }
        elseif ($firstLook.Size -ne 220) { $refreshFail = "the display mode structure is $($firstLook.Size) bytes, not 220" }
        elseif (-not $firstLook.Panel) { $refreshFail = "the main screen is $($firstLook.Wide) x $($firstLook.High), not the built-in 2880 x 1920 panel, so the task cannot be tested now. Disconnect the external screen and run the rebuild again" }
        elseif ($firstLook.Source -eq 'unknown') { $refreshFail = 'Windows does not report the power source' }
        elseif ($firstLook.TestBattery -ne 0) { $refreshFail = "this screen does not offer $RefreshBattery Hz (test code $($firstLook.TestBattery)); change `$RefreshBattery at the top" }
        elseif ($firstLook.TestPlugged -ne 0) { $refreshFail = "this screen does not offer $RefreshPlugged Hz (test code $($firstLook.TestPlugged)); change `$RefreshPlugged at the top" }
        else {
          Write-Ok "Screen read: $($firstLook.Wide) x $($firstLook.High) at $($firstLook.Hz) Hz on $($firstLook.Source); it offers both $RefreshBattery Hz and $RefreshPlugged Hz"
          $variant = ''
          foreach ($headless in @($true, $false)) {
            $variantWord = 'hidden PowerShell window (may flash for a moment)'
            if ($headless) { $variantWord = 'no window (conhost --headless)' }
            $testLine = ''
            try { Register-RefreshTask $headless $refreshUser $refreshMark; $testLine = Test-RefreshTask } catch { $testLine = 'could not run: ' + [string]$_.Exception.Message }
            $testPart = $testLine.Split('|')
            $testGood = ($testPart.Count -ge 8) -and ($testPart[5] -eq 'ok') -and (($testPart[4] -match '^changes [1-9]') -or ([int]$RefreshBattery -eq [int]$RefreshPlugged))
            if (-not $testLine) { $testLine = 'no result within 60 s' }
            Write-Inf "Test through the task, ${variantWord}: $testLine"
            if ($testGood) { $variant = $variantWord; break }
          }
          if ($variant) { Write-Ok "Task test passed: started through the task, the script changed the refresh rate and left it at the rate for the current power source. Variant in use: $variant" }
          else { $refreshFail = 'the task did not change the refresh rate in its test (see the INFO lines above)' }
        }
        if ($refreshFail) {
          Unregister-ScheduledTask -TaskName $refreshTask -Confirm:$false -ErrorAction SilentlyContinue
          Remove-Item -LiteralPath $refreshFile -Force -ErrorAction SilentlyContinue
          Remove-Item -LiteralPath (Join-Path $refreshDir 'test.flag') -Force -ErrorAction SilentlyContinue
          Write-Bad "Refresh-rate task not installed: $refreshFail. The task and its script were removed again; nothing else is affected"
        }
      }
      if (-not $refreshFail) {
        $refreshTaskNow = Get-ScheduledTask -TaskName $refreshTask -ErrorAction SilentlyContinue
        $refreshProblems = @(Get-RefreshProblems $refreshTaskNow $refreshUser $refreshMark)
        if ($refreshProblems.Count -eq 0) { Write-Ok "Task: runs as $refreshUser without admin rights; 5 triggers (sign-in, unlock, power source change, wake from sleep, wake from hibernate); allowed on battery" } else { Write-Bad "Task: $($refreshProblems -join '; ')" }
        if ((Get-TextHash ([IO.File]::ReadAllText($refreshFile))) -eq $refreshHash) { Write-Ok 'Installed sp9-refresh.ps1 is v1 (SHA-256 match)' } else { Write-Bad 'Installed sp9-refresh.ps1 does not match v1' }
        $lastLook = Get-RefreshReport
        $nudged = $false
        if ($lastLook.Ok -and $lastLook.Panel -and $lastLook.Source -ne 'unknown' -and $lastLook.Hz -ne $lastLook.Want) {
          # The rate was changed by hand since the last power event: run the task once and look again.
          $nudged = $true
          Start-ScheduledTask -TaskName $refreshTask
          Start-Sleep -Seconds 15
          $lastLook = Get-RefreshReport
        }
        if (-not $lastLook.Ok) { Write-Bad "The installed script gave no report ($($lastLook.Text))" }
        elseif (-not $lastLook.Panel) { Write-Wrn "The main screen is $($lastLook.Wide) x $($lastLook.High), not the built-in 2880 x 1920 panel; the task leaves the refresh rate alone until the built-in screen is the main screen again" }
        elseif ($lastLook.Source -eq 'unknown') { Write-Wrn 'Windows does not report the power source right now, so the refresh rate could not be judged' }
        elseif ($lastLook.Hz -eq $lastLook.Want) { Write-Ok "Refresh rate now: $($lastLook.Hz) Hz on $($lastLook.Source), as set ($RefreshBattery Hz on battery, $RefreshPlugged Hz plugged in)$(if ($nudged) { '; it had been changed by hand and was set back just now' })" }
        else { Write-Bad "Refresh rate is $($lastLook.Hz) Hz on $($lastLook.Source); the task should have set $($lastLook.Want) Hz. Last run: $([string](Get-Content -LiteralPath (Join-Path $refreshDir 'last-run.txt') -TotalCount 1 -ErrorAction SilentlyContinue))" }
      }
    }
  } catch { Write-Bad "Refresh rate: $($_.Exception.Message)" }

  Write-Head '11. Panel self-refresh'
  try {
    if ($PanelSelfRefresh -ne 'on') { Write-Inf "Panel self-refresh: left as it is (`$PanelSelfRefresh is '$PanelSelfRefresh')" }
    elseif (-not $psrKey) { Write-Wrn 'Panel self-refresh: the Intel graphics registry key was not found or could not be read in pre-flight, so nothing was set' }
    else {
      Write-Inf 'Self-refresh lets the screen hold its picture while nothing changes, and with PSR2 only the changed part is sent, so the graphics side can rest. My readings of 3 Dec: battery with a blinking cursor 2.2 W with PSR2 off, 0.8 W with it on; plugged-in idle 1.8 W before, 0.9-1.5 W after'
      foreach ($change in $psrChanges) { Set-ItemProperty -Path $psrKey -Name $change.Name -Value 0 -Type DWord }
      $psrNow = Get-ItemProperty -Path $psrKey
      if ($null -ne $psrNow.PSR2Disable -and [int]$psrNow.PSR2Disable -eq 0 -and $null -ne $psrNow.PsrDisableInAc -and [int]$psrNow.PsrDisableInAc -eq 0) {
        if ($psrChanges.Count -gt 0) { Write-Wrn 'Panel self-refresh: PSR2 allowed (PSR2Disable 0) and self-refresh allowed on the charger (PsrDisableInAc 0); restart Windows so the graphics driver picks it up' }
        else { Write-Ok 'Panel self-refresh: PSR2 allowed (PSR2Disable 0) and self-refresh allowed on the charger (PsrDisableInAc 0)' }
      }
      else { Write-Bad "Panel self-refresh did not read back (PSR2Disable '$($psrNow.PSR2Disable)', PsrDisableInAc '$($psrNow.PsrDisableInAc)'; both should be 0)" }
    }
  } catch { Write-Bad "Panel self-refresh: $($_.Exception.Message)" }

  Write-Head "12. Asleep means asleep (bt-standby $btVersion)"
  try {
    if ($BtStandby -eq 'off') {
      if ($btTasksFound.Count -eq 0 -and -not (Test-Path -LiteralPath $btDir)) { Write-Ok "bt-standby: off, as `$BtStandby says (not installed)" }
      else {
        foreach ($name in $btTasksFound) { Stop-ScheduledTask -TaskName $name -ErrorAction SilentlyContinue; Unregister-ScheduledTask -TaskName $name -Confirm:$false }
        $btOnLine = ''
        foreach ($pair in @(@('bt-standby.ps1', 'on'), @('radio.ps1', 'logon'))) {
          $btScript = Join-Path $btDir $pair[0]
          if (-not $btOnLine -and (Test-Path -LiteralPath $btScript)) { $btOnLine = Invoke-BtMain $btScript $pair[1] }
        }
        if ($btOnLine -match 'radio now On') { Write-Ok "Bluetooth turned on ($btOnLine)" } else { Write-Wrn "Bluetooth could not be confirmed on ($btOnLine); turn it on in Quick Settings if it is off" }
        if (Test-Path -LiteralPath $btArmedFile) { foreach ($device in @(Get-Content -LiteralPath $btArmedFile)) { if ($device) { & powercfg /deviceenablewake "$device" | Out-Null; Write-Inf "Allowed to wake the Surface again: $device" } } }
        if ($null -ne $btTimersNow -and $btTimersNow -ne 1) { & powercfg /setdcvalueindex SCHEME_CURRENT SUB_SLEEP RTCWAKE 1 | Out-Null; & powercfg /setactive SCHEME_CURRENT | Out-Null }
        Remove-Item -LiteralPath $btDir -Recurse -Force -ErrorAction SilentlyContinue
        $btLeft = @($btKnownTasks | Where-Object { Get-ScheduledTask -TaskName $_ -ErrorAction SilentlyContinue })
        if ($btLeft.Count -eq 0 -and -not (Test-Path -LiteralPath $btDir)) { Write-Ok "bt-standby removed, as `$BtStandby says: no tasks, no folder; wake timers on battery now $(Get-BtWakeTimers) (1 = on, the Windows default)" }
        else { Write-Bad "bt-standby could not be removed completely (tasks left: $($btLeft -join ', '); folder still there: $(Test-Path -LiteralPath $btDir))" }
      }
    }
    else {
      Write-Inf "bt-standby ${btVersion}: the Bluetooth radio goes off the moment the screen goes off, so no Bluetooth key, mouse or pen can wake the Surface in the bag. The power button, or plugging in the charger, wakes it and turns Bluetooth back on; any other wake is sent back to standby. Since v8 the off command is also sent from inside Windows' screen-off signal, before the slower part runs. Pause it by creating the file $btUserDir\pause. Log: $btLog"
      $btFail = ''
      if ($needBt) {
        try {
          New-Item -ItemType Directory -Path $btUserDir -Force | Out-Null
          & icacls.exe $btUserDir /grant '*S-1-5-32-545:(OI)(CI)M' | Out-Null
          if ($LASTEXITCODE -ne 0) { throw "icacls could not make $btUserDir writable (exit $LASTEXITCODE)" }
          [void](Set-BtSearchFlag $SearchHostFix)
          # Try the new script from a side file first: one that does not start or fails its self-test never replaces the installed one.
          $btTryPath = Join-Path $btDir 'bt-standby.try.ps1'
          $btTry = ''
          try {
            Set-Content -LiteralPath $btTryPath -Value $btMainText -Encoding UTF8
            $btTry = Invoke-BtMain $btTryPath 'test'
          } finally { Remove-Item -LiteralPath $btTryPath -Force -ErrorAction SilentlyContinue }
          if ($btTry -notmatch $btTestGood) { throw "the new script did not pass its self-test before installing, so the installed one was left untouched. Its output: $btTry" }
          Write-Ok "New script passed its self-test from a side file before anything was replaced"
          foreach ($btFile in $btFiles) {
            $btPath = Join-Path $btDir $btFile.Name
            Set-Content -LiteralPath $btPath -Value $btFile.Text -Encoding UTF8
            if ((Get-TextHash ([IO.File]::ReadAllText($btPath))) -ne $btFile.Hash) { throw "$($btFile.Name) did not read back identical after writing" }
          }
          Write-Ok "bt-standby $btVersion script(s) written and read back identical (SHA-256)"
          $btTest = Invoke-BtMain (Join-Path $btDir $btMain) 'test'
          Write-Inf "Self-test: $btTest"
          if ($btTest -notmatch $btTestGood) { throw 'the self-test did not pass (see the Self-test line above)' }
          Write-Ok "Self-test passed: $btTestWord"
          if (Test-Path -LiteralPath (Join-Path $btUserDir 'pause')) { Write-Inf 'bt-standby is paused (the file user\pause exists), so the helper was not judged in the self-test' }
          elseif ($btTest -match 'helper from another thread: off sent in \d+ ms, radio then Off') { Write-Ok 'Helper works: "off" sent from another thread, as the screen-off signal sends it, switched the radio off' }
          else { Write-Wrn 'Helper: "off" sent from another thread did not switch the radio off in the self-test. The watcher still switches Bluetooth off the way v5 did (that code runs after the helper), only later. Open an issue on GitHub with this output' }
          if ($btTest -notmatch 'back on: \w+, radio now On') { Write-Wrn 'After the helper test Bluetooth was not confirmed on; if it is off, turn it on in Quick Settings' }
          # The old watcher must not run beside the new one. From here to the start of the new watcher nothing guards the radio.
          foreach ($name in $btTasksFound) { Stop-ScheduledTask -TaskName $name -ErrorAction SilentlyContinue }
          Start-Sleep -Seconds 2
          foreach ($spec in $btTasks) {
            $btRunWord = ''
            foreach ($run in @($spec.Runs)) {
              Register-BtTask $spec $run $btUser
              if (-not $spec.Stamp) { $btRunWord = [string]$run.Word; break }
              if (Test-BtStamp $spec.Name $btStamp) { $btRunWord = [string]$run.Word; break }
              Write-Inf "Task $($spec.Name), $($run.Word): it did not stamp $btStamp within 10 s"
            }
            if (-not $btRunWord) { throw "task $($spec.Name) did not pass its test" }
            if ($spec.Stamp) { Write-Ok "Task $($spec.Name) test passed: started through the task, it stamped the unlock file. Variant in use: $btRunWord" }
          }
          $btSince = Get-Date
          Start-ScheduledTask -TaskName 'bt-standby-watch'
          $btStart = Wait-BtWatcher $btSince
          if (-not $btStart) { throw 'the watcher did not start through its task within 30 s' }
          Write-Ok "Watcher started through its task: $btStart"
          # Only now, with the new version running, remove what another version left behind.
          $btNames = @($btTasks | ForEach-Object { [string]$_.Name }); $btKeep = @($btFiles | ForEach-Object { [string]$_.Name })
          foreach ($name in @($btKnownTasks | Where-Object { $btNames -notcontains $_ })) {
            if (Get-ScheduledTask -TaskName $name -ErrorAction SilentlyContinue) { Unregister-ScheduledTask -TaskName $name -Confirm:$false; Write-Inf "Removed task $name of another bt-standby version" }
          }
          foreach ($name in @($btKnownFiles | Where-Object { $btKeep -notcontains $_ })) { Remove-Item -LiteralPath (Join-Path $btDir $name) -Force -ErrorAction SilentlyContinue }
          foreach ($name in $btStale) { Remove-Item -LiteralPath (Join-Path $btUserDir $name) -Force -ErrorAction SilentlyContinue }
        } catch {
          $btFail = [string]$_.Exception.Message
          # Whatever watcher task is registered at this point (old or new) is started again, so the bag stays protected.
          Start-ScheduledTask -TaskName 'bt-standby-watch' -ErrorAction SilentlyContinue
          Write-Bad "bt-standby $btVersion is not fully installed: $btFail. The watcher task that is registered was started again; nothing else is affected. Open an issue on GitHub with this output"
        }
      }
      if (-not $btFail) {
        $btProblems = @(Get-BtTaskProblems $btUser)
        if ($btProblems.Count -eq 0) { Write-Ok "Tasks: all $($btTasks.Count) registered for $btUser without admin rights and allowed on battery ($(@($btTasks | ForEach-Object { [string]$_.Name }) -join ', '))" } else { Write-Bad "Tasks: $($btProblems -join '; ')" }
        $btWrong = @($btFiles | Where-Object { $btPath = Join-Path $btDir $_.Name; -not (Test-Path -LiteralPath $btPath) -or (Get-TextHash ([IO.File]::ReadAllText($btPath))) -ne $_.Hash })
        if ($btWrong.Count -eq 0) { Write-Ok "Installed bt-standby script(s) are $btVersion (SHA-256 match)" } else { Write-Bad "Installed bt-standby script(s) do not match ${btVersion}: $(@($btWrong | ForEach-Object { [string]$_.Name }) -join ', ')" }
        $btWatch = Get-ScheduledTask -TaskName 'bt-standby-watch' -ErrorAction SilentlyContinue
        if ($btWatch -and [string]$btWatch.State -ne 'Running') {
          $btSince = Get-Date
          Start-ScheduledTask -TaskName 'bt-standby-watch'
          [void](Wait-BtWatcher $btSince)
          $btWatch = Get-ScheduledTask -TaskName 'bt-standby-watch' -ErrorAction SilentlyContinue
        }
        if ($btWatch -and [string]$btWatch.State -eq 'Running') { Write-Ok 'Watcher is running: Bluetooth goes off when the screen goes off' } else { Write-Bad 'The watcher is not running, so Bluetooth stays on while asleep' }
        if (Test-Path -LiteralPath (Join-Path $btUserDir 'pause')) { Write-Wrn "bt-standby is paused: the file $btUserDir\pause exists. Delete it to resume" }
        $btFlag = Set-BtSearchFlag $SearchHostFix
        if ($btFlag -ne $SearchHostFix) { Write-Bad "SearchHost step: the switch file did not read back as '$SearchHostFix' (it reads '$btFlag')" }
        elseif ($btFlag -eq 'on') { Write-Ok 'SearchHost step: on (the watcher restarts SearchHost 3 s after each unlock, or 20 s after the screen comes on)' }
        else { Write-Inf "SearchHost step: off (`$SearchHostFix at the top), so SearchHost is left alone and dwm can stay busy after a wake" }
      }
      if ($btArmedNow.Count -gt 0) {
        New-Item -ItemType Directory -Path $btDir -Force | Out-Null
        if (-not (Test-Path -LiteralPath $btArmedFile)) { Set-Content -LiteralPath $btArmedFile -Value $btArmedNow -Encoding UTF8 }
        foreach ($device in $btArmedNow) { & powercfg /devicedisablewake "$device" | Out-Null }
      }
      $btArmedAfter = @(Get-BtArmed)
      if ($btArmedAfter.Count -eq 0) { Write-Ok 'No device is allowed to wake the Surface (wake_armed: none)' }
      else { Write-Inf "Allowed to wake the Surface again: $($btArmedAfter -join ', '). A Bluetooth device gets this back each time it reconnects; it is harmless, because Bluetooth is off while asleep and any other wake is sent back" }
      if ($null -ne $btTimersNow) {
        if ($btTimersNow -ne 0) { & powercfg /setdcvalueindex SCHEME_CURRENT SUB_SLEEP RTCWAKE 0 | Out-Null; & powercfg /setactive SCHEME_CURRENT | Out-Null }
        if ((Get-BtWakeTimers) -eq 0) { Write-Ok 'Wake timers on battery: off' } else { Write-Bad 'Wake timers on battery did not read back as off' }
      }
    }
  } catch { Write-Bad "bt-standby: $($_.Exception.Message)" }

  Write-Head '13. Wi-Fi power saving (battery)'
  try {
    if ($WifiPowerSaving -ne 'max') { Write-Inf "Wi-Fi power saving on battery: left as it is (`$WifiPowerSaving is '$WifiPowerSaving'); it reads $(if ($null -eq $wifiBefore) { 'unknown' } else { $wifiBefore }) (0 = off, 1 = low, 2 = medium, 3 = maximum)" }
    elseif ($null -eq $wifiBefore) { Write-Wrn 'Wi-Fi power saving on battery could not be read in pre-flight, so nothing was set' }
    else {
      Write-Inf 'On battery the Wi-Fi adapter rests as deeply as it can between packets (maximum power saving; it was medium until 9 Dec). Plugged in is not touched'
      if ($wifiBefore -ne 3) { & powercfg /setdcvalueindex SCHEME_CURRENT $wifiSub $wifiSet 3 | Out-Null; & powercfg /setactive SCHEME_CURRENT | Out-Null }
      $wifiAfterHit = [regex]::Match((& powercfg /qh SCHEME_CURRENT $wifiSub $wifiSet | Out-String), 'Current DC Power Setting Index:\s*0x([0-9a-fA-F]+)')
      if ($wifiAfterHit.Success -and [Convert]::ToInt32($wifiAfterHit.Groups[1].Value, 16) -eq 3) { Write-Ok 'Wi-Fi power saving on battery: maximum (3)' } else { Write-Bad 'Wi-Fi power saving on battery did not read back as 3' }
    }
  } catch { Write-Bad "Wi-Fi power saving: $($_.Exception.Message)" }

  Write-Head '14. Browser switch (dwm graphics memory)'
  try {
    if ($BrowserSwitch -eq 'leave') { Write-Inf "Browser switch: left as it is (`$BrowserSwitch is 'leave')" }
    elseif (-not $browserSameUser) { Write-Wrn "Browser switch: skipped, because this admin window does not belong to the user at the desktop ($refreshUser). Sign in as that user, open PowerShell as administrator from there and run the rebuild again" }
    else {
      $browserWant = ($BrowserSwitch -eq 'on')
      Write-Inf "Each time a Chromium window closes, dwm keeps graphics memory that it gives back only when dwm restarts (9 Dec, per open and close: Thorium 42 MB, Chrome 70 to 75 MB, Thorium with the switch about 0). 'on' puts $browserFlag into every shortcut and command of the browsers in `$BrowserExes; 'off' takes it out. A browser that is open picks it up at its next start"
      $browserNow = @(Get-BrowserEntries)
      if ($browserNow.Count -eq 0) { Write-Inf 'Browser switch: no shortcut or command of a browser in $BrowserExes was found, so there is nothing to set' }
      else {
        $browserWork = @($browserNow | Where-Object { $_.Has -ne $browserWant })
        $browserDone = 0; $browserOdd = 0; $browserFailed = 0
        if ($browserWork.Count -gt 0) {
          $browserUndo = @($browserWork | ForEach-Object { if ($_.Kind -eq 'shortcut') { "shortcut | $($_.Where) | arguments were: $($_.Value)" } else { "registry | $($_.Where) | was: $($_.Value)" } })
          Set-Content -LiteralPath $browserUndoFile -Value $browserUndo -Encoding UTF8
          if (-not (Test-Path -LiteralPath $browserUndoFile)) { throw "the values from before could not be saved to $browserUndoFile, so nothing was changed" }
          Write-Ok "Values from before saved to $browserUndoFile"
        }
        foreach ($entry in $browserWork) {
          try {
            $browserNew = Get-BrowserNewValue $entry $browserWant
            if ($browserNew -eq [string]$entry.Value) { $browserOdd++; Write-Wrn "Browser switch: this command has a form the rebuild does not rewrite, so it was left alone: $($entry.Where) = $($entry.Value)"; continue }
            if (Set-BrowserEntry $entry $browserNew) { $browserDone++ } else { $browserFailed++; Write-Bad "Browser switch: did not read back as written: $($entry.Where)" }
          } catch { $browserFailed++; Write-Bad "Browser switch: $($entry.Where): $($_.Exception.Message)" }
        }
        $browserAfter = @(Get-BrowserEntries)
        $browserWrong = @($browserAfter | Where-Object { $_.Has -ne $browserWant })
        $browserWord = if ($browserWant) { 'have the switch' } else { 'are without the switch' }
        if ($browserWrong.Count -eq 0) { Write-Ok "Browser switch ${BrowserSwitch}: all $($browserAfter.Count) browser shortcut(s) and command(s) $browserWord (read back; $browserDone changed in this run)" }
        elseif ($browserFailed -eq 0 -and $browserWrong.Count -eq $browserOdd) { Write-Inf "Browser switch ${BrowserSwitch}: $($browserAfter.Count - $browserWrong.Count) of $($browserAfter.Count) $browserWord; the $browserOdd left alone are listed above" }
        else { Write-Bad "Browser switch ${BrowserSwitch}: $($browserWrong.Count) of $($browserAfter.Count) browser shortcut(s) and command(s) are not as wanted: $(@($browserWrong | Select-Object -First 4 | ForEach-Object { [string]$_.Where }) -join '; ')" }
      }
    }
  } catch { Write-Bad "Browser switch: $($_.Exception.Message)" }
}

$fails = @($lv | Where-Object { $_ -eq 'FAIL' }).Count
$warns = @($lv | Where-Object { $_ -eq 'WARN' }).Count
Write-Host ''
$revertShown = $revertFile -replace '^STOPPED\|', ''
if ($revertShown) { Write-Host "Undo commands for anything changed: $revertShown" -ForegroundColor Gray }
if ($fails -eq 0 -and $warns -eq 0) { Write-Host "RESULT: full rebuild done and verified (plugged in $PluggedProfile, battery $BatteryProfile)." -ForegroundColor Green }
elseif ($fails -eq 0) { Write-Host "RESULT: full rebuild done and verified (plugged in $PluggedProfile, battery $BatteryProfile); $warns warning(s) to read." -ForegroundColor Yellow }
else { Write-Host "RESULT: $fails failure(s), $warns warning(s). Open an issue on GitHub with this output." -ForegroundColor Red }
}
