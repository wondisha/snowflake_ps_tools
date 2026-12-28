<#
.SYNOPSIS
    Connects to a Snowflake account using RSA key-pair JWT authentication or an OAuth/PAT token.

.DESCRIPTION
    Establishes an authenticated session for all SnowflakeTools cmdlets against the
    Snowflake SQL REST API. Supports passwordless RSA key-pair JWT authentication
    (KeyPair parameter set) with optional encrypted private key passphrases and
    automatic fingerprint/token handling, or direct token authentication (Token parameter set).

.PARAMETER AccountIdentifier
    Your Snowflake account identifier (for example, 'xy12345.us-east-1' or 'orgname-accountname').

.PARAMETER User
    The Snowflake username associated with the RSA public key (KeyPair parameter set).

.PARAMETER PrivateKeyPath
    Full path to the PKCS#8 (.p8) private key file used to sign the JWT (KeyPair parameter set).

.PARAMETER PublicKeyFingerprint
    Optional SHA-256 public key fingerprint (for example, 'SHA256:...'). If omitted, it can be derived or matched as configured.

.PARAMETER PrivateKeyPassphrase
    Optional SecureString passphrase for an encrypted .p8 private key file (KeyPair parameter set).

.PARAMETER Token
    OAuth token or programmatic access token (PAT) for direct token authentication (Token parameter set).

.PARAMETER Role
    Optional default Snowflake role to assume for queries run in this session.

.PARAMETER Warehouse
    Optional default virtual warehouse to use for queries run in this session.

.EXAMPLE
    Connect-SfInstance -AccountIdentifier 'xy12345.us-east-1' -User 'SVC_FINOPS' -PrivateKeyPath 'C:\keys\rsa_key.p8'

    Connects using an unencrypted RSA key-pair JWT with the user's default role and warehouse.

.EXAMPLE
    $pass = Read-Host 'Key passphrase' -AsSecureString
    Connect-SfInstance -AccountIdentifier 'xy12345.us-east-1' -User 'SVC_FINOPS' -PrivateKeyPath 'C:\keys\rsa_key.p8' -PrivateKeyPassphrase $pass -Role 'SYSADMIN' -Warehouse 'COMPUTE_WH'

    Connects using an encrypted RSA private key and pins the session to a specific role and warehouse.

.EXAMPLE
    Connect-SfInstance -AccountIdentifier 'xy12345.us-east-1' -Token $env:SNOWFLAKE_TOKEN -Role 'SYSADMIN' -Warehouse 'COMPUTE_WH'

    Connects using an OAuth or programmatic access token instead of an RSA key pair.

.LINK
    https://github.com/wondisha/snowflake_ps_tools
#>
function Connect-SfInstance {
    [CmdletBinding(DefaultParameterSetName = 'Token')]
    param(
        [Parameter(Mandatory)][string]$AccountIdentifier,
        [Parameter(Mandatory, ParameterSetName = 'Token')][string]$Token,
        [Parameter(Mandatory, ParameterSetName = 'KeyPair')][string]$User,
        [Parameter(Mandatory, ParameterSetName = 'KeyPair')][string]$PrivateKeyPath,
        [Parameter(ParameterSetName = 'KeyPair')][string]$PublicKeyFingerprint,
        [Parameter(ParameterSetName = 'KeyPair')][SecureString]$PrivateKeyPassphrase,
        [string]$Role = 'SYSADMIN',
        [string]$Warehouse
    )

    if ($PSCmdlet.ParameterSetName -eq 'KeyPair') {
        $jwtParams = @{
            AccountIdentifier = $AccountIdentifier
            User              = $User
            PrivateKeyPath    = $PrivateKeyPath
        }
        if (-not [string]::IsNullOrWhiteSpace($PublicKeyFingerprint)) {
            $jwtParams.PublicKeyFingerprint = $PublicKeyFingerprint
        }
        if ($PrivateKeyPassphrase) {
            $jwtParams.PrivateKeyPassphrase = $PrivateKeyPassphrase
        }

        $authToken = New-SfJwtToken @jwtParams
        $tokenType = 'KEYPAIR_JWT'

        $script:SfConnection = @{
            BaseUrl              = "https://$AccountIdentifier.snowflakecomputing.com/api/v2/statements"
            Headers              = @{
                'Authorization'                        = "Bearer $authToken"
                'Content-Type'                         = 'application/json'
                'Accept'                               = 'application/json'
                'X-Snowflake-Authorization-Token-Type' = $tokenType
            }
            AuthType             = $tokenType
            AccountIdentifier    = $AccountIdentifier
            User                 = $User
            PrivateKeyPath       = $PrivateKeyPath
            PublicKeyFingerprint = $PublicKeyFingerprint
            PrivateKeyPassphrase = $PrivateKeyPassphrase
            Role                 = $Role
            Warehouse            = $Warehouse
            TokenExpiresAt       = (Get-Date).AddMinutes(55)
        }
    }
    else {
        $authToken = $Token
        $tokenType = 'PROGRAMMATIC_ACCESS_TOKEN'

        $script:SfConnection = @{
            BaseUrl   = "https://$AccountIdentifier.snowflakecomputing.com/api/v2/statements"
            Headers   = @{
                'Authorization'                        = "Bearer $authToken"
                'Content-Type'                         = 'application/json'
                'Accept'                               = 'application/json'
                'X-Snowflake-Authorization-Token-Type' = $tokenType
            }
            AuthType  = $tokenType
            Role      = $Role
            Warehouse = $Warehouse
        }
    }

    Write-Verbose "Connected to Snowflake account '$AccountIdentifier' using $tokenType."
}
