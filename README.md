# SnowflakeTools

A PowerShell module (`v0.2.0`) for managing and monitoring Snowflake instances using passwordless RSA key-pair JWT authentication.

## Repository Structure

```text
snowflake_ps_tools/
├── SnowflakeTools.psd1        # Module manifest (FunctionsToExport validated in CI)
├── SnowflakeTools.psm1        # Root module loader
├── Public/                    # Exported cmdlets (*.ps1)
│   ├── Connect-SfInstance.ps1
│   ├── New-SfJwtToken.ps1
│   ├── Get-SfWarehouse.ps1
│   ├── Get-SfQueryHistory.ps1
│   ├── Get-SfRole.ps1
│   ├── Get-SfDatabase.ps1
│   └── Get-SfActiveSession.ps1
├── Tests/                     # Pester unit tests
└── .github/workflows/         # CI validation (FunctionsToExport vs Public/*.ps1 + Pester)
```

## Prerequisites

- **PowerShell 7+** (Windows, macOS, or Linux)
- **OpenSSL** (for generating PKCS#8 RSA key pairs)
- **Snowflake account** with a user permitted to run `ALTER USER ... SET RSA_PUBLIC_KEY` (e.g., `ACCOUNTADMIN` or `USERADMIN`)
- **Pester** module (optional, for running local unit tests)

---

## Step-by-Step Setup & Usage

### Step 1: Generate an RSA Key Pair

Generate a 2048-bit PKCS#8 RSA private key and matching public key **outside** the repository directory (for example, in `~/.snowflake/keys/`):

```powershell
# Create key directory outside the repo
New-Item -ItemType Directory -Force -Path "$HOME\.snowflake\keys" | Out-Null

# Generate unencrypted PKCS#8 private key (.p8) and public key (.pub)
openssl genrsa 2048 | openssl pkcs8 -topk8 -nocrypt -out "$HOME\.snowflake\keys\wondi_rsa_key_v2.p8"
openssl rsa -in "$HOME\.snowflake\keys\wondi_rsa_key_v2.p8" -pubout -out "$HOME\.snowflake\keys\wondi_rsa_key_v2.pub"
```

> **Security:** Never commit `.p8` or `.pem` private keys to Git. Confirm `*.p8`, `*.pem`, and `*.key` are excluded in `.gitignore`.

### Step 2: Register the Public Key in Snowflake

Extract the public key body (excluding the `-----BEGIN PUBLIC KEY-----` and `-----END PUBLIC KEY-----` lines):

```powershell
(Get-Content "$HOME\.snowflake\keys\wondi_rsa_key_v2.pub" | Where-Object { $_ -notmatch 'PUBLIC KEY' }) -join ''
```

In Snowsight, assign the public key to your Snowflake user and verify its SHA-256 fingerprint:

```sql
ALTER USER <YOUR_USERNAME> SET RSA_PUBLIC_KEY='<PUBLIC_KEY_BODY>';

-- Verify the fingerprint stored in Snowflake
DESC USER <YOUR_USERNAME>;
```

### Step 3: Clone the Repository and Install Locally

```powershell
git clone [https://github.com/wondisha/snowflake_ps_tools.git](https://github.com/wondisha/snowflake_ps_tools.git)
cd snowflake_ps_tools

# Import the module into your current PowerShell session
Import-Module .\SnowflakeTools.psd1 -Force

# Confirm exported cmdlets
Get-Command -Module SnowflakeTools
```

### Step 4: Connect with JWT Authentication

Use `Connect-SfInstance` (which internally calls `New-SfJwtToken` using your `.p8` private key and normalized username casing):

```powershell
Connect-SfInstance `
  -Account "<ORGNAME-ACCOUNTNAME>" `
  -User "<YOUR_USERNAME>" `
  -Role "ACCOUNTADMIN" `
  -PrivateKeyPath "$HOME\.snowflake\keys\wondi_rsa_key_v2.p8"
```

### Step 5: Run Operational Cmdlets

Once connected, run any of the exported cmdlets:

```powershell
# Inspect warehouses
Get-SfWarehouse

# List databases
Get-SfDatabase

# Inspect roles
Get-SfRole

# Retrieve recent query history
Get-SfQueryHistory

# Monitor active sessions (queries SNOWFLAKE.INFORMATION_SCHEMA.QUERY_HISTORY)
Get-SfActiveSession
```

---

## Testing & CI Validation

Run the Pester unit test suite locally before pushing changes:

```powershell
Invoke-Pester -Output Detailed
```

CI automatically validates that:
1. All Pester unit tests pass.
2. `FunctionsToExport` in `SnowflakeTools.psd1` matches every cmdlet file in `Public/*.ps1`.

---

## Publishing Checklist (PowerShell Gallery)

1. Bump `ModuleVersion` in `SnowflakeTools.psd1`.
2. Confirm `FunctionsToExport` explicitly lists all cmdlets in `Public/*.ps1` (no wildcards `*`).
3. Run `Invoke-Pester` and confirm all tests pass.
4. Run `Test-ModuleManifest .\SnowflakeTools.psd1`.
5. Publish using your PowerShell Gallery API key:
   ```powershell
   Publish-Module -Path . -NuGetApiKey $env:PSGALLERY_API_KEY
   ```

---

## Troubleshooting

| Symptom | Cause / Fix |
| :--- | :--- |
| `JWT token is invalid` | Confirm the `RSA_PUBLIC_KEY` in Snowflake matches your `.p8` file, verify the SHA-256 fingerprint via `DESC USER`, and check username casing in `New-SfJwtToken`. |
| `Invalid identifier` in `Get-SfActiveSession` | Ensure the module is updated to query `SNOWFLAKE.INFORMATION_SCHEMA.QUERY_HISTORY` and re-import with `Import-Module .\SnowflakeTools.psd1 -Force`. |
| CI fails on export validation | Ensure every `Public/*.ps1` file name matches an entry in `FunctionsToExport` inside `SnowflakeTools.psd1`. |
