# Hente faktiske CPU-målinger. 
# Kommandoen kjører i 20 sekunder, der den tar en ny måling hvert 2. sekund og tar 10 måliger. 
Get-Counter -Counter "\Processor(_Total)\% Processor Time" -SampleInterval 2 -MaxSamples 30 | 
    ForEach-Object {
        [PSCustomObject]@{
            Timestamp = $_.Timestamp
            Computer = $_.CounterSamples[0].Path.Split('\')[2]
            Counter = $_.CounterSamples[0].Path
            Value = [math]::Round($_.CounterSamples[0].CookedValue, 2)
        }
    } | Export-Csv -Path "$PSScriptRoot\CPU_Monitoring.csv" -NoTypeInformation

# Memory
Get-Counter -Counter "\Memory\Available Bytes" -SampleInterval 2 -MaxSamples 10 | 
    ForEach-Object {
        [PSCustomObject]@{
            Timestamp = $_.Timestamp
            Computer = $_.CounterSamples[0].Path.Split('\')[2]
            Counter = $_.CounterSamples[0].Path
            Value = [math]::Round($_.CounterSamples[0].CookedValue, 2)
        }
    } | Export-Csv -Path "$PSScriptRoot\Memory_Monitoring.csv" -NoTypeInformation

# Disk
Get-Counter -Counter "\PhysicalDisk(_Total)\% Disk Time" -SampleInterval 2 -MaxSamples 10 | 
    ForEach-Object {
        [PSCustomObject]@{
            Timestamp = $_.Timestamp
            Computer = $_.CounterSamples[0].Path.Split('\')[2]
            Counter = $_.CounterSamples[0].Path
            Value = [math]::Round($_.CounterSamples[0].CookedValue, 2)
        }
    } | Export-Csv -Path "$PSScriptRoot\Disk_Monitoring.csv" -NoTypeInformation

# Network 
Get-Counter -Counter "\Network Interface(*)\Bytes Total/sec" -SampleInterval 2 -MaxSamples 10 | 
    ForEach-Object {
        [PSCustomObject]@{
            Timestamp = $_.Timestamp
            Computer = $_.CounterSamples[0].Path.Split('\')[2]
            Counter = $_.CounterSamples[0].Path
            Value = [math]::Round($_.CounterSamples[0].CookedValue, 2)
        }
    } | Export-Csv -Path "$PSScriptRoot\Network_Monitoring.csv" -NoTypeInformation