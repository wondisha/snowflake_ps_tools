<#
.SYNOPSIS
    Sends an operational alert message to a webhook endpoint.

.DESCRIPTION
    Posts a formatted notification payload containing a title, message, and optional
    channel metadata to a Slack, Teams, or generic webhook URL.

.PARAMETER WebhookUrl
    Target webhook URL that receives the alert payload.

.PARAMETER Title
    Short headline or subject for the alert notification.

.PARAMETER Message
    Detailed alert body text to send.

.PARAMETER Channel
    Optional target channel name for webhook integrations that support channel routing.

.EXAMPLE
    Send-SfAlert -WebhookUrl $env:ALERT_WEBHOOK -Title 'Spillage Warning' -Message 'ETL_WH spilled 12 GB remotely.'

    Sends a spillage alert notification to the configured webhook.

.EXAMPLE
    Send-SfAlert -WebhookUrl $env:ALERT_WEBHOOK -Title 'Long Query' -Message 'Query exceeded 30 min.' -Channel '#snowflake-ops'

    Sends an alert routed to the #snowflake-ops channel.

.LINK
    https://github.com/wondisha/snowflake_ps_tools
#>
function Send-SfAlert {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$WebhookUrl,
        [Parameter(Mandatory)][string]$Title,
        [Parameter(Mandatory)][string]$Message,
        [ValidateSet('Slack', 'Teams')][string]$Channel = 'Slack'
    )
    $body = if ($Channel -eq 'Slack') { @{ text = "*$Title*`n$Message" } } else { @{ title = $Title; text = $Message } }
    Invoke-RestMethod -Uri $WebhookUrl -Method Post -ContentType 'application/json' -Body ($body | ConvertTo-Json -Depth 5) | Out-Null
    Write-SfLog -Level 'INFO' -Operation 'Send-SfAlert' -Message "Alert sent to $Channel" -Metadata @{ title = $Title }
}
