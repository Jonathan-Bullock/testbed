#Install Microsoft Graph PowerShell SDK
Install-Module Microsoft.Graph -Scope CurrentUser
#Authenticate to Microsoft Graph:
Connect-MgGraph -Scopes "Directory.Read.All"
# Import the Microsoft Graph module
Import-Module Microsoft.Graph

# Authenticate to Microsoft Graph
Connect-MgGraph -Scopes "Directory.Read.All"

# Get the list of tenants
$tenants = Get-MgDirectoryTenant

# Extract tenant IDs and display them
$tenantIds = $tenants.Id
$tenantIds
# Store the tenant IDs in a variable for further processing
$tenantIdsList = @()

foreach ($tenant in $tenants) {
    $tenantIdsList += $tenant.Id
}

# Display the tenant IDs
$tenantIdsList



Install-Module MSOnline

$tenantIds = @(
    "tenantID1",  # Replace with actual tenant IDs
    "tenantID2",
    "tenantID3"
)

# Import the MSOnline module
Import-Module MSOnline

# Function to get MFA status of users
function Get-MFAStatus {
    $MFAStatus = @()

    $users = Get-MsolUser -All

    foreach ($user in $users) {
        $strongAuthMethods = $user.StrongAuthenticationMethods
        $mfaEnabled = $strongAuthMethods.Count -gt 0

        $MFAStatus += [PSCustomObject]@{
            TenantID          = $currentTenantID
            UserPrincipalName = $user.UserPrincipalName
            DisplayName       = $user.DisplayName
            MFAEnabled        = $mfaEnabled
        }
    }

    return $MFAStatus
}

$allTenantsMFAStatus = @()

foreach ($tenantID in $tenantIds) {
    $currentTenantID = $tenantID

    # Connect to the tenant
    Connect-MsolService -TenantId $currentTenantID

    # Get MFA status for the current tenant
    $tenantMFAStatus = Get-MFAStatus

    # Add the tenant's MFA status to the overall list
    $allTenantsMFAStatus += $tenantMFAStatus
}

# Export the combined MFA status report to CSV
$allTenantsMFAStatus | Export-Csv -Path "C:\Path\To\Export\AllTenantsMFAStatusReport.csv" -NoTypeInformation