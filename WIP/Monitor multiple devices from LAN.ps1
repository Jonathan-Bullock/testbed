$monitors = $env:monitors
$monitors = @("example.com", "192.0.2.10", "google.com") #for Testing

#check that the variable has been defined 
if($monitors -eq $null){
        write-host '<-Start Result->'
 	    write-host "STATUS=The Monitors Variable is Null. Exiting since there is notheing to monitor."
 	    write-host '<-End Result->'
 	    exit 0
    }
#check that there are addresses in the variable
#Exit early if either of the above are not the correct values. Don't need to wast time doing evaluation if there are not host to monitor
#should write a message for the ealry status to indicate the above.




Test-Connection -ComputerName $monitors

foreach ($i in $monitors){
Test-NetConnection $i -WarningVariable $warning

}


$war



(write-warning "test") 3> $warning
$warning

