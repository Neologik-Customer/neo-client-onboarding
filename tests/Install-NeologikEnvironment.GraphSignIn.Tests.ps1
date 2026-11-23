#Requires -Version 7.4
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
    Tests of the Microsoft Graph session and the Global Administrator check of
    Install-NeologikEnvironment.ps1.

    Microsoft Graph can refuse the token of the session after the sign-in, for example when
    Continuous Access Evaluation applies a Conditional Access policy on the network location.
    The script then signs in to Microsoft Graph interactively. The Global Administrator check
    counts a role that the user holds directly and a role that the user holds through a
    role-assignable group.

    Run: pwsh -NoProfile -Command "Invoke-Pester -Path tests -CI"
#>

Describe 'Install-NeologikEnvironment.ps1 (Microsoft Graph session and Global Administrator check)' {

BeforeAll {
    $script:ScriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'Install-NeologikEnvironment.ps1'

    # Stubs for the Az and Microsoft Graph commands: a command must exist before Pester can mock it.
    function Get-AzRoleAssignment { [CmdletBinding()] param($Scope, $SignInName, $ObjectId, $RoleDefinitionName) }
    function Invoke-MgGraphRequest { [CmdletBinding()] param($Method, $Uri) }
    function Connect-MgGraph { [CmdletBinding()] param($TenantId, $Scopes, $AccessToken) }
    function Disconnect-MgGraph { [CmdletBinding()] param() }

    # The script under test: dot-sourced, so its functions are defined here and its guarded main entry does not run.
    . $script:ScriptPath

    $script:GlobalAdministrator = '62e90394-69f5-4237-9190-012177145e10'
    $script:LocationChallenge = 'GET https://graph.microsoft.com/v1.0/me HTTP/2.0 401 Unauthorized: Continuous access evaluation resulted in challenge with result: InteractionRequired and code: LocationConditionEvaluationSatisfied'

    Mock Write-Log { }
    Mock Write-Host { }
}

Context 'Confirm-NeologikGraphSession' {

    BeforeEach {
        $script:NonInteractiveMode = $false
        $script:GraphReads = 0
        Mock Connect-MgGraph { }
        Mock Disconnect-MgGraph { }
    }

    It 'keeps the session when Microsoft Graph accepts the token' {
        Mock Invoke-MgGraphRequest { @{ id = 'user-1' } }
        { Confirm-NeologikGraphSession -TenantId 'tenant-1' } | Should -Not -Throw
        Should -Invoke Connect-MgGraph -Times 0 -Exactly
        Should -Invoke Disconnect-MgGraph -Times 0 -Exactly
    }

    It 'signs in interactively, with the tenant and the scopes of the onboarding script, when Microsoft Graph refuses the token' {
        Mock Invoke-MgGraphRequest {
            $script:GraphReads++
            if ($script:GraphReads -eq 1) { throw $script:LocationChallenge }
            @{ id = 'user-1' }
        }
        { Confirm-NeologikGraphSession -TenantId 'tenant-1' } | Should -Not -Throw
        Should -Invoke Disconnect-MgGraph -Times 1 -Exactly
        Should -Invoke Connect-MgGraph -Times 1 -Exactly -ParameterFilter {
            $TenantId -eq 'tenant-1' -and -not $AccessToken -and
            @($Scopes) -contains 'Directory.ReadWrite.All' -and @($Scopes) -contains 'AgentIdentityBlueprintPrincipal.ReadWrite.All'
        }
        $script:GraphReads | Should -Be 2
    }

    It 'stops an unattended run when Microsoft Graph refuses the token, and signs in to nothing' {
        $script:NonInteractiveMode = $true
        Mock Invoke-MgGraphRequest { throw $script:LocationChallenge }
        { Confirm-NeologikGraphSession -TenantId 'tenant-1' } | Should -Throw -ExpectedMessage '*an unattended run cannot sign in interactively*'
        Should -Invoke Connect-MgGraph -Times 0 -Exactly
    }

    It 'stops when Microsoft Graph refuses the interactive sign-in as well, and names the sign-in log' {
        Mock Invoke-MgGraphRequest { throw $script:LocationChallenge }
        { Confirm-NeologikGraphSession -TenantId 'tenant-1' } | Should -Throw -ExpectedMessage '*refused the interactive sign-in as well*sign-in log*'
        Should -Invoke Connect-MgGraph -Times 1 -Exactly
    }
}

Context 'Test-RequiredPermissions: the Global Administrator role' {

    BeforeEach {
        $script:LogFile = Join-Path $TestDrive "log-$([guid]::NewGuid().ToString('N')).log"
        $script:ConfigData = @{ UserAccount = 'admin@contoso.com' }
        $script:NonInteractiveMode = $true
        Mock Get-AzRoleAssignment { @([pscustomobject]@{ RoleDefinitionName = 'Owner'; Condition = $null }) }
        $script:Memberships = @()
        $script:Assignments = @()
        $script:AssignmentsRefused = $false
        Mock Invoke-MgGraphRequest {
            if ($Uri -like 'v1.0/me/transitiveMemberOf/microsoft.graph.directoryRole*') { return @{ value = @($script:Memberships) } }
            if ($Uri -like 'v1.0/me`?*') { return @{ id = 'user-1' } }
            if ($Uri -like 'v1.0/roleManagement/directory/roleAssignmentScheduleInstances*') {
                if ($script:AssignmentsRefused) { throw '403 Forbidden: the tenant has no licence for Privileged Identity Management' }
                return @{ value = @($script:Assignments) }
            }
            throw "The test does not expect the request $Uri"
        }
    }

    It 'passes a Global Administrator role that the membership lists, held directly or through a role-assignable group' {
        $script:Memberships = @(@{ roleTemplateId = $script:GlobalAdministrator })
        Test-RequiredPermissions -SubscriptionId '00000000-0000-0000-0000-000000000001' | Should -BeTrue
        Should -Invoke Invoke-MgGraphRequest -Times 1 -Exactly -ParameterFilter { $Uri -like 'v1.0/me/transitiveMemberOf/*' }
        Should -Invoke Invoke-MgGraphRequest -Times 0 -Exactly -ParameterFilter { $Uri -like 'v1.0/me/memberOf/*' }
    }

    It 'passes when only the active role assignments list Global Administrator for the whole directory' {
        $script:Assignments = @(@{ roleDefinitionId = $script:GlobalAdministrator; directoryScopeId = '/' })
        Test-RequiredPermissions -SubscriptionId '00000000-0000-0000-0000-000000000001' | Should -BeTrue
        Should -Invoke Invoke-MgGraphRequest -Times 1 -Exactly -ParameterFilter { $Uri -like "*principalId eq 'user-1'*" }
    }

    It 'stops when neither read lists Global Administrator' {
        $script:Memberships = @(@{ roleTemplateId = 'fe930be7-5e62-47db-91af-98c3a49a38b1' })
        $script:Assignments = @(@{ roleDefinitionId = 'fe930be7-5e62-47db-91af-98c3a49a38b1'; directoryScopeId = '/' })
        { Test-RequiredPermissions -SubscriptionId '00000000-0000-0000-0000-000000000001' } |
            Should -Throw -ExpectedMessage 'The user does not hold the Global Administrator role*'
    }

    It 'does not count an active assignment that is limited to an administrative unit' {
        $script:Assignments = @(@{ roleDefinitionId = $script:GlobalAdministrator; directoryScopeId = '/administrativeUnits/unit-1' })
        { Test-RequiredPermissions -SubscriptionId '00000000-0000-0000-0000-000000000001' } |
            Should -Throw -ExpectedMessage 'The user does not hold the Global Administrator role*'
    }

    It 'relies on the membership alone when the active role assignments cannot be read' {
        $script:AssignmentsRefused = $true
        { Test-RequiredPermissions -SubscriptionId '00000000-0000-0000-0000-000000000001' } |
            Should -Throw -ExpectedMessage 'The user does not hold the Global Administrator role*'
        $script:Memberships = @(@{ roleTemplateId = $script:GlobalAdministrator })
        Test-RequiredPermissions -SubscriptionId '00000000-0000-0000-0000-000000000001' | Should -BeTrue
    }
}

Context 'The order of the Microsoft Graph steps in Connect-AzureEnvironment' {

    It 'checks the Microsoft Graph session after the sign-in and before the first read of the signed-in user' {
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:ScriptPath, [ref]$null, [ref]$null)
        $connect = $ast.Find({
                param($node)
                $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Connect-AzureEnvironment'
            }, $true)
        $commands = @($connect.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true))
        $lastSignIn = @($commands | Where-Object { $_.GetCommandName() -eq 'Connect-MgGraph' }) | Select-Object -Last 1
        $confirm = @($commands | Where-Object { $_.GetCommandName() -eq 'Confirm-NeologikGraphSession' }) | Select-Object -First 1
        $userRead = @($commands | Where-Object { $_.GetCommandName() -eq 'Get-AzADUser' }) | Select-Object -First 1
        $confirm | Should -Not -BeNullOrEmpty
        $confirm.Extent.StartOffset | Should -BeGreaterThan $lastSignIn.Extent.StartOffset
        $confirm.Extent.StartOffset | Should -BeLessThan $userRead.Extent.StartOffset
    }
}

}
