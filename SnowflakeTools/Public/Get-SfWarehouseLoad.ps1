<#
.SYNOPSIS
    Retrieves virtual warehouse concurrency and queueing load metrics.

.DESCRIPTION
    Queries historical running and queued query load for Snowflake virtual warehouses
    over a specified lookback window in hours.

.PARAMETER Name
    Optional virtual warehouse name to filter load metrics.

.PARAMETER HoursBack
    Number of hours to look back for warehouse load metrics.

.EXAMPLE
    Get-SfWarehouseLoad -HoursBack 24

    Returns warehouse load metrics across the past 24 hours.

.EXAMPLE
    Get-SfWarehouseLoad -Name 'ETL_WH' -HoursBack 168

    Returns load and queueing metrics for ETL_WH over the past 7 days.

.LINK
    https://github.com/wondisha/snowflake_ps_tools
#>
function Get-SfWarehouseLoad {
    [CmdletBinding()]
    param([string]$Name, [int]$HoursBack = 24)
    $whereName = if ($Name) { "AND WAREHOUSE_NAME = '$($Name.Replace("'", "''"))'" } else { '' }
    $sql = "SELECT START_TIME, END_TIME, WAREHOUSE_NAME, AVG_RUNNING, AVG_QUEUED_LOAD, AVG_QUEUED_PROVISIONING, AVG_BLOCKED FROM SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_LOAD_HISTORY WHERE START_TIME >= DATEADD(hour, -$HoursBack, CURRENT_TIMESTAMP()) $whereName ORDER BY START_TIME DESC"
    foreach ($row in (Invoke-SfQuery -Query $sql)) {
        [PSCustomObject]@{ StartTime = $row.START_TIME; EndTime = $row.END_TIME; WarehouseName = $row.WAREHOUSE_NAME; AvgRunning = [double]$row.AVG_RUNNING; AvgQueuedLoad = [double]$row.AVG_QUEUED_LOAD; AvgQueuedProvisioning = [double]$row.AVG_QUEUED_PROVISIONING; AvgBlocked = [double]$row.AVG_BLOCKED }
    }
}
