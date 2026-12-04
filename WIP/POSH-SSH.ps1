Install-Module -Name Posh-SSH
import-Module -Name Posh-SSH

foreach($switch in $list){
    $connection  = New-SSHSession -ComputerName $switch.ip -Credential $credentials -AcceptKey:$true
    $session = Get-SSHSession -ComputerName $switch.ip
    $stream.WriteLine("Show Mac-address")
    $macaddress= $stream.Read()

    $session = Get-SSHSession
}

Get-SSHSession


New-SSHSession -ComputerName 192.168.1.1 -Credential $credentials -AcceptKey:$true


$start = Get-Date
$i = 100
while ($i -gt 0){
(Invoke-SSHCommand -SessionId 8 -Command "ping 192.168.1.1").output
$i = $i - 1
}
$start = Get-Date
sleep 1
(get-date)-$start


Invoke-SSHCommand -SessionId 6 -Command "ping 192.168.1.1"

$sessionOption = New-SSHSessionOption -OperationTimeout 30000
New-SSHSession -ComputerName 192.168.1.1 -Credential $credential -SessionOption -OperationTimeout 30000



<#Getting Error:

PS C:\Users\<USER>> Invoke-SSHCommand -SessionId 8 -Command "ping 192.168.1.1"
Exception calling "BeginExecute" with "0" argument(s): "An established connection was aborted by the server."
At C:\Program Files\WindowsPowerShell\Modules\Posh-SSH\3.2.0\Posh-SSH.psm1:377 char:17
+                 $Async = $cmd.BeginExecute()
+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException
    + FullyQualifiedErrorId : SshConnectionException
 
Exception calling "EndExecute" with "1" argument(s): "Value cannot be null.
Parameter name: asyncResult"
At C:\Program Files\WindowsPowerShell\Modules\Posh-SSH\3.2.0\Posh-SSH.psm1:294 char:25
+                         $Output = $_.cmd.EndExecute($_.Async)
+                         ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException
    + FullyQualifiedErrorId : ArgumentNullException
 
#>