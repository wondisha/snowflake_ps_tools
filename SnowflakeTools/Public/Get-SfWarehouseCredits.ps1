<#
.SYNOPSIS
    Retrieves virtual warehouse credit usage.

.DESCRIPTION
    Summarizes Snowflake compute credit consumption per virtual warehouse over a
    specified number of days for cost tracking and FinOps reporting.

.PARAMETER Name
    Optional virtual warehouse name to filter credit usage.

.PARAMETER DaysBack
    Number of days to look back for warehouse credit consumption.

.EXAMPLE
    Get-SfWarehouseCredits -DaysBack 30

    Shows total credits consumed by each warehouse over the last 30 days.

.EXAMPLE
    Get-SfWarehouseCredits -Name 'BI_WH' -DaysBack 7

    Shows credit consumption for BI_WH over the last 7 days.

.LINK
    https://github.com/wondisha/snowflake_ps_tools
#>
function Get-SfWarehouseCredits {
    [CmdletBinding()]
    param([string]$Name, [int]$DaysBack = 30)
    $whereName = if ($Name) { "AND WAREHOUSE_NAME = '$($Name.Replace("'", "''"))'" } else { '' }
    $sql = "SELECT WAREHOUSE_NAME, SUM(CREDITS_USED) AS TOTAL_CREDITS, SUM(CREDITS_USED_COMPUTE) AS COMPUTE_CREDITS, SUM(CREDITS_USED_CLOUD_SERVICES) AS CLOUD_SERVICES_CREDITS FROM SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY WHERE START_TIME >= DATEADD(day, -$DaysBack, CURRENT_TIMESTAMP()) $whereName GROUP BY WAREHOUSE_NAME ORDER BY TOTAL_CREDITS DESC"
    foreach ($row in (Invoke-SfQuery -Query $sql)) {
        [PSCustomObject]@{ WarehouseName = $row.WAREHOUSE_NAME; TotalCredits = [math]::Round([double]$row.TOTAL_CREDITS, 4); ComputeCredits = [math]::Round([double]$row.COMPUTE_CREDITS, 4); CloudServicesCredits = [math]::Round([double]$row.CLOUD_SERVICES_CREDITS, 4) }
    }
}
