function Get-SfRole {
    [CmdletBinding()]
    param([string]$Name)
    $roles = foreach ($r in (Invoke-SfQuery -Query 'SHOW ROLES')) {
        [PSCustomObject]@{ Name = $r.name; Owner = $r.owner; AssignedToUsers = [int]$r.assigned_to_users; GrantedToRoles = [int]$r.granted_to_roles; GrantedRoles = [int]$r.granted_roles; CreatedOn = $r.created_on; Comment = $r.comment }
    }
    if ($Name) { $roles | Where-Object { $_.Name -like $Name } } else { $roles }
}
