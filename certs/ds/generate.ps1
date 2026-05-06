# Generates a self-signed PEM keypair for ping-ds and distributes it to the
# DS and IDM build contexts. Re-run with -Force to rotate.
#
# Usage:
#   ./certs/ds/generate.ps1
#   ./certs/ds/generate.ps1 -Force

[CmdletBinding()]
param(
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$RepoRoot   = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$WorkDir    = Join-Path $RepoRoot 'certs\ds'
$DsCertDir  = Join-Path $RepoRoot 'ds\certs'
$IdmCertDir = Join-Path $RepoRoot 'openidm\certs'

$CertPem = Join-Path $WorkDir 'cert.pem'
$KeyPem  = Join-Path $WorkDir 'key.pem'

if ((Test-Path $CertPem) -and -not $Force) {
    Write-Host "ds cert already exists at $CertPem (use -Force to regenerate)"
} else {
    Write-Host "Generating self-signed cert for CN=ping-ds (SAN: ping-ds, localhost, 127.0.0.1)..."
    New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null
    docker run --rm -v "${WorkDir}:/out" alpine/openssl req `
        -x509 -newkey rsa:2048 -nodes -days 3650 `
        -keyout /out/key.pem -out /out/cert.pem `
        -subj "/CN=ping-ds" `
        -addext "subjectAltName=DNS:ping-ds,DNS:localhost,IP:127.0.0.1" `
        -addext "keyUsage=digitalSignature,keyEncipherment,dataEncipherment,keyCertSign,cRLSign" `
        -addext "extendedKeyUsage=serverAuth,clientAuth"
    if ($LASTEXITCODE -ne 0) { throw "openssl failed (exit $LASTEXITCODE)" }
}

# Distribute to the DS build context. PingDS PEM key manager wants a single
# file containing cert+key; the trust manager wants the public cert.
New-Item -ItemType Directory -Force -Path $DsCertDir | Out-Null
# Byte-level concat preserves openssl's LF endings; Get-Content/Set-Content
# would either flatten line breaks (-NoNewline) or convert them to CRLF.
$KeypairBytes = [System.IO.File]::ReadAllBytes($CertPem) + [System.IO.File]::ReadAllBytes($KeyPem)
[System.IO.File]::WriteAllBytes((Join-Path $DsCertDir 'ssl-key-pair'), $KeypairBytes)
[System.IO.File]::WriteAllBytes((Join-Path $DsCertDir 'master-key'),   $KeypairBytes)
Copy-Item -Force $CertPem (Join-Path $DsCertDir 'trust.pem')

# Distribute to the IDM build context (public cert only).
New-Item -ItemType Directory -Force -Path $IdmCertDir | Out-Null
Copy-Item -Force $CertPem (Join-Path $IdmCertDir 'ds-ca.pem')

Write-Host "Done. Cert distributed to:"
Write-Host "  $DsCertDir"
Write-Host "  $IdmCertDir"
