# Hyper-V Off Tool

A Windows app that turns off Hyper-V and everything built on it, for people whose VirtualBox, VMware or other software [cannot run next to Hyper-V](https://learn.microsoft.com/en-us/troubleshoot/windows-client/application-management/virtualization-apps-not-work-with-hyper-v).

> [!WARNING]
> Windows becomes [less secure](#what-you-lose). WSL 2, Docker Desktop and Hyper-V virtual machines stop working. PIN, fingerprint and face sign-in are removed, so you need your password. The PC restarts up to twice. There is no undo button, so read [how to turn it back on](#turn-it-back-on) first.

**[Download HyperV-Off-Tool-v1.0.2.zip](https://github.com/jestermaxdelta/hyper-v-off-tool/releases/download/v1.0.2/HyperV-Off-Tool-v1.0.2.zip)** for Windows 10 (version 1903 or later) and Windows 11, not Windows Server.

This page describes that version. The newer window in this repo is not released yet.

![The app before a run. Quick check shows the hypervisor and VBS as Running, next to four steps: back up, turn off, restart, verify.](.github/images/window.png)

## Before you start

- **Test your password.** In **Settings → Accounts → Sign-in options**, turn off **For improved security, only allow Windows Hello sign-in for Microsoft accounts on this device**, because it hides the password box. Press <kbd>Win</kbd>+<kbd>L</kbd> and sign in with your password once. If your Microsoft account has no password, add one first.
- **Save your [BitLocker recovery key](https://support.microsoft.com/en-us/windows/security/encryption/find-your-bitlocker-recovery-key)** outside this PC, and open this page on your phone.
- **Check your passkeys.** Any saved on this PC can be lost, so have a second way into those accounts.
- **Back up your files.** The restore point does not cover them.
- **On a work or school PC, ask IT first.**

## Turn it off

1. **Check the download.** Run this in your Downloads folder. If the hash is different, delete the file.

   ```powershell
   Get-FileHash .\HyperV-Off-Tool-v1.0.2.zip
   # D3E3F9E6747AB998E471F7548589A047A0A7F586C2A587FBC61F86F1BE8C9D5B
   ```

2. **Unpack it.** Right-click the ZIP, choose **Extract All** and keep the files together.
3. **Open `Start-HyperV-Off-Console.cmd`** and approve the administrator prompt. The scripts are unsigned, so Windows may warn you. Leave the PowerShell window open, and stay off the **Testing** page: it can turn off Microsoft Defender.
4. **Save your work and click Turn off Hyper-V.** If the button says **Already off**, you are done. Confirm within 12 seconds, or press <kbd>Esc</kbd> to back out.

   ![The confirm screen. It lists what will be turned off and has switches for restarting automatically, removing the firmware lock and opening again after restart.](.github/images/confirm.png)

5. **Wait for the restart.** The tool makes a restore point first, and stops if it cannot. You get a 30-second warning. **Cancel restart** delays it but undoes nothing.
6. **Watch the screen as the PC starts.** If Microsoft asks you to confirm a change, press the key it shows, usually <kbd>F3</kbd>.
7. **Sign in with your password.** The app opens again and finishes by itself. The **Overview** page then shows this:

   ![The app after a run. It says Hyper-V is off, all four steps are done, the hypervisor is Stopped and VBS is Off.](.github/images/done.png)

## Turn it back on

1. **Go back to the restore point.** Press <kbd>Win</kbd>+<kbd>R</kbd>, run `rstrui` and pick **Before disabling Hyper-V and VBS** with the date of your run. It removes programs and drivers installed since then, and it cannot promise to bring back firmware settings or saved sign-ins. If Windows does not start, use **Troubleshoot → Advanced options → System Restore**.
2. **Let the hypervisor start again.** The restore point may not cover boot settings. Run this in PowerShell as administrator. "Element not found" is fine.

   ```powershell
   bcdedit /set '{current}' hypervisorlaunchtype auto
   bcdedit /deletevalue '{current}' vsmlaunchtype
   ```

3. **Turn on the features you use.** Press <kbd>Win</kbd>+<kbd>R</kbd>, run `optionalfeatures` and tick them. WSL 2 needs **Virtual Machine Platform**. The others are **Hyper-V**, **Windows Sandbox** and **Windows Hypervisor Platform**. Restart.
4. **Turn on Memory Integrity** in **Windows Security → Device security → Core isolation details** if it is off, and restart.
5. **Set up your PIN** in **Settings → Accounts → Sign-in options**, then fingerprint or face.
6. **Check it.** Run `msinfo32`. **Virtualization-based security** should say **Running**. If you used Credential Guard, it must also be listed under the security services that are running.

**No restore point?** Windows 11 24H2 deletes them after [60 days at most](https://support.microsoft.com/en-us/help/5060842), so do not wait. Without one there is no complete way back. Keep the `Backup-` folder in `C:\ProgramData\Disable-HyperV-Fully` and ask someone experienced to restore from it. It holds your old boot, VBS and Credential Guard settings and a list of your Windows features, but not your PIN settings.

## What you lose

| Protection | Without it |
| --- | --- |
| **Memory Integrity** | Drivers are no longer checked from a protected area, so malware reaches the core of Windows more easily. |
| **Credential Guard** (Enterprise and Education) | Malware with administrator rights can steal password hashes and other sign-in secrets. |
| **VBS**, Secure Launch, kernel shadow stacks | The protected area is gone, with two defences for start-up and the kernel. |

Windows Sandbox and Application Guard are removed too, and some Android emulators stop or slow down. Your Linux files, containers and virtual disks are not deleted. BitLocker is paused for at most two restarts.

## If something goes wrong

- **Windows says your PIN isn't available:** choose **Sign-in options**, then the password icon.
- **It stops at the restore point:** nothing was turned off. Turn on **System Protection** for drive C:, free at least 2 GB and try again.
- **"Finished, but not everything is off.":** run it again and press the key on the Microsoft screen. On a managed PC, a policy may be turning VBS back on.

The [guide](GUIDE.md#troubleshooting) has more fixes, the log files and the command line. [Report a problem](https://github.com/jestermaxdelta/hyper-v-off-tool/issues)
