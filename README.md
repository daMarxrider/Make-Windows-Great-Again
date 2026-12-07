# Make Windows Great Again

A PowerShell script that turns **Safe Mode with Networking** into a usable daily work environment by whitelisting the drivers and services you actually need.

## Background

At a previous job, the company laptops loaded the software stacks of two different operating departments at startup. With all of that running, the machines lagged so badly that they were barely usable.

Safe Mode with Networking skips almost all of it: Windows only loads the drivers and services listed under

```
HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot\Network
```

The catch is that Safe Mode also drops things you need for real work, such as sound, Bluetooth, external monitors and media keys. This script adds exactly those entries to the SafeBoot whitelist, so Windows boots lean but still has everything required for the job.

## What it whitelists

| Area | What gets added |
| --- | --- |
| Audio | Runs `SoundInSafeMode\GetSafeModeSound.BAT`, which adds the *Sound, video and game controllers* device class, `AudioEndpointBuilder`, `AudioSrv` and `MMCSS` |
| Bluetooth | All services matching `*bluetooth*` / `*bth*`, plus the device classes of all Bluetooth drivers |
| Hyper-V | All `Hyper-V` services and `HvHost` |
| Office | `sppsvc` (Software Protection, needed for Office licensing) |
| Monitors | The device classes of all *PnP monitor* drivers |
| Keyboard media keys | `hidserv` (Human Interface Device Service) |

Services are added as `Service` entries; driver device classes are added by their `ClassGuid`. Entries that already exist are skipped.

## Requirements

- Windows 7, 8.1, 10 or 11
- An elevated PowerShell (Run as administrator)
- `SetACL.exe` by Helge Klein for the audio step (see below)

## Setup

1. Clone or download this repository.
2. Download [SetACL](https://helgeklein.com/setacl/) and place the executables at:
   ```
   SoundInSafeMode\32-bit\SetACL.exe
   SoundInSafeMode\64-bit\SetACL.exe
   ```
   SetACL is freeware and is not included in this repository.
3. Open PowerShell as administrator in the repository folder and run:
   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass
   .\make_windows_great_again.ps1
   ```
4. Boot into Safe Mode with Networking, for example with:
   ```powershell
   bcdedit /set {current} safeboot network
   ```
   and reboot. To return to a normal boot:
   ```powershell
   bcdedit /deletevalue {current} safeboot
   ```

Sound only works in **Safe Mode with Networking**, not in plain Safe Mode, because all entries are written to the `Network` key.

## Customizing

Each block in the script follows the same pattern: collect services (`Get-Service`) or signed drivers (`Win32_PnPSignedDriver`) by name, then create a key for each under the `SafeBoot\Network` path. To whitelist something else, copy a block and change the filter.

## Undoing changes

The script only creates registry keys. To remove an entry, delete the corresponding key under `HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot\Network`. Back up that key before running the script if you want an easy way back:

```powershell
reg export HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot safeboot-backup.reg
```

## Warning

This modifies the boot configuration and the registry. Safe Mode is not meant to be a daily driver: security software, updates and other services that are normally running will not be. Use it at your own risk, and check with your IT department before using it on a company machine.

## Credits

- `GetSafeModeSound.BAT` and its installation instructions come from the *SoundInSafeMode* package that circulated on Windows help forums.
- [SetACL](https://helgeklein.com/setacl/) by Helge Klein.
