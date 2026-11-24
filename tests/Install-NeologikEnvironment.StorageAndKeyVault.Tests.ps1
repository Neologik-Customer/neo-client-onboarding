#Requires -Version 7.4
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
    Tests of the question "Create the storage account and the Key Vault?" of
    Install-NeologikEnvironment.ps1.

    With the answer N, the onboarding script creates no storage account and no Key Vault and
    uploads no file. The onboarding script writes the client secret of the deployment identity
    to a file that only the signed-in user can read, and creates no client secret of the
    Platform Sign-in application. The deployment by Neologik creates the Key Vault and that
    client secret.

    Run: pwsh -NoProfile -Command "Invoke-Pester -Path tests -CI"
#>

Describe 'Install-NeologikEnvironment.ps1 (storage account and Key Vault question)' {

BeforeAll {
    $script:ScriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'Install-NeologikEnvironment.ps1'

    # Stubs for the Az and Microsoft Graph commands: a command must exist before Pester can mock it.
    function Invoke-MgGraphRequest { [CmdletBinding()] param($Method, $Uri) }
    function Get-MgApplication { [CmdletBinding()] param($ApplicationId) }
    function Update-MgApplication { [CmdletBinding()] param($ApplicationId, $DisplayName) }
    function New-MgApplication { [CmdletBinding()] param($DisplayName, $UniqueName, $SignInAudience, $GroupMembershipClaims, $Web, $Api) }
    function Get-MgServicePrincipal { [CmdletBinding()] param($Filter) }
    function New-MgServicePrincipal { [CmdletBinding()] param($AppId) }
    function Get-MgApplicationOwner { [CmdletBinding()] param($ApplicationId) }
    function New-MgApplicationOwnerByRef { [CmdletBinding()] param($ApplicationId, $BodyParameter) }
    function Get-MgServicePrincipalOwner { [CmdletBinding()] param($ServicePrincipalId) }
    function New-MgServicePrincipalOwnerByRef { [CmdletBinding()] param($ServicePrincipalId, $BodyParameter) }
    function Add-MgApplicationPassword { [CmdletBinding()] param($ApplicationId, $PasswordCredential) }
    function Get-MgGroupAppRoleAssignment { [CmdletBinding()] param($GroupId) }
    function New-MgGroupAppRoleAssignment { [CmdletBinding()] param($GroupId, $PrincipalId, $ResourceId, $AppRoleId) }
    function Get-AzKeyVaultSecret { [CmdletBinding()] param($VaultName, $Name) }
    function Set-AzKeyVaultSecret { [CmdletBinding()] param($VaultName, $Name, $SecretValue) }

    # The script under test: dot-sourced, so its functions are defined here and its guarded main entry does not run.
    . $script:ScriptPath

    $script:ScriptText = Get-Content -Raw $script:ScriptPath

    Mock Write-Log { }
    Mock Write-Host { }
}

BeforeEach {
    $script:ConfigData = @{ TenantId = '9c1f43a2-0000-4000-8000-000000000001' }
    $script:Answers = @{}
    $script:SecretFile = $null
}

Context 'The answer' {

    It 'means Y when the configuration holds no answer, as in the checkpoint of an earlier version' {
        Test-NeologikCreateStorageAndKeyVault | Should -BeTrue
    }

    It 'means Y for the answer Y' {
        $script:ConfigData['CreateStorageAndKeyVault'] = $true
        Test-NeologikCreateStorageAndKeyVault | Should -BeTrue
    }

    It 'means N for the answer N' {
        $script:ConfigData['CreateStorageAndKeyVault'] = $false
        Test-NeologikCreateStorageAndKeyVault | Should -BeFalse
    }

    It 'asks the question in a run with questions, and reads the answer file first' {
        $script:ScriptText | Should -Match ([regex]::Escape('Write-Host "Create the storage account and the Key Vault?" -ForegroundColor Cyan'))
        ([regex]::Matches($script:ScriptText, [regex]::Escape("Get-AnswerBool 'createStorageAndKeyVault'"))).Count | Should -Be 2
    }

    It 'holds the key createStorageAndKeyVault in the example answer file, with the value true' {
        $example = Get-Content -Raw (Join-Path (Split-Path -Parent $PSScriptRoot) 'inputs-example.json') | ConvertFrom-Json
        $example.createStorageAndKeyVault | Should -BeTrue
    }
}

Context 'The answer file of an unattended run' {

    BeforeEach {
        $script:Answers = @{ organizationCode = 'abc'; organizationName = 'Contoso Ltd'; fqdn = 'neologik.contoso.com'; environmentType = 'dev'; azureRegion = 'uksouth' }
    }

    It 'creates both resources when the answer file holds no answer' {
        $null = Set-ConfigFromAnswerFile
        $script:ConfigData['CreateStorageAndKeyVault'] | Should -BeTrue
        $script:ConfigData['DeployStorageAccountName'] | Should -Be 'stneodeployabcdevuks01'
    }

    It 'records N and no storage account name for the answer false' {
        $script:Answers['createStorageAndKeyVault'] = $false
        $null = Set-ConfigFromAnswerFile
        $script:ConfigData['CreateStorageAndKeyVault'] | Should -BeFalse
        $script:ConfigData['DeployStorageAccountName'] | Should -Be ''
    }

    It 'reads no storage account name for the answer false, so a name that is not valid stops nothing' {
        $script:Answers['createStorageAndKeyVault'] = 'false'
        $script:Answers['storageAccountName'] = 'Not-A-Valid-Name'
        { Set-ConfigFromAnswerFile } | Should -Not -Throw
        $script:ConfigData['DeployStorageAccountName'] | Should -Be ''
    }

    It 'still checks the storage account name for the answer true' {
        $script:Answers['createStorageAndKeyVault'] = $true
        $script:Answers['storageAccountName'] = 'Not-A-Valid-Name'
        { Set-ConfigFromAnswerFile } | Should -Throw -ExpectedMessage "*storageAccountName 'not-a-valid-name'*"
    }
}

Context 'The client secret file' {

    BeforeEach {
        $script:Path = Join-Path $TestDrive 'NeologikDeploymentSecret-abcdev01.json'
        Write-NeologikSecretFile -Path $script:Path -TenantId 'tenant-1' -SubscriptionId 'subscription-1' -ClientId 'client-1' -ClientSecret 'secret-1'
    }

    It 'holds the four values that Neologik stores for the deployment, and nothing else' {
        $content = Get-Content -Raw $script:Path | ConvertFrom-Json
        ($content.PSObject.Properties.Name -join ',') | Should -Be 'clientId,clientSecret,subscriptionId,tenantId'
        $content.clientId | Should -Be 'client-1'
        $content.clientSecret | Should -Be 'secret-1'
        $content.subscriptionId | Should -Be 'subscription-1'
        $content.tenantId | Should -Be 'tenant-1'
    }

    It 'lets only the signed-in user read the file' -Skip:(-not $IsWindows) {
        $acl = Get-Acl -Path $script:Path
        $acl.AreAccessRulesProtected | Should -BeTrue
        $rules = @($acl.Access)
        $rules.Count | Should -Be 1
        $user = [System.Security.Principal.WindowsIdentity]::GetCurrent().User
        $rules[0].IdentityReference.Translate([System.Security.Principal.SecurityIdentifier]) | Should -Be $user
    }

    It 'never writes the client secret to the log' {
        Should -Invoke Write-Log -ParameterFilter { $Message -like '*secret-1*' } -Times 0
    }

    It 'is in the ignore file of the repository' {
        Get-Content -Raw (Join-Path (Split-Path -Parent $PSScriptRoot) '.gitignore') | Should -Match ([regex]::Escape('NeologikDeploymentSecret-*.json'))
    }
}

Context 'The Platform Sign-in application' {

    BeforeEach {
        $script:ConfigData['SolutionName'] = 'neo-abcdev-uks-01'
        $script:ConfigData['SolutionShortName'] = 'abcdev01'
        $script:ConfigData['HostName'] = 'neologik.contoso.com'
        Mock Invoke-MgGraphRequest { @{ id = 'app-object-1' } }
        Mock Get-MgApplication { [pscustomobject]@{ Id = 'app-object-1'; AppId = 'app-client-1'; DisplayName = 'Neologik Platform Sign-in - abcdev01' } }
        Mock Get-MgServicePrincipal { [pscustomobject]@{ Id = 'sp-1' } }
        Mock Get-MgApplicationOwner { @([pscustomobject]@{ Id = 'deploy-sp-1' }) }
        Mock Get-MgServicePrincipalOwner { @([pscustomobject]@{ Id = 'deploy-sp-1' }) }
        Mock Get-AzKeyVaultSecret { $null }
        Mock Add-MgApplicationPassword { [pscustomobject]@{ SecretText = 'sign-in-secret' } }
        Mock Set-AzKeyVaultSecret { }
        # A group that matches neither role pattern: the function then makes no group assignment.
        $script:Groups = @(@{ Name = 'Neologik User Group - abcdev01'; Id = 'group-1' })
    }

    It 'creates no client secret and reads no Key Vault after the answer N' {
        $null = New-NeologikNceAuthApp -SecurityGroups $script:Groups -DeploySpObjectId 'deploy-sp-1' -KeyVaultName 'kvabcdev01' -SkipClientSecret
        Should -Invoke Get-AzKeyVaultSecret -Times 0
        Should -Invoke Add-MgApplicationPassword -Times 0
        Should -Invoke Set-AzKeyVaultSecret -Times 0
        $script:ConfigData['NceAuthApp'].KeyVaultSecretName | Should -Be 'sp-admin-neo-abcdev-uks-01-auth-secret'
    }

    It 'creates the client secret and stores the client secret in the Key Vault after the answer Y' {
        $null = New-NeologikNceAuthApp -SecurityGroups $script:Groups -DeploySpObjectId 'deploy-sp-1' -KeyVaultName 'kvabcdev01'
        Should -Invoke Add-MgApplicationPassword -Times 1
        Should -Invoke Set-AzKeyVaultSecret -Times 1 -ParameterFilter { $VaultName -eq 'kvabcdev01' -and $Name -eq 'sp-admin-neo-abcdev-uks-01-auth-secret' }
    }
}

Context 'The main run' {

    It 'creates the Key Vault only after the answer Y' {
        $script:ScriptText | Should -Match 'if \(Test-NeologikCreateStorageAndKeyVault\) \{\s+\$null = New-NeologikKeyVault '
    }

    It 'creates the storage account only after the answer Y' {
        $script:ScriptText | Should -Match 'if \(Test-NeologikCreateStorageAndKeyVault\) \{\s+\$null = New-NeologikStorageAccount '
    }

    It 'asks the Platform Sign-in function for no client secret after the answer N' {
        $script:ScriptText | Should -Match ([regex]::Escape('-SkipClientSecret:(-not (Test-NeologikCreateStorageAndKeyVault))'))
    }

    It 'writes the client secret file after the answer N' {
        $script:ScriptText | Should -Match ([regex]::Escape('$script:SecretFile = Join-Path $PSScriptRoot "NeologikDeploymentSecret-$($script:ConfigData[''SolutionShortName'']).json"'))
    }
}

Context 'The configuration file and the completion summary after the answer N' {

    BeforeEach {
        $script:ConfigData['CreateStorageAndKeyVault'] = $false
        $script:ConfigData['KeyVault'] = @{ Name = 'kvabcdev01'; Created = $false }
        $script:OutputFile = Join-Path $TestDrive 'Neologik_abc01_Configuration_20261124_120000.json'
        $script:LogFile = Join-Path $TestDrive 'NeologikOnboarding_20261124_120000.log'
        $script:SecretFile = Join-Path $TestDrive 'NeologikDeploymentSecret-abcdev01.json'
        Mock Copy-NeologikFileToStorage { $true }
    }

    It 'records the answer in the configuration file' {
        Export-ConfigurationData -WithoutSummary
        $config = Get-Content -Raw $script:OutputFile | ConvertFrom-Json
        $config.CreateStorageAndKeyVault | Should -BeFalse
        $config.KeyVault.Name | Should -Be 'kvabcdev01'
        $config.KeyVault.Created | Should -BeFalse
    }

    It 'uploads no file' {
        Export-ConfigurationData -WithoutSummary
        Should -Invoke Copy-NeologikFileToStorage -Times 0
    }

    It 'names the configuration file, the log and the client secret file in the next steps' {
        Export-ConfigurationData
        Should -Invoke Write-Host -ParameterFilter { "$Object" -like "*$($script:OutputFile)*" }
        Should -Invoke Write-Host -ParameterFilter { "$Object" -like "*$($script:LogFile)*" }
        Should -Invoke Write-Host -ParameterFilter { "$Object" -like "*$($script:SecretFile)*" }
        Should -Invoke Write-Host -ParameterFilter { "$Object" -like '*Delete the client secret file*' }
    }

    It 'shows no step that needs the Key Vault or the storage account' {
        Export-ConfigurationData
        Should -Invoke Write-Host -ParameterFilter { "$Object" -like '*Check that the Key Vault*' } -Times 0
        Should -Invoke Write-Host -ParameterFilter { "$Object" -like '*upload the .pfx file to the storage account*' } -Times 0
    }
}

}
