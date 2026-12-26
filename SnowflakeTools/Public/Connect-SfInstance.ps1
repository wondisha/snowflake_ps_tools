function Connect-SfInstance {
    [CmdletBinding(DefaultParameterSetName = 'Token')]
    param(
        [Parameter(Mandatory)][string]$AccountIdentifier,
        [Parameter(Mandatory, ParameterSetName = 'Token')][string]$Token,
        [Parameter(Mandatory, ParameterSetName = 'KeyPair')][string]$User,
        [Parameter(Mandatory, ParameterSetName = 'KeyPair')][string]$PrivateKeyPath,
        [Parameter(Mandatory, ParameterSetName = 'KeyPair')][string]$PublicKeyFingerprint,
        [Parameter(ParameterSetName = 'KeyPair')][SecureString]$PrivateKeyPassphrase,
        [string]$Role = 'SYSADMIN',
        [string]$Warehouse
    )
    if ($PSCmdlet.ParameterSetName -eq 'KeyPair') {
        $jwtParams = @{ AccountIdentifier = $AccountIdentifier; User = $User; PrivateKeyPath = $PrivateKeyPath; PublicKeyFingerprint = $PublicKeyFingerprint }
        if ($PrivateKeyPassphrase) { $jwtParams.PrivateKeyPassphrase = $PrivateKeyPassphrase }
        $authToken = New-SfJwtToken @jwtParams
        $tokenType = 'KEYPAIR_JWT'
    } else {
        $authToken = $Token
        $tokenType = 'PROGRAMMATIC_ACCESS_TOKEN'
    }
    $script:SfConnection = @{
        BaseUrl   = "https://$AccountIdentifier.snowflakecomputing.com/api/v2/statements"
        Headers   = @{ 'Authorization' = "Bearer $authToken"; 'Content-Type' = 'application/json'; 'Accept' = 'application/json'; 'X-Snowflake-Authorization-Token-Type' = $tokenType }
        Role      = $Role
        Warehouse = $Warehouse
    }
    Write-Verbose "Connected to Snowflake account '$AccountIdentifier' using $tokenType."
}
