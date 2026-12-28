## [0.3.2] - 2026-12-28
### Added
- Comment-based help (`.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER`, `.EXAMPLE`, `.LINK`) across all 18 exported cmdlets so `Get-Help <Cmdlet> -Examples` and `-Full` work out of the box.

# Changelog

## [0.3.0] - 2026-12-27

### Added
- Diagnostic & query-control cmdlets: `Get-SfLongRunningQuery`, `Get-SfWarehouseSpillage`, and `Stop-SfQuery` (with `-WhatIf` support for `SYSTEM$CANCEL_QUERY`).
- Auto-computed RSA SHA256 fingerprint in `New-SfJwtToken` via .NET (`ExportSubjectPublicKeyInfo` + `SHA256.HashData`), making `-PublicKeyFingerprint` optional in `Connect-SfInstance`.
- Automatic `KEYPAIR_JWT` token refresh in `Invoke-SfQuery` before expiration (55-minute refresh window stored in `TokenExpiresAt`) to prevent mid-session `390144` errors.

### Fixed
- Elapsed-time reporting in `Get-SfActiveSession`.
- Cross-account key-pair ergonomics by removing the requirement to manually pass `-PublicKeyFingerprint`.
- PowerShell 7 (`pwsh`) compatibility with `ImportFromPem` and validated `SnowflakeTools.psd1` exports.

### Testing
- Validated `SnowflakeTools.psd1` (`v0.3.0`) with `Test-ModuleManifest`.
- Passed 6/6 unit tests in `Tests\Diagnostics.Tests.ps1` using Pester v6.3.0.

## [0.2.0]
<!-- keep your existing 0.2.0 notes here untouched -->


# Changelog

All notable changes to `SnowflakeTools` are documented in this file.

## [0.2.0] - 2026-12-26

### Added
- Module manifest (`SnowflakeTools.psd1`) and root loader (`SnowflakeTools.psm1`).
- Passwordless RSA key-pair JWT authentication via `New-SfJwtToken` and `Connect-SfInstance`.
- Core operational cmdlets:
  - `Get-SfWarehouse`
  - `Get-SfQueryHistory`
  - `Get-SfRole`
  - `Get-SfDatabase`
  - `Get-SfActiveSession`
- Pester unit test suite and PowerShell Gallery publishing checklist.
- CI validation verifying `FunctionsToExport` in `SnowflakeTools.psd1` matches `Public/*.ps1`.

### Fixed
- Updated `Get-SfActiveSession` to query `SNOWFLAKE.INFORMATION_SCHEMA.QUERY_HISTORY` to resolve an invalid identifier error.
- Normalized username casing in `New-SfJwtToken` for consistent JWT generation.
