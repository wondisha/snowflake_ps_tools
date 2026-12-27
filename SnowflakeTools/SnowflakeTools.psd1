@{
    RootModule           = 'SnowflakeTools.psm1'
    ModuleVersion        = '0.3.1'
    CompatiblePSEditions = @('Core', 'Desktop')
    GUID                 = 'a7e3c9f2-4b81-4d9a-9c52-8e1f0d3b6a44'
    Author               = 'Wondi Wolde'
    CompanyName          = 'Wondi Wolde'
    Copyright            = '(c) 2026 Wondi Wolde. All rights reserved.'
    Description          = 'dbatools-style PowerShell module for managing Snowflake warehouses, clusters, FinOps, and queries via the Snowflake SQL REST API.'
    PowerShellVersion    = '5.1'
    FunctionsToExport    = @(
        'Connect-SfInstance',
        'Invoke-SfQuery',
        'Get-SfWarehouse',
        'Set-SfWarehouse',
        'Set-SfWarehouseSchedule',
        'Get-SfWarehouseLoad',
        'Get-SfWarehouseCredits',
        'Get-SfWarehouseRecommendation',
        'Get-SfQueryHistory',
        'Get-SfCortexCredits',
        'Get-SfDatabase',
        'Get-SfRole',
        'Get-SfActiveSession',
        'Stop-SfQuery',
        'Invoke-SfSessionCleanup',
        'Send-SfAlert',
        'Get-SfLongRunningQuery',
        'Get-SfWarehouseSpillage'
    )
    CmdletsToExport      = @()
    VariablesToExport    = @()
    AliasesToExport      = @()
    PrivateData          = @{
        PSData = @{
            Tags         = @('Snowflake', 'Database', 'Warehouse', 'FinOps', 'dbatools')
            LicenseUri   = 'https://github.com/wondisha/snowflake_ps_tools/blob/main/LICENSE'
            ProjectUri   = 'https://github.com/wondisha/snowflake_ps_tools'
            ReleaseNotes = 'v0.3.1: Fixed blank-size handling in Get-SfWarehouseRecommendation, added MIT License metadata (LicenseUri), and updated ownership info.'
        }
    }
}
