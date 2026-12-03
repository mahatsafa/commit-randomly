# Lib\AstEncoder.ps1
# Encodes tokenized scripts using a dictionary, and decodes payloads.

function Convert-TokensToIndices {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string[]]$Tokens,
        [Parameter(Mandatory=$true)]
        [hashtable]$TokenToIndexMap
    )
    $indices = foreach ($t in $Tokens) {
        if (-not $TokenToIndexMap.ContainsKey($t)) {
            throw "Token '$t' not found in dictionary map."
        }
        $TokenToIndexMap[$t]
    }
    return ,$indices
}

function Convert-IndicesToTokens {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [int[]]$Indices,
        [Parameter(Mandatory=$true)]
        [hashtable]$IndexToTokenMap
    )
    $tokens = foreach ($i in $Indices) {
        if (-not $IndexToTokenMap.ContainsKey($i)) {
            throw "Index '$i' not found in reverse dictionary."
        }
        $IndexToTokenMap[$i]
    }
    return ,$tokens
}

function Encode-AstTokens {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string[]]$Tokens,
        [Parameter(Mandatory=$true)]
        $Dictionary
    )
    $indices = Convert-TokensToIndices -Tokens $Tokens -TokenToIndexMap $Dictionary.Map

    # Minimalistic: encode as byte array (1 index per byte, 0-based, max 255 tokens)
    if ($Dictionary.Size -gt 255) {
        throw "Dictionary too large for simple 1-byte encoding."
    }
    $bytes = [byte[]]@($indices)
    return $bytes
}

function Decode-AstTokens {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [byte[]]$Payload,
        [Parameter(Mandatory=$true)]
        $Dictionary
    )
    $indices = foreach ($b in $Payload) { [int]$b }
    $tokens = Convert-IndicesToTokens -Indices $indices -IndexToTokenMap $Dictionary.ReverseMap
    return ,$tokens
}

function Join-TokensAsScript {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string[]]$Tokens
    )
    # Very basic: join with spaces, not reconstructing perfect PowerShell syntax
    return ($Tokens -join " ")
}

function Encode-AstScript {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string]$ScriptText,
        [Parameter(Mandatory=$true)]
        $Dictionary
    )
    . "$PSScriptRoot\AstTokenizer.ps1"
    $tokens = Get-AstScriptToken -ScriptText $ScriptText
    $payload = Encode-AstTokens -Tokens $tokens -Dictionary $Dictionary
    return $payload
}

function Decode-AstPayload {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [byte[]]$Payload,
        [Parameter(Mandatory=$true)]
        $Dictionary
    )
    $tokens = Decode-AstTokens -Payload $Payload -Dictionary $Dictionary
    $scriptText = Join-TokensAsScript -Tokens $tokens
    return $scriptText
}

Export-ModuleMember -Function *-Ast*,Convert-TokensToIndices,Convert-IndicesToTokens,Join-TokensAsScript
