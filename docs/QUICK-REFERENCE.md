# Install-NeologikEnvironment.ps1: Quick Reference

This guide covers one script only: `Install-NeologikEnvironment.ps1`, the onboarding script. It tells you who can run the script, how to run it, and what every option does.

For the full list of changes and permissions, read [FULL-REFERENCE.md](FULL-REFERENCE.md). For the script in detail, read [TECHNICAL-REFERENCE.md](TECHNICAL-REFERENCE.md).

## What the script does

You run the script once. It prepares your Azure subscription and your Microsoft Entra tenant for one Neologik Platform environment. It creates:

* one resource group
* four security groups
* the deployment identity that Neologik signs in with
* the Platform Sign-in application and the agent identity blueprint
* a Key Vault, a storage account and four managed identities

At the end it writes a configuration file and a log, and uploads both to the storage account so that Neologik can read them.

The question "Create the storage account and the Key Vault?" lets your organisation skip both resources. With the answer `N`, the script uploads no file and writes the client secret of the deployment identity to a file. You then send the configuration file, the log and the client secret file to Neologik by your organisation's secure method. The deployment by Neologik creates the Key Vault.

The script creates nothing until you have accepted the terms, signed in, and confirmed the configuration summary.

## Who can run the script

The person who runs the script needs both of these roles. The script checks both before it creates anything and stops if either is missing.

| Role | Where | Why |
|---|---|---|
| **Owner** | On the Azure subscription | The script assigns Azure roles. Contributor is not enough |
| **Global Administrator** | In the Microsoft Entra tenant | The script creates application registrations, grants Microsoft Graph permissions and assigns a directory role |

The account can hold Global Administrator directly or through a role-assignable group. With Privileged Identity Management, activate the role before the run, for longer than the run takes.

Multi factor authentication must be turned on for the account. Azure requires it for every change the script makes.

## What you need before you start

| Item | Detail |
|---|---|
| Workstation | Windows 10 or Windows 11 with an internet connection |
| PowerShell | PowerShell 7.4 or later. Windows PowerShell 5.1 cannot run the script. Install from https://aka.ms/powershell |
| The onboarding kit | Extracted to one folder, for example `C:\Neologik`. Keep `NeologikGuestUsers.txt` and `resource-providers.txt` next to the script |
| Values | Your organisation code (three characters), your organisation name and the host name of the environment, for example `neologik.contoso.com`. See [PRE-ONBOARDING-INFO-GATHERING.md](PRE-ONBOARDING-INFO-GATHERING.md) |

## How to run the script

1. Open **PowerShell 7**. Do not open Windows PowerShell.
2. Go to the folder of the onboarding kit:

```powershell
cd C:\Neologik
```

3. Allow the scripts to run in this window only:

```powershell
Get-ChildItem .\*.ps1 | Unblock-File
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

4. Start the script:

```powershell
.\Install-NeologikEnvironment.ps1
```

5. Follow the prompts:

| Stage | What you do |
|---|---|
| Terms | Read the terms, then type `I ACCEPT` |
| Modules | Press Enter to let the script install the missing PowerShell modules for your account |
| Sign in | A browser window opens. Sign in with the account that holds both roles |
| Subscription | The script shows the subscription and checks your roles |
| Questions | Answer each question. Press Enter to accept a default value |
| Summary | Read the summary, then type `Y` to continue |
| Creation | Leave the window open until the completion summary appears |

Without any option, the script asks every question on screen. The options below let you give answers in advance, skip a step, or run with no questions at all.

## All options

Every option is optional. Give an option after the script name, for example `.\Install-NeologikEnvironment.ps1 -EnvironmentType prd`.

### Options that give an answer

| Option | What it does | Default |
|---|---|---|
| `-OrganizationCode <code>` | Your organisation code of three characters, for example `abc` | The script asks |
| `-EnvironmentType <type>` | `dev` or `prd` | `dev` |
| `-AzureRegion <region>` | The Azure region for the resources, for example `uksouth` or `ukwest` | `uksouth` |
| `-TenantId <id or domain>` | The tenant to sign in to, as a tenant ID or a domain name such as `contoso.onmicrosoft.com` | The script asks before a new sign in |
| `-SubscriptionName <name>` | The Azure subscription to use. The script stops if the account cannot see it | The subscription of the sign in |
| `-KeyVaultName <name>` | A name of your choice for the Key Vault. 3 to 24 characters: letters, digits and hyphens, starting with a letter | `kv<short name>`, for example `kvabcprd01` |
| `-AnswerFile <path>` | A JSON file of answers. Each value becomes the default for the matching question. Copy `inputs-example.json` to start | `inputs.json` in the folder of the script, when the file exists |

### Options that skip a step

| Option | What it does |
|---|---|
| `-SkipPowerShellUpdate` | Does not check the PowerShell version |
| `-SkipModuleInstall` | Installs no PowerShell module. The script still checks that each module is present and stops if one is missing |
| `-SkipGuestInvitation` | Invites no Neologik guest user. Use this when you create the Neologik support accounts in your own tenant. The security groups are still created |
| `-FreshRun` | Deletes the checkpoint of an earlier run without asking and starts again |

### Options for a deployment service principal you created yourself

Use these only when you followed [CREATE-SP-GUIDE.md](CREATE-SP-GUIDE.md). Otherwise the script creates the deployment identity for you.

| Option | What it does |
|---|---|
| `-ExistingServicePrincipalObjectId <id>` | The object ID of the enterprise application of your service principal. Not the application ID or the client ID. The script then creates no new application, service principal or client secret, and assigns the roles to yours |
| `-ExistingServicePrincipalSecret <secret>` | The client secret of your service principal. The script stores it in the Key Vault as `neologik-deployment-service-principle-secret`. Without this option, add the secret to the Key Vault yourself before the first deployment |

### Options for a run with no questions

| Option | What it does |
|---|---|
| `-NonInteractive` | The script asks nothing. The answer file must hold at least `organizationCode`, `organizationName` and `fqdn`. You must sign in to Azure and to Microsoft Graph before you start the script. A checkpoint from an earlier run stops the script unless you also give `-FreshRun` |
| `-AcceptTerms` | Accepts the Neologik Terms of Use and the Privacy Policy. Required with `-NonInteractive`. The script writes the acceptance to the log |

Before a run with `-NonInteractive`, sign in with the multi factor authentication claim that Azure requires:

```powershell
Connect-AzAccount -ClaimsChallenge
Connect-MgGraph
```

## Examples

Run with questions on screen:

```powershell
.\Install-NeologikEnvironment.ps1
```

Give the main answers up front and answer the rest on screen:

```powershell
.\Install-NeologikEnvironment.ps1 -OrganizationCode "abc" -EnvironmentType "prd" -AzureRegion "ukwest"
```

Use a Key Vault name of your choice and skip the guest invitation:

```powershell
.\Install-NeologikEnvironment.ps1 -KeyVaultName "kv-contoso-neo" -SkipGuestInvitation
```

Use a deployment service principal you created yourself:

```powershell
.\Install-NeologikEnvironment.ps1 -ExistingServicePrincipalObjectId "<object id>" -ExistingServicePrincipalSecret "<secret>"
```

Run with no questions, after you signed in:

```powershell
Connect-AzAccount -ClaimsChallenge
Connect-MgGraph
.\Install-NeologikEnvironment.ps1 -NonInteractive -AcceptTerms -FreshRun -AnswerFile .\inputs.json -SkipPowerShellUpdate -SkipModuleInstall
```

## If the run stops

The script saves its progress in `NeologikCheckpoint.json` in the folder of the script. The file holds no secret.

1. Fix the cause. The error on screen and the log file name it.
2. Run the script again.
3. At "Resume from this checkpoint?", press Enter.

The script restores your answers and reuses everything the earlier run created. To start from the beginning instead, run the script with `-FreshRun`.

## Files the script leaves behind

| File | Where | What it is |
|---|---|---|
| `Neologik_<code><index>_Configuration_<timestamp>.json` | Folder of the script, and the `json` container of the storage account | Every name, ID and role the script created. Neologik reads this file |
| `NeologikOnboarding_<timestamp>.log` | Folder of the script, and the `logs` container of the storage account | The log of the run |
| `NeologikCheckpoint.json` | Folder of the script | Progress of an unfinished run. Deleted when the run completes |

## Where to read more

| Document | Purpose |
|---|---|
| [../README.md](../README.md) | The place to start, with every question the script asks |
| [FULL-REFERENCE.md](FULL-REFERENCE.md) | Each change the script makes and each permission it grants |
| [TECHNICAL-REFERENCE.md](TECHNICAL-REFERENCE.md) | The script in detail |
| [CREATE-SP-GUIDE.md](CREATE-SP-GUIDE.md) | How to create the deployment service principal yourself |
