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
