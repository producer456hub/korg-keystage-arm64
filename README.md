# KORG Keystage 49 — Windows ARM64 Driver Fix

Fixes the KORG Keystage 49 (VID_0944 PID_0219) not appearing as a MIDI device in DAWs on Windows ARM64 (e.g. Snapdragon X, Surface Pro X).

## The Problem

The official KORG driver (`KORGUM64.SYS`) is x64-only and its INF has no `NTarm64` section. On Windows ARM64:

- Windows falls back to the generic USB Audio class driver (`wdma_usb.inf`)
- The class driver loads `usbaudio.sys` but never registers `wdmaud.drv` as the WDM MIDI port driver
- Result: the Keystage does **not appear as a MIDI device** in DAWs and audio applications

## What's Included

| File | Purpose |
|---|---|
| `KorgKeystageARM64.inf` | ARM64-aware INF referencing only Windows inbox drivers — for future use once Microsoft Attestation Signing is obtained |
| `fix_keystage_reg.ps1` | Registry fix script — the immediate working solution (no driver signing required) |

## Quick Fix (Recommended)

The registry script directly adds the missing `wdmaud.drv` MIDI port registration to the device's Device Parameters. No test signing or kernel driver required.

**Run as Administrator:**

```powershell
powershell -ExecutionPolicy Bypass -File fix_keystage_reg.ps1
```

Then restart the Windows Audio service (or reboot), unplug and replug the Keystage.

**Expected result in any DAW:**
```
MIDI Out: Keystage, MIDIOUT2 (Keystage)
MIDI In:  Keystage, MIDIIN2 (Keystage)
```

## What the Script Does

For `USB\VID_0944&PID_0219&MI_02` (MIDI interface):
```
Device Parameters\Drivers\SubClasses         = "midi"
Device Parameters\Drivers\midi\wdmaud.drv\Driver      = "wdmaud.drv"
Device Parameters\Drivers\midi\wdmaud.drv\Description = "KORG Keystage MIDI"
```

For `USB\VID_0944&PID_0219&MI_00` (Audio interface):
```
Device Parameters\Drivers\SubClasses              = "wave,midi,mixer,aux"
Device Parameters\Drivers\wave\wdmaud.drv\Driver      = "wdmaud.drv"
Device Parameters\Drivers\wave\wdmaud.drv\Description = "KORG Keystage Audio"
```

## The INF (Advanced)

`KorgKeystageARM64.inf` is a proper driver package that uses only Microsoft inbox drivers (`usbaudio.sys`, `wdmaud.drv`). It requires a signed catalog to install under Secure Boot.

To install it properly, submit to [Microsoft Hardware Dev Center](https://partner.microsoft.com/dashboard/hardware) for Attestation Signing, then:

```
pnputil /add-driver KorgKeystageARM64.inf /install
```

## Tested On

- Windows 11 ARM64 (Snapdragon)
- KORG Keystage 49 firmware (as shipped)
- Ableton Live, FL Studio, Reaper — all detect the device after fix

## Note on the Registry Fix Persistence

The registry entries written by `fix_keystage_reg.ps1` are tied to the device instance ID (`7&5E1D871&0&0002`). If you plug the Keystage into a different USB port, Windows may assign a new instance ID and the fix will need to be re-run.
