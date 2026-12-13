# Hyper-V Off Tool

## Before making changes

**Changing these settings reduces Windows security.** Credential isolation,
memory integrity and PIN sign-in may be lost. A restore point cannot guarantee
recovery of account credentials, firmware policy or personal files. On a
managed PC, stop and contact IT.

- Keep an independent backup of your files and confirm you can sign in with
  your password. Save your BitLocker recovery key somewhere accessible from
  another device. Never put it in a support ticket.
- To leave the confirmation screen before starting, choose **Cancel**, close
  that sheet or press **Esc**. Cancelling a restart later only postpones the
  reboot. It cannot undo changes already made.

### Offline recovery

Copy this README to another device or print it before making changes.
If sign-in fails, use **Sign-in options** and select your password. If Windows will not boot, open Windows
Recovery Environment and choose **Troubleshoot → Advanced options → System
Restore**. Select a point from before the change. Windows may require the
drive recovery key. If no suitable point is available, stop. Contact your administrator or
Microsoft support with the error message. Do not send any recovery key. If a
backup exists, ask for help verifying it before restoring anything.

After recovery, verify BitLocker protection, Windows Security, account access
and any required virtualisation features. Re-enrol Windows Hello if necessary.
Use your organisation's recovery process for managed devices.

This tool turns off Hyper-V, VBS, Credential Guard, Memory Integrity, and the
Windows features that depend on the Microsoft hypervisor.

## How to use it

1. Right-click the ZIP and choose **Extract All**. Keep all the files together.
2. Double-click `Start-HyperV-Off-Console.cmd`.
3. Approve the Windows administrator prompt.
4. Follow **What to do now** on the Home page. In short: save your work, close
   other apps, and make sure you know your Windows account **password**.
5. Click **Turn off Hyper-V**, tick the two confirmations, and click
   **Turn off Hyper-V** again.

The PC may need to restart up to twice. The tool carries on by itself and the
window reopens after you sign in. If Windows shows a Microsoft confirmation
screen while the PC starts, press the key shown on screen. This is usually F3.

The Home page always tells you what to do next, and the button at the bottom
right always does the next right thing (for example **Restart now** or
**Try again**). Press **F1** for help at any time.

## Requirements

- Windows 10 (version 1903 or later) or Windows 11.
- Windows Server is not supported: it has no System Restore, so the tool cannot
  create the restore point it needs. The window tells you this before anything
  changes.

## Safety checks

- A new restore point must be created and confirmed before anything is changed.
- The current boot and security settings are saved first.
- BitLocker is paused only for the required restart window and then turned back on.
- Restart work runs from a folder that only administrators and SYSTEM can change.
- Any partly prepared restart files are cleaned up if something fails.
- The tool stops after two restart attempts, so it cannot get stuck in a loop.

## How to undo it

Open **Help** in the tool and click **Open System Restore**, or run
`rstrui.exe`. Look for **Before disabling Hyper-V and VBS**. If the point is
missing or the restore fails, stop and follow the offline recovery checklist
above. Verify account access and Windows Security after recovery.

## Logs and saved files

The tool keeps its log and recovery files here:

`C:\ProgramData\Disable-HyperV-Fully`

- `Operational-Events.jsonl` contains the short entries shown on the Activity page.
- `Disable-HyperV-Fully.log` contains the technical support log.
- `Final-Status.txt` says whether everything was turned off and lists anything left.
- `Backup-*` folders contain the saved boot and security settings.

If something fails, the Home page names the fix and the Activity entry says what
to do next. **Copy for support** copies the status and recent activity. Review
the text privately and remove computer names, personal paths and any secrets
before sharing it.

## Smart behavior

- If Hyper-V and VBS are **already off** when you start the tool, it says so,
  changes nothing, and removes itself from sign-in startup.
- The "Open this window after restarting" option only reopens the window while
  work is still in progress. As soon as Hyper-V is confirmed off, that entry is
  removed automatically.
- A previous run that stopped early is shown as "Needs attention" instead of
  looking like a fresh start, together with what to fix.
- Only one copy of the window can be open at a time.

## About your sign-in PIN

This tool also **disables Windows Hello PIN sign-in** on purpose. PINs are
sealed to the PC's TPM using boot measurements, and turning off Hyper-V/VBS
changes those measurements. That is what causes the blue
"Something happened and your PIN isn't available" screen. With the PIN removed
ahead of time, you simply sign in with the account password (the Microsoft
account or local password) and the PIN option is not offered.

## A few limits

- This cannot safely change Intel VT-x or AMD SVM settings in the BIOS or UEFI.
- Work or school policies may turn VBS back on later.
- A restore point is useful, but it is not a backup of personal files.
- The PowerShell files are not digitally signed. Check the ZIP hash before use and
  do not run a copy from someone you do not trust.
