$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$packages = @(Get-ChildItem -Directory -LiteralPath "$env:RUNNER_TEMP/dist")
if ($packages.Count -ne 1) { throw 'Expected one Windows game directory.' }
$game = $packages[0].FullName
$executables = @("$game/Main.exe", "$game/Binaries/Main.exe")
foreach ($file in $executables + @("$game/Assets.ldpak", "$game/Data.ldpak", "$game/Scripts.ldpak")) {
    if ((Get-Item -LiteralPath $file).Length -eq 0) { throw "Empty file: $file" }
}
if (-not (Get-ChildItem -File -Path "$game/Binaries/*.dll")) { throw 'Missing Windows runtime DLLs.' }

if ($env:WINDOWS_SIGNING_CERTIFICATE -or $env:WINDOWS_SIGNING_CERTIFICATE_PASSWORD) {
    if (-not ($env:WINDOWS_SIGNING_CERTIFICATE -and $env:WINDOWS_SIGNING_CERTIFICATE_PASSWORD)) {
        throw 'Set both WINDOWS_SIGNING_CERTIFICATE and WINDOWS_SIGNING_CERTIFICATE_PASSWORD.'
    }
    $pfx = Join-Path $env:RUNNER_TEMP 'xxmt-signing.pfx'
    $cert = $null
    try {
        [IO.File]::WriteAllBytes($pfx, [Convert]::FromBase64String($env:WINDOWS_SIGNING_CERTIFICATE))
        $password = ConvertTo-SecureString $env:WINDOWS_SIGNING_CERTIFICATE_PASSWORD -AsPlainText -Force
        $cert = Import-PfxCertificate -FilePath $pfx -Password $password -CertStoreLocation Cert:\CurrentUser\My
        if (-not $cert.HasPrivateKey) { throw 'Missing code signing private key.' }
        foreach ($file in $executables) {
            & signtool.exe sign /sha1 $cert.Thumbprint /fd SHA256 /tr http://timestamp.digicert.com /td SHA256 $file
            if ($LASTEXITCODE -ne 0) { throw "Signing failed: $file" }
            & signtool.exe verify /pa $file
            if ($LASTEXITCODE -ne 0) { throw "Signature verification failed: $file" }
        }
    } finally {
        Remove-Item -LiteralPath $pfx -Force -ErrorAction SilentlyContinue
        if ($cert) { Remove-Item -LiteralPath "Cert:\CurrentUser\My\$($cert.Thumbprint)" -DeleteKey }
    }
} else {
    Write-Host 'Packaging without Authenticode.'
}
"PACKAGE_PATH=$game" >> $env:GITHUB_ENV
