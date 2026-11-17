#Requires -Version 7.4
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
    Tests of three checks of Install-NeologikEnvironment.ps1: the Owner role with a condition,
    the full text of an error in the log file, and the access model of an existing Key Vault.
    Also the count text of the resource provider messages.

    Run: pwsh -NoProfile -Command "Invoke-Pester -Path tests -CI"
#>

Describe 'Install-NeologikEnvironment.ps1 (Owner condition, error detail and Key Vault)' {

BeforeAll {
    $script:ScriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'Install-NeologikEnvironment.ps1'

    # Stubs for the Az and Microsoft Graph commands: a command must exist before Pester can mock it.
    function Get-AzRoleAssignment { [CmdletBinding()] param($Scope, $SignInName, $ObjectId, $RoleDefinitionName) }
    function Invoke-MgGraphRequest { [CmdletBinding()] param($Method, $Uri) }
    function Get-AzKeyVault { [CmdletBinding()] param($ResourceGroupName, $VaultName) }
    function Update-AzKeyVault { [CmdletBinding()] param($ResourceGroupName, $VaultName, [switch]$EnableRbacAuthorization) }
    function Get-AzResourceGroup { [CmdletBinding()] param($Name) }

    # The script under test: dot-sourced, so its functions are defined here and its guarded main entry does not run.
    . $script:ScriptPath

    Mock Write-Host { }
}

Context 'The full text of an error in the log file' {

    BeforeEach {
        $script:LogFile = Join-Path $TestDrive "log-$([guid]::NewGuid().ToString('N')).log"
        $script:LastLoggedErrorRecord = $null
    }

    It 'records the inner exception of an error logged inside a catch block' {
        try {
            throw [System.Exception]::new('An error occurred while sending the request.', [System.IO.IOException]::new('The connection was reset by the remote host'))
        }
        catch {
            Write-Log "The script could not create the Key Vault: $_" -Level Error
        }
        $log = Get-Content -Raw -LiteralPath $script:LogFile
        $log | Should -Match 'The script could not create the Key Vault: An error occurred while sending the request'
        $log | Should -Match '\[Detail\] Inner exception 1: System\.IO\.IOException: The connection was reset by the remote host'
    }

    It 'records the full text of one error once, however many lines the catch block logs' {
        try { throw 'Forbidden' }
        catch {
            Write-Log 'first line' -Level Error
            Write-Log 'second line' -Level Error
        }
        @(Get-Content -LiteralPath $script:LogFile | Where-Object { $_ -match '\[Detail\] Exception:' }).Count | Should -Be 1
    }

    It 'records no detail for a message outside a catch block' {
        Write-Log 'A plain warning' -Level Warning
        Get-Content -Raw -LiteralPath $script:LogFile | Should -Not -Match '\[Detail\]'
    }
}

Context 'Format-NeologikCount' {

    It 'uses the singular for one and the plural otherwise' {
        Format-NeologikCount 1 'preview feature' 'preview features' | Should -Be '1 preview feature'
        Format-NeologikCount 2 'preview feature' 'preview features' | Should -Be '2 preview features'
        Format-NeologikCount 0 'preview feature' 'preview features' | Should -Be '0 preview features'
    }
}

Context 'Test-RequiredPermissions: the Owner role' {

    BeforeEach {
        $script:LogFile = Join-Path $TestDrive "log-$([guid]::NewGuid().ToString('N')).log"
        $script:ConfigData = @{ UserAccount = 'admin@contoso.com' }
        $script:NonInteractiveMode = $true
        Mock Invoke-MgGraphRequest { [pscustomobject]@{ value = @([pscustomobject]@{ roleTemplateId = '62e90394-69f5-4237-9190-012177145e10' }) } }
    }

    It 'passes an Owner role without a condition' {
        Mock Get-AzRoleAssignment { @([pscustomobject]@{ RoleDefinitionName = 'Owner'; Condition = $null }) }
        Test-RequiredPermissions -SubscriptionId '00000000-0000-0000-0000-000000000001' | Should -BeTrue
    }

    It 'stops before any change when the only Owner role has a condition, and names the portal steps' {
        Mock Get-AzRoleAssignment { @([pscustomobject]@{ RoleDefinitionName = 'Owner'; Condition = "((!(ActionMatches{'Microsoft.Authorization/roleAssignments/write'})))" }) }
        { Test-RequiredPermissions -SubscriptionId '00000000-0000-0000-0000-000000000001' } |
            Should -Throw -ExpectedMessage 'Insufficient permissions: the Owner role of the user on the subscription has a condition*'
        Should -Invoke Write-Host -ParameterFilter { "$Object" -like "*Allow user to assign all roles (highly privileged)*" }
        Should -Invoke Invoke-MgGraphRequest -Times 0 -Exactly
    }

    It 'passes when one Owner role has a condition and another has none' {
        Mock Get-AzRoleAssignment {
            @([pscustomobject]@{ RoleDefinitionName = 'Owner'; Condition = 'a condition' },
              [pscustomobject]@{ RoleDefinitionName = 'Owner'; Condition = '' })
        }
        Test-RequiredPermissions -SubscriptionId '00000000-0000-0000-0000-000000000001' | Should -BeTrue
    }

    It 'stops when the user holds no Owner role' {
        Mock Get-AzRoleAssignment { @([pscustomobject]@{ RoleDefinitionName = 'Contributor'; Condition = $null }) }
        { Test-RequiredPermissions -SubscriptionId '00000000-0000-0000-0000-000000000001' } |
            Should -Throw -ExpectedMessage '*does not hold the Owner role*'
    }
}

Context 'New-NeologikKeyVault: an existing Key Vault' {

    BeforeEach {
        $script:LogFile = Join-Path $TestDrive "log-$([guid]::NewGuid().ToString('N')).log"
        Mock Import-Module { }
        Mock Confirm-ResourceProviderReady { }
        Mock Enable-NeologikKeyVaultRbac { }
        # The test stops the function after the check of the access model.
        Mock Get-AzResourceGroup { throw 'the test stops the run here' }
    }

    It 'turns on Azure role-based access control when the existing Key Vault uses access policies' {
        Mock Get-AzKeyVault { [pscustomobject]@{ VaultName = 'kvtest01'; EnableRbacAuthorization = $false } }
        { New-NeologikKeyVault -ResourceGroupName 'rg-test' -Location 'uksouth' -KeyVaultName 'kvtest01' -SecurityGroups @(@{ Name = 'Neologik Admin User Group - test01' }) -SubscriptionId '00000000-0000-0000-0000-000000000001' } | Should -Throw -ExpectedMessage '*the test stops the run here*'
        Should -Invoke Enable-NeologikKeyVaultRbac -Times 1 -Exactly -ParameterFilter { $KeyVaultName -eq 'kvtest01' }
    }

    It 'leaves an existing Key Vault that uses Azure role-based access control as it is' {
        Mock Get-AzKeyVault { [pscustomobject]@{ VaultName = 'kvtest01'; EnableRbacAuthorization = $true } }
        { New-NeologikKeyVault -ResourceGroupName 'rg-test' -Location 'uksouth' -KeyVaultName 'kvtest01' -SecurityGroups @(@{ Name = 'Neologik Admin User Group - test01' }) -SubscriptionId '00000000-0000-0000-0000-000000000001' } | Should -Throw -ExpectedMessage '*the test stops the run here*'
        Should -Invoke Enable-NeologikKeyVaultRbac -Times 0 -Exactly
    }
}
}
