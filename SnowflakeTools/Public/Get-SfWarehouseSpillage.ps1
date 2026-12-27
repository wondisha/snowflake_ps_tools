function Get-SfWarehouseSpillage {
    [CmdletBinding()]
    param(
        [Parameter()]
        [string]$Warehouse,

        [Parameter()]
        [int]$DaysBack = 7,

        [Parameter()]
        [switch]$RemoteOnly,

        [Parameter()]
        [int]$Top = 50
    )

    $spillageFilter = if ($RemoteOnly) {
        "BYTES_SPILLED_TO_REMOTE_STORAGE > 0"
    }
    else {
        "(BYTES_SPILLED_TO_LOCAL_STORAGE > 0 OR BYTES_SPILLED_TO_REMOTE_STORAGE > 0)"
    }

    $filters = @(
        "START_TIME >= DATEADD('day', -$DaysBack, CURRENT_TIMESTAMP())",
        $spillageFilter
    )

    if ($Warehouse) { $filters += "WAREHOUSE_NAME = '$($Warehouse.ToUpper())'" }

    $sql = @"
SELECT
    QUERY_ID,
    USER_NAME,
    WAREHOUSE_NAME,
    WAREHOUSE_SIZE,
    ROUND(BYTES_SPILLED_TO_LOCAL_STORAGE / POWER(1024, 3), 2) AS LOCAL_SPILL_GB,
    ROUND(BYTES_SPILLED_TO_REMOTE_STORAGE / POWER(1024, 3), 2) AS REMOTE_SPILL_GB,
    ROUND(TOTAL_ELAPSED_TIME / 1000, 2) AS DURATION_SECONDS,
    START_TIME,
    SUBSTR(QUERY_TEXT, 1, 200) AS QUERY_PREVIEW
FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE $($filters -join ' AND ')
ORDER BY BYTES_SPILLED_TO_REMOTE_STORAGE DESC, BYTES_SPILLED_TO_LOCAL_STORAGE DESC
LIMIT $Top;
"@

    Invoke-SfQuery -Query $sql
}
