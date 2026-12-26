function Write-SfLog {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Message,
        [ValidateSet('INFO', 'WARN', 'ERROR')][string]$Level = 'INFO',
        [string]$Operation = 'SnowflakeTools',
        [hashtable]$Metadata,
        [string]$LogPath = "$HOME\.snowflake\snowflaketools.log.jsonl"
    )
    $entry = [ordered]@{ timestamp = [DateTimeOffset]::UtcNow.ToString('o'); level = $Level; operation = $Operation; message = $Message; metadata = $Metadata }
    $json  = $entry | ConvertTo-Json -Compress -Depth 5
    $dir   = Split-Path -Path $LogPath -Parent
    if ($dir -and -not (Test-Path -Path $dir)) { New-Item -Path $dir -ItemType Directory -Force | Out-Null }
    Add-Content -Path $LogPath -Value $json -Encoding utf8
    Write-Verbose $json
}
