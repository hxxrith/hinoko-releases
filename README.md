# Hinoko Releases

Public binary releases for [Hinoko Dynamic Island](https://hinoko.hxxrith.cv).

## Maintainer gate for new Windows binary releases

Release ZIPs for v1.10.0 and v1.11.0 contain unsigned legacy executables. A matching SHA-256 hash checks file integrity but is not proof of publisher identity. Do not claim those versions are signed.

For a **new** release, build from a reviewed source commit on Windows. Sign the standalone EXE with the approved code-signing certificate (hardware token, Windows certificate store, or your organization's managed signing service), using SHA-256 and an RFC 3161 timestamp. Do not use a self-signed replacement or commit the signing key, certificate password, or credential files. Record the approved signer thumbprint independently of the signed file. See [Microsoft SignTool documentation](https://learn.microsoft.com/en-us/windows/win32/seccrypto/signtool).

Before packaging or publishing, run the release gate in Windows PowerShell 5.1. It fails unless the EXE has a trusted, embedded, timestamped Authenticode signature from the intended signer:

```powershell
.\Test-ReleaseExecutable.ps1 -Path '.\Hinoko-DynamicIsland-Windows-x64.exe' -ExpectedSignerThumbprint '<APPROVED_40_HEX_THUMBPRINT>'
```

Use the SHA-256 returned by this check to generate `SHA256SUMS.txt` **after signing**, place the signed EXE in the ZIP, and extract the final ZIP to a clean location to run the gate again. Publish the new ZIP and its checksums only when both checks pass. If signing credentials are unavailable, do not publish a new Windows binary as signed; publish source only or wait for the authorized signing operator. This procedure does not modify existing release assets.
