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
