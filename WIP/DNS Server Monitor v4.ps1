<#this Monitor was written with the intent to run on Datto RMM network probes with the possibility for
 being expanded to change DNS providers if DNS filter is failing to resolve so that it fails open instead of closed.
 Jonathan A. Bullock 2024/02/12
 #>
function Test-DnsProviders{
$i = 0..3 #Initialize Array
#check with multiple services for the clients network public IP
$i[0] = (Invoke-RestMethod -Uri "https://ipinfo.io/").ip
$i[1] = (Invoke-WebRequest -Uri "https://api.ipify.org/" -UseBasicParsing).Content
$i[2] = (Invoke-WebRequest -Uri "https://ifconfig.me/ip" -UseBasicParsing).Content
#This value is important since it is also used to check if DNS filter is authenticated
$i[3] = (nslookup myip.dnsfilter.com 2>$null | Select-String -Pattern "\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}" | ForEach-Object { $_.Matches.Value } | Select-Object -Index 1)
#Group the values of the array and return the most common item
$PublicIP = $i | Group-Object | Sort-Object Count -Descending | Select-Object -First 1 -ExpandProperty Name
$ConfirmedCount = ($i.Count)-($i | Group-Object | Sort-Object Count -Descending | Select-Object -First 1 -ExpandProperty count).count

#Check if Public IP is authenticated to DNS Filter.
if ($i[3] -ne $PublicIP){
    $count = $i.Count
    #start Writting Error
    write-host '<-Start Result->'
 	write-host "STATUS=DNS Filter is not authenticated for this network. Need to check that this clients public IP: ($PublicIP) is added under clients site in admin portal. This public IP has been confirmed with $ConfirmedCount of $count Public IP Self Lookup Providers."
 	write-host '<-End Result->'
 	exit 1
 }
    #hope  to insclude environment variable to pull clients site name 





#list of interfaces using the intended source providers
#If the client uses a LAN DNS cache/forwarder a RMM site Variable will need to be added in the format "<IP-1>","<IP-2>" Named LANDNSServer
$IntendedDNS = "103.247.36.36", "103.247.37.37",$env:LANDNSServer

$interFaceCount = $IntendedDNS | ForEach-Object {get-DnsClientServerAddress | Where-Object ServerAddresses -Contains $_}

if ($interFaceCount.Count -lt 1) {
    Write-Error "There are no interfaces on this device with an approved DNS Provider"

    #No error status all is good
    $DNSClientServerAddress = (get-DnsClientServerAddress | Out-String)
    write-host '<-Start Result->'
    $interFaceCount.Count
 	write-host "STATUS=Network Interface DNS provider is not set to DNS Filter. If the client uses a LAN DNS cache/forwarder a RMM site Variable will need to be added in the format "<IP-1>,<IP-2>" Named LANDNSServer or update the interface or disable monitor for this device to add an exclusion with a note on the ticket explaining the reason. Using Servers: "
     get-DnsClientServerAddress
 	write-host '<-End Result->'
 	exit 1
 }

}

Test-DnsProviders


<#
IE needs to have run at least once on a device to be able to do advanced parcing for the invoke-webrequest commandlet.
To get around this need to use -UseBasicParsing flag or possible the below registry tweek

https://stackoverflow.com/questions/38005341/the-response-content-cannot-be-parsed-because-the-internet-explorer-engine-is-no?newreg=77edbd85dc664730b2939043d1c5b157
You can disable need to run Internet Explorer's first launch configuration by running this PowerShell script, it will adjust corresponding registry property:
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Internet Explorer\Main" -Name "DisableFirstRunCustomize" -Value 2
After this, WebClient will work without problems


#>