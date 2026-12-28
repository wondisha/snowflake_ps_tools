<#
.SYNOPSIS
    Retrieves currently active queries and sessions in Snowflake.

.DESCRIPTION
    Queries active Snowflake sessions via the SQL REST API so you can inspect running
    workloads, identify blocking or long-running statements, and optionally filter by warehouse.

.PARAMETER WarehouseName
    Optional virtual warehouse name to filter active sessions.

.PARAMETER ResultLimit
    Maximum number of active session records to return.

.EXAMPLE
    Get-SfActiveSession

    Lists currently active Snowflake sessions across accessible warehouses.

.EXAMPLE
    Get-SfActiveSession -WarehouseName 'COMPUTE_WH' -ResultLimit 25

    Returns up to 25 active sessions running on COMPUTE_WH.

.LINK
    https://github.com/wondisha/snowflake_ps_tools
#>
function Get-SfActiveSession {
    [CmdletBinding()]
    param([string]$WarehouseName, [int]$ResultLimit = 100)
    $whereWh = if ($WarehouseName) { "AND WAREHOUSE_NAME = '$($WarehouseName.Replace("'", "''"))'" } else { '' }
    $sql = "SELECT QUERY_ID, SESSION_ID, USER_NAME, ROLE_NAME, WAREHOUSE_NAME, EXECUTION_STATUS, START_TIME, CASE WHEN EXECUTION_STATUS = 'RUNNING' THEN DATEDIFF('millisecond', START_TIME, CURRENT_TIMESTAMP()) / 1000 ELSE TOTAL_ELAPSED_TIME / 1000 END AS ELAPSED_SECONDS, QUEUED_OVERLOAD_TIME / 1000 AS QUEUED_SECONDS, LEFT(QUERY_TEXT, 120) AS QUERY_SNIPPET FROM TABLE(SNOWFLAKE.INFORMATION_SCHEMA.QUERY_HISTORY(RESULT_LIMIT => $ResultLimit)) WHERE EXECUTION_STATUS IN ('RUNNING', 'QUEUED', 'BLOCKED') $whereWh ORDER BY START_TIME ASC"
    foreach ($row in (Invoke-SfQuery -Query $sql)) {
        [PSCustomObject]@{ QueryId = $row.QUERY_ID; SessionId = $row.SESSION_ID; UserName = $row.USER_NAME; RoleName = $row.ROLE_NAME; WarehouseName = $row.WAREHOUSE_NAME; Status = $row.EXECUTION_STATUS; StartTime = $row.START_TIME; ElapsedSeconds = [math]::Round([double]$row.ELAPSED_SECONDS, 2); QueuedSeconds = [math]::Round([double]$row.QUEUED_SECONDS, 2); QuerySnippet = $row.QUERY_SNIPPET }
    }
}
