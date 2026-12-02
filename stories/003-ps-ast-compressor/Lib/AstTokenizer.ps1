# Lib\AstTokenizer.ps1
# Parses PowerShell AST script structure, counts token frequencies, and generates symbol mapping tables.

function Get-AstScriptToken {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$ScriptText
    )

    $parseErrors = $null
    $tokens = $null
    $scriptAst = [System.Management.Automation.Language.Parser]::ParseInput($ScriptText, [ref]$tokens, [ref]$parseErrors)

    if ($parseErrors -and $parseErrors.Count -gt 0) {
        $errorMsg = ($parseErrors | ForEach-Object { $_.Message }) -join "; "
        throw "AST Parsing failed: $errorMsg"
    }

    $extractedTokens = [System.Collections.Generic.List[string]]::new()

    foreach ($token in $tokens) {
        if (-not [string]::IsNullOrWhiteSpace($token.Text)) {
            $extractedTokens.Add($token.Text)
        }
    }

    $astNodes = $scriptAst.FindAll({ $true }, $true)
    foreach ($node in $astNodes) {
        if ($node -is [System.Management.Automation.Language.VariableExpressionAst]) {
            $extractedTokens.Add('$' + $node.VariablePath.UserPath)
        } elseif ($node -is [System.Management.Automation.Language.CommandAst]) {
            $cmdName = $node.GetCommandName()
            if (-not [string]::IsNullOrEmpty($cmdName)) {
                $extractedTokens.Add($cmdName)
            }
        }
    }

    return $extractedTokens.ToArray()
}

function Get-TokenFrequencyTable {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string[]]$Tokens
    )

    $frequencyMap = @{}

    foreach ($token in $Tokens) {
        if ($frequencyMap.ContainsKey($token)) {
            $frequencyMap[$token]++
        } else {
            $frequencyMap[$token] = 1
        }
    }

    $sortedList = [System.Collections.Generic.List[PSCustomObject]]::new()
    foreach ($key in $frequencyMap.Keys) {
        $sortedList.Add([PSCustomObject]@{
            Token = $key
            Count = $frequencyMap[$key]
        })
    }

    return ($sortedList | Sort-Object -Property Count -Descending)
}

function New-AstDictionary {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        $FrequencyTable,

        [int]$MinFrequency = 1
    )

    $map = [ordered]@{}
    $reverseMap = [ordered]@{}
    $id = 0

    foreach ($entry in $FrequencyTable) {
        if ($entry.Count -ge $MinFrequency) {
            $tokenStr = $entry.Token
            if (-not $map.Contains($tokenStr)) {
                $map[$tokenStr] = $id
                $reverseMap[$id] = $tokenStr
                $id++
            }
        }
    }

    return [PSCustomObject]@{
        Map        = $map
        ReverseMap = $reverseMap
        Size       = $map.Count
    }
}
