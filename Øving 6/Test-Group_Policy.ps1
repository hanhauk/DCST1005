# Test spesifikke GPO-innstillinger
$computers = @("DC1", "SRV1", "CL1")

foreach ($computer in $computers) {
    Write-Host "`n=== GPO Settings on $computer ===" -ForegroundColor Cyan
    
    # Test Password Policy (på DC1)
    if ($computer -eq "DC1") {
        Write-Host "`nPassword Policy:" -ForegroundColor Yellow
        net accounts /domain
    }
    
    # Test Audit Policy
    Write-Host "`nAudit Policy:" -ForegroundColor Yellow
    Invoke-Command -ComputerName $computer -ScriptBlock {
        auditpol /get /category:*
    }
}