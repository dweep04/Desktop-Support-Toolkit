# Windows Desktop Support & Troubleshooting Toolkit

A PowerShell-based Windows troubleshooting toolkit designed to perform automated PC health checks, system diagnostics, network troubleshooting, and generate support reports.

## Features

- **PC Health Monitoring:** Checks basic system health information.
- **Disk Space Monitoring:** Identifies low disk space.
- **Network Diagnostics:** Performs network connectivity checks.
- **Windows Services Monitoring:** Checks important Windows services.
- **Event Log Analysis:** Identifies relevant Windows system events.
- **Automated Reporting:** Generates diagnostic reports.
- **Troubleshooting Guide:** Includes common IT support scenarios and solutions.

## Technology Stack

- Windows PowerShell
- Windows Management Instrumentation (WMI)
- Windows Event Logs
- Windows Networking Utilities

## Project Structure

```text
Desktop-Support-Toolkit/
│
├── SupportToolkit.ps1
├── README.md
├── reports/
└── .gitignore
```

## How to Run

1. Download or clone this repository.
2. Open Windows PowerShell.
3. Navigate to the project folder.
4. Run:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\SupportToolkit.ps1
```

## Purpose

This project demonstrates practical Windows desktop support skills, system monitoring, network troubleshooting, Windows service diagnostics, event log analysis, and automated reporting.

## Author

Developed as a practical Desktop Support and IT Support portfolio project.