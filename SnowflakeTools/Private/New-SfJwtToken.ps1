function New-SfJwtToken {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$AccountIdentifier,
        [Parameter(Mandatory)][string]$User,
        [Parameter(Mandatory)][string]$PrivateKeyPath,
        [Parameter(Mandatory)][string]$PublicKeyFingerprint,
        [SecureString]$PrivateKeyPassphrase,
        [int]$LifetimeMinutes = 59
    )
    function ConvertTo-Base64Url([byte[]]$Bytes) {
        [Convert]::ToBase64String($Bytes).TrimEnd('=').Replace('+', '-').Replace('/', '_')
    }
    $account       = ($AccountIdentifier.Split('.')[0]).ToUpper()
    $qualifiedUser = "$account.$($User.ToUpper())"
    $now           = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $exp           = $now + ($LifetimeMinutes * 60)

    $header     = @{ alg = 'RS256'; typ = 'JWT' } | ConvertTo-Json -Compress
    $payload    = @{ iss = "$qualifiedUser.$PublicKeyFingerprint"; sub = $qualifiedUser; iat = $now; exp = $exp } | ConvertTo-Json -Compress
    $headerB64  = ConvertTo-Base64Url ([Text.Encoding]::UTF8.GetBytes($header))
    $payloadB64 = ConvertTo-Base64Url ([Text.Encoding]::UTF8.GetBytes($payload))
    $unsigned   = "$headerB64.$payloadB64"

    $ext = [IO.Path]::GetExtension($PrivateKeyPath).ToLower()
    $rsa = $null
    try {
        if ($ext -in @('.p12', '.pfx')) {
            $cert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new($PrivateKeyPath, $PrivateKeyPassphrase)
            $rsa  = [System.Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPrivateKey($cert)
            if (-not $rsa) { throw "No RSA private key found in '$PrivateKeyPath'." }
        } else {
            $pem = Get-Content -Path $PrivateKeyPath -Raw
            $rsa = [System.Security.Cryptography.RSA]::Create()
            if ($PrivateKeyPassphrase) {
                $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($PrivateKeyPassphrase)
                try { $rsa.ImportFromEncryptedPem($pem, [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)) }
                finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
            } else {
                $rsa.ImportFromPem($pem)
            }
        }
        $sigBytes = $rsa.SignData([Text.Encoding]::UTF8.GetBytes($unsigned), [System.Security.Cryptography.HashAlgorithmName]::SHA256, [System.Security.Cryptography.RSASignaturePadding]::Pkcs1)
    } finally {
        if ($rsa) { $rsa.Dispose() }
    }
    return "$unsigned.$(ConvertTo-Base64Url $sigBytes)"
}
