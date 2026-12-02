# Tests\TestTokenizer.ps1
. "$PSScriptRoot\..\Lib\AstTokenizer.ps1"

$sampleScript = @"
function Get-Greeting {
    param([string]`$Name)
    Write-Output "Hello `$Name"
    Write-Output "Welcome `$Name"
}
Get-Greeting -Name "World"
"@

$tokens = Get-AstScriptToken -ScriptText $sampleScript
$freqTable = Get-TokenFrequencyTable -Tokens $tokens
$dictionary = New-AstDictionary -FrequencyTable $freqTable -MinFrequency 1

Write-Output "Tokens extracted: $($tokens.Count)"
Write-Output "Unique dictionary symbols: $($dictionary.Size)"
Write-Output "Top token: $($freqTable[0].Token) (count: $($freqTable[0].Count))"
