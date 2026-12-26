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
