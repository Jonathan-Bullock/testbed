Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Create the main form
$form = New-Object System.Windows.Forms.Form
$form.Text = "Network Diagnostics Tool"
$form.Size = New-Object System.Drawing.Size(600, 500)
$form.StartPosition = "CenterScreen"

# Create a text box for output
$outputBox = New-Object System.Windows.Forms.TextBox
$outputBox.Location = New-Object System.Drawing.Point(10, 10)
$outputBox.Size = New-Object System.Drawing.Size(560, 300)
$outputBox.Multiline = $true
$outputBox.ScrollBars = "Vertical"
$outputBox.ReadOnly = $true
$form.Controls.Add($outputBox)

# Function to append text to output box
function Write-OutputBox {
    param($Text)
    $outputBox.AppendText("$Text`r`n")
    $outputBox.ScrollToCaret()
}

# Network Diagnostic Functions
function Test-PhysicalLink {
    $ adapters = Get-NetAdapter | Where-Object { $_.Status -eq "Up" }
    if ($adapters) {
        $result = "Physical Link Test: PASSED`r`nConnected Adapters:`r`n"
        foreach ($adapter in $adapters) {
            $result += " - $($adapter.Name): $($adapter.Status)`r`n"
        }
    } else {
        $result = "Physical Link Test: FAILED`r`nNo connected adapters found."
    }
    Write-OutputBox $result
    return $result.Contains("PASSED")
}

function Test-LocalGatewayPing {
    $gateways = (Get-NetRoute -DestinationPrefix "0.0.0.0/0").NextHop
    $result = "Local Gateway Ping Test:`r`n"
    $success = $false
    
    foreach ($gateway in $gateways) {
        if ($gateway -and (Test-Connection -ComputerName $gateway -Count 2 -Quiet)) {
            $result += " - Gateway $gateway: PASSED`r`n"
            $success = $true
        } else {
            $result += " - Gateway $gateway: FAILED`r`n"
        }
    }
    Write-OutputBox $result
    return $success
}

function Test-ISPGatewayPing {
    try {
        $ispGateway = (Invoke-WebRequest -Uri "https://ipinfo.io/ip" -UseBasicParsing).Content.Trim()
        $result = "ISP Gateway Ping Test:`r`n"
        if (Test-Connection -ComputerName $ispGateway -Count 2 -Quiet) {
            $result += " - ISP Gateway $ispGateway: PASSED`r`n"
        } else {
            $result += " - ISP Gateway $ispGateway: FAILED`r`n"
        }
    } catch {
        $result = "ISP Gateway Ping Test: FAILED`r`nError retrieving ISP gateway."
    }
    Write-OutputBox $result
    return $result.Contains("PASSED")
}

function Test-LocalDNS {
    $result = "Local DNS Resolution Test:`r`n"
    $success = $false
    try {
        $localHost = [System.Net.Dns]::GetHostByName("localhost")
        if ($localHost) {
            $result += " - localhost resolution: PASSED`r`n"
            $success = $true
        } else {
            $result += " - localhost resolution: FAILED`r`n"
        }
    } catch {
        $result += " - localhost resolution: FAILED`r`nError: $_`r`n"
    }
    Write-OutputBox $result
    return $success
}

function Test-PublicDNS {
    $result = "Public DNS Resolution Test:`r`n"
    $success = $false
    $testDomains = @("google.com", "cloudflare.com")
    
    foreach ($domain in $testDomains) {
        try {
            $dnsResult = [System.Net.Dns]::GetHostAddresses($domain)
            if ($dnsResult) {
                $result += " - $domain resolution: PASSED`r`n"
                $success = $true
            } else {
                $result += " - $domain resolution: FAILED`r`n"
            }
        } catch {
            $result += " - $domain resolution: FAILED`r`nError: $_`r`n"
        }
    }
    Write-OutputBox $result
    return $success
}

function Test-DNSServersPerInterface {
    $result = "DNS Servers Test per Interface:`r`n"
    $success = $false
    $interfaces = Get-NetIPConfiguration
    
    foreach ($interface in $interfaces) {
        $result += "Interface: $($interface.InterfaceAlias)`r`n"
        $dnsServers = $interface.DNSServer.ServerAddresses
        if ($dnsServers) {
            foreach ($server in $dnsServers) {
                if (Test-Connection -ComputerName $server -Count 2 -Quiet) {
                    $result += " - DNS Server $server: PASSED`r`n"
                    $success = $true
                } else {
                    $result += " - DNS Server $server: FAILED`r`n"
                }
            }
        } else {
            $result += " - No DNS Servers configured`r`n"
        }
        $result += "`r`n"
    }
    Write-OutputBox $result
    return $success
}

# Create buttons for individual tests
$tests = @(
    @{Name="Physical Link"; Func={Test-PhysicalLink}},
    @{Name="Local Gateway Ping"; Func={Test-LocalGatewayPing}},
    @{Name="ISP Gateway Ping"; Func={Test-ISPGatewayPing}},
    @{Name="Local DNS"; Func={Test-LocalDNS}},
    @{Name="Public DNS"; Func={Test-PublicDNS}},
    @{Name="DNS Servers"; Func={Test-DNSServersPerInterface}}
)

$yPos = 320
foreach ($test in $tests) {
    $button = New-Object System.Windows.Forms.Button
    $button.Location = New-Object System.Drawing.Point(10, $yPos)
    $button.Size = New-Object System.Drawing.Size(120, 30)
    $button.Text = $test.Name
    $button.Add_Click($test.Func)
    $form.Controls.Add($button)
    $yPos += 40
}

# Create Run All Tests button
$runAllButton = New-Object System.Windows.Forms.Button
$runAllButton.Location = New-Object System.Drawing.Point(150, 320)
$runAllButton.Size = New-Object System.Drawing.Size(120, 30)
$runAllButton.Text = "Run All Tests"
$runAllButton.Add_Click({
    Write-OutputBox "=== Running All Tests ===`r`n"
    $results = @()
    foreach ($test in $tests) {
        $result = & $test.Func
        $results += @{Name=$test.Name; Passed=$result}
    }
    $summary = "`r`n=== Test Summary ===`r`n"
    foreach ($result in $results) {
        $status = if ($result.Passed) { "PASSED" } else { "FAILED" }
        $summary += "$($result.Name): $status`r`n"
    }
    Write-OutputBox $summary
    [System.Windows.Forms.MessageBox]::Show($summary, "Test Results")
})
$form.Controls.Add($runAllButton)

# Create Clear Output button
$clearButton = New-Object System.Windows.Forms.Button
$clearButton.Location = New-Object System.Drawing.Point(150, 360)
$clearButton.Size = New-Object System.Drawing.Size(120, 30)
$clearButton.Text = "Clear Output"
$clearButton.Add_Click({ $outputBox.Clear() })
$form.Controls.Add($clearButton)

# Show the form
[void]$form.ShowDialog()
