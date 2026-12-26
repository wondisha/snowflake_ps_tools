function Get-SfQueryHistory {
    [CmdletBinding()]
    param([string]$WarehouseName, [string]$UserName, [int]$HoursBack = 24, [double]$MinElapsedSeconds = 0, [switch]$SpillingOnly, [int]$Top = 50, [ValidateSet('ElapsedTime', 'RemoteSpill', 'LocalSpill', 'QueuedTime')][string]$OrderBy = 'ElapsedTime')
    $filters = [System.Collections.Generic.List[string]]::new()
    $filters.Add("START_TIME >= DATEADD(hour, -$HoursBack, CURRENT_TIMESTAMP())")
    $filters.Add("TOTAL_ELAPSED_TIME >= $([int]($MinElapsedSeconds * 1000))")
    if ($WarehouseName) { $filters.Add("WAREHOUSE_NAME = '$($WarehouseName.Replace("'", "''"))'") }
    if ($UserName)      { $filters.Add("USER_NAME = '$($UserName.Replace("'", "''"))'") }
    if ($SpillingOnly)  { $filters.Add("(BYTES_SPILLED_TO_LOCAL_STORAGE > 0 OR BYTES_SPILLED_TO_REMOTE_STORAGE > 0)") }
    $orderClause = switch ($OrderBy) {
        'RemoteSpill' { 'BYTES_SPILLED_TO_REMOTE_STORAGE DESC NULLS LAST' }
        'LocalSpill'  { 'BYTES_SPILLED_TO_LOCAL_STORAGE DESC NULLS LAST' }
        'QueuedTime'  { 'QUEUED_OVERLOAD_TIME DESC NULLS LAST' }
        default       { 'TOTAL_ELAPSED_TIME DESC NULLS LAST' }
    }
    $sql = "SELECT QUERY_ID, START_TIME, USER_NAME, ROLE_NAME, WAREHOUSE_NAME, WAREHOUSE_SIZE, EXECUTION_STATUS, ROUND(TOTAL_ELAPSED_TIME / 1000.0, 2) AS ELAPSED_SECONDS, ROUND(QUEUED_OVERLOAD_TIME / 1000.0, 2) AS QUEUED_SECONDS, ROUND(COALESCE(BYTES_SPILLED_TO_LOCAL_STORAGE, 0) / 1073741824.0, 3) AS LOCAL_SPILL_GB, ROUND(COALESCE(BYTES_SPILLED_TO_REMOTE_STORAGE, 0) / 1073741824.0, 3) AS REMOTE_SPILL_GB, ROUND(COALESCE(BYTES_SCANNED, 0) / 1073741824.0, 3) AS SCANNED_GB, PARTITIONS_SCANNED, PARTITIONS_TOTAL, LEFT(QUERY_TEXT, 160) AS QUERY_SNIPPET FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY WHERE $($filters -join ' AND ') ORDER BY $orderClause LIMIT $Top"
    foreach ($row in (Invoke-SfQuery -Query $sql)) {
        [PSCustomObject]@{ QueryId = $row.QUERY_ID; StartTime = $row.START_TIME; UserName = $row.USER_NAME; RoleName = $row.ROLE_NAME; WarehouseName = $row.WAREHOUSE_NAME; WarehouseSize = $row.WAREHOUSE_SIZE; Status = $row.EXECUTION_STATUS; ElapsedSeconds = [double]$row.ELAPSED_SECONDS; QueuedSeconds = [double]$row.QUEUED_SECONDS; LocalSpillGB = [double]$row.LOCAL_SPILL_GB; RemoteSpillGB = [double]$row.REMOTE_SPILL_GB; ScannedGB = [double]$row.SCANNED_GB; PartitionsScanned = if ($null -ne $row.PARTITIONS_SCANNED) { [int64]$row.PARTITIONS_SCANNED } else { 0 }; PartitionsTotal = if ($null -ne $row.PARTITIONS_TOTAL) { [int64]$row.PARTITIONS_TOTAL } else { 0 }; QuerySnippet = $row.QUERY_SNIPPET }
    }
}
