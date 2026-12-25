# Check administrator privileges
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)

if (-not $principal.IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)) {
    Write-Host "ERROR: Run PowerShell as Administrator!" -ForegroundColor Red
    exit 1
}

# Set file paths
$folder = Split-Path -Parent $MyInvocation.MyCommand.Path
$reportPath = Join-Path $folder "secpol.txt"
$tempPath = Join-Path $env:TEMP "security_export.inf"

Write-Host "Collecting security policies..."

# Export local security policy
secedit.exe /export /cfg $tempPath /areas SECURITYPOLICY USER_RIGHTS

if ($LASTEXITCODE -ne 0) {
    Write-Host "Export failed!" -ForegroundColor Red
    exit 1
}

# Read exported policy
$policy = Get-Content $tempPath

# Create report
$report = @()
$report += "WINDOWS SECURITY POLICY REPORT"
$report += "================================"
$report += "Computer: $env:COMPUTERNAME"
$report += "Date: $(Get-Date)"
$report += ""
$report += "PASSWORD POLICY"
$report += "================================"

$report += $policy | Where-Object {
    $_ -match '^\[System Access\]' -or
    $_ -match '^(MinimumPasswordLength|MaximumPasswordAge|MinimumPasswordAge|PasswordComplexity|PasswordHistorySize)\s*='
}

$report += ""
$report += "ADDITIONAL ACCOUNT SETTINGS"
$report += "================================"
$report += net accounts

$report += ""
$report += "FULL SECURITY POLICY EXPORT"
$report += "================================"
$report += $policy

# Save report
$report | Out-File -FilePath $reportPath -Encoding UTF8

# Remove temporary file
Remove-Item $tempPath -Force -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "SUCCESS! Report created:" -ForegroundColor Green
Write-Host $reportPath -ForegroundColor Cyan