<#
.SYNOPSIS
    Terminates runaway or long-running Snowflake queries.

.DESCRIPTION
    Identifies active queries exceeding a specified elapsed duration and cancels them.
    Supports -WhatIf and -Confirm via ShouldProcess before terminating sessions.

.PARAMETER MaxElapsedSeconds
    Maximum allowed elapsed runtime in seconds before a query is targeted for cleanup.

.PARAMETER WarehouseName
    Optional virtual warehouse name to scope session cleanup.

.PARAMETER Force
    Bypasses confirmation prompts when canceling matching queries.

.EXAMPLE
    Invoke-SfSessionCleanup -MaxElapsedSeconds 1800 -WhatIf

    Previews which active queries running longer than 30 minutes would be terminated.

.EXAMPLE
    Invoke-SfSessionCleanup -MaxElapsedSeconds 3600 -WarehouseName 'BI_WH' -Force

    Cancels active queries on BI_WH running longer than 1 hour without prompting.

.LINK
    https://github.com/wondisha/snowflake_ps_tools
#>
function Invoke-SfSessionCleanup {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param([int]$MaxElapsedSeconds = 1800, [string]$WarehouseName, [switch]$Force)
    $params = @{}
    if ($WarehouseName) { $params.WarehouseName = $WarehouseName }
    $longRunning = Get-SfActiveSession @params | Where-Object { $_.ElapsedSeconds -ge $MaxElapsedSeconds }
    foreach ($session in $longRunning) {
        if (-not $Force) {
            [PSCustomObject]@{ QueryId = $session.QueryId; UserName = $session.UserName; WarehouseName = $session.WarehouseName; ElapsedSeconds = $session.ElapsedSeconds; Action = 'DryRun (use -Force to cancel)'; QuerySnippet = $session.QuerySnippet }
            continue
        }
        if ($PSCmdlet.ShouldProcess("$($session.QueryId) ($($session.UserName), $($session.ElapsedSeconds)s)", 'Cancel runaway query')) {
            $cancel = Stop-SfQuery -QueryId $session.QueryId -Confirm:$false
            Write-SfLog -Level 'WARN' -Operation 'Invoke-SfSessionCleanup' -Message "Canceled runaway query $($session.QueryId)" -Metadata @{ user = $session.UserName; warehouse = $session.WarehouseName; elapsedSeconds = $session.ElapsedSeconds }
            [PSCustomObject]@{ QueryId = $session.QueryId; UserName = $session.UserName; WarehouseName = $session.WarehouseName; ElapsedSeconds = $session.ElapsedSeconds; Action = $cancel.Result; QuerySnippet = $session.QuerySnippet }
        }
    }
}
