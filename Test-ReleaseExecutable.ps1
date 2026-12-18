#requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Path,

    # Pin a certificate thumbprint from the maintainer's trusted records.
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Fa-f0-9]{40}$')]
    [string]$ExpectedSignerThumbprint
)

$ErrorActionPreference = 'Stop'
$file = Get-Item -LiteralPath $Path
if ($file.PSIsContainer -or $file.Extension -ine '.exe') {
    throw 'Pass the standalone Windows .exe, not the ZIP or a directory.'
}
$signature = Get-AuthenticodeSignature -LiteralPath $file.FullName
if ($signature.Status -ne 'Valid' -or $null -eq $signature.SignerCertificate) {
    throw "Release executable does not have a trusted signature: $($signature.Status)."
}
if ($signature.SignatureType -ne 'Authenticode') {
    throw 'Expected an embedded Authenticode signature, not a local catalog signature.'
}
if ($signature.SignerCertificate.Thumbprint -ine $ExpectedSignerThumbprint) {
    throw 'Release executable signer does not match the approved release certificate.'
}
if ($null -eq $signature.TimeStamperCertificate) {
    throw 'Release executable signature is not timestamped.'
}

Get-FileHash -Algorithm SHA256 -LiteralPath $file.FullName
