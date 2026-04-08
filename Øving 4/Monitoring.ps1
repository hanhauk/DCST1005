$scriptblock = { 
    $cpu = (Get-Counter '\Processor(_Total)\% Processor Time').CounterSamples   # Henter CPU-målinger 
    $memPercent = (Get-Counter '\Memory\% Committed Bytes In Use').CounterSamples  # Henter minneprosent 
    $memAvailable = (Get-Counter '\Memory\Available MBytes').CounterSamples  # Henter tilgjengelig minne i MB 
    $phyDisk = (Get-Counter '\PhysicalDisk(_Total)\% Disk Time').CounterSamples  # Henter diskbruk i prosent
    $networkInt = (Get-Counter '\Network Interface(*)\Bytes Total/sec').CounterSamples | Measure-Object CookedValue -Sum   # Henter nettverksbruk i bytes per sekund og summerer for alle nettverksgrensesnitt
    
    [PSCustomObject]@{
        ComputerName = $env:COMPUTERNAME  # Legger til datamaskinnavnet for å kunne skille mellom resultatene fra de to serverne
        Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"  # Legger til et tidsstempel for å kunne se når målingene ble tatt
        CPU_Percent = [math]::Round($cpu.CookedValue, 2)   # Legger til CPU-bruken i prosent, avrundet til 2 desimaler for bedre lesbarhet
        Memory_Percent = [math]::Round($memPercent.CookedValue, 2)  # Legger til minneprosenten, avrundet til 2 desimaler for bedre lesbarhet
        Memory_Available_MB = [math]::Round($memAvailable.CookedValue, 2)   # Legger til tilgjengelig minne i MB, avrundet til 2 desimaler for bedre lesbarhet
        Physical_Disk = [math]::Round($phyDisk.CookedValue, 2)   # Legger til diskbruk i prosent, avrundet til 2 desimaler for bedre lesbarhet
        Network_BytesPerSec = [math]::Round($networkInt.Sum, 2)   # Legger til total nettverksbruk i bytes per sekund, avrundet til 2 desimaler for bedre lesbarhet
    }
}

$performanceResults = Invoke-Command -ComputerName dc1,srv1 -ScriptBlock $scriptblock  # Kjør scriptblokken på begge serverne for å hente ytelsesdata
$performanceResults | Export-Csv -Path "C:\Monitoring\RemoteMonitoring.csv" -NoTypeInformation  # Eksporterer resultatene til en CSV-fil for senere analyse eller rapportering

$performanceResults # Skriver ut resultatene i konsollen for å kunne se dem direkte etter kjøring av scriptet

