#Requires -Version 7.4
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
    Tests of the tenant question before the Azure sign-in of Install-NeologikEnvironment.ps1.
    The administrator names the tenant that holds the subscription, and the sign-in covers
    that tenant only. An empty answer signs in to every tenant of the account.

    Run: pwsh -NoProfile -Command "Invoke-Pester -Path tests -CI"
#>

Describe 'Install-NeologikEnvironment.ps1 (tenant of the sign-in)' {

BeforeAll {
    $script:ScriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'Install-NeologikEnvironment.ps1'

    # Stubs for the Az commands: a command must exist before Pester can mock it.
    function Get-AzContext { [CmdletBinding()] param() }

    # The script under test: dot-sourced, so its functions are defined here and its guarded main entry does not run.
    . $script:ScriptPath

    Mock Write-Log { }
    Mock Write-Host { }
}

Context 'Test-SignInTenantValue' {

    It 'accepts a tenant ID' {
        Test-SignInTenantValue -Value '11111111-2222-3333-4444-555555555555' | Should -BeTrue
    }

    It 'accepts a domain name' {
        Test-SignInTenantValue -Value 'contoso.onmicrosoft.com' | Should -BeTrue
        Test-SignInTenantValue -Value 'contoso.co.uk' | Should -BeTrue
    }

    It 'refuses a value that is neither a tenant ID nor a domain name' {
        Test-SignInTenantValue -Value 'contoso' | Should -BeFalse
        Test-SignInTenantValue -Value 'not a tenant' | Should -BeFalse
        Test-SignInTenantValue -Value 'admin@contoso.com' | Should -BeFalse
    }
}

Context 'Read-SignInTenant' {

    It 'returns an empty string when the administrator presses Enter' {
        Mock Read-Host { '' }
        Read-SignInTenant | Should -Be ''
    }

    It 'returns the tenant that the administrator types, without spaces' {
        Mock Read-Host { '  contoso.onmicrosoft.com ' }
        Read-SignInTenant | Should -Be 'contoso.onmicrosoft.com'
    }

    It 'asks again after a value that is not a tenant' {
        $script:Answers = [System.Collections.Generic.Queue[string]]::new([string[]]@('contoso', '11111111-2222-3333-4444-555555555555'))
        Mock Read-Host { $script:Answers.Dequeue() }
        Read-SignInTenant | Should -Be '11111111-2222-3333-4444-555555555555'
        Should -Invoke Read-Host -Times 2 -Exactly
    }
}

Context 'Connect-AzureEnvironment' {

    BeforeEach {
        # The test stops the sign-in at Invoke-AzConnect and records the tenant that the sign-in names.
        $script:SignInTenant = 'not called'
        Mock Import-Module { }
        Mock Get-AzContext { }
        Mock Invoke-AzConnect { $script:SignInTenant = $TenantId; throw 'the test stops the sign-in here' }
        $script:ForceReAuth = $false
        $script:NonInteractiveMode = $false
    }

    It 'asks for the tenant before a new sign-in, and signs in to the tenant that the administrator types' {
        Mock Read-SignInTenant { 'contoso.onmicrosoft.com' }
        { Connect-AzureEnvironment } | Should -Throw -ExpectedMessage '*the test stops the sign-in here*'
        Should -Invoke Read-SignInTenant -Times 1 -Exactly
        $script:SignInTenant | Should -Be 'contoso.onmicrosoft.com'
    }

    It 'signs in to every tenant of the account when the administrator presses Enter' {
        Mock Read-SignInTenant { '' }
        { Connect-AzureEnvironment } | Should -Throw -ExpectedMessage '*the test stops the sign-in here*'
        $script:SignInTenant | Should -BeNullOrEmpty
    }

    It 'does not ask when -TenantId names the tenant' {
        Mock Read-SignInTenant { 'other.onmicrosoft.com' }
        { Connect-AzureEnvironment -TenantId '11111111-2222-3333-4444-555555555555' } | Should -Throw -ExpectedMessage '*the test stops the sign-in here*'
        Should -Invoke Read-SignInTenant -Times 0 -Exactly
        $script:SignInTenant | Should -Be '11111111-2222-3333-4444-555555555555'
    }

    It 'does not ask in an unattended run' {
        $script:NonInteractiveMode = $true
        Mock Read-SignInTenant { 'other.onmicrosoft.com' }
        { Connect-AzureEnvironment } | Should -Throw -ExpectedMessage '*the test stops the sign-in here*'
        Should -Invoke Read-SignInTenant -Times 0 -Exactly
    }

    It 'does not ask when the administrator keeps an existing Azure session' {
        Mock Get-AzContext { [pscustomobject]@{ Account = [pscustomobject]@{ Id = 'admin@contoso.com' }; Tenant = [pscustomobject]@{ Id = '11111111-2222-3333-4444-555555555555' } } }
        Mock Get-ArmTokenMfaClaimStatus { 'Present' }
        Mock Read-SignInTenant { 'other.onmicrosoft.com' }
        # The rest of the function reads the tenant and signs in to Microsoft Graph. The test stops the function
        # where the function keeps the existing session.
        Mock Write-Log { if ($Message -like 'Using the existing Azure session*') { throw 'the test stops the run here' } }
        { Connect-AzureEnvironment } | Should -Throw -ExpectedMessage '*the test stops the run here*'
        Should -Invoke Read-SignInTenant -Times 0 -Exactly
        $script:SignInTenant | Should -Be 'not called'
    }
}
}
