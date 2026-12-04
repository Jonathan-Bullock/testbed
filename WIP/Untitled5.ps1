function Get-FirstCharacters {
    param (
        [string]$inputString
    )

    $words = $inputString -split '\s+'
    
    $result = $words | ForEach-Object {
        if ($_ -ne "") {
            $_.Substring(0,1)
        }
    }

    $result -join ''
}

# Example usage:
$inputString = "Hello World"
$firstCharacters = Get-FirstCharacters -inputString $inputString
Write-Output $firstCharacters
