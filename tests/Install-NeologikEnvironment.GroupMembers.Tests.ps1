#Requires -Version 7.4
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
    Tests of the security group members of Install-NeologikEnvironment.ps1.

    The onboarding script reads the members of each security group once, then adds the missing
    accounts with one Microsoft Graph request for up to 20 accounts. After a refused request, the
    script adds the accounts of that request one at a time. With guest invitation, the script asks
    whether to add the accounts. With the answer N, the script adds no account, and the
    completion summary lists the accounts to add by hand.

    Run: pwsh -NoProfile -Command "Invoke-Pester -Path tests -CI"
#>

Describe 'Install-NeologikEnvironment.ps1 (security group members)' {

BeforeAll {
    $script:ScriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'Install-NeologikEnvironment.ps1'
    # Stubs for the Microsoft Graph commands: a command must exist before Pester can mock it.
    function Get-MgGroupMember { [CmdletBinding()] param($GroupId, [switch]$All, $PageSize, $Filter) }
    function New-MgGroupMember { [CmdletBinding()] param($GroupId, $DirectoryObjectId) }
    function Invoke-MgGraphRequest { [CmdletBinding()] param($Method, $Uri, $Body, $ContentType) }
    function Get-MgGroup { [CmdletBinding()] param($Filter, $GroupId) }
    function Update-MgGroup { [CmdletBinding()] param($GroupId, $DisplayName, $Description) }
    function New-MgGroup { [CmdletBinding()] param($DisplayName, $Description, [switch]$MailEnabled, [switch]$SecurityEnabled, $MailNickname) }
    # The script under test: dot-sourced, so its functions are defined here and its guarded main entry does not run.
    . $script:ScriptPath
    $script:ScriptText = Get-Content -Raw $script:ScriptPath
    Mock Write-Log { }
    Mock Write-Host { }

    function New-TestAccounts([int]$Count) {
        @(1..$Count | ForEach-Object { @{ Id = "user-$_"; Label = "user$_@neologik.ai" } })
    }
}

Context 'Add-NeologikGroupMembers' {

    BeforeEach {
        Mock Get-MgGroupMember { @() }
        Mock Invoke-MgGraphRequest { }
        Mock New-MgGroupMember { }
    }

    It 'adds 25 missing accounts with two requests, of 20 and 5 accounts' {
        $result = Add-NeologikGroupMembers -GroupId 'group-1' -GroupName 'Neologik User Group - abcdev01' -Accounts (New-TestAccounts 25)
        Should -Invoke Invoke-MgGraphRequest -Times 2 -Exactly
        Should -Invoke Invoke-MgGraphRequest -Times 1 -Exactly -ParameterFilter { $Method -eq 'PATCH' -and $Uri -like '*/groups/group-1' -and @(($Body | ConvertFrom-Json).'members@odata.bind').Count -eq 20 }
        Should -Invoke Invoke-MgGraphRequest -Times 1 -Exactly -ParameterFilter { @(($Body | ConvertFrom-Json).'members@odata.bind').Count -eq 5 }
        Should -Invoke New-MgGroupMember -Times 0 -Exactly
        @($result.Added).Count | Should -Be 25
    }

    It 'reads the members of the group once' {
        $null = Add-NeologikGroupMembers -GroupId 'group-1' -GroupName 'g' -Accounts (New-TestAccounts 3)
        Should -Invoke Get-MgGroupMember -Times 1 -Exactly -ParameterFilter { $All -and $PageSize -eq 999 }
    }

    It 'skips the accounts that are already members' {
        Mock Get-MgGroupMember { @([pscustomobject]@{ Id = 'user-1' }, [pscustomobject]@{ Id = 'user-2' }) }
        $result = Add-NeologikGroupMembers -GroupId 'group-1' -GroupName 'g' -Accounts (New-TestAccounts 3)
        Should -Invoke Invoke-MgGraphRequest -Times 1 -Exactly -ParameterFilter { @(($Body | ConvertFrom-Json).'members@odata.bind').Count -eq 1 -and $Body -like '*directoryObjects/user-3*' }
        @($result.AlreadyMembers).Count | Should -Be 2
        @($result.Added) | Should -Be @('user3@neologik.ai')
    }

    It 'sends no request when every account is a member' {
        Mock Get-MgGroupMember { @([pscustomobject]@{ Id = 'user-1' }) }
        $null = Add-NeologikGroupMembers -GroupId 'group-1' -GroupName 'g' -Accounts (New-TestAccounts 1)
        Should -Invoke Invoke-MgGraphRequest -Times 0 -Exactly
    }

    It 'adds the accounts one at a time after a refused request, so one account cannot block the others' {
        Mock Invoke-MgGraphRequest { throw 'Request_BadRequest' }
        Mock New-MgGroupMember { if ($DirectoryObjectId -eq 'user-2') { throw 'Request_ResourceNotFound' } }
        $result = Add-NeologikGroupMembers -GroupId 'group-1' -GroupName 'g' -Accounts (New-TestAccounts 3)
        Should -Invoke New-MgGroupMember -Times 3 -Exactly
        @($result.Added) | Should -Be @('user1@neologik.ai', 'user3@neologik.ai')
        @($result.Failed) | Should -Be @('user2@neologik.ai')
    }

    It 'adds every account when the read of the members fails' {
        Mock Get-MgGroupMember { throw 'Authorization_RequestDenied' }
        $null = Add-NeologikGroupMembers -GroupId 'group-1' -GroupName 'g' -Accounts (New-TestAccounts 3)
        Should -Invoke Invoke-MgGraphRequest -Times 1 -Exactly -ParameterFilter { @(($Body | ConvertFrom-Json).'members@odata.bind').Count -eq 3 }
    }

    It 'adds an account that appears twice only once' {
        $accounts = @(@{ Id = 'user-1'; Label = 'a' }, @{ Id = 'user-1'; Label = 'a' })
        $null = Add-NeologikGroupMembers -GroupId 'group-1' -GroupName 'g' -Accounts $accounts
        Should -Invoke Invoke-MgGraphRequest -Times 1 -Exactly -ParameterFilter { @(($Body | ConvertFrom-Json).'members@odata.bind').Count -eq 1 }
    }
}

Context 'The answer to the question about the security groups' {

    It 'adds the accounts when the configuration holds no answer' {
        $script:ConfigData = @{}
        Test-NeologikAddAccountsToGroups | Should -BeTrue
    }

    It 'adds no account after the answer N' {
        $script:ConfigData = @{ AddAccountsToGroups = $false }
        Test-NeologikAddAccountsToGroups | Should -BeFalse
    }

    It 'asks the question with guest invitation and reads the answer file key first' {
        $script:ScriptText | Should -Match ([regex]::Escape('Write-Host "Add the Neologik accounts to the security groups?"'))
        $script:ScriptText | Should -Match ([regex]::Escape("Get-AnswerBool 'addAccountsToGroups'"))
    }

    It 'restores Y for a checkpoint of an earlier version' {
        $script:ScriptText | Should -Match ([regex]::Escape("if (-not `$script:ConfigData.ContainsKey('AddAccountsToGroups')) {"))
    }

    It 'records the answer in the configuration file' {
        $script:ScriptText | Should -Match ([regex]::Escape("'AddAccountsToGroups' = [bool](Test-NeologikAddAccountsToGroups)"))
    }
}

Context 'New-NeologikSecurityGroups and the answer' {

    BeforeEach {
        $script:ConfigData = @{
            AddAccountsToGroups = $false
            SolutionShortName   = 'abcdev01'
            CurrentUserId       = 'admin-1'
            UserAccount         = 'admin@contoso.com'
        }
        Mock Find-NeologikGroupByName { [pscustomobject]@{ Id = "id-$Name"; DisplayName = $Name; Description = 'earlier' } }
        Mock Update-MgGroup { }
        Mock Add-NeologikGroupMembers { }
    }

    It 'adds no account after the answer N, and lists the accounts to add by hand for each of the four groups' {
        $guests = @(@{ UserId = 'guest-1'; Email = 'support@neologik.ai' })
        $groups = New-NeologikSecurityGroups -GuestUsers $guests -OrganizationCode 'abc' -EnvironmentType 'dev' -EnvironmentIndex '01'
        @($groups).Count | Should -Be 4
        Should -Invoke Add-NeologikGroupMembers -Times 0 -Exactly
        $byHand = @($script:ConfigData['AccountsToAddByHand'])
        $byHand.Count | Should -Be 4
        $byHand[0].Group | Should -Be 'Neologik User Group - abcdev01'
        @($byHand[0].Accounts) | Should -Be @('support@neologik.ai', 'admin@contoso.com')
    }

    It 'adds the guest and the signed-in user with one call for each group after the answer Y' {
        $script:ConfigData['AddAccountsToGroups'] = $true
        $guests = @(@{ UserId = 'guest-1'; Email = 'support@neologik.ai' })
        $null = New-NeologikSecurityGroups -GuestUsers $guests -OrganizationCode 'abc' -EnvironmentType 'dev' -EnvironmentIndex '01'
        Should -Invoke Add-NeologikGroupMembers -Times 4 -Exactly -ParameterFilter { @($Accounts).Count -eq 2 }
        @($script:ConfigData['AccountsToAddByHand']).Count | Should -Be 0
    }
}
}
