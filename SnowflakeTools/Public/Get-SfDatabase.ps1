function Get-SfDatabase {
    [CmdletBinding()]
    param([string]$Name)
    $databases = foreach ($db in (Invoke-SfQuery -Query 'SHOW DATABASES')) {
        [PSCustomObject]@{ Name = $db.name; Owner = $db.owner; Origin = $db.origin; RetentionTime = [int]$db.retention_time; CreatedOn = $db.created_on; Comment = $db.comment }
    }
    if ($Name) { $databases | Where-Object { $_.Name -like $Name } } else { $databases }
}
