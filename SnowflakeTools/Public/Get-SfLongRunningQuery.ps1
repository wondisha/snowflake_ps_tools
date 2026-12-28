<#
.SYNOPSIS
    Finds queries that exceed a minimum execution duration.

.DESCRIPTION
    Identifies long-running Snowflake queries from query history or in real time,
    with optional filtering by warehouse, user, and lookback window.

.PARAMETER MinDurationSeconds
    Minimum execution duration in seconds required to include a query.

.PARAMETER Warehouse
    Optional virtual warehouse name to filter results.

.PARAMETER User
    Optional Snowflake username to filter results.

.PARAMETER HoursBack
    Number of hours to look back when querying historical executions.

.PARAMETER RealTime
    When specified, checks currently running queries instead of historical records.

.EXAMPLE
    Get-SfLongRunningQuery -MinDurationSeconds 300 -HoursBack 24

    Finds queries from the last 24 hours that ran for 5 minutes or longer.

.EXAMPLE
    Get-SfLongRunningQuery -MinDurationSeconds 120 -Warehouse 'ETL_WH' -RealTime

    Lists currently executing queries on ETL_WH running longer than 2 minutes.

.LINK
    https://github.com/wondisha/snowflake_ps_tools
#>
function Get-SfLongRunningQuery {
    [CmdletBinding()]
    param(
        [Parameter()]
        [int]$MinDurationSeconds = 60,

        [Parameter()]
        [string]$Warehouse,

        [Parameter()]
        [string]$User,

        [Parameter()]
        [int]$HoursBack = 24,

        [Parameter()]
        [switch]$RealTime
    )

    $minMs = $MinDurationSeconds * 1000
    $filters = @("TOTAL_ELAPSED_TIME >= $minMs")

    if ($Warehouse) { $filters += "WAREHOUSE_NAME = '$($Warehouse.ToUpper())'" }
    if ($User)      { $filters += "USER_NAME = '$($User.ToUpper())'" }

    if ($RealTime) {
        $sql = @"
SELECT
    QUERY_ID,
    USER_NAME,
    WAREHOUSE_NAME,
    EXECUTION_STATUS,
    ROUND(TOTAL_ELAPSED_TIME / 1000, 2) AS DURATION_SECONDS,
    START_TIME,
    SUBSTR(QUERY_TEXT, 1, 200) AS QUERY_PREVIEW
FROM TABLE(SNOWFLAKE.INFORMATION_SCHEMA.QUERY_HISTORY(
    END_TIME_RANGE_START => DATEADD('hour', -$HoursBack, CURRENT_TIMESTAMP()),
    RESULT_LIMIT => 1000
))
WHERE $($filters -join ' AND ')
ORDER BY TOTAL_ELAPSED_TIME DESC;
"@
    }
    else {
        $filters += "START_TIME >= DATEADD('hour', -$HoursBack, CURRENT_TIMESTAMP())"
        $sql = @"
SELECT
    QUERY_ID,
    USER_NAME,
    WAREHOUSE_NAME,
    WAREHOUSE_SIZE,
    EXECUTION_STATUS,
    ROUND(TOTAL_ELAPSED_TIME / 1000, 2) AS DURATION_SECONDS,
    START_TIME,
    SUBSTR(QUERY_TEXT, 1, 200) AS QUERY_PREVIEW
FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE $($filters -join ' AND ')
ORDER BY TOTAL_ELAPSED_TIME DESC
LIMIT 100;
"@
    }

    Invoke-SfQuery -Query $sql
}
