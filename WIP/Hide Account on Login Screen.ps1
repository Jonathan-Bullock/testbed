# Set the variable for the registry path
$registryPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon\SpecialAccounts\UserList"
get-ItemProperty -Path $registryPath

#Create base path if it doesn't exist
if (-not (Test-Path $registryPath)) {
    Write-Host "Path Doesn't exist and is now being created"
    New-Item -Path $registryPath -Force
}

$registryPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon\SpecialAccounts\"

Get-ChildItem -Path $registryPath


    Get-ChildItem -Path $registryPath | Select-Object -ExpandProperty PSChildName
} else {
    Write-Warning "The registry key was not found. This usually means no accounts are hidden via this method."
}


Set-ItemProperty -Path $registryPath -Name "support" -Value 0



Get-ChildItem -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon\SpecialAccounts"


