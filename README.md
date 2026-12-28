# Hyper-V Off Tool

A Windows app that turns off Hyper-V and everything built on it, for people whose VirtualBox, VMware or other software [cannot run next to Hyper-V](https://learn.microsoft.com/en-us/troubleshoot/windows-client/application-management/virtualization-apps-not-work-with-hyper-v).

> [!WARNING]
> It makes Windows less secure, stops WSL 2, Docker Desktop and Hyper-V virtual machines, and removes PIN sign-in. You need your account password afterwards. Read [what you lose](#what-you-lose) first.

**[Download HyperV-Off-Tool-v1.0.2.zip](https://github.com/jestermaxdelta/hyper-v-off-tool/releases/download/v1.0.2/HyperV-Off-Tool-v1.0.2.zip)** for Windows 10 (version 1903 or later) and Windows 11, not Windows Server.

[Before you start](#before-you-start) · [Turn it off](#turn-it-off) · [Turn it all back on](#turn-it-all-back-on) · [Problems](#if-something-goes-wrong)

![The app before a run. Quick check shows the hypervisor and VBS as Running, next to four steps: back up, turn off, restart, verify.](.github/images/window.png)

## What you lose

| Security | What changes |
| --- | --- |
| **Memory Integrity** (HVCI) | Windows no longer checks drivers from a protected area. Malware has an easier way into the core of the system. |
| **Credential Guard** | Password hashes and other sign-in secrets are no longer kept apart, so malware with administrator rights can steal them. Only Enterprise and Education editions have this. |
| **VBS**, Secure Launch, kernel shadow stacks | The protected area behind the two above is gone, and so are two defences for start-up and the Windows kernel. |
| **Windows Hello** | No PIN, fingerprint or face. You sign in with your password. The stored Windows Hello data is deleted, which can include passkeys saved on this PC. |

BitLocker is paused for at most two restarts. The disk stays encrypted.

| Feature | What stops working |
| --- | --- |
| **WSL 2** | Linux distributions do not start. |
| **Docker Desktop** | Does not start. It needs WSL 2 or Hyper-V. |
| **Hyper-V** | Virtual machines do not start, and Hyper-V Manager is removed. |
| **Windows Sandbox, Application Guard** | Removed. |
| **Windows Hypervisor Platform** | Programs that use it, such as some Android emulators, stop or slow down. |

Your Linux files, containers and virtual disks are not deleted. A normal run does not touch Microsoft Defender or the virtualisation setting in your BIOS.

## Before you start

- **Test your password.** In **Settings → Accounts → Sign-in options**, turn off **For improved security, only allow Windows Hello sign-in for Microsoft accounts on this device**. While that is on, Windows hides the password box. Then press <kbd>Win</kbd>+<kbd>L</kbd> and sign in with your password once. If your Microsoft account has no password, add one first.
- **Save your [BitLocker recovery key](https://account.microsoft.com/devices/recoverykey)** outside this PC, and open this page on your phone so you can reach the undo steps.
- **Check your passkeys.** Have a second way into any account that uses one saved on this PC.
- **Back up your files.** The restore point the tool makes does not cover them.
- **On a work or school PC, ask IT.** Their policy can turn all of this back on.

## Turn it off

1. **Check the download.** Open PowerShell in your Downloads folder and run this. If the hash is different, delete the file.

   ```powershell
   Get-FileHash .\HyperV-Off-Tool-v1.0.2.zip
   # D3E3F9E6747AB998E471F7548589A047A0A7F586C2A587FBC61F86F1BE8C9D5B
   ```

2. **Unpack it.** Right-click the ZIP, choose **Extract All** and keep the files together.
3. **Open `Start-HyperV-Off-Console.cmd`** and approve the administrator prompt. The scripts are not signed, so Windows may warn about the publisher. Leave the PowerShell window behind the app open.
4. **Look at Quick check.** If the hypervisor and VBS are already off, the button says **Already off** and you are done.
5. **Save your work and click Turn off Hyper-V.** Read the summary, then click **Yes, turn it off** within 12 seconds. **Cancel** or <kbd>Esc</kbd> backs out.

   ![The confirm screen. It lists what will be turned off and has switches for restarting automatically, removing the firmware lock and opening again after restart.](.github/images/confirm.png)

6. **Wait for the restart.** The tool first makes a restore point and saves your current settings. If Windows cannot make the restore point, it stops there. You get a 30-second warning before the restart. **Cancel restart** only delays it and undoes nothing.
7. **Watch the screen as the PC starts.** If Microsoft asks you to confirm a change, press the key it shows, usually <kbd>F3</kbd>.
8. **Sign in with your password.** The app opens again, checks everything and may restart once more. It is finished when the **Overview** page shows this:

   ![The app after a run. It says Hyper-V is off, all four steps are done, the hypervisor is Stopped and VBS is Off.](.github/images/done.png)

Leave the **Testing** page alone. Its **Disable Windows Security** button turns off Microsoft Defender, which you do not need for any of this.

## Turn it all back on

The app has no undo button. Do these steps in order.

1. **Undo the settings with System Restore.** Press <kbd>Win</kbd>+<kbd>R</kbd>, run `rstrui` and pick **Before disabling Hyper-V and VBS** with the date of your run. Programs and drivers installed since then are removed. If Windows does not start, use **Troubleshoot → Advanced options → System Restore** on the recovery screen.

   Windows 11 24H2 keeps restore points for [up to 60 days](https://support.microsoft.com/en-us/help/5060842). If yours is gone, do this instead:

   <details>
   <summary><strong>Undo the settings by hand</strong></summary>

   Open PowerShell as administrator and paste this. It removes the values the tool wrote, then puts back the ones it saved before your first run. A red "does not exist" line means that value was already gone.

   ```powershell
   $policy  = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows'
   $control = 'HKLM:\SYSTEM\CurrentControlSet\Control'
   Remove-ItemProperty "$policy\DeviceGuard" EnableVirtualizationBasedSecurity, RequirePlatformSecurityFeatures, LsaCfgFlags, HypervisorEnforcedCodeIntegrity, ConfigureSystemGuardLaunch
   Remove-ItemProperty "$policy\System" AllowPINLogon, AllowDomainPINLogon
   Remove-ItemProperty "$control\Lsa" LsaCfgFlags
   Remove-ItemProperty "$control\DeviceGuard" EnableVirtualizationBasedSecurity, RequirePlatformSecurityFeatures, Locked, Mandatory
   foreach ($name in 'CredentialGuard', 'HypervisorEnforcedCodeIntegrity', 'SystemGuard', 'KernelShadowStacks') {
       Remove-ItemProperty "$control\DeviceGuard\Scenarios\$name" Enabled
   }
   Remove-ItemProperty "$control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" Locked

   $backup = Get-ChildItem 'C:\ProgramData\Disable-HyperV-Fully\Backup-*' | Sort-Object Name | Select-Object -First 1
   Get-ChildItem "$($backup.FullName)\DeviceGuard-*.reg" | ForEach-Object { reg import $_.FullName }

   Set-Service NgcCtnrSvc -StartupType Manual
   ```

   If Credential Guard had its own setting, `LsaCfgFlags.json` in that backup folder shows the old value.

   </details>

2. **Let the hypervisor start again.** A restore point may not cover boot settings, so run these in PowerShell as administrator either way. "Element not found" on the second line is fine.

   ```powershell
   bcdedit /set '{current}' hypervisorlaunchtype auto
   bcdedit /deletevalue '{current}' vsmlaunchtype
   ```

3. **Turn on the features you use.** Press <kbd>Win</kbd>+<kbd>R</kbd>, run `optionalfeatures` and tick them. WSL 2, and Docker Desktop on WSL 2, need **Virtual Machine Platform**. The others are **Hyper-V**, **Windows Sandbox** and **Windows Hypervisor Platform**. Then restart.
4. **Turn on Memory Integrity** in **Windows Security → Device security → Core isolation details** if it is still off, and restart again.
5. **Set up your PIN** in **Settings → Accounts → Sign-in options → PIN (Windows Hello)**, then your fingerprint or face.
6. **Check it.** Run `msinfo32`. **Virtualization-based security** should say **Running**. Under **Services Running**, Memory Integrity is listed as **Hypervisor enforced Code Integrity**.

Credential Guard comes back by itself only on [PCs where Windows turns it on by default](https://learn.microsoft.com/en-us/windows/security/identity-protection/credential-guard/#default-enablement). If it was locked in the firmware, the <kbd>F3</kbd> screen removed that lock, and only a new policy can set it again.

## If something goes wrong

| What you see | What to do |
| --- | --- |
| "Your PIN isn't available" | Choose **Sign-in options**, then the password icon. |
| The run stops at the restore point | Hyper-V and your security settings were not changed. Turn on **System Protection** for drive C:, free at least 2 GB and try again. |
| "BitLocker state is unknown" | Hyper-V and your security settings were not changed. Make sure you have the recovery key, then try again. |
| "Finished, but not everything is off." | Run it again and press the key on the Microsoft screen. On a managed PC, a policy may be turning VBS back on. |
| **Check this PC** logs **FAILED** | Before a run this only means Hyper-V or VBS is still on. |
| BitLocker stays paused | Run `Resume-BitLocker -MountPoint 'C:'` in PowerShell as administrator. |

Logs, backups and the result are in `C:\ProgramData\Disable-HyperV-Fully`. They contain your PC name, so read them before you share them.

## Without the window

`Disable-HyperV-Fully.ps1` does the work. **Without a switch it starts at once and does not ask you to confirm.** To only check the PC, open PowerShell as administrator in the unpacked folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\Disable-HyperV-Fully.ps1 -VerifyOnly
```

It prints `RESULT: Windows hypervisor fully disabled = True` when everything is off. `-NoRestart` leaves the restart to you, and `-SkipFirmwareOptOut` skips the <kbd>F3</kbd> screen.

This page describes v1.0.2. The code in this repo has a newer window that is not released yet, described in the [guide](GUIDE.md). [Release notes](https://github.com/jestermaxdelta/hyper-v-off-tool/releases/tag/v1.0.2) · [Report a problem](https://github.com/jestermaxdelta/hyper-v-off-tool/issues)
