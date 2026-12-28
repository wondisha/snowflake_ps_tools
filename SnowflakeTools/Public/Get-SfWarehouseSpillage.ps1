<#
.SYNOPSIS
    Reports queries spilling memory to local or remote storage.

.DESCRIPTION
    Identifies Snowflake warehouse spillage events to pinpoint memory-constrained queries
    that benefit from warehouse resizing or query optimization.

.PARAMETER Warehouse
    Optional virtual warehouse name to filter spillage results.

.PARAMETER DaysBack
    Number of days to look back for spillage events.

.PARAMETER RemoteOnly
    When specified, returns only queries that spilled to remote storage.

.PARAMETER Top
    Maximum number of spillage records to return.

.EXAMPLE
    Get-SfWarehouseSpillage -DaysBack 7 -Top 20

    Returns the top 20 spilling queries from the last 7 days.

.EXAMPLE
    Get-SfWarehouseSpillage -Warehouse 'ETL_WH' -RemoteOnly

    Lists queries on ETL_WH that spilled to remote storage.

.LINK
    https://github.com/wondisha/snowflake_ps_tools
#>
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
