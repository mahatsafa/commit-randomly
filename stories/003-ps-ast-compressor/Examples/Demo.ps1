# Examples\Demo.ps1
# Demo: Compress a sample script and run the self-extracting launcher.

$projRoot = Split-Path $PSScriptRoot -Parent
. "$projRoot\Invoke-AstCompressor.ps1"

$sampleScript = @"
function Hello {
    param([string]`$Name)
    Write-Output "Hello `$Name"
    Write-Output "Demo complete."
}
Hello -Name "World"
"@

Write-Host "Original script:"
Write-Host $sampleScript

$launcher = New-AstCompressedLauncher -ScriptText $sampleScript

Write-Host "Generated self-extracting launcher:"
Write-Host $launcher

Write-Host "`n--- Executing decompressed script output:"
Invoke-Expression $launcher
