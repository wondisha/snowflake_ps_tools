<#
.SYNOPSIS
    Lists roles in the connected Snowflake account.

.DESCRIPTION
    Retrieves Snowflake role definitions visible to the active session, optionally
    filtered by role name.

.PARAMETER Name
    Optional role name to filter results.

.EXAMPLE
    Get-SfRole

    Lists all roles visible to the connected session.

.EXAMPLE
    Get-SfRole -Name 'SYSADMIN'

    Returns details for the SYSADMIN role.

.LINK
    https://github.com/wondisha/snowflake_ps_tools
#>
function Get-SfRole {
    [CmdletBinding()]
    param([string]$Name)
    $roles = foreach ($r in (Invoke-SfQuery -Query 'SHOW ROLES')) {
        [PSCustomObject]@{ Name = $r.name; Owner = $r.owner; AssignedToUsers = [int]$r.assigned_to_users; GrantedToRoles = [int]$r.granted_to_roles; GrantedRoles = [int]$r.granted_roles; CreatedOn = $r.created_on; Comment = $r.comment }
    }
    if ($Name) { $roles | Where-Object { $_.Name -like $Name } } else { $roles }
}
