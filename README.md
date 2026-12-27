![Hyper-V Off Tool](.github/banner.svg)

Hyper-V Off Tool checks Windows virtualisation status and can turn off Hyper-V, related Windows security protections and Windows Hello PIN sign-in.

**These changes reduce security.** Credential Guard and Memory Integrity can stop protecting your PC. WSL 2 and Windows Sandbox may stop working. On a work or school PC, contact your administrator first.

## Before opening the tool

- Use Windows 10 version 1903 or later, or Windows 11, with Windows PowerShell 5.1 and administrator access. Windows Server is unsupported.
- Back up personal files. Confirm that your account password works even without a PIN.
- Keep your BitLocker recovery key accessible from another device. Never paste the key into a ticket.
- Print or save the [offline recovery checklist](outputs/README-HyperV-Off-Console.md#offline-recovery) on another device.

## Check your PC

Download the ZIP from the [latest release](https://github.com/jestermaxdelta/hyper-v-off-tool/releases/latest). The scripts are unsigned. In PowerShell, substitute the downloaded filename and compare the hash with the SHA-256 value in the release notes.

```powershell
Get-FileHash -LiteralPath '.\HyperV-Off-Tool-vX.Y.Z.zip' -Algorithm SHA256
```

If the values differ, stop. Otherwise choose **Extract All**, keep the files together and open `Start-HyperV-Off-Console.cmd`. Review the administrator prompt, then use **Check this PC** or **F5** to inspect status.

**Cancel** or **Esc** leaves the confirmation screen before changes begin. **Cancel restart** only requests a delay. If Windows cannot confirm it, save your work immediately. Postponing a restart leaves changes in place.

## Recover and verify

1. If the PIN fails, choose **Sign-in options** and use your password.
2. Open **Help → Open System Restore**. If Windows cannot start, use **Troubleshoot → Advanced options → System Restore** in Windows Recovery Environment.
3. Look for **Before disabling Hyper-V and VBS**. If the point is missing or restoration fails, stop and contact your administrator or Microsoft support.
4. Verify BitLocker protection, Windows Security, sign-in and the virtualisation features you need. You may need to enrol Windows Hello again.

A restore point cannot guarantee full recovery. Review **Activity → Copy for support** before sharing anything. Remove computer names, personal paths and any secrets.

[Full guide](GUIDE.md) · [Log locations](GUIDE.md#logs-and-files) · [Troubleshooting](GUIDE.md#troubleshooting) · [Recovery checks](https://github.com/jestermaxdelta/hyper-v-off-tool/blob/master/tests/RestartSafety.ps1)
