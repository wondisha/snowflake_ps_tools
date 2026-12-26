function Invoke-SfQuery {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Query,
        [string]$Role = $script:SfConnection.Role,
        [string]$Warehouse = $script:SfConnection.Warehouse,
        [int]$PollIntervalSeconds = 2,
        [int]$TimeoutSeconds = 300
    )
    if (-not $script:SfConnection) { throw "Not connected. Run Connect-SfInstance first." }
    $body = @{ statement = $Query; role = $Role; timeout = $TimeoutSeconds }
    if ($Warehouse) { $body.warehouse = $Warehouse }
    $response = Invoke-WebRequest -Uri $script:SfConnection.BaseUrl -Method Post -Headers $script:SfConnection.Headers -Body ($body | ConvertTo-Json -Depth 5) -UseBasicParsing
    $payload  = $response.Content | ConvertFrom-Json
    $handle   = $payload.statementHandle
    $elapsed  = 0
    while ($response.StatusCode -eq 202) {
        if ($elapsed -ge $TimeoutSeconds) { throw "Query timed out after $TimeoutSeconds seconds (Handle: $handle)." }
        Start-Sleep -Seconds $PollIntervalSeconds
        $elapsed += $PollIntervalSeconds
        $response = Invoke-WebRequest -Uri "$($script:SfConnection.BaseUrl)/$handle" -Method Get -Headers $script:SfConnection.Headers -UseBasicParsing
        $payload  = $response.Content | ConvertFrom-Json
    }
    $columns  = $payload.resultSetMetaData.rowType.name
    $emitRows = {
        param($Rows)
        foreach ($row in $Rows) {
            $obj = [ordered]@{}
            for ($i = 0; $i -lt $columns.Count; $i++) { $obj[$columns[$i]] = $row[$i] }
            [PSCustomObject]$obj
        }
    }
    if ($payload.data) { & $emitRows $payload.data }
    $partitionCount = $payload.resultSetMetaData.partitionInfo.Count
    if ($partitionCount -gt 1) {
        for ($p = 1; $p -lt $partitionCount; $p++) {
            $partResp = Invoke-RestMethod -Uri "$($script:SfConnection.BaseUrl)/$handle?partition=$p" -Method Get -Headers $script:SfConnection.Headers
            if ($partResp.data) { & $emitRows $partResp.data }
        }
    }
}
