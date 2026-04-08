# Test for weak passwords
$weakPasswords = Get-Content "common-passwords.txt"
$domain = "InfraIT.sec"

# Get all domain users
$users = Get-ADUser -Filter * -Properties SamAccountName | 
         Where-Object { $_.Enabled -eq $true }

Write-Host "Testing for weak passwords..." -ForegroundColor Yellow
Write-Host "Total users to test: $($users.Count)`n" -ForegroundColor Cyan

$vulnerableAccounts = @()

foreach ($user in $users) {
    $username = $user.SamAccountName
    
    foreach ($password in $weakPasswords) {
        try {
            $secPassword = ConvertTo-SecureString $password -AsPlainText -Force
            $cred = New-Object System.Management.Automation.PSCredential ("$domain\$username", $secPassword)
            
            # Test authentication
            $connection = New-Object System.DirectoryServices.DirectoryEntry("LDAP://DC1", $cred.UserName, $password)
            
            if ($connection.Name) {
                Write-Host "✗ VULNERABLE: $username uses password: $password" -ForegroundColor Red
                $vulnerableAccounts += [PSCustomObject]@{
                    Username = $username
                    Password = $password
                }
            }
        }
        catch {
            # Authentication failed - good!
        }
    }
}

# Summary
Write-Host "`n=== SUMMARY ===" -ForegroundColor Cyan
if ($vulnerableAccounts.Count -eq 0) {
    Write-Host "✓ No weak passwords found! (GOOD)" -ForegroundColor Green
} else {
    Write-Host "✗ Found $($vulnerableAccounts.Count) accounts with weak passwords:" -ForegroundColor Red
    $vulnerableAccounts | Format-Table -AutoSize
}