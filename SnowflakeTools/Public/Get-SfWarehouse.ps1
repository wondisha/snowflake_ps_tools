<#
.SYNOPSIS
    Lists virtual warehouses and their configurations.

.DESCRIPTION
    Retrieves Snowflake virtual warehouse properties such as size, state, auto-suspend
    settings, and cluster counts, optionally filtered by warehouse name.

.PARAMETER Name
    Optional virtual warehouse name to filter results.

.EXAMPLE
    Get-SfWarehouse

    Lists all virtual warehouses visible to the current role.

.EXAMPLE
    Get-SfWarehouse -Name 'COMPUTE_WH'

    Returns configuration details for COMPUTE_WH.

.LINK
    https://github.com/wondisha/snowflake_ps_tools
#>
function Get-SfWarehouse {
    [CmdletBinding()]
    param([string]$Name)
    $warehouses = foreach ($wh in (Invoke-SfQuery -Query 'SHOW WAREHOUSES')) {
        [PSCustomObject]@{
            Name = $wh.name; State = $wh.state; Type = $wh.type; Size = $wh.size
            MinClusterCount = [int]$wh.min_cluster_count; MaxClusterCount = [int]$wh.max_cluster_count
            StartedClusters = [int]$wh.started_clusters; Running = [int]$wh.running; Queued = [int]$wh.queued
            AutoSuspendSec = [int]$wh.auto_suspend; AutoResume = [bool]::Parse($wh.auto_resume)
            ScalingPolicy = $wh.scaling_policy; Owner = $wh.owner
        }
    }
    if ($Name) { $warehouses | Where-Object { $_.Name -like $Name } } else { $warehouses }
}
