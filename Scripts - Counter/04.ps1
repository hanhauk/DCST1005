$scriptblock = { 
    $cpu = (Get-Counter '\Processor(_Total)\% Processor Time').CounterSamples
    $memPercent = (Get-Counter '\Memory\% Committed Bytes In Use').CounterSamples
    $memAvailable = (Get-Counter '\Memory\Available MBytes').CounterSamples
    
    [PSCustomObject]@{
        ComputerName = $env:COMPUTERNAME
        CPU = [math]::Round($cpu.CookedValue, 2)
        MemoryPercent = [math]::Round($memPercent.CookedValue, 2)
        MemoryAvailableMB = [math]::Round($memAvailable.CookedValue, 2)
    }
}

$results = Invoke-Command -ComputerName dc1,srv1 -ScriptBlock $scriptblock

foreach ($server in $results) {
    Write-Host "`n=== $($server.ComputerName) ===" -ForegroundColor Cyan
    
    # CPU Status
    $cpuColor = if ($server.CPU -gt 80) { "Red" } elseif ($server.CPU -gt 60) { "Yellow" } else { "Green" }
    Write-Host "  CPU: $($server.CPU)%" -ForegroundColor $cpuColor
    
    # Memory Status
    $memColor = if ($server.MemoryPercent -gt 90) { "Red" } elseif ($server.MemoryPercent -gt 75) { "Yellow" } else { "Green" }
    Write-Host "  Memory Used: $($server.MemoryPercent)%" -ForegroundColor $memColor
    Write-Host "  Memory Available: $($server.MemoryAvailableMB) MB" -ForegroundColor $memColor
}