$serviceScriptBlock = {

    if ($env:COMPUTERNAME -eq "DC1") {
        $services = "NTDS","DNS","Kdc","DFSR","Netlogon"   # Velger tjenester som er relevante for en Domain Controller
    }
    elseif ($env:COMPUTERNAME -eq "SRV1") {  # Velger tjenester som er relevante for en webserver
        $services = "DFS","W3SVC"
    }

    foreach ($svc in $services) {
        $service = Get-Service -Name $svc -ErrorAction SilentlyContinue  # Håndterer tilfeller der tjenesten ikke finnes på serveren

        [PSCustomObject]@{
            ComputerName = $env:COMPUTERNAME  # Legger til datamaskinnavnet for å kunne skille mellom resultatene fra de to serverne
            ServiceName = $svc     # Legger til tjenestenavnet for å kunne identifisere hvilken tjeneste det gjelder
            Status = $service.Status   # Legger til tjenestens status (Running, Stopped, etc.) for å kunne rapportere dette i HTML-rapporten
            Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"   # Legger til et tidsstempel for å kunne se når statusen ble sjekket
        }
    }
}

$serviceResults = Invoke-Command -ComputerName dc1,srv1 -ScriptBlock $serviceScriptBlock  # Kjør scriptblokken på begge serverne for å hente tjenestestatus
$serviceResults | Export-Csv -Path "C:\Monitoring\ServiceStatus.csv" -NoTypeInformation   # Eksporterer resultatene til en CSV-fil for senere analyse eller rapportering

$serviceResults  # Skriver ut resultatene i konsollen for å kunne se dem direkte etter kjøring av scriptet