$scriptblock = { 
    try {
        $cpu = (Get-Counter '\Processor(_Total)\% Processor Time').CounterSamples
        $memPercent = (Get-Counter '\Memory\% Committed Bytes In Use').CounterSamples
        $memAvailable = (Get-Counter '\Memory\Available MBytes').CounterSamples
        
        [PSCustomObject]@{
            ComputerName = $env:COMPUTERNAME
            Status = "Success"
            CPU_Percent = [math]::Round($cpu.CookedValue, 2)
            Memory_Percent = [math]::Round($memPercent.CookedValue, 2)
            Memory_Available_MB = [math]::Round($memAvailable.CookedValue, 2)
            ErrorMessage = $null
        }
    }
    catch {
        [PSCustomObject]@{
            ComputerName = $env:COMPUTERNAME
            Status = "Failed"
            CPU_Percent = $null
            Memory_Percent = $null
            Memory_Available_MB = $null
            ErrorMessage = $_.Exception.Message
        }
    }
}

$results = Invoke-Command -ComputerName dc1,srv1,offline-server -ScriptBlock $scriptblock -ErrorAction SilentlyContinue

# Vis suksessfulle
$results | Where-Object Status -eq "Success" | Format-Table -AutoSize

# Vis feilede
$results | Where-Object Status -eq "Failed" | Format-Table ComputerName, ErrorMessage -AutoSize