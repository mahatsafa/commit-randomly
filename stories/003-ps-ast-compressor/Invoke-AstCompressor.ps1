# Invoke-AstCompressor.ps1
# Generates a self-extracting compressed script payload with inline bootstrap.

. "$PSScriptRoot\Lib\AstTokenizer.ps1"
. "$PSScriptRoot\Lib\AstEncoder.ps1"

function Export-AstDictionary {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        $Dictionary
    )
    # Serialize as JSON, but only the map (token->index)
    $map = @{}
    foreach ($k in $Dictionary.Map.Keys) { $map[$k] = $Dictionary.Map[$k] }
    return ($map | ConvertTo-Json -Compress)
}

function Import-AstDictionary {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Json
    )
    $map = ConvertFrom-Json $Json
    $rev = @{}
    foreach ($k in $map.Keys) {
        $idx = [int]$map[$k]
        $rev[$idx] = $k
    }
    return [PSCustomObject]@{
        Map        = $map
        ReverseMap = $rev
        Size       = $map.Count
    }
}

function Convert-BytesToBase64 {
    param([byte[]]$Bytes)
    return [Convert]::ToBase64String($Bytes)
}

function Convert-Base64ToBytes {
    param([string]$Base64)
    return [Convert]::FromBase64String($Base64)
}

function New-AstCompressedLauncher {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$ScriptText
    )
    # 1. Tokenize and build dictionary
    $tokens = Get-AstScriptToken -ScriptText $ScriptText
    $freq   = Get-TokenFrequencyTable -Tokens $tokens
    $dict   = New-AstDictionary -FrequencyTable $freq -MinFrequency 1

    # 2. Encode payload
    $payloadBytes = Encode-AstTokens -Tokens $tokens -Dictionary $dict
    $payloadB64 = Convert-BytesToBase64 $payloadBytes
    $dictJson = Export-AstDictionary $dict

    # 3. Compose bootstrap code
    # (Minimal version: reconstruct and Invoke-Expression)
    $bootstrap = @"
`$dictJson  = @'
$dictJson
'@
`$payloadB64 = '$payloadB64'

function Convert-Base64ToBytes([string]`$b64) { [Convert]::FromBase64String(`$b64) }
`$payload = Convert-Base64ToBytes `$payloadB64

function Import-AstDictionary([string]`$Json) {
    `$map=ConvertFrom-Json `$Json
    `$rev=@{}; foreach(`$k in `$map.Keys){`$idx=[int]`$map[`$k];`$rev[`$idx]=`$k}
    [PSCustomObject]@{Map=`$map;ReverseMap=`$rev;Size=`$map.Count}
}
`$dict = Import-AstDictionary `$dictJson

function Convert-IndicesToTokens(`$Indices,`$IndexToTokenMap) {
    foreach(`$i in `$Indices){if(-not `$IndexToTokenMap.ContainsKey(`$i)){throw "Index not found"} `$IndexToTokenMap[`$i]}
}

function Join-TokensAsScript([string[]]`$Tokens) { `$Tokens -join " " }

`$tokens = Convert-IndicesToTokens ([int[]]`$payload) `$dict.ReverseMap
`$script = Join-TokensAsScript `$tokens

Invoke-Expression `$script
"@
    return $bootstrap
}

Export-ModuleMember -Function New-AstCompressedLauncher
