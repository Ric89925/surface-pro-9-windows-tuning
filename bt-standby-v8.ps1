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
