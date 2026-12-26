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
