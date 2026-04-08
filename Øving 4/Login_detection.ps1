$logScriptBlock = {

    Get-WinEvent -FilterHashtable @{ # Henter mislykkede innloggingsforsøk fra sikkerhetsloggen
        LogName='Security'  # Spesifiserer at man vil hente hendelser fra sikkerhetsloggen
        Id=4625  # Spesifiserer at man vil hente hendelser med ID 4625, som representerer mislykkede innloggingsforsøk
        StartTime=(Get-Date).AddHours(-24)  # Spesifiserer at man vil hente hendelser som har skjedd i løpet av de siste 24 timene
    } | ForEach-Object {  # ForEach-Object brukes for å transformere hver hendelse til et mer lesbart format

        [PSCustomObject]@{  # Oppretter et tilpasset objekt for hver hendelse, som gjør det enklere å eksportere til CSV senere
            ComputerName = $env:COMPUTERNAME   #| Legger til datamaskinnavnet for å kunne skille mellom resultatene fra de to serverne
            TimeCreated = $_.TimeCreated  # Legger til tidspunktet for når innloggingsforsøket skjedde
            Message = $_.Message  # Legger til selve meldingen fra hendelsen som inneholder informasjon om hvem som prøvde å logge inn og hvorfor det mislyktes
        }
    }
}

$failedLogins = Invoke-Command -ComputerName dc1,srv1 -ScriptBlock $logScriptBlock  # Kjører scriptblokken på begge serverne for å hente mislykkede innloggingsforsøk
$failedLogins | Export-Csv -Path "C:\Monitoring\FailedLogins.csv" -NoTypeInformation # Eksporterer resultatene til en CSV-fil for senere analyse eller rapportering

$failedLogins
