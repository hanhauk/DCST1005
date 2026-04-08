$scriptblock = { 
    $cpu = (Get-Counter '\Processor(_Total)\% Processor Time').CounterSamples
    $memPercent = (Get-Counter '\Memory\% Committed Bytes In Use').CounterSamples
    $memAvailable = (Get-Counter '\Memory\Available MBytes').CounterSamples
    
    [PSCustomObject]@{
        ComputerName = $env:COMPUTERNAME
        Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        CPU_Percent = [math]::Round($cpu.CookedValue, 2)
        Memory_Percent = [math]::Round($memPercent.CookedValue, 2)
        Memory_Available_MB = [math]::Round($memAvailable.CookedValue, 2)
    }
}

# Kjør og vis som tabell
$results = Invoke-Command -ComputerName dc1,srv1 -ScriptBlock $scriptblock
$results | Format-Table -AutoSize

# Eller eksporter til CSV
$results | Export-Csv -Path "C:\Logs\ServerHealth_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv" -NoTypeInformation