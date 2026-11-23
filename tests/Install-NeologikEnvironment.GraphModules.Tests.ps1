#Requires -Version 7.4
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
    Tests of the Microsoft Graph module version of Install-NeologikEnvironment.ps1.
    Each Microsoft Graph module requires Microsoft.Graph.Authentication at the same
    version as itself. The onboarding script imports every Microsoft Graph module at
    one version that all the modules share, before the first Microsoft Graph command.

    Run: pwsh -NoProfile -Command "Invoke-Pester -Path tests -CI"
#>

Describe 'Install-NeologikEnvironment.ps1 (Microsoft Graph module version)' {

BeforeAll {
    $script:ScriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'Install-NeologikEnvironment.ps1'

    # The script under test: dot-sourced, so its functions are defined here and its guarded main entry does not run.
    . $script:ScriptPath

    # A manifest-only module in the test module folder, at one version.
    function New-GraphTestModule([string]$Name, [string]$Version) {
        $base = Join-Path $script:ModuleRoot "$Name\$Version"
        $null = New-Item -ItemType Directory -Path $base -Force
        Set-Content -LiteralPath (Join-Path $base "$Name.psd1") -Value "@{ ModuleVersion = '$Version' }"
    }

    # Every Microsoft Graph module of the onboarding script, at each named version.
    function New-GraphTestModuleSet([string[]]$Versions) {
        foreach ($name in $script:GraphModules) {
            foreach ($version in $Versions) { New-GraphTestModule -Name $name -Version $version }
        }
    }

    Mock Write-Log { }
    Mock Write-Host { }
}

BeforeEach {
    # The test module folder is the only module path, so that Get-Module finds the test modules only.
    $script:ModuleRoot = Join-Path $TestDrive ([guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path $script:ModuleRoot
    $script:SavedModulePath = $env:PSModulePath
    $env:PSModulePath = $script:ModuleRoot

    # No Microsoft Graph module is loaded, unless a test says otherwise.
    Mock Get-Module { } -ParameterFilter { -not $ListAvailable }
    Mock Import-Module { }
}

AfterEach {
    $env:PSModulePath = $script:SavedModulePath
}

Context 'Get-NeologikSharedModuleVersion' {

    It 'returns the highest version that every module has' {
        New-GraphTestModuleSet -Versions '2.38.0', '2.40.0'
        New-GraphTestModule -Name 'Microsoft.Graph.Authentication' -Version '2.41.2'
        Get-NeologikSharedModuleVersion -Names $script:GraphModules -MinimumVersion '2.0.0' | Should -Be ([version]'2.40.0')
    }

    It 'returns nothing when the modules share no version' {
        New-GraphTestModule -Name 'Microsoft.Graph.Authentication' -Version '2.41.2'
        foreach ($name in ($script:GraphModules | Select-Object -Skip 1)) { New-GraphTestModule -Name $name -Version '2.40.0' }
        Get-NeologikSharedModuleVersion -Names $script:GraphModules -MinimumVersion '2.0.0' | Should -BeNullOrEmpty
    }

    It 'returns nothing when a module is not installed' {
        foreach ($name in ($script:GraphModules | Select-Object -Skip 1)) { New-GraphTestModule -Name $name -Version '2.40.0' }
        Get-NeologikSharedModuleVersion -Names $script:GraphModules -MinimumVersion '2.0.0' | Should -BeNullOrEmpty
    }

    It 'ignores a shared version below the minimum version' {
        New-GraphTestModuleSet -Versions '1.28.0'
        Get-NeologikSharedModuleVersion -Names $script:GraphModules -MinimumVersion '2.0.0' | Should -BeNullOrEmpty
    }
}

Context 'Test-RequiredModules' {

    It 'counts Microsoft Graph as missing when the Microsoft Graph modules share no version' {
        New-GraphTestModule -Name 'Microsoft.Graph.Authentication' -Version '2.41.2'
        foreach ($name in ($script:GraphModules | Select-Object -Skip 1)) { New-GraphTestModule -Name $name -Version '2.40.0' }
        $missing = @(Test-RequiredModules)
        @($missing | Where-Object { $_.Name -eq 'Microsoft.Graph' }).Count | Should -Be 1
    }

    It 'counts Microsoft Graph as installed when the Microsoft Graph modules share a version, without the module Microsoft.Graph itself' {
        New-GraphTestModuleSet -Versions '2.40.0'
        New-GraphTestModule -Name 'Microsoft.Graph.Authentication' -Version '2.41.2'
        $missing = @(Test-RequiredModules)
        @($missing | Where-Object { $_.Name -eq 'Microsoft.Graph' }).Count | Should -Be 0
    }

    It 'names the five Microsoft Graph modules that the onboarding script imports, and installs version 2.40.0' {
        $entry = $script:RequiredModules | Where-Object { $_.Name -eq 'Microsoft.Graph' }
        $entry.Modules | Should -Be @('Microsoft.Graph.Authentication', 'Microsoft.Graph.Identity.DirectoryManagement', 'Microsoft.Graph.Identity.SignIns', 'Microsoft.Graph.Groups', 'Microsoft.Graph.Applications')
        $entry.InstallVersion | Should -Be '2.40.0'
    }
}

Context 'Import-NeologikGraphModules' {

    It 'imports every Microsoft Graph module at the version that the modules share' {
        New-GraphTestModuleSet -Versions '2.40.0'
        New-GraphTestModule -Name 'Microsoft.Graph.Authentication' -Version '2.41.2'
        { Import-NeologikGraphModules } | Should -Not -Throw
        Should -Invoke Import-Module -Times 5 -Exactly -ParameterFilter { "$RequiredVersion" -eq '2.40.0' }
        Should -Invoke Import-Module -Times 5 -Exactly
    }

    It 'imports every Microsoft Graph module at the version that the PowerShell window already holds' {
        New-GraphTestModuleSet -Versions '2.40.0', '2.41.2'
        Mock Get-Module { [pscustomobject]@{ Name = 'Microsoft.Graph.Authentication'; Version = [version]'2.41.2' } } -ParameterFilter { -not $ListAvailable -and $Name -eq 'Microsoft.Graph.Authentication' }
        { Import-NeologikGraphModules } | Should -Not -Throw
        Should -Invoke Import-Module -Times 5 -Exactly -ParameterFilter { "$RequiredVersion" -eq '2.41.2' }
    }

    It 'asks for a new PowerShell window when a module is missing at the version that the window already holds' {
        New-GraphTestModuleSet -Versions '2.40.0'
        Mock Get-Module { [pscustomobject]@{ Name = 'Microsoft.Graph.Authentication'; Version = [version]'2.41.2' } } -ParameterFilter { -not $ListAvailable -and $Name -eq 'Microsoft.Graph.Authentication' }
        Mock Import-Module { throw 'The specified module was not loaded.' } -ParameterFilter { $Name -eq 'Microsoft.Graph.Identity.DirectoryManagement' }
        { Import-NeologikGraphModules } | Should -Throw -ExpectedMessage '*already holds version 2.41.2*Microsoft.Graph.Identity.DirectoryManagement*Open a new PowerShell 7 window*'
    }

    It 'stops when the Microsoft Graph modules share no version' {
        New-GraphTestModule -Name 'Microsoft.Graph.Authentication' -Version '2.41.2'
        { Import-NeologikGraphModules } | Should -Throw -ExpectedMessage '*share no installed version*installs version 2.40.0*'
        Should -Invoke Import-Module -Times 0 -Exactly
    }
}

Context 'The order of the imports in the script' {

    BeforeAll {
        $script:Ast = [System.Management.Automation.Language.Parser]::ParseFile($script:ScriptPath, [ref]$null, [ref]$null)
    }

    It 'imports each Microsoft Graph module only through Import-NeologikGraphModules' {
        $imports = @($script:Ast.FindAll({
                    param($node)
                    $node -is [System.Management.Automation.Language.CommandAst] -and
                    $node.GetCommandName() -eq 'Import-Module' -and
                    $node.Extent.Text -match 'Microsoft\.Graph'
                }, $true))
        $imports.Count | Should -Be 0 -Because 'Import-NeologikGraphModules imports every Microsoft Graph module at one version'
    }

    It 'imports the Microsoft Graph modules in Start-NeologikOnboarding before the first Microsoft Graph command' {
        $start = $script:Ast.Find({
                param($node)
                $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Start-NeologikOnboarding'
            }, $true)
        $commands = @($start.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true))
        $import = @($commands | Where-Object { $_.GetCommandName() -eq 'Import-NeologikGraphModules' }) | Select-Object -First 1
        $firstGraph = @($commands | Where-Object { $_.GetCommandName() -match '^[A-Za-z]+-Mg[A-Z]' -or $_.GetCommandName() -eq 'Connect-AzureEnvironment' }) | Select-Object -First 1
        $import | Should -Not -BeNullOrEmpty
        $import.Extent.StartOffset | Should -BeLessThan $firstGraph.Extent.StartOffset
    }
}

}
