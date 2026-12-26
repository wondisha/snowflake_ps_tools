function Stop-SfQuery {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param([Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)][string]$QueryId)
    process {
        $sql = "SELECT SYSTEM`$CANCEL_QUERY('$QueryId') AS RESULT"
        if ($PSCmdlet.ShouldProcess($QueryId, 'Cancel Snowflake query')) {
            $result = Invoke-SfQuery -Query $sql
            [PSCustomObject]@{ QueryId = $QueryId; Result = $result.RESULT }
        }
    }
}
