# Test Security Settings på alle servere
$computers = @("DC1", "SRV1", "CL1")

foreach ($computer in $computers) {
    Write-Host "`n=== Testing $computer ===" -ForegroundColor Cyan
    
    # Test 1: SMBv1 Protocol (skal være disabled)
    Write-Host "`nChecking SMBv1 status..." -ForegroundColor Yellow
    $smb1 = Invoke-Command -ComputerName $computer -ScriptBlock {
        Get-WindowsOptionalFeature -Online -FeatureName SMB1Protocol
    }
    
    if ($smb1.State -eq "Disabled") {
        Write-Host "✓ SMBv1 is disabled (GOOD)" -ForegroundColor Green
    } else {
        Write-Host "✗ SMBv1 is enabled (SECURITY RISK)" -ForegroundColor Red
    }
    
    # Test 2: Windows Firewall Status
    Write-Host "`nChecking Windows Firewall..." -ForegroundColor Yellow
    $firewall = Invoke-Command -ComputerName $computer -ScriptBlock {
        Get-NetFirewallProfile | Select-Object Name, Enabled
    }
    
    foreach ($profile in $firewall) {
        if ($profile.Enabled) {
            Write-Host "✓ $($profile.Name) profile is enabled (GOOD)" -ForegroundColor Green
        } else {
            Write-Host "✗ $($profile.Name) profile is disabled (BAD)" -ForegroundColor Red
        }
    }
    
    # Test 3: PowerShell Execution Policy
    Write-Host "`nChecking PowerShell Execution Policy..." -ForegroundColor Yellow
    $execPolicy = Invoke-Command -ComputerName $computer -ScriptBlock {
        Get-ExecutionPolicy
    }
    Write-Host "Execution Policy: $execPolicy" -ForegroundColor White
    
    # Test 4: Local Administrator Accounts
    Write-Host "`nChecking local administrators..." -ForegroundColor Yellow
    $admins = Invoke-Command -ComputerName $computer -ScriptBlock {
        Get-LocalGroupMember -Group "Administrators" | Select-Object Name
    }
    Write-Host "Local Administrators:" -ForegroundColor White
    $admins | ForEach-Object { Write-Host "  - $($_.Name)" }
}