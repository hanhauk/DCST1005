$logPath = "C:\Logs\ServerMonitoring"
if (-not (Test-Path $logPath)) {
    New-Item -Path $logPath -ItemType Directory -Force | Out-Null
}

$scriptblock = { 
    $cpu = (Get-Counter '\Processor(_Total)\% Processor Time').CounterSamples
    $memPercent = (Get-Counter '\Memory\% Committed Bytes In Use').CounterSamples
    $memAvailable = (Get-Counter '\Memory\Available MBytes').CounterSamples
    
    [PSCustomObject]@{
        ComputerName = $env:COMPUTERNAME
        Timestamp = Get-Date
        CPU_Percent = [math]::Round($cpu.CookedValue, 2)
        Memory_Percent = [math]::Round($memPercent.CookedValue, 2)
        Memory_Available_MB = [math]::Round($memAvailable.CookedValue, 2)
    }
}

# Overvåk hvert 30. sekund i 10 minutter
$duration = 10  # minutter
$interval = 30  # sekunder
$samples = ($duration * 60) / $interval

for ($i = 1; $i -le $samples; $i++) {
    Write-Progress -Activity "Server Monitoring" -Status "Sample $i av $samples" -PercentComplete (($i / $samples) * 100)
    
    $results = Invoke-Command -ComputerName dc1,srv1 -ScriptBlock $scriptblock
    
    # Append til CSV
    $logFile = "$logPath\ServerHealth_$(Get-Date -Format 'yyyyMMdd').csv"
    $results | Export-Csv -Path $logFile -NoTypeInformation -Append
    
    # Sjekk for kritiske verdier
    $critical = $results | Where-Object { $_.CPU_Percent -gt 90 -or $_.Memory_Percent -gt 90 }
    if ($critical) {
        $critical | ForEach-Object {
            $alert = "[ALERT] $($_.ComputerName) - CPU: $($_.CPU_Percent)% | Memory: $($_.Memory_Percent)%"
            Write-Host $alert -ForegroundColor Red
            Add-Content -Path "$logPath\Alerts_$(Get-Date -Format 'yyyyMMdd').txt" -Value "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') - $alert"
        }
    }
    
    if ($i -lt $samples) {
        Start-Sleep -Seconds $interval
    }
}

Write-Host "Overvåking fullført. Logg lagret i: $logFile" -ForegroundColor Green