function Set-SfWarehouse {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)][string]$Name,
        [ValidateSet('X-SMALL','SMALL','MEDIUM','LARGE','X-LARGE','2X-LARGE','3X-LARGE','4X-LARGE','5X-LARGE','6X-LARGE')][string]$Size,
        [int]$MinClusterCount, [int]$MaxClusterCount, [int]$AutoSuspendSec,
        [ValidateSet('STANDARD','ECONOMY')][string]$ScalingPolicy
    )
    process {
        $clauses = @()
        if ($Size) { $clauses += "WAREHOUSE_SIZE = '$Size'" }
        if ($PSBoundParameters.ContainsKey('MinClusterCount')) { $clauses += "MIN_CLUSTER_COUNT = $MinClusterCount" }
        if ($PSBoundParameters.ContainsKey('MaxClusterCount')) { $clauses += "MAX_CLUSTER_COUNT = $MaxClusterCount" }
        if ($PSBoundParameters.ContainsKey('AutoSuspendSec'))  { $clauses += "AUTO_SUSPEND = $AutoSuspendSec" }
        if ($ScalingPolicy) { $clauses += "SCALING_POLICY = '$ScalingPolicy'" }
        if ($clauses.Count -eq 0) { Write-Warning "No properties specified for '$Name'."; return }
        $sql = "ALTER WAREHOUSE `"$Name`" SET " + ($clauses -join ' ')
        if ($PSCmdlet.ShouldProcess($Name, $sql)) { Invoke-SfQuery -Query $sql | Out-Null }
    }
}
