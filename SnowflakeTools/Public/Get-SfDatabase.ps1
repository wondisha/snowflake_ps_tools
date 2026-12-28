<#
.SYNOPSIS
    Lists databases in the connected Snowflake account.

.DESCRIPTION
    Retrieves database metadata visible to the current session role, optionally filtered
    by database name.

.PARAMETER Name
    Optional database name to filter results.

.EXAMPLE
    Get-SfDatabase

    Lists all databases visible to the current role.

.EXAMPLE
    Get-SfDatabase -Name 'ANALYTICS'

    Returns metadata for the ANALYTICS database.

.LINK
    https://github.com/wondisha/snowflake_ps_tools
#>
function Get-SfDatabase {
    [CmdletBinding()]
    param([string]$Name)
    $databases = foreach ($db in (Invoke-SfQuery -Query 'SHOW DATABASES')) {
        [PSCustomObject]@{ Name = $db.name; Owner = $db.owner; Origin = $db.origin; RetentionTime = [int]$db.retention_time; CreatedOn = $db.created_on; Comment = $db.comment }
    }
    if ($Name) { $databases | Where-Object { $_.Name -like $Name } } else { $databases }
}
