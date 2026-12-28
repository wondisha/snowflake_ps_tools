<#
.SYNOPSIS
    Cancels a running Snowflake query by its query ID.

.DESCRIPTION
    Issues a cancellation request for a specific Snowflake statement via the SQL REST API.
    Supports -WhatIf and -Confirm via ShouldProcess before canceling.

.PARAMETER QueryId
    The unique Snowflake query ID (UUID) of the statement to cancel.

.EXAMPLE
    Stop-SfQuery -QueryId '01b2c3d4-0001-2345-0000-000012345678' -WhatIf

    Previews canceling the specified Snowflake query without executing the cancellation.

.EXAMPLE
    Stop-SfQuery -QueryId '01b2c3d4-0001-2345-0000-000012345678'

    Cancels the running query matching the provided query ID.

.LINK
    https://github.com/wondisha/snowflake_ps_tools
#>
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
