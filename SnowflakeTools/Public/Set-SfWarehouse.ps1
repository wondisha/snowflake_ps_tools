<#
.SYNOPSIS
    Modifies configuration settings on a Snowflake virtual warehouse.

.DESCRIPTION
    Updates warehouse size, cluster scaling bounds, auto-suspend timeout, or scaling
    policy. Supports -WhatIf and -Confirm via ShouldProcess.

.PARAMETER Name
    Name of the Snowflake virtual warehouse to modify.

.PARAMETER Size
    Target warehouse size (for example, 'X-SMALL', 'SMALL', 'MEDIUM', 'LARGE').

.PARAMETER MinClusterCount
    Minimum number of clusters for a multi-cluster warehouse.

.PARAMETER MaxClusterCount
    Maximum number of clusters for a multi-cluster warehouse.

.PARAMETER AutoSuspendSec
    Auto-suspend timeout in seconds.

.PARAMETER ScalingPolicy
    Multi-cluster scaling policy (for example, 'STANDARD' or 'ECONOMY').

.EXAMPLE
    Set-SfWarehouse -Name 'COMPUTE_WH' -AutoSuspendSec 60

    Updates COMPUTE_WH to automatically suspend after 60 seconds of inactivity.

.EXAMPLE
    Set-SfWarehouse -Name 'BI_WH' -Size 'MEDIUM' -MinClusterCount 1 -MaxClusterCount 3 -ScalingPolicy 'ECONOMY' -WhatIf

    Previews scaling and policy updates for BI_WH without applying changes.

.LINK
    https://github.com/wondisha/snowflake_ps_tools
#>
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
