<#Uninstall Datto RMM
intentions is that this would be deployed using GPO or Intune
Created by: Jonthan Bullock 20240206
#>


# List of host names to exclude 
$hostNameList = @(
"DC-01",
"DC-02",
"DC01",
)

# Host name to check
$checkHostName = (hostname)

# Check if the host name is in the list
if ($hostNameList -contains $checkHostName) {
 Write-error "Host name is in the exclusions list. Exiting with Error"
 Exit 1 #exit with error
} else {
  Write-Host "Host name is not in the exclusions list. Proceeding with Uninstall"
  winget uninstall CentraStage  --accept-source-agreements
}