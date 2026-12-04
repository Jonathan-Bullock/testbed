(New-Object System.Net.WebClient).DownloadFile("https://www.noip.com/download/windows/latest","$file")
$env:TEMPAgentInstall.exe /?

Invoke-WebRequest -Uri "https://www.noip.com/download/windows/latest" -OutFile ".\NOIP-DUC.EXE"
.\NOIP-DUC.EXE

Start-Process msiexec.exe -ArgumentList '/i', '.\NOIP-DUC.EXE', '/quiet', '/norestart' -Wait

Start-Process msiexec.exe -ArgumentList '/i', '.\NOIP-DUC.EXE', '/quiet', '/norestart', '/L*V', '.\install.log' -Wait

MSIEXEC.EXE /".\NOIP-DUC.EXE" /quite /norestart /log ".\noipinstall-log.txt"


(New-Object System.Net.WebClient).DownloadFile("https://<RMM_HOST>/csm/profile/downloadAgent/<SITE_AGENT_ID>", "$env:TEMP/AgentInstall.exe");start-process "$env:TEMP/AgentInstall.exe"