# Surface Pro 9 Windows tuning

Power, thermal and standby tuning for the **Surface Pro 9 (Intel i5-1235U)** on Windows 11, in
PowerShell. One script sets everything; a second, read-only script checks that it all
still holds.

| File | What it is |
|---|---|
| `full-rebuild-v1.30.ps1` | Sets everything below. It reads first, changes only what differs, and re-running it on a correct machine changes nothing. Carries chassiscap v3.6 and bt-standby v8 inside it. |
| `routine-check-v3.35.ps1` | Read-only check: plan values, governor and watcher hashes and logs, boosts, clamps, sleep, Wi-Fi, idle load. Prints PASS / WARN / FAIL. |
| `chassiscap-v3.6.ps1` | The thermal governor: the same text the rebuild installs and checks by SHA-256. |
| `bt-standby-v8.ps1` | The standby watcher: the same text the rebuild installs and checks by SHA-256. |

**Status: full rebuild v1.30 / routine check v3.35.** Both ran on the Surface on 10 Dec
2026: the rebuild found every setting already correct and ended "done and verified", and the
routine check passed with no warnings or failures ("everything is working"). chassiscap v3.6 and
bt-standby v8 had been running since the evening of 9 Dec. Every result below is from a dated run.

**Version numbers.** The repo starts at v1.30 because the numbers carry on from the builds I made
for my own Surface before publishing: the full rebuild before v1.30, the routine check before
v3.35, chassiscap before v3.6 and bt-standby before v8. Some of those builds were withdrawn. The
repo holds only the current versions.

## The problem: a 400 MHz clamp at 50 °C skin temperature

tz04 is the Surface Pro 9's skin (chassis) temperature sensor. At about 50 °C the embedded
controller pulls BD PROCHOT and the CPU drops to 400 MHz at once. All four clamps I logged came
at tz04 49.8 to 50.0 °C. Nothing in Windows or ThrottleStop switches it off: ThrottleStop's BD
PROCHOT box is locked and the Surface's UEFI config variable is write-protected. Surface's own
SurfaceThermalPolicy driver avoids the clamp by switching half the cores off as tz04 nears 50 °C.

**chassiscap** replaces that driver. It holds tz04 at 48 to 49 °C by moving the CPU frequency
cap, so the clamp never fires and no cores are switched off. The clamp itself is never touched.

- Two loops. Outer, per new tz04 reading: power target = learned holding power + gain x
  (setpoint - temperature predicted ahead). Inner, every poll: package power from the RAPL
  energy counter against that target, cap down or up in 100 / 300 MHz steps.
- Engage tests: at the band, predicted ahead, power well over the learned value, 45 s ahead,
  and (new in v3.6) a slow climb: from 47.0 °C when 90 s ahead reaches 49.5 °C.
- On battery it also boosts (eagerness 40 / 40) while a sustained load runs: one process at 0.85
  of a thread, the P-core CPUs carrying 1.6 threads, 3 threads in total, or one CPU 85 % busy.
- Runs as SYSTEM at boot, with a watchdog. Its Linux port in C is
  [capgovd](https://github.com/Ric89925/capgovd).

## What the full rebuild sets

- **Power plan, battery (v5.8, E-first):** eagerness P 60 / E 70 so light work runs at low
  clocks, core parking on, short threads prefer the E-cores, touch and pen lift both core types
  to at least 50 % for a moment, woken P-cores start at 50 %, and the fan runs before the CPU is slowed.
- **Power plan, plugged in (p3):** P-cores never parked, eagerness 20 / 20, long-running work
  starts on the E-cores, short bursts prefer the P-cores.
- **chassiscap v3.6** with its task, folder permissions and self-test (SHA-256 checked).
- **bt-standby v8, asleep means asleep:** Bluetooth goes off the moment the screen goes off, so
  a Bluetooth keyboard or mouse cannot wake the Surface in the bag. Only the power button or the
  charger wakes it; any other wake goes back to standby after 6 s unless you unlock (Windows'
  battery-drain safety wake excepted). A small compiled helper sends "off" from inside Windows'
  screen-off signal. It also restarts SearchHost after a wake (it can hold an endless animation
  that keeps dwm busy).
- **Refresh rate** by power source: 100 Hz on battery, 120 Hz plugged in.
- **Panel self-refresh (PSR2)** allowed on both power sources.
- **Wi-Fi power saving** on battery at maximum.
- Defender scheduled scans off, SurfaceThermalPolicy off, no network while asleep on battery,
  Windows background throttling off, Surface fan gear max, quiet updates (manual by default).
- **Checks only:** ThrottleStop autostart, power modes, Memory integrity.
- **Never touched:** battery protection, the 400 MHz clamp, ThrottleStop's own settings.

Every choice is a switch at the top of the rebuild (`$BatteryProfile`, `$PluggedProfile`,
`$BtStandby`, `$RefreshBattery`, `$WifiPowerSaving`, ...). Each run writes an
undo file.

## Measured results

All on the same Surface Pro 9 (i5-1235U), Windows 11.

| Date (2026) | Conditions | Result |
|---|---|---|
| Nov (recorded by 27 Nov) | Load runs up to the clamp | All four clamps at tz04 49.8 to 50.0 °C |
| 25 Nov | All-core load on battery, E-core parking limit 25 % | 49.2 W fell to 26.5 W |
| 25 Nov | Single thread, battery and plugged in | P-core 4323 to 4365 MHz at about 19 W; E-core 3259 to 3294 MHz at about 9.5 W |
| 26 Nov | 2 h recording; chassiscap v3.1 engaged once, on the charger | Held about 30 W at tz04 48.7 °C, no clamp; tz04 max 47.2 °C on battery |
| 27 Nov | Battery, 20 s scroll-and-tap rounds, same page and brightness | P-core eagerness 40 against 20: 2.34 W (20 %) less package power, felt the same |
| 29 Nov | Sleep, Bluetooth mouse off | 107 to 109 mW drain (about two weeks on 36.8 Wh) |
| 3 Dec | Battery, package power by refresh rate | 120 Hz 2.8 W, 100 Hz 2.2 W, 75 Hz 1.8 W |
| 3 Dec | Battery, blinking cursor | 2.2 W with PSR2 off, 0.8 W with it on |
| 5 to 7 Dec | Windows sleep study | 99.8 to 99.9 % hardware low-power time, about 0.1 W asleep |
| 9 Dec | bt-standby v8, five screen-offs | Helper sent "off" 18 to 131 ms after the screen-off signal each time |
| 9 Dec | chassiscap boost under the process rule, 102 min of use | 19 boosts, 437 s, about 7 % of the time (about 70 % under the old P-core level) |
| 10 Dec | Full rebuild v1.30, then routine check v3.35, on battery | Rebuild: all 26 plan values already correct, nothing changed. Check: every line PASS or INFO |
| 10 Dec | Routine check v3.35, 19 h since boot (incl. sleep and charging) | chassiscap v3.6: 87 battery boosts, 1,920 s (3 % of the time since boot); no clamp, no errors |
| 10 Dec | Routine check v3.35, bt-standby v8 since it started | Helper sent "off" at 12 of 12 screen-offs, at most 61 ms after the screen-off signal |
| 10 Dec | Routine check v3.35, on battery | Idle: package 2.0 W, all CPUs 3 % busy. Single thread on a P-core with chassiscap boost on: 4387 MHz |

Not measured yet:

- Whether v3.6's slow-climb test steps in early enough on a graphics-heavy load. The two clamps
  it was written for came 5 to 8 s after engaging at 48.7 to 49.0 °C, on 29 Nov and 7 Dec.
- The case bt-standby v8 was built for, an input wake within seconds of screen-off, has not
  happened under v8 yet.

## Install

Needs: a Surface Pro 9, Windows 11, an admin PowerShell, and
[ThrottleStop](https://www.techpowerup.com/download/techpowerup-throttlestop/) set to PL1 / PL2
100 W, MMIO lock on, PROCHOT Offset 0, Speed Shift unticked, starting at sign-in (the rebuild
only checks this). Memory integrity must be off for ThrottleStop.

1. Read the switches at the top of `full-rebuild-v1.30.ps1` and set them.
2. Open PowerShell as administrator, paste the whole file (it is one `& { ... }` block) and
   press Enter. Or run it as a file:
   `powershell -NoProfile -ExecutionPolicy Bypass -File .\full-rebuild-v1.30.ps1`
3. Restart (background throttling and PSR2 take effect after it).
4. Later, any time: run `routine-check-v3.35.ps1` the same way. It changes nothing.

If either ends with failures, open an issue with its output.

## Credits

- **[LeoDJ](https://gist.github.com/LeoDJ/eaab4bd9d3dd082eea5555a312046bb8)**: sending a wake back to standby with the screen-off message (`SC_MONITORPOWER`),
  used in bt-standby.
- **ThrottleStop** by Kevin Glynn: sets the power limits; not part of this repo.

## License

GPL-3.0, see [LICENSE](LICENSE).
