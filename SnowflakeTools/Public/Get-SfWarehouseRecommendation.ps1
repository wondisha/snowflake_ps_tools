function Get-SfWarehouseRecommendation {
    [CmdletBinding()]
    param(
        [int]$DaysBack = 30,
        [int]$HoursLoadLookback = 168,
        [double]$HighQueueThreshold = 0.5,
        [double]$LowRunningThreshold = 0.25,
        [int]$MaxAutoSuspendSec = 60
    )

    $warehouses = Get-SfWarehouse
    $credits    = Get-SfWarehouseCredits -DaysBack $DaysBack
    $loads      = Get-SfWarehouseLoad -HoursBack $HoursLoadLookback
    $creditMap  = @{}
    foreach ($c in $credits) { $creditMap[$c.WarehouseName] = $c.TotalCredits }

    foreach ($wh in $warehouses) {
        $whLoads      = $loads | Where-Object { $_.WarehouseName -eq $wh.Name }
        $avgRunning   = if ($whLoads) { ($whLoads | Measure-Object -Property AvgRunning -Average).Average } else { 0 }
        $avgQueued    = if ($whLoads) { ($whLoads | Measure-Object -Property AvgQueuedLoad -Average).Average } else { 0 }
        $totalCredits = if ($creditMap.ContainsKey($wh.Name)) { $creditMap[$wh.Name] } else { 0 }

        $hasSize      = -not [string]::IsNullOrWhiteSpace($wh.Size)
        $displaySize  = if ($hasSize) { $wh.Size } else { 'Unknown' }

        $recs = [System.Collections.Generic.List[string]]::new()
        if ($wh.AutoSuspendSec -gt $MaxAutoSuspendSec) {
            $recs.Add("Lower AUTO_SUSPEND from $($wh.AutoSuspendSec)s to ${MaxAutoSuspendSec}s")
        }
        if ($totalCredits -eq 0 -and $wh.State -eq 'STARTED') {
            $recs.Add("Idle/unused in last $DaysBack days")
        }
        elseif ($avgQueued -ge $HighQueueThreshold) {
            $recs.Add("High queueing (avg $("{0:N2}" -f $avgQueued)) — increase MaxClusterCount or Size")
        }
        elseif ($avgRunning -lt $LowRunningThreshold -and $hasSize -and $wh.Size -notin @('X-Small', 'X-SMALL')) {
            $recs.Add("Low concurrency (avg $("{0:N2}" -f $avgRunning)) — consider downsizing from $($wh.Size)")
        }

        if ($recs.Count -gt 0) {
            [PSCustomObject]@{
                WarehouseName  = $wh.Name
                Size           = $displaySize
                AutoSuspendSec = $wh.AutoSuspendSec
                CreditsUsed    = $totalCredits
                AvgRunning     = [math]::Round($avgRunning, 3)
                AvgQueuedLoad  = [math]::Round($avgQueued, 3)
                Recommendation = $recs -join '; '
            }
        }
    }
}
