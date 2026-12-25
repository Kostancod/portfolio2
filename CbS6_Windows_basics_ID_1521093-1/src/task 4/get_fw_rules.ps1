# Names of rules created for the assignment
$ruleNames = @(
    "Block_http_conn",
    "Allow_rdp_conn",
    "Block_ftp_conn",
    "Block_ping_conn"
)

# Get firewall rules
$rules = Get-NetFirewallRule -DisplayName $ruleNames -ErrorAction SilentlyContinue

# Create report
$report = @()
$report += "WINDOWS FIREWALL RULES REPORT"
$report += "================================"
$report += "Computer: $env:COMPUTERNAME"
$report += "Date: $(Get-Date)"
$report += ""

foreach ($rule in $rules) {

    $filter = Get-NetFirewallPortFilter -AssociatedNetFirewallRule $rule

    $protocol = switch ([string]$filter.Protocol) {
        "6" { "TCP" }
        "17" { "UDP" }
        "1" { "ICMPv4" }
        "256" { "Any" }
        default { [string]$filter.Protocol }
    }

    $localPort = $filter.LocalPort -join ", "
    $remotePort = $filter.RemotePort -join ", "

    $report += "Rule name: $($rule.DisplayName)"
    $report += "Enabled: $($rule.Enabled)"
    $report += "Protocol: $protocol"
    $report += "Local port: $localPort"
    $report += "Remote port: $remotePort"
    $report += "Action: $($rule.Action)"
    $report += "Profile: $($rule.Profile)"
    $report += "--------------------------------"
}

# Save report
$folder = Split-Path -Parent $MyInvocation.MyCommand.Path
$reportPath = Join-Path $folder "result.txt"

$report | Out-File -FilePath $reportPath -Encoding UTF8

Write-Host "SUCCESS! Report created:" -ForegroundColor Green
Write-Host $reportPath -ForegroundColor Cyan