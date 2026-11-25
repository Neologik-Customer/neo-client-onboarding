#Requires -Version 7.4
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
    Tests of the failed reads of Install-NeologikEnvironment.ps1.

    A failed read of role assignments shows Azure's own error. The message names the Owner role
    only when Azure reports a missing permission, and names the sign-in policy when Azure asks for
    a new sign-in. A failed Microsoft Graph read before a create stops the run, so the onboarding
    script never creates a second security group or a second application registration.

    Run: pwsh -NoProfile -Command "Invoke-Pester -Path tests -CI"
#>

Describe 'Install-NeologikEnvironment.ps1 (failed reads)' {

BeforeAll {
    $script:ScriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'Install-NeologikEnvironment.ps1'

    # Stubs for the Microsoft Graph commands: a command must exist before Pester can mock it.
    function Get-MgGroup { [CmdletBinding()] param($Filter, $GroupId) }
    function New-MgGroup { [CmdletBinding()] param($DisplayName, $Description, $MailEnabled, $SecurityEnabled, $MailNickname) }
    function Update-MgGroup { [CmdletBinding()] param($GroupId, $DisplayName, $Description) }
    function Get-MgGroupMember { [CmdletBinding()] param($GroupId, [switch]$All, $PageSize, $Filter) }
    function New-MgGroupMember { [CmdletBinding()] param($GroupId, $DirectoryObjectId) }

    # The script under test: dot-sourced, so its functions are defined here and its guarded main entry does not run.
    . $script:ScriptPath

    $script:ScriptText = Get-Content -Raw $script:ScriptPath
    $script:LocationChallenge = 'Continuous access evaluation resulted in challenge with result: InteractionRequired and code: LocationConditionEvaluationSatisfied'
    $script:ReadRefused = "The client 'admin@contoso.com' with object id '1' does not have authorization to perform action 'Microsoft.Authorization/roleAssignments/read' over scope '/subscriptions/1' (AuthorizationFailed)"

    Mock Write-Log { }
    Mock Write-Host { }
}

BeforeEach {
    $script:ConfigData = @{ TenantId = '9c1f43a2-0000-4000-8000-000000000001'; SolutionShortName = 'abcdev01' }
}

Context 'A failed read of role assignments' {

    It 'names the sign-in policy, not a permission, when Azure asks for a new sign-in' {
        $record = [System.Management.Automation.ErrorRecord]::new([System.Exception]::new($script:LocationChallenge), 'test', 'NotSpecified', $null)
        { Stop-NeologikRoleReadFailure -ErrorRecord $record -What 'the role assignment Reader' } | Should -Throw -ExpectedMessage 'Sign-in required:*LocationConditionEvaluationSatisfied*'
        Should -Invoke Write-Host -ParameterFilter { "$Object" -like '*SIGN-IN REQUIRED*' }
        Should -Invoke Write-Host -ParameterFilter { "$Object" -like '*Owner role*' } -Times 0
    }

    It 'names the Owner role when Azure reports a missing permission, with the error of Azure' {
        $record = [System.Management.Automation.ErrorRecord]::new([System.Exception]::new($script:ReadRefused), 'test', 'NotSpecified', $null)
        { Stop-NeologikRoleReadFailure -ErrorRecord $record -What 'the role assignment Reader' } | Should -Throw -ExpectedMessage 'Insufficient permissions: Cannot verify role assignments. Azure''s error:*AuthorizationFailed*'
        Should -Invoke Write-Host -ParameterFilter { "$Object" -like '*The Owner role on the subscription is required*' }
    }

    It 'shows any other error as Azure gives the error, and names no role' {
        $record = [System.Management.Automation.ErrorRecord]::new([System.Exception]::new('The remote name could not be resolved'), 'test', 'NotSpecified', $null)
        { Stop-NeologikRoleReadFailure -ErrorRecord $record -What 'the role assignment Reader' } | Should -Throw -ExpectedMessage '*The remote name could not be resolved*'
        Should -Invoke Write-Host -ParameterFilter { "$Object" -like '*Owner role*' } -Times 0
    }

    It 'writes the error of Azure to the log' {
        $record = [System.Management.Automation.ErrorRecord]::new([System.Exception]::new($script:LocationChallenge), 'test', 'NotSpecified', $null)
        { Stop-NeologikRoleReadFailure -ErrorRecord $record -What 'the role assignment Reader' } | Should -Throw
        Should -Invoke Write-Log -ParameterFilter { $Message -like '*LocationConditionEvaluationSatisfied*' }
    }

    It 'reports every read of role assignments through the same function' {
        ([regex]::Matches($script:ScriptText, [regex]::Escape('Stop-NeologikRoleReadFailure -ErrorRecord $_'))).Count | Should -Be 3
        ([regex]::Matches($script:ScriptText, [regex]::Escape('The Owner role on the subscription is required.'))).Count | Should -Be 1
    }
}

Context 'A failed read of a security group' {

    It 'stops with the error of Microsoft Graph when the read fails' {
        Mock Get-MgGroup { throw 'InteractiveBrowserCredential authentication failed: User canceled authentication.' }
        { Find-NeologikGroupByName -Name 'Neologik NCE Contributors - abcdev01' } | Should -Throw -ExpectedMessage "*could not read the security group 'Neologik NCE Contributors - abcdev01'*User canceled authentication*"
    }

    It 'stops and names the ids when two security groups share the name' {
        Mock Get-MgGroup { @([pscustomobject]@{ Id = 'group-1' }, [pscustomobject]@{ Id = 'group-2' }) }
        { Find-NeologikGroupByName -Name 'Neologik NCE Contributors - abcdev01' } | Should -Throw -ExpectedMessage '*holds 2 security groups*group-1, group-2*'
    }

    It 'returns the security group when one exists' {
        Mock Get-MgGroup { [pscustomobject]@{ Id = 'group-1' } }
        (Find-NeologikGroupByName -Name 'Neologik NCE Contributors - abcdev01').Id | Should -Be 'group-1'
    }

    It 'returns nothing when no security group has the name' {
        Mock Get-MgGroup { }
        Find-NeologikGroupByName -Name 'Neologik NCE Contributors - abcdev01' | Should -BeNullOrEmpty
    }

    It 'creates no security group when the read fails' {
        Mock Get-MgGroup { throw 'InteractiveBrowserCredential authentication failed: User canceled authentication.' }
        Mock New-MgGroup { [pscustomobject]@{ Id = 'new-group' } }
        { New-NeologikSecurityGroups -GuestUsers @() } | Should -Throw -ExpectedMessage '*could not read the security group*'
        Should -Invoke New-MgGroup -Times 0
    }
}

Context 'Every lookup before a create' {

    It 'reads with -ErrorAction Stop' {
        $script:ScriptText | Should -Not -Match 'Get-MgGroup -Filter [^\r\n]*-ErrorAction SilentlyContinue'
        $script:ScriptText | Should -Not -Match 'Get-Mg(Application|ServicePrincipal|ApplicationOwner|ServicePrincipalOwner|GroupAppRoleAssignment|DirectoryRole) [^\r\n]*-ErrorAction SilentlyContinue'
    }
}

}
