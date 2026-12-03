
# ==========================================
# REPORT CONFIGURATION
# ==========================================

$ReportDirectory = Join-Path $PSScriptRoot "reports"

# Create reports folder if it does not exist
New-Item -ItemType Directory -Force -Path $ReportDirectory |
    Out-Null

# Generate a unique timestamp for each report
$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"

$ReportPath = Join-Path $ReportDirectory "SupportReport_$Timestamp.txt"

# Start recording all script output
Start-Transcript -Path $ReportPath


# ==========================================
# DIAGNOSTIC SUMMARY COUNTERS
# ==========================================

$script:WarningCount = 0
$script:CriticalCount = 0
$script:PassedCount = 0

# ==========================================
# WINDOWS DESKTOP SUPPORT TOOLKIT
# Module 1: PC Health Checks
# ==========================================

Write-Host ""
Write-Host "=========================================="
Write-Host "       PC HEALTH DIAGNOSTICS"
Write-Host "=========================================="

# 1. Computer information
Write-Host ""
Write-Host "--- COMPUTER INFORMATION ---"

Write-Host "Computer Name: $env:COMPUTERNAME"
Write-Host "Current Date: $(Get-Date)"

# 2. Windows operating system
Write-Host ""
Write-Host "--- OPERATING SYSTEM ---"

$OS = Get-CimInstance Win32_OperatingSystem

Write-Host "Windows: $($OS.Caption)"
Write-Host "Version: $($OS.Version)"
Write-Host "Last Boot: $($OS.LastBootUpTime)"

# 3. CPU information
Write-Host ""
Write-Host "--- PROCESSOR ---"

$CPU = Get-CimInstance Win32_Processor |
    Select-Object -First 1

Write-Host "CPU Model: $($CPU.Name.Trim())"
Write-Host "Logical Processors: $($CPU.NumberOfLogicalProcessors)"

# 4. RAM information
Write-Host ""
Write-Host "--- MEMORY (RAM) ---"

$Computer = Get-CimInstance Win32_ComputerSystem

$TotalRAM = [math]::Round(
    $Computer.TotalPhysicalMemory / 1GB, 2
)

$FreeRAM = [math]::Round(
    (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB, 2
)

$UsedRAM = [math]::Round($TotalRAM - $FreeRAM, 2)

Write-Host "Total RAM: $TotalRAM GB"
Write-Host "Available RAM: $FreeRAM GB"
Write-Host "Approximate Used RAM: $UsedRAM GB"

# 5. System uptime
Write-Host ""
Write-Host "--- SYSTEM UPTIME ---"

$BootTime = $OS.LastBootUpTime
$Uptime = (Get-Date) - $BootTime

Write-Host "Days: $($Uptime.Days)"
Write-Host "Hours: $($Uptime.Hours)"
Write-Host "Minutes: $($Uptime.Minutes)"

Write-Host ""
Write-Host "PC HEALTH CHECK COMPLETED"


# ==========================================
# MODULE 2: DISK-SPACE MONITORING
# ==========================================

Write-Host ""
Write-Host "=========================================="
Write-Host "       DISK SPACE MONITORING"
Write-Host "=========================================="

# Get local fixed disks
$Disks = Get-CimInstance Win32_LogicalDisk `
    -Filter "DriveType=3"

foreach ($Disk in $Disks) {

    # Skip a disk if its capacity is unavailable
    if (-not $Disk.Size -or $Disk.Size -le 0) {
        continue
    }

    # Convert bytes into gigabytes
    $TotalGB = [math]::Round($Disk.Size / 1GB, 2)
    $FreeGB = [math]::Round($Disk.FreeSpace / 1GB, 2)
    $UsedGB = [math]::Round($TotalGB - $FreeGB, 2)

    # Calculate free-space percentage
    $FreePercent = [math]::Round(
        ($Disk.FreeSpace / $Disk.Size) * 100, 2
    )

    $UsedPercent = [math]::Round(
        100 - $FreePercent, 2
    )

    # Determine disk status
    if ($FreePercent -lt 10) {
        $Status = "CRITICAL"
    }
    elseif ($FreePercent -lt 15) {
        $Status = "WARNING"
    }
    else {
        $Status = "OK"
    }

    if ($Status -eq "CRITICAL") {
    $script:CriticalCount++
} elseif ($Status -eq "WARNING") {
    $script:WarningCount++
} else {
    $script:PassedCount++
}

    # Display the results
    Write-Host ""
    Write-Host "Drive: $($Disk.DeviceID)"
    Write-Host "Total Space: $TotalGB GB"
    Write-Host "Used Space: $UsedGB GB"
    Write-Host "Free Space: $FreeGB GB"
    Write-Host "Used Percentage: $UsedPercent%"
    Write-Host "Free Percentage: $FreePercent%"
    Write-Host "Disk Status: $Status"

    if ($Status -eq "CRITICAL") {
        Write-Host "ACTION: Investigate low disk space immediately." `
            -ForegroundColor Red
    }
    elseif ($Status -eq "WARNING") {
        Write-Host "ACTION: Review storage and plan cleanup." `
            -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "DISK MONITORING COMPLETED"


# ==========================================
# MODULE 3: NETWORK DIAGNOSTICS
# ==========================================

Write-Host ""
Write-Host "=========================================="
Write-Host "       NETWORK DIAGNOSTICS"
Write-Host "=========================================="

# 1. Show active network adapters
Write-Host ""
Write-Host "--- NETWORK ADAPTERS ---"

$Adapters = Get-NetAdapter -ErrorAction SilentlyContinue |
    Where-Object { $_.Status -eq "Up" }

if ($Adapters) {
    foreach ($Adapter in $Adapters) {
        Write-Host "Name: $($Adapter.Name)"
        Write-Host "Status: $($Adapter.Status)"
        Write-Host "Link Speed: $($Adapter.LinkSpeed)"
        Write-Host ""
    }
} else {
    Write-Host "No active network adapters detected."
}

# 2. Inspect IP configuration
Write-Host "--- IP CONFIGURATION ---"

$Configurations = Get-NetIPConfiguration |
    Where-Object {
        $_.NetAdapter.Status -eq "Up"
    }

foreach ($Config in $Configurations) {
    Write-Host "Interface: $($Config.InterfaceAlias)"
    Write-Host "IPv4: $($Config.IPv4Address.IPAddress -join ', ')"

    $Gateway = $Config.IPv4DefaultGateway.NextHop

    if ($Gateway) {
        Write-Host "Gateway: $($Gateway -join ', ')"
    } else {
        Write-Host "Gateway: Not configured"
    }

    $DNS = $Config.DnsServer.ServerAddresses

    if ($DNS) {
        Write-Host "DNS Servers: $($DNS -join ', ')"
    } else {
        Write-Host "DNS Servers: Not listed"
    }

    Write-Host ""
}

# 3. Test external IP connectivity
Write-Host "--- EXTERNAL IP TEST ---"

try {
    $IPTest = Test-Connection `
        -ComputerName "1.1.1.1" `
        -Count 2 `
        -Quiet `
        -ErrorAction Stop

    if ($IPTest) {
        Write-Host "External IP test: PASS" 
        $script:PassedCount++
    } else {
        Write-Host "External IP test: NO ICMP REPLY"
        $script:WarningCount++
    }
} catch {
    Write-Host "External IP test: FAILED OR BLOCKED"
    $script:WarningCount++
}

# 4. Test DNS resolution
Write-Host ""
Write-Host "--- DNS TEST ---"

try {
    $DNSResult = Resolve-DnsName `
        -Name "example.com" `
        -ErrorAction Stop

    $ResolvedAddresses = @(
        $DNSResult |
        Where-Object {
            $_.Type -in @("A", "AAAA")
        } |
        Select-Object -ExpandProperty IPAddress
    )

    if ($ResolvedAddresses.Count -gt 0) {
        Write-Host "DNS resolution: PASS"
        Write-Host "Resolved address: $($ResolvedAddresses -join ', ')"
        $script:PassedCount++
    } else {
        Write-Host "DNS query completed; no A/AAAA address returned."
    }
} catch {
    Write-Host "DNS resolution: FAILED"
    Write-Host "Error: $($_.Exception.Message)"
    $script:WarningCount++
}

Write-Host ""
Write-Host "NETWORK DIAGNOSTICS COMPLETED"


# ==========================================
# MODULE 4: WINDOWS SERVICES & EVENT LOGS
# ==========================================

Write-Host ""
Write-Host "=========================================="
Write-Host " WINDOWS SERVICES & EVENT LOG DIAGNOSTICS"
Write-Host "=========================================="

# 1. Check selected Windows services
Write-Host ""
Write-Host "--- WINDOWS SERVICE STATUS ---"

$ServiceNames = @("Spooler", "wuauserv", "BITS", "WinDefend")

foreach ($ServiceName in $ServiceNames) {
    $Service = Get-CimInstance Win32_Service `
        -Filter "Name='$ServiceName'" `
        -ErrorAction SilentlyContinue

    if ($Service) {
        Write-Host "Service: $($Service.DisplayName)"
        Write-Host "Name: $($Service.Name)"
        Write-Host "Current State: $($Service.State)"
        Write-Host "Startup Mode: $($Service.StartMode)"

        if ($Service.State -eq "Stopped") {
            Write-Host "Note: Stopped does not automatically mean faulty; verify whether the service is needed." `
                -ForegroundColor Yellow
        }

        Write-Host ""
    } else {
        Write-Host "Service '$ServiceName' was not found or could not be queried."
        Write-Host ""
    }
}

# 2. Review recent System event-log warnings and errors
Write-Host "--- RECENT SYSTEM EVENT LOGS (LAST 24 HOURS) ---"

try {
    $Events = @(
        Get-WinEvent -FilterHashtable @{
            LogName   = "System"
            Level     = @(1, 2, 3)
            StartTime = (Get-Date).AddHours(-24)
        } -MaxEvents 10 -ErrorAction Stop
    )

    if ($Events.Count -gt 0) {
        foreach ($Event in $Events) {
    if ($Event.Level -eq 1 -or $Event.Level -eq 2) {
        $script:CriticalCount++
    } elseif ($Event.Level -eq 3) {
        $script:WarningCount++
    }
}
        foreach ($Event in $Events) {
            Write-Host "Time: $($Event.TimeCreated)"
            Write-Host "Level: $($Event.LevelDisplayName)"
            Write-Host "Event ID: $($Event.Id)"
            Write-Host "Source: $($Event.ProviderName)"

            $Message = ($Event.Message -replace '\s+', ' ').Trim()
            if ($Message.Length -gt 250) {
                $Message = $Message.Substring(0, 250) + "..."
            }

            Write-Host "Message: $Message"
            Write-Host "------------------------------------------"
        }
    } else {
        Write-Host "No matching System warnings or errors found in the last 24 hours."
    }
} catch {
    Write-Host "Could not read System event logs."
    Write-Host "Details: $($_.Exception.Message)"
}

Write-Host ""
Write-Host "SERVICE AND EVENT LOG CHECK COMPLETED"


# ==========================================
# MODULE 6: OVERALL DIAGNOSTIC SUMMARY
# ==========================================

Write-Host ""
Write-Host "=========================================="
Write-Host "       OVERALL DIAGNOSTIC SUMMARY"
Write-Host "=========================================="

Write-Host "Passed Checks: $script:PassedCount" -ForegroundColor Green
Write-Host "Warnings: $script:WarningCount" -ForegroundColor Yellow
Write-Host "Critical Findings: $script:CriticalCount" -ForegroundColor Red

if ($script:CriticalCount -gt 0) {
    $OverallStatus = "NEEDS INVESTIGATION"
    Write-Host "Overall Status: $OverallStatus" -ForegroundColor Red
} elseif ($script:WarningCount -gt 0) {
    $OverallStatus = "REVIEW RECOMMENDED"
    Write-Host "Overall Status: $OverallStatus" -ForegroundColor Yellow
} else {
    $OverallStatus = "NO COUNTED ISSUES FOUND"
    Write-Host "Overall Status: $OverallStatus" -ForegroundColor Green
}

Write-Host ""
Write-Host "--- RECOMMENDED ACTIONS ---"

if ($script:CriticalCount -gt 0) {
    Write-Host "1. Investigate critical findings first."
    Write-Host "2. Review Windows event logs for related errors."
    Write-Host "3. Document findings before making changes."
} elseif ($script:WarningCount -gt 0) {
    Write-Host "1. Review warning messages."
    Write-Host "2. Verify network and disk conditions."
    Write-Host "3. Investigate relevant Windows event logs."
} else {
    Write-Host "No counted issues detected. Continue routine monitoring."
}

Write-Host ""
Write-Host "DIAGNOSTIC SUMMARY COMPLETED"

# ==========================================
# REPORT GENERATION COMPLETED
# ==========================================

Write-Host ""
Write-Host "=========================================="
Write-Host "       REPORT GENERATED SUCCESSFULLY"
Write-Host "=========================================="

Write-Host "Report Location: $ReportPath"

Stop-Transcript
