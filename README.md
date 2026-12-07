# Make Windows Great Again

A PowerShell script that turns **Safe Mode with Networking** into a usable daily work environment by whitelisting the drivers and services you actually need.

## Background

At a previous job, the company laptops loaded the software stacks of two different operating departments at startup. With all of that running, the machines lagged so badly that they were barely usable.

To put a number on it, I once ran a stopwatch on my phone for a full workday, timing every period the laptop was completely frozen. That day was regular development work in Visual Studio, with Docker containers required to run the unit tests. Out of an 8-hour workday, the laptop was completely frozen for **4 hours and 36 minutes**, more than half the day.

Safe Mode with Networking skips almost all of it: Windows only loads the drivers and services listed under

```
HKLM\SYSTEM\CurrentControlSet\Control\SafeBoot\Network
```

The catch is that Safe Mode also drops things you need for real work, such as sound, Bluetooth, external monitors and media keys. This script adds exactly those entries to the SafeBoot whitelist, so Windows boots lean but still has everything required for the job.

## Project status

This project is not being developed any further. I put it on GitHub because it means a lot to me. The other developers in my department loved it, the sysadmins hated it.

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

This modifies the boot configuration and the registry. Safe Mode is not meant to be a daily driver: security software, updates and other services that are normally running will not be. Use it at your own risk, and check with your IT department before using it on a company machine. If IT says no, ask your manager whether they are willing to take the blame. After all, they suffer too when their team spends half the day staring at a frozen laptop.

## Credits

This project builds on two pieces of third-party software:

- **SoundInSafeMode** (`SoundInSafeMode\GetSafeModeSound.BAT` and `InstallationInstructions.txt`)
  - Original download: [SoundInSafeMode.ZIP on Google Drive](https://drive.google.com/uc?export=download&id=12M9B8JK5EXQYBFbmPHc2lTgdsaI1uTEv) (link taken from the package's own instructions; it may no longer be available)
  - The package does not name its author. What is known: the files in this copy are dated April 2020, it targets Windows 7, 8.1 and 10, and it enables sound in Safe Mode with Networking by adding the audio device class and the `AudioEndpointBuilder`, `AudioSrv` and `MMCSS` services to the SafeBoot whitelist.
  - Most likely origin: the BleepingComputer thread [Booting into Safe Mode *with* Sound - How can it be done?](https://www.bleepingcomputer.com/forums/t/690992/booting-into-safe-mode-with-sound-how-can-it-be-done/) (February 2019). In [post #27](https://www.bleepingcomputer.com/forums/t/690992/booting-into-safe-mode-with-sound-how-can-it-be-done/page-2#entry4694856), user **britechguy** published a SetACL-based script with the same steps as `GetSafeModeSound.BAT` (take ownership for the Administrators SID, grant full control, delete and recreate the key, separate 32-bit and 64-bit SetACL builds), and later posts in the thread describe the key checks and `REG DELETE /va` behavior found in the BAT. britechguy credits forum user **jenae** with working out the registry method. The ZIP itself is not posted in that thread, so this attribution is based on the matching content, not a confirmed download source.
  - Where to look for the original:
    - [The BleepingComputer thread](https://www.bleepingcomputer.com/forums/t/690992/booting-into-safe-mode-with-sound-how-can-it-be-done/) (script development and discussion)
    - [Ten Forums: Enable audio in safemode](https://www.tenforums.com/sound-audio/78741-enable-audio-safemode.html) (related thread linked from the BleepingComputer discussion)
    - [Web search for "GetSafeModeSound.BAT"](https://duckduckgo.com/?q=%22GetSafeModeSound.BAT%22) and [for "SoundInSafeMode"](https://duckduckgo.com/?q=%22SoundInSafeMode%22+safe+mode+with+networking)
  - If you are the author or know who is, please open an issue so the credit can be corrected.
- **SetACL** by Helge Klein (freeware)
  - Homepage: <https://helgeklein.com/setacl/>
  - Documentation: <https://helgeklein.com/setacl/documentation/command-line-version-setacl-exe/>
  - Used by `GetSafeModeSound.BAT` to take ownership of the protected audio registry key so it can be recreated.
