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
