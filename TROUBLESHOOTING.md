
# IT Support Troubleshooting Guide

This guide documents common first-level IT support scenarios,
initial diagnostic steps, possible causes, and recommended actions.

## 1. Computer Running Slowly

**Symptoms**
- Applications take a long time to open.
- Computer freezes or responds slowly.
- High CPU or RAM usage.

**Initial checks**
```powershell
Get-Process | Sort-Object CPU -Descending | Select-Object -First 10
Get-CimInstance Win32_OperatingSystem
```

**Possible causes**
- Too many background applications.
- Insufficient available RAM.
- High CPU usage.
- Low disk space.
- Malware or unwanted software.

**Recommended actions**
- Identify resource-heavy processes.
- Close unnecessary applications after user approval.
- Check available disk space.
- Run an approved antivirus scan.
- Restart the computer if appropriate.

## 2. No Internet Connection

**Symptoms**
- Websites do not load.
- Internet connectivity is unavailable.
- Network icon shows disconnected.

**Initial checks**
```powershell
ipconfig /all
Get-NetIPConfiguration
ping 1.1.1.1
nslookup example.com
```

**Possible causes**
- Wi-Fi disconnected.
- Router or ISP issue.
- DHCP configuration problem.
- DNS resolution failure.

**Recommended actions**
- Verify Wi-Fi or Ethernet connection.
- Check IP address and default gateway.
- Compare gateway connectivity with external IP connectivity.
- Investigate DNS if IP connectivity works but domain names fail.
- Escalate suspected router or ISP problems.

## 3. DNS Resolution Failure

**Symptoms**
- Internet appears connected.
- Websites fail when using domain names.
- IP-based connectivity may still work.

**Initial checks**
```powershell
nslookup example.com
ipconfig /all
```

**Recommended actions**
- Verify configured DNS servers.
- Test another known domain.
- Check whether the issue affects one device or multiple devices.
- Escalate persistent DNS server issues.

## 4. Low Disk Space

**Symptoms**
- Low storage notifications.
- Applications fail to update.
- Files cannot be saved.

**Initial checks**
```powershell
Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"
```

**Recommended actions**
- Identify large files and unnecessary temporary data.
- Use Windows Storage settings or Disk Cleanup.
- Check Recycle Bin after user approval.
- Never delete unknown system files.
- Consider storage expansion if necessary.

## 5. Printer Not Working

**Symptoms**
- Print jobs remain pending.
- Printer appears offline.
- Documents do not print.

**Initial checks**
```powershell
Get-Service Spooler
Get-Printer
```

**Recommended actions**
- Verify printer power and network/USB connection.
- Check default printer selection.
- Check the print queue.
- Investigate the Print Spooler service.
- Restart the service only when authorized.
- Check printer drivers if the issue continues.

## 6. Windows Application Crashing

**Symptoms**
- Application closes unexpectedly.
- Application freezes.
- Error messages appear.

**Initial checks**
```powershell
Get-WinEvent -FilterHashtable @{
    LogName = "Application"
    Level = @(1,2,3)
    StartTime = (Get-Date).AddHours(-24)
} -MaxEvents 10
```

**Recommended actions**
- Record the exact error and time.
- Check relevant Application event logs.
- Restart the application.
- Check for approved updates.
- Escalate recurring crashes with the collected evidence.

## 7. Suspicious Login or Security Alert

**Symptoms**
- Unexpected login notifications.
- Repeated failed login attempts.
- Unfamiliar account activity.

**Recommended actions**
- Record the time and affected account.
- Preserve relevant logs.
- Follow the organization's incident-response procedure.
- Escalate to the security team.
- Never share passwords or OTPs.

## General IT Support Procedure

1. Understand the user's reported problem.
2. Record the symptoms and time.
3. Collect diagnostic information.
4. Identify possible causes.
5. Apply an approved, low-risk fix.
6. Verify whether the issue is resolved.
7. Document the result.
8. Escalate unresolved or security-related incidents.

**Important:** Do not make system, network, account, or security changes without appropriate authorization.
