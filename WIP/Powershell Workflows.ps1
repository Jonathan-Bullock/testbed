workflow Test-Workflow
{
    Parallel
    {
         Get-Process | Write-Host
         Get-Service | Write-Host
    }
}

#https://learn.microsoft.com/en-us/powershell/module/psworkflow/about/about_workflows?view=powershell-5.1