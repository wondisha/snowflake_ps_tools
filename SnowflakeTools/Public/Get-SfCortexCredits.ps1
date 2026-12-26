function Get-SfCortexCredits {
    [CmdletBinding()]
    param([int]$DaysBack = 30, [string]$UserName, [int]$Top = 50)
    $userFilter = if ($UserName) { "AND U.NAME = '$($UserName.Replace("'", "''"))'" } else { '' }
    $sql = "SELECT A.USAGE_TIME, A.QUERY_ID, U.NAME AS USER_NAME, A.WAREHOUSE_ID, A.FUNCTION_NAME, A.MODEL_NAME, A.TOKENS, A.TOKEN_CREDITS FROM SNOWFLAKE.ACCOUNT_USAGE.CORTEX_AISQL_USAGE_HISTORY A LEFT JOIN SNOWFLAKE.ACCOUNT_USAGE.USERS U ON U.USER_ID = A.USER_ID WHERE A.USAGE_TIME >= DATEADD(day, -$DaysBack, CURRENT_TIMESTAMP()) $userFilter ORDER BY A.TOKEN_CREDITS DESC NULLS LAST LIMIT $Top"
    foreach ($row in (Invoke-SfQuery -Query $sql)) {
        [PSCustomObject]@{ UsageTime = $row.USAGE_TIME; QueryId = $row.QUERY_ID; UserName = $row.USER_NAME; WarehouseId = $row.WAREHOUSE_ID; FunctionName = $row.FUNCTION_NAME; ModelName = $row.MODEL_NAME; Tokens = if ($null -ne $row.TOKENS) { [int64]$row.TOKENS } else { 0 }; TokenCredits = if ($null -ne $row.TOKEN_CREDITS) { [double]$row.TOKEN_CREDITS } else { 0 } }
    }
}
