function New-SfJwtToken {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$AccountIdentifier,

        [Parameter(Mandatory)]
        [string]$User,

        [Parameter(Mandatory)]
        [string]$PrivateKeyPath,

        # Optional: auto-computed from PrivateKeyPath when omitted
        [string]$PublicKeyFingerprint,

        [int]$LifetimeMinutes = 59
    )

    function ConvertTo-Base64Url {
        param([byte[]]$Bytes)
        [Convert]::ToBase64String($Bytes).TrimEnd('=').Replace('+', '-').Replace('/', '_')
    }

    if (-not (Test-Path -Path $PrivateKeyPath)) {
        throw "Private key file not found: $PrivateKeyPath"
    }

    $pem = Get-Content -Path $PrivateKeyPath -Raw
    $rsa = [System.Security.Cryptography.RSA]::Create()
    try {
        $rsa.ImportFromPem($pem)

        # Auto-compute SHA256 fingerprint if caller didn't pass one
        if ([string]::IsNullOrWhiteSpace($PublicKeyFingerprint)) {
            $pubBytes = $rsa.ExportSubjectPublicKeyInfo()
            $hash     = [System.Security.Cryptography.SHA256]::HashData($pubBytes)
            $PublicKeyFingerprint = "SHA256:$([Convert]::ToBase64String($hash))"
            Write-Verbose "Auto-computed public key fingerprint: $PublicKeyFingerprint"
        }

        # Snowflake expects uppercase ACCOUNT (org-account without domain) and USER in iss/sub
        $qualifiedAccount = $AccountIdentifier.ToUpperInvariant().Split('.')[0]
        $qualifiedUser    = $User.ToUpperInvariant()

        $now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
        $exp = $now + ($LifetimeMinutes * 60)

        $headerJson = @{ alg = 'RS256'; typ = 'JWT' } | ConvertTo-Json -Compress
        $payloadJson = @{
            iss = "$qualifiedAccount.$qualifiedUser.$PublicKeyFingerprint"
            sub = "$qualifiedAccount.$qualifiedUser"
            iat = $now
            exp = $exp
        } | ConvertTo-Json -Compress

        $headerB64  = ConvertTo-Base64Url -Bytes ([System.Text.Encoding]::UTF8.GetBytes($headerJson))
        $payloadB64 = ConvertTo-Base64Url -Bytes ([System.Text.Encoding]::UTF8.GetBytes($payloadJson))
        $unsigned   = "$headerB64.$payloadB64"

        $sigBytes = $rsa.SignData(
            [System.Text.Encoding]::UTF8.GetBytes($unsigned),
            [System.Security.Cryptography.HashAlgorithmName]::SHA256,
            [System.Security.Cryptography.RSASignaturePadding]::Pkcs1
        )
        $sigB64 = ConvertTo-Base64Url -Bytes $sigBytes

        return "$unsigned.$sigB64"
    }
    finally {
        $rsa.Dispose()
    }
}
