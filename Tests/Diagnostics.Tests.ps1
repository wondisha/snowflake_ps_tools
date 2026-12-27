BeforeAll {
    Import-Module "$PSScriptRoot\..\SnowflakeTools\SnowflakeTools.psd1" -Force
}

Describe 'Get-SfLongRunningQuery' {
    It 'Queries ACCOUNT_USAGE.QUERY_HISTORY by default' {
        Mock -ModuleName SnowflakeTools Invoke-SfQuery { return $Query }
        $result = Get-SfLongRunningQuery -MinDurationSeconds 120 -Warehouse 'COMPUTE_WH'
        $result | Should -Match 'ACCOUNT_USAGE\.QUERY_HISTORY'
        $result | Should -Match 'TOTAL_ELAPSED_TIME >= 120000'
        $result | Should -Match "WAREHOUSE_NAME = 'COMPUTE_WH'"
    }

    It 'Queries INFORMATION_SCHEMA.QUERY_HISTORY when -RealTime is used' {
        Mock -ModuleName SnowflakeTools Invoke-SfQuery { return $Query }
        $result = Get-SfLongRunningQuery -MinDurationSeconds 30 -RealTime
        $result | Should -Match 'INFORMATION_SCHEMA\.QUERY_HISTORY'
    }
}

Describe 'Get-SfWarehouseSpillage' {
    It 'Filters for local or remote spillage by default' {
        Mock -ModuleName SnowflakeTools Invoke-SfQuery { return $Query }
        $result = Get-SfWarehouseSpillage -DaysBack 7
        $result | Should -Match 'BYTES_SPILLED_TO_LOCAL_STORAGE > 0'
        $result | Should -Match 'BYTES_SPILLED_TO_REMOTE_STORAGE > 0'
    }

    It 'Filters strictly for remote spillage when -RemoteOnly is set' {
        Mock -ModuleName SnowflakeTools Invoke-SfQuery { return $Query }
        $result = Get-SfWarehouseSpillage -RemoteOnly
        $result | Should -Not -Match 'BYTES_SPILLED_TO_LOCAL_STORAGE > 0'
        $result | Should -Match 'BYTES_SPILLED_TO_REMOTE_STORAGE > 0'
    }
}

Describe 'Stop-SfQuery' {
    It 'Does not execute CANCEL_QUERY when -WhatIf is passed' {
        Mock -ModuleName SnowflakeTools Invoke-SfQuery {}
        Stop-SfQuery -QueryId '01b23456-0000-0000-0000-000000000001' -WhatIf
        Should -Invoke -ModuleName SnowflakeTools Invoke-SfQuery -Times 0
    }

    It 'Calls SYSTEM$CANCEL_QUERY when confirmed' {
        Mock -ModuleName SnowflakeTools Invoke-SfQuery {}
        Stop-SfQuery -QueryId '01b23456-0000-0000-0000-000000000001' -Confirm:$false
        Should -Invoke -ModuleName SnowflakeTools Invoke-SfQuery -Times 1 -ParameterFilter {
            $Query -match "CANCEL_QUERY\('01b23456-0000-0000-0000-000000000001'\)"
        }
    }
}
