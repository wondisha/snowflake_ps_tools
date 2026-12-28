<#
.SYNOPSIS
    Applies a preset or custom warehouse sizing profile for scheduled operations.

.DESCRIPTION
    Configures a virtual warehouse using a named profile or explicit size, cluster count,
    and auto-suspend parameters. Supports -WhatIf and -Confirm via ShouldProcess.

.PARAMETER Name
    Name of the Snowflake virtual warehouse to update.

.PARAMETER Profile
    Named schedule profile to apply (for example, peak or off-peak presets).

.PARAMETER Size
    Optional warehouse size override.

.PARAMETER MinClusterCount
    Optional minimum cluster count override.

.PARAMETER MaxClusterCount
    Optional maximum cluster count override.

.PARAMETER AutoSuspendSec
    Optional auto-suspend timeout override in seconds.

.EXAMPLE
    Set-SfWarehouseSchedule -Name 'BI_WH' -Profile 'OffHours' -WhatIf

    Previews the warehouse changes associated with the OffHours profile.

.EXAMPLE
    Set-SfWarehouseSchedule -Name 'ETL_WH' -Profile 'Peak' -Size 'LARGE' -AutoSuspendSec 120

    Applies the Peak schedule profile with explicit size and auto-suspend overrides.

.LINK
    https://github.com/wondisha/snowflake_ps_tools
#>
function Set-SfWarehouseSchedule {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)][string[]]$Name,
        [ValidateSet('BusinessHours', 'OffHours', 'Suspend')][string]$Profile = 'OffHours',
        [ValidateSet('X-SMALL','SMALL','MEDIUM','LARGE','X-LARGE','2X-LARGE','3X-LARGE','4X-LARGE','5X-LARGE','6X-LARGE')][string]$Size,
        [int]$MinClusterCount, [int]$MaxClusterCount, [int]$AutoSuspendSec
    )
    begin {
        $defaults = @{
            BusinessHours = @{ Size = 'MEDIUM';  MinClusterCount = 1; MaxClusterCount = 4; AutoSuspendSec = 300 }
            OffHours      = @{ Size = 'X-SMALL'; MinClusterCount = 1; MaxClusterCount = 1; AutoSuspendSec = 60  }
        }
    }
    process {
        foreach ($whName in $Name) {
            if ($Profile -eq 'Suspend') {
                $sql = "ALTER WAREHOUSE `"$whName`" SUSPEND"
                if ($PSCmdlet.ShouldProcess($whName, $sql)) {
                    Invoke-SfQuery -Query $sql | Out-Null
                    [PSCustomObject]@{ WarehouseName = $whName; Profile = $Profile; Action = 'Suspended' }
                }
                continue
            }
            $cfg = $defaults[$Profile]
            $setParams = @{
                Name            = $whName
                Size            = if ($PSBoundParameters.ContainsKey('Size'))            { $Size }            else { $cfg.Size }
                MinClusterCount = if ($PSBoundParameters.ContainsKey('MinClusterCount')) { $MinClusterCount } else { $cfg.MinClusterCount }
                MaxClusterCount = if ($PSBoundParameters.ContainsKey('MaxClusterCount')) { $MaxClusterCount } else { $cfg.MaxClusterCount }
                AutoSuspendSec  = if ($PSBoundParameters.ContainsKey('AutoSuspendSec'))  { $AutoSuspendSec }  else { $cfg.AutoSuspendSec }
            }
            if ($PSCmdlet.ShouldProcess($whName, "Apply $Profile schedule")) {
                Set-SfWarehouse @setParams -Confirm:$false
                [PSCustomObject]@{ WarehouseName = $whName; Profile = $Profile; Size = $setParams.Size; MinClusterCount = $setParams.MinClusterCount; MaxClusterCount = $setParams.MaxClusterCount; AutoSuspendSec = $setParams.AutoSuspendSec; Action = 'Updated' }
            }
        }
    }
}
