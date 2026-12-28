# SnowflakeTools

[![PowerShell Gallery Version](https://img.shields.io/powershellgallery/v/SnowflakeTools?label=PSGallery)](https://www.powershellgallery.com/packages/SnowflakeTools)
[![PowerShell Gallery Downloads](https://img.shields.io/powershellgallery/dt/SnowflakeTools?label=Downloads)](https://www.powershellgallery.com/packages/SnowflakeTools)
[![License: MIT](https://img.shields.io/github/license/wondisha/snowflake_ps_tools)](https://github.com/wondisha/snowflake_ps_tools/blob/main/LICENSE)

[![PowerShell Gallery Version](https://img.shields.io/powershellgallery/v/SnowflakeTools?label=PSGallery)](https://www.powershellgallery.com/packages/SnowflakeTools)

A PowerShell module (`v0.3.2`) for managing and monitoring Snowflake instances using passwordless RSA key-pair JWT authentication.

## Repository Structure

```text
snowflake_ps_tools/
├── SnowflakeTools/
│   ├── SnowflakeTools.psd1        # Module manifest (FunctionsToExport validated in CI)
│   ├── SnowflakeTools.psm1        # Root module loader
│   ├── Private/                   # Internal helpers (e.g., New-SfJwtToken.ps1)
│   └── Public/                    # Exported cmdlets (*.ps1)
│       ├── Connect-SfInstance.ps1
│       ├── Invoke-SfQuery.ps1
│       ├── Get-SfWarehouse.ps1
│       ├── Set-SfWarehouse.ps1
│       ├── Set-SfWarehouseSchedule.ps1
│       ├── Get-SfWarehouseLoad.ps1
│       ├── Get-SfWarehouseCredits.ps1
│       ├── Get-SfWarehouseRecommendation.ps1
│       ├── Get-SfQueryHistory.ps1
│       ├── Get-SfCortexCredits.ps1
│       ├── Get-SfDatabase.ps1
│       ├── Get-SfRole.ps1
│       ├── Get-SfActiveSession.ps1
│       ├── Get-SfLongRunningQuery.ps1
│       ├── Get-SfWarehouseSpillage.ps1
│       ├── Stop-SfQuery.ps1
│       ├── Invoke-SfSessionCleanup.ps1
│       └── Send-SfAlert.ps1
├── Tests/                         # Pester unit tests
│   └── Diagnostics.Tests.ps1
└── .github/workflows/             # CI validation (FunctionsToExport vs Public/*.ps1 + Pester)
```

## Prerequisites

- **PowerShell 5.1 or PowerShell 7+** (Windows, macOS, or Linux)
- **OpenSSL** (for generating PKCS#8 RSA key pairs)
- **Snowflake account** with a user permitted to run `ALTER USER ... SET RSA_PUBLIC_KEY` (e.g., `ACCOUNTADMIN` or `USERADMIN`)
- **Pester v5+ / v6+** module (optional, for running local unit tests)

---

## Step-by-Step Setup & Usage

### Step 1: Generate an RSA Key Pair

Generate a 2048-bit PKCS#8 RSA private key and matching public key outside the repository directory (for example, in `~/.snowflake/keys/`):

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
Import-Module .\SnowflakeTools\SnowflakeTools.psd1 -Force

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

#### Diagnostics & Query Control (`v0.3.0`)

```powershell
# Find queries running longer than 2 minutes on COMPUTE_WH in the last 24 hours
Get-SfLongRunningQuery -MinDurationSeconds 120 -Warehouse COMPUTE_WH

# Check near-real-time long-running queries (last 4 hours, >30s)
Get-SfLongRunningQuery -MinDurationSeconds 30 -HoursBack 4 -RealTime

# Identify remote storage spillage over the past 7 days
Get-SfWarehouseSpillage -DaysBack 7 -RemoteOnly -Top 25

# Dry-run and cancel a specific query
Stop-SfQuery -QueryId '01b23456-0000-0000-0000-000000000001' -WhatIf
Stop-SfQuery -QueryId '01b23456-0000-0000-0000-000000000001' -Confirm:$false

# Pipe long-running queries directly into Stop-SfQuery with confirmation
Get-SfLongRunningQuery -MinDurationSeconds 600 -RealTime | Stop-SfQuery -WhatIf
```

---

## Testing & CI Validation

Run the Pester v5/v6 unit test suite locally before pushing changes. *(On Windows PowerShell 5.1, open a fresh window before importing Pester 5/6 so built-in Pester `3.4.0` is not loaded side by side.)*

```powershell
# Install Pester 5+ (one-time setup)
Install-Module -Name Pester -MinimumVersion 5.0 -Scope CurrentUser -Force -SkipPublisherCheck
Import-Module Pester -MinimumVersion 5.0 -Force

# Run diagnostics unit tests
Invoke-Pester -Path .\Tests\Diagnostics.Tests.ps1 -Output Detailed
```

CI automatically validates that:
- All Pester unit tests pass.
- `FunctionsToExport` in `SnowflakeTools.psd1` matches every cmdlet file in `Public/*.ps1`.

---

## Publishing Checklist (PowerShell Gallery)

1. Bump `ModuleVersion` in `SnowflakeTools\SnowflakeTools.psd1`.
2. Confirm `FunctionsToExport` explicitly lists all cmdlets in `Public/*.ps1` (no wildcards `*` and no duplicates).
3. Run `Invoke-Pester -Output Detailed` and confirm all tests pass.
4. Run `Test-ModuleManifest .\SnowflakeTools\SnowflakeTools.psd1`.
5. Publish using your PowerShell Gallery API key:

```powershell
Publish-Module -Path .\SnowflakeTools -NuGetApiKey $env:PSGALLERY_API_KEY
```

---

## Troubleshooting

| Symptom | Cause / Fix |
| :--- | :--- |
| **JWT token is invalid** | Confirm the `RSA_PUBLIC_KEY` in Snowflake matches your `.p8` file, verify the SHA-256 fingerprint via `DESC USER`, and check username casing in `New-SfJwtToken`. |
| **Invalid identifier in `Get-SfActiveSession`** | Ensure the module is updated to query `SNOWFLAKE.INFORMATION_SCHEMA.QUERY_HISTORY` and re-import with `Import-Module .\SnowflakeTools\SnowflakeTools.psd1 -Force`. |
| **CI fails on export validation** | Ensure every `Public/*.ps1` file name matches a unique entry in `FunctionsToExport` inside `SnowflakeTools.psd1`. |
| **Pester side-by-side loading error** | Restart PowerShell and import Pester 5/6 before running `Invoke-Pester` so built-in Pester `3.4.0` is not loaded in the same session. |
| **Multiple `SnowflakeTools` versions loaded** | Remove any older installed copy (e.g., in `OneDrive\Documents\WindowsPowerShell\Modules\SnowflakeTools`) and run `Get-Module SnowflakeTools -All \| Remove-Module -Force`. |

---

## Changelog

### `v0.3.0`
- Added `Get-SfLongRunningQuery` (supports `ACCOUNT_USAGE.QUERY_HISTORY` and `-RealTime` via `INFORMATION_SCHEMA.QUERY_HISTORY`).
- Added `Get-SfWarehouseSpillage` (supports local/remote spillage filtering, `-RemoteOnly`, `-DaysBack`, `-Warehouse`, and `-Top`).
- Validated `Stop-SfQuery` (`SYSTEM$CANCEL_QUERY` with `-WhatIf` and `-Confirm` support).
- Added `Tests/Diagnostics.Tests.ps1` Pester v6 test suite (6 passing unit tests).
- Updated `README.md` with new diagnostics/query-control cmdlets, examples, and Pester v6 troubleshooting.

### `v0.2.0`
- Initial modular release with RSA key-pair JWT authentication (`Connect-SfInstance`), `Invoke-SfQuery`, warehouse/FinOps management, session monitoring, and alerting cmdlets.
