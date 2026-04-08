$webPath = "\\srv1\c$\inetpub\wwwroot"  # Definerer en sti for å lagre HTML-rapportene, som er tilgjengelig via webserveren på SRV1

$performanceResults = Import-Csv "C:\Monitoring\RemoteMonitoring.csv"
$serviceResults     = Import-Csv "C:\Monitoring\ServiceStatus.csv"
$failedLogins       = Import-Csv "C:\Monitoring\FailedLogins.csv"


$performanceResults | ConvertTo-Html -Title "Performance Overview" -PreContent "<h1>Infrastructure Performance Overview</h1>" |
    Out-File "$webPath\performanceoverview.html"  # Lagrer den genererte HTML-siden i webserverens rotmappe, slik at den kan nås via en nettleser

$serviceResults | ConvertTo-Html -Title "Service Status" -PreContent "<h1>Infrastructure Service Status</h1>" |
    Out-File "$webPath\servicestatus.html"   # Lagrer den genererte HTML-siden i webserverens rotmappe

$failedLogins | ConvertTo-Html -Title "Failed Logins" -PreContent "<h1>Failed Logins (Last 24h)</h1>" |
    Out-File "$webPath\failedlogins.html"  # Lagrer den genererte HTML-siden for mislykkede innloggingsforsøk i webserverens rotmappe


$indexContent = @"
<h1>Infrastructure Dashboard</h1>
<ul>
    <li><a href='performanceoverview.html'>Performance Overview</a></li>
    <li><a href='servicestatus.html'>Service Status</a></li>
    <li><a href='failedlogins.html'>Failed Logins</a></li>
</ul>
"@

$indexContent | Out-File "$webPath\index.html"  # Lagrer den genererte index-siden i webserverens rotmappe, slik at den kan nås via en nettleser
