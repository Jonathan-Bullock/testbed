$usrS1Token = $env:usrS1Token
if (Test-Path variable:$usrS1Token) {
    Write-Warning "Datto RMM Site Variable is missing to activate this product. Attepting to continue without..."
}

.\SentinelOne_windows.exe -t $usrS1Token /q /NO RESTART

write-host $usrS1Token