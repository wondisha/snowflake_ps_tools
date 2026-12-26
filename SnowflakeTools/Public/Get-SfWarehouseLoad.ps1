function Get-SfWarehouseLoad {
    [CmdletBinding()]
    param([string]$Name, [int]$HoursBack = 24)
    $whereName = if ($Name) { "AND WAREHOUSE_NAME = '$($Name.Replace("'", "''"))'" } else { '' }
    $sql = "SELECT START_TIME, END_TIME, WAREHOUSE_NAME, AVG_RUNNING, AVG_QUEUED_LOAD, AVG_QUEUED_PROVISIONING, AVG_BLOCKED FROM SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_LOAD_HISTORY WHERE START_TIME >= DATEADD(hour, -$HoursBack, CURRENT_TIMESTAMP()) $whereName ORDER BY START_TIME DESC"
    foreach ($row in (Invoke-SfQuery -Query $sql)) {
        [PSCustomObject]@{ StartTime = $row.START_TIME; EndTime = $row.END_TIME; WarehouseName = $row.WAREHOUSE_NAME; AvgRunning = [double]$row.AVG_RUNNING; AvgQueuedLoad = [double]$row.AVG_QUEUED_LOAD; AvgQueuedProvisioning = [double]$row.AVG_QUEUED_PROVISIONING; AvgBlocked = [double]$row.AVG_BLOCKED }
    }
}
