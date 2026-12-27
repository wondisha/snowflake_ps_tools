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
