$scriptblock = { 
    $cpu = (Get-Counter '\Processor(_Total)\% Processor Time').CounterSamples
    $memPercent = (Get-Counter '\Memory\% Committed Bytes In Use').CounterSamples
    $memAvailable = (Get-Counter '\Memory\Available MBytes').CounterSamples
    
    [PSCustomObject]@{
        ComputerName = $env:COMPUTERNAME
        Timestamp = Get-Date -Format "HH:mm:ss"
        CPU = [math]::Round($cpu.CookedValue, 2)
        MemPercent = [math]::Round($memPercent.CookedValue, 2)
        MemAvailMB = [math]::Round($memAvailable.CookedValue, 2)
    }
}

Write-Host "Kontinuerlig overvåking startet. Trykk Ctrl+C for å stoppe..." -ForegroundColor Yellow
Write-Host ""

while ($true) {
    Clear-Host
    Write-Host "=== Server Health Dashboard ===" -ForegroundColor Cyan
    Write-Host "Sist oppdatert: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Gray
    Write-Host ""
    
    $results = Invoke-Command -ComputerName dc1,srv1 -ScriptBlock $scriptblock -ErrorAction SilentlyContinue
    $results | Format-Table -AutoSize
    
    Start-Sleep -Seconds 5
}