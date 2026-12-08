# Version History

## Overview

This document lists the versions of the Neologik onboarding kit. For each version, this document states what changed for you.

| Subject | Detail |
|---|---|
| Version of the onboarding kit | The version of the onboarding kit follows the version of the Neologik Platform |
| Record on your resource group | The onboarding script records the version of the onboarding kit on your resource group, in the tag `NeologikOnboardingKit`. The migration script of the Neologik migration package records the version that a migration brings your environment to. The Neologik Platform reads the tag before an upgrade |
| Versions 5.0.4 and 5.0.5 | The onboarding kit has no version 5.0.4 and no version 5.0.5 |

## Contents

1. [Scripts in this version](#scripts-in-this-version)
2. [Version 5.2.14](#version-5214)
2. [Version 5.2.13](#version-5213)
2. [Version 5.2.12](#version-5212)
2. [Version 5.2.11](#version-5211)
2. [Version 5.2.10](#version-5210)
2. [Version 5.2.9](#version-529)
2. [Version 5.2.8](#version-528)
2. [Version 5.2.7](#version-527)
2. [Version 5.2.6](#version-526)
2. [Version 5.2.5](#version-525)
2. [Version 5.2.4](#version-524)
2. [Version 5.2.3](#version-523)
2. [Version 5.2.2](#version-522)
2. [Version 5.2.1](#version-521)
2. [Version 5.2.0](#version-520)
2. [Version 5.1.14](#version-5114)
2. [Version 5.1.13](#version-5113)
2. [Version 5.1.12](#version-5112)
2. [Version 5.1.11](#version-5111)
2. [Version 5.1.10](#version-5110)
2. [Version 5.1.9](#version-519)
2. [Version 5.1.8](#version-518)
2. [Version 5.1.7](#version-517)
2. [Version 5.1.6](#version-516)
2. [Version 5.1.5](#version-515)
2. [Version 5.1.4](#version-514)
2. [Version 5.1.3](#version-513)
2. [Version 5.1.2](#version-512)
2. [Version 5.1.1](#version-511)
2. [Version 5.1.0](#version-510)
2. [Version 5.0.23](#version-5023)
2. [Version 5.0.22](#version-5022)
2. [Version 5.0.21](#version-5021)
2. [Version 5.0.20](#version-5020)
2. [Version 5.0.19](#version-5019)
2. [Version 5.0.18](#version-5018)
2. [Version 5.0.17](#version-5017)
2. [Version 5.0.16](#version-5016)
2. [Version 5.0.15](#version-5015)
2. [Version 5.0.14](#version-5014)
2. [Version 5.0.13](#version-5013)
2. [Version 5.0.12](#version-5012)
2. [Version 5.0.11](#version-5011)
3. [Version 5.0.10](#version-5010)
3. [Version 5.0.9](#version-509)
3. [Version 5.0.8](#version-508)
4. [Version 5.0.7](#version-507)
5. [Version 5.0.6](#version-506)
6. [Version 5.0.3](#version-503)
7. [Version 5.0.2](#version-502)
8. [Version 5.0.1](#version-501)
9. [Version 5.0.0](#version-500)
10. [Earlier versions](#earlier-versions)

## Scripts in this version

The table shows the version that the script reports.

| Script | Version of the script | Purpose |
|---|---|---|
| `Install-NeologikEnvironment.ps1` | v5.2.14 | Prepares the Azure subscription and the Microsoft Entra tenant for one Neologik Platform environment |

The scripts for the tasks that follow onboarding (`Grant-NeologikAgentAccess.ps1`, `Export-NeologikCertificate.ps1`, `Register-NeologikResourceProviders.ps1`, `Upgrade-TeamsAppInstallations.ps1` and `Remove-NeologikDirectoryObjects.ps1`) are in the administrator tools repository, [neo-client-admin-tools](https://github.com/Neologik-Customer/neo-client-admin-tools), from version 5.2.10. That repository holds the version history of those scripts from version 5.2.10. The entries below record the changes to those scripts up to version 5.2.9, the last version of the onboarding kit that held the scripts.

## Version 5.2.14

**Date**: 2026-12-08

This version is on the line of Neologik Platform v5.2. A Neologik-managed TLS certificate is kept in the AKS cluster of your environment, and in no Key Vault. Your own certificate stays in the Key Vault of your environment. The onboarding script is unchanged apart from the version number.

| Item | Change |
|---|---|
| `docs/TECHNICAL-REFERENCE.md` | The section **Where the certificate is kept** states where each kind of certificate is kept |
| `Install-NeologikEnvironment.ps1` | The version of the onboarding kit is v5.2.14 |

## Version 5.2.13

**Date**: 2026-12-08

This version is on the line of Neologik Platform v5.2. The documents state where the TLS certificate is kept: in the Key Vault of your environment. Neologik keeps no copy. The onboarding script is unchanged apart from the version number.

| Item | Change |
|---|---|
| `README.md`, `docs/TECHNICAL-REFERENCE.md`, `docs/FULL-REFERENCE.md` and `docs/secure-overview.md` | The certificate and the private key stay in the Key Vault of your environment, and each deployment of the ingress reads the certificate there. The technical reference states this under **Where the certificate is kept**, and the other documents link to that section |
| `Install-NeologikEnvironment.ps1` | The version of the onboarding kit is v5.2.13 |

## Version 5.2.12

**Date**: 2026-12-03

This version is on the line of Neologik Platform v5.2. The analytics reporting guide lists the website certificate that the reporting component reads, and lists everything that the component reports about the schedule of your cluster. The onboarding script is unchanged apart from the version number.

| Item | Change |
|---|---|
| `docs/ANALYTICS-REPORTING-GUIDE.md` | Lists the website certificate: the thumbprint, the expiry date, the subject and the issuer of the certificate that your environment's web address presents, with daily counts of three certificate checks. The **Schedule** row also lists the time zone, the number of minutes after each start during which readings are ignored, and the time the component last started |
| `Install-NeologikEnvironment.ps1` | The version of the onboarding kit is v5.2.12 |

## Version 5.2.11

**Date**: 2026-12-01

This version is on the line of Neologik Platform v5.2. The onboarding script registers the resource provider of Azure Maps, which the Azure Maps App needs. For an environment onboarded with an earlier version, `Register-NeologikResourceProviders.ps1` of the administrator tools, [neo-client-admin-tools](https://github.com/Neologik-Customer/neo-client-admin-tools), registers the resource provider from version 5.2.11.

| Item | Change |
|---|---|
| `resource-providers.txt` | Lists `Microsoft.Maps`. The onboarding script registers the resource provider with the others, so the Azure Maps App can create the environment's Azure Maps account |
| `Install-NeologikEnvironment.ps1` | The version of the onboarding kit is v5.2.11 |

## Version 5.2.10

**Date**: 2026-11-25

This version is on the line of Neologik Platform v5.2. The scripts and guides for the tasks that follow onboarding moved to the administrator tools repository, [neo-client-admin-tools](https://github.com/Neologik-Customer/neo-client-admin-tools). The onboarding script works as in version 5.2.9.

| Item | Change |
|---|---|
| `Grant-NeologikAgentAccess.ps1`, `Export-NeologikCertificate.ps1`, `Register-NeologikResourceProviders.ps1`, `Upgrade-TeamsAppInstallations.ps1` and `Remove-NeologikDirectoryObjects.ps1` | Moved to the administrator tools repository. The onboarding kit holds the onboarding script only. Download the administrator tools when a task that follows onboarding applies |
| `docs/GRANT-AGENT-ACCESS-SCRIPT-GUIDE.md`, `docs/AGENT-ACCOUNT-ACCESS-GUIDE.md`, `docs/PFX-CERT-GUIDE.md`, `docs/TEAMS-APP-UPGRADE-GUIDE.md` and `docs/UNINSTALL-GUIDE.md` | Moved to the administrator tools repository |
| `inputs-example.json` | The example answer file is in the folder `docs` |
| `README.md`, `docs/FINISHING-STEPS-GUIDE.md` and `docs/TECHNICAL-REFERENCE.md` | The documents point at the administrator tools repository where they named a moved script or guide. The messages of the onboarding script do the same |
| `Install-NeologikEnvironment.ps1` | The version of the onboarding kit is v5.2.10 |

## Version 5.2.9

**Date**: 2026-11-25

This version is on the line of Neologik Platform v5.2. The onboarding script adds the accounts to each security group with one Microsoft Graph request for up to 20 accounts, and asks whether to add the accounts.

| Item | Change |
|---|---|
| `Install-NeologikEnvironment.ps1` | The onboarding script reads the members of each security group once, then adds the missing accounts with one Microsoft Graph request for up to 20 accounts. After a refused request, the onboarding script adds the accounts of that request one at a time, so that one account cannot block the others |
| `Install-NeologikEnvironment.ps1` | With guest invitation, the onboarding script asks "Add the Neologik accounts to the security groups?" With `N`, the onboarding script adds no account, and the completion summary lists the accounts to add in the Microsoft Entra admin center. The key in the answer file is `addAccountsToGroups`, `true` by default |
| `README.md`, `docs/FULL-REFERENCE.md`, `docs/TECHNICAL-REFERENCE.md` and `inputs-example.json` | The documents describe the question and the key in the answer file |
| `Install-NeologikEnvironment.ps1` and `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.2.9 |

## Version 5.2.8

**Date**: 2026-11-25

This version is on the line of Neologik Platform v5.2. The onboarding script creates no client secret of the Platform Sign-in application. The Neologik Platform needs no client secret of the Platform Sign-in application.

| Item | Change |
|---|---|
| `Install-NeologikEnvironment.ps1` | The onboarding script creates no client secret of the Platform Sign-in application after either answer, and stores no secret `sp-admin-<solution name>-auth-secret` in the Key Vault |
| `docs/FULL-REFERENCE.md`, `docs/TECHNICAL-REFERENCE.md` and `docs/secure-overview.md` | The documents list one client secret, of the deployment identity |
| `Install-NeologikEnvironment.ps1` and `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.2.8 |

## Version 5.2.7

**Date**: 2026-11-24

This version is on the line of Neologik Platform v5.2. The onboarding script asks whether to create the storage account and the Key Vault. An organisation that sends the files to Neologik by its own secure method answers N. A failed read now stops the onboarding script with the error of Azure or Microsoft Graph.

| Item | Change |
|---|---|
| `Install-NeologikEnvironment.ps1` | The onboarding script asks "Create the storage account and the Key Vault?", with Y as the default. The answer file key is `createStorageAndKeyVault`. With Y, the run is the same as before |
| `Install-NeologikEnvironment.ps1` | With N, the onboarding script creates no storage account and no Key Vault, and uploads no file. The onboarding script writes the client secret of the deployment identity to the file `NeologikDeploymentSecret-<short name>.json` in the folder of the onboarding kit. Only the signed-in user can read the file. The onboarding script creates no client secret of the Platform Sign-in application. The deployment by Neologik creates the Key Vault. The completion summary names the files to send to Neologik |
| `inputs-example.json` | The example answer file holds the key `createStorageAndKeyVault` |
| `README.md`, `docs/FULL-REFERENCE.md`, `docs/QUICK-REFERENCE.md` and `docs/TECHNICAL-REFERENCE.md` | The documents describe the question and the run without the storage account and the Key Vault |
| `Install-NeologikEnvironment.ps1` | When the onboarding script cannot read role assignments, the message shows Azure's own error. The message names the Owner role only when Azure reports a missing permission. When Azure asks for a new sign-in, the message says so. A Conditional Access policy on the network location is one cause. The message points to the `Connect-AzAccount` command in Azure's error. Before this version, every failed read showed "The Owner role on the subscription is required" |
| `Install-NeologikEnvironment.ps1` | A failed Microsoft Graph read before a create now stops the onboarding script with the error of Microsoft Graph. The rule covers the reads of a security group, an application registration, a service principal, the owners and group assignments of an application, and a directory role. Before this version, a failed read counted as "not found", and the onboarding script could create a second security group or a second application registration with the same name. When two security groups share a name, the onboarding script stops and names the id of each |
| `Install-NeologikEnvironment.ps1` and `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.2.7 |

## Version 5.2.6

**Date**: 2026-11-23

This version is on the line of Neologik Platform v5.2. The onboarding script and the Teams upgrade script run on a workstation that holds Microsoft Graph PowerShell modules of more than one version. The onboarding script also runs in a tenant whose Conditional Access policy refuses the Microsoft Graph token from the Azure session, and for an account that holds Global Administrator through a role-assignable group.

| Item | Change |
|---|---|
| `Install-NeologikEnvironment.ps1` | The onboarding script imports the five Microsoft Graph modules that the script uses at one version, right after the module check and before the first Microsoft Graph command. The version is the version that the PowerShell window already holds, or else the highest installed version that the five modules share. The module check counts Microsoft Graph as missing when the five modules share no installed version 2.0.0 or later, and the onboarding script then installs version 2.40.0. Before this version, a workstation with a newer `Microsoft.Graph.Authentication` beside the other Microsoft Graph modules at 2.40.0 stopped the run at the check of the roles, with the message "Assembly with same name is already loaded" |
| `Upgrade-TeamsAppInstallations.ps1` | Version v0.2.5. The Teams upgrade script imports its three Microsoft Graph modules at one version in the same way. When the three modules share no installed version, the Teams upgrade script installs version 2.40.0 of each module that lacks that version |
| `Grant-NeologikAgentAccess.ps1` | When the two Microsoft Graph modules share no installed version, the grants script installs version 2.40.0 of each module that lacks that version, checks the signatures and loads both modules at 2.40.0. Before this version, the grants script stopped with ACTION REQUIRED and an install command |
| `docs/GRANT-AGENT-ACCESS-SCRIPT-GUIDE.md` | The guide describes how the grants script chooses the version of the Microsoft Graph modules |
| `Install-NeologikEnvironment.ps1` | After the sign-in to Microsoft Graph, the onboarding script reads the signed-in user once. When Microsoft Graph refuses the token, the onboarding script ends the session and makes the interactive sign-in. Before this version, a Conditional Access policy on the network location, applied by Continuous Access Evaluation, refused the token that the onboarding script took from the Azure session, and every later Microsoft Graph request failed with 401 |
| `Install-NeologikEnvironment.ps1` | The check of the Global Administrator role counts a role that the account holds through a role-assignable group. The check reads the directory roles of the account, direct and through groups, and then the active role assignments of Privileged Identity Management. Before this version, the check read only the roles that the account holds directly, and stopped the run of an account that holds Global Administrator through a group |
| `docs/FULL-REFERENCE.md`, `docs/QUICK-REFERENCE.md` and `docs/TECHNICAL-REFERENCE.md` | The documents describe the check of the Microsoft Graph session and the check of the Global Administrator role |
| `Install-NeologikEnvironment.ps1` and `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.2.6 |

## Version 5.2.5

**Date**: 2026-11-20

This version is on the line of Neologik Platform v5.2. The onboarding kit gains a short quick reference for the administrator who runs the onboarding script. The security reference for approvers keeps its content under a new name. No script changes its behaviour.

| Item | Change |
|---|---|
| `docs/QUICK-REFERENCE.md` | A new document for the administrator who runs the onboarding script: who can run the script, what to have ready, how to run the script, every option of the script with its default value, examples, and what to do when a run stops |
| `docs/FULL-REFERENCE.md` | The security reference for approvers, before this version named `docs/QUICK-REFERENCE.md`. The content is unchanged. The references in `README.md`, `docs/CREATE-SP-GUIDE.md`, `docs/TECHNICAL-REFERENCE.md`, `docs/secure-overview.md` and the help of the onboarding script name the new file |
| `README.md` | A new section, "Names the onboarding script uses", lists the variables behind each name and shows every object that the onboarding script creates for one example environment. The documents table lists the quick reference |
| `Install-NeologikEnvironment.ps1` and `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.2.5 |

## Version 5.2.4

**Date**: 2026-11-19

This version is on the line of Neologik Platform v5.2. The grants script grants the shared mailbox of an email channel whose address contains an apostrophe.

| Item | Change |
|---|---|
| `Grant-NeologikAgentAccess.ps1` | The recipient filter of the management scope doubles each apostrophe of the shared mailbox address, so the filter reads the whole address as one value. Example: o'brien@contoso.com gives the filter `PrimarySmtpAddress -eq 'o''brien@contoso.com'`. Before this version, Exchange Online refused the grant of such an address |
| `Install-NeologikEnvironment.ps1` and `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.2.4 |

## Version 5.2.3

**Date**: 2026-11-17

This version is on the line of Neologik Platform v5.2. The onboarding script stops before any change when the Owner role has a condition, records the full text of each error in the log file, and checks the access model of an existing Key Vault.

| Item | Change |
|---|---|
| `Install-NeologikEnvironment.ps1` | The check of the roles also reads the condition on the Owner role of the signed-in user. When every Owner role of the user has a condition, such as the Azure portal's limit "all roles except privileged administrator roles", the onboarding script stops before it changes anything. The message names the steps in the Azure portal that remove the condition. Before this version, the run went halfway and then stopped at the assignment of Role Based Access Control Administrator to the deployment identity |
| `Install-NeologikEnvironment.ps1` | When Azure refuses a role assignment, the message quotes Azure's error and names the likely cause: an Owner role with a condition. Before this version, the message said only that the Owner role was required |
| `Install-NeologikEnvironment.ps1` | Each warning and each error that the onboarding script logs while it handles a failure also writes the full text of the failure to the log file: each exception, inner exceptions included, and the error details from Azure. The screen keeps the short message. Before this version, the log file held only the outer message, which often hides the cause, for example "An error occurred while sending the request" |
| `Install-NeologikEnvironment.ps1` | When the Key Vault already exists, the onboarding script reads the access model of the Key Vault, and turns on Azure role-based access control when it is off, as for a new Key Vault. Before this version, a resumed run never checked the access model |
| `Install-NeologikEnvironment.ps1` | The messages about the resource providers use the singular for a count of one, for example "1 preview feature" |
| `docs/TECHNICAL-REFERENCE.md` and `docs/QUICK-REFERENCE.md` | The requirements state that the Owner role must allow the assignment of all roles. The troubleshooting table names the steps that remove a condition on the Owner role |
| `Install-NeologikEnvironment.ps1` and `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.2.3 |

## Version 5.2.2

**Date**: 2026-11-17

This version is on the line of Neologik Platform v5.2. Each script installs a fixed version of the Microsoft Graph modules, the onboarding script checks the modules with `-SkipModuleInstall`, and the onboarding script asks for the tenant of the Azure sign-in.

| Item | Change |
|---|---|
| `Install-NeologikEnvironment.ps1`, `Grant-NeologikAgentAccess.ps1`, `Upgrade-TeamsAppInstallations.ps1` and `Remove-NeologikDirectoryObjects.ps1` | When a Microsoft Graph module is missing, each script installs version 2.40.0 of the module exactly. Every file of version 2.40.0 carries a valid signature of Microsoft Corporation. The signature check reads version 2.40.0. Before this version, each script installed the newest version. Versions 2.41.0, 2.41.1 and 2.41.2 hold the file `Microsoft.Graph.Authentication.Loader.dll` with no signature, so the signature check removed the modules and stopped the run |
| `Install-NeologikEnvironment.ps1` | With `-SkipModuleInstall`, the onboarding script still checks each required module and installs nothing. When a module is missing, the onboarding script stops before the sign-in and names each missing module. Before this version, the onboarding script skipped the check, and a missing module stopped the run at the first Az command with the message `The term 'Get-AzContext' is not recognized` |
| `Install-NeologikEnvironment.ps1` | Before a new sign-in to Azure, the onboarding script asks for the tenant ID or the domain name of the tenant that holds the Azure subscription. The sign-in then covers that tenant only. Press Enter to sign in to every tenant of your account, as before this version. `-TenantId` names the tenant, and the onboarding script then asks nothing. An unattended run asks nothing |
| `Install-NeologikEnvironment.ps1` | The onboarding script writes and uploads the configuration file and the log before the registrations of the other resource providers, at the new step 15b. Neologik can start work while Azure registers the resource providers. The first upload lists those resource providers under `ResourceProvidersPending`. After the registrations, the onboarding script writes and uploads the configuration file and the full log again. Before this version, the onboarding script uploaded the configuration file only after every registration |
| `resource-providers.txt` | The list no longer holds the preview feature `Microsoft.ContainerService/AzureLinuxCVMPreview`. The Neologik Platform does not use the preview feature. The list holds one preview feature, `Microsoft.Compute/EncryptionAtHost`, which the GitHub runner virtual machine of a Private Endpoint environment uses |
| `Upgrade-TeamsAppInstallations.ps1` | The version of the script is v0.2.4 |
| `Remove-NeologikDirectoryObjects.ps1` | The version of the script is 1.2 |
| `docs/TECHNICAL-REFERENCE.md`, `docs/QUICK-REFERENCE.md`, `docs/GRANT-AGENT-ACCESS-SCRIPT-GUIDE.md`, `docs/TEAMS-APP-UPGRADE-GUIDE.md` and `docs/UNINSTALL-GUIDE.md` | Each document names the version of the Microsoft Graph modules that the script installs. The quick reference describes the question about the tenant, the first upload and the new step numbers |
| `Install-NeologikEnvironment.ps1` and `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.2.2 |

## Version 5.2.1

**Date**: 2026-11-16

This version is on the line of Neologik Platform v5.2. The grants script acts only on the Exchange Online objects that each lookup names, reuses only a management scope of exactly the mailbox, and moves the role assignments of an email channel whose mailbox changed. No step of the onboarding script changes.

| Item | Change |
|---|---|
| `Grant-NeologikAgentAccess.ps1` | Each lookup in Exchange Online keeps only the object that the lookup names. Microsoft documents that Exchange Online can answer the lookup of a value that names no object with every object of that kind. The grants script keeps only the Exchange service principal with the client id of the identity, and only the role assignments of that Exchange service principal. The grants script keeps only the management scope or the role assignment with the exact name. Before this version, the grants script used the whole answer. A second run with `-RemoveLegacyGrantAppIds`, after the identity was gone, could then remove the role assignments of an email channel |
| `Grant-NeologikAgentAccess.ps1` | When the lookup of a management scope or a role assignment finds no object with the exact name, the grants script creates the object. Before this version, an answer that held other objects could stop the grants script from creating the object |
| `Grant-NeologikAgentAccess.ps1` | The grants script reuses a management scope with another name only when the recipient filter of the management scope is exactly `PrimarySmtpAddress -eq '<mailbox>'`, the filter that the grants script creates. The comparison ignores case and the amount of white space. A management scope with any other filter counts as absent, so the grants script creates the management scope of the mailbox. Before this version, the grants script also reused a management scope whose filter held the address of the mailbox inside a longer address. Example: the management scope of `uksales@contoso.com` for the mailbox `sales@contoso.com` |
| `Grant-NeologikAgentAccess.ps1` | When the mailbox of an email channel changes, the grants script moves the three role assignments of the identity to the management scope of the new mailbox, with `Set-ManagementRoleAssignment`. The identity then loses the earlier mailbox. The grants script finds the management scope of the new mailbox by the exact recipient filter, whatever the name of the management scope. When no management scope has that filter, the grants script creates one. When `Scope-<identity name>` names another mailbox, the new management scope takes the first free name of `Scope-<identity name>-2`, `Scope-<identity name>-3` and so on, within the limit of 64 characters. A run with `-Verify` reports each move as pending. The grants script never changes or removes a management scope. Before this version, the role assignments stayed on the management scope of the earlier mailbox, so the identity never read the new mailbox |
| `Grant-NeologikAgentAccess.ps1` | When Exchange Online holds more than one Exchange service principal with the client id of an identity, the grants script changes nothing for the identity. The summary reports the item as `FAILED` |
| `Install-NeologikEnvironment.ps1` and `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.2.1 |

## Version 5.2.0

**Date**: 2026-11-10

This version is on the line of Neologik Platform v5.2. This version limits the roles that the identities of the Neologik Platform can assign.

| Item | Change |
|---|---|
| `Install-NeologikEnvironment.ps1` | The deployment identity holds Role Based Access Control Administrator on the resource group without a condition, as in version 5.1.14. A deployment of Neologik Platform v5.1 checks this role before the first step. The deployment stops when this role has a condition |
| `Install-NeologikEnvironment.ps1` | Role Based Access Control Administrator on the subscription is limited to Reader and Cost Management Reader, for service principals only |
| `Install-NeologikEnvironment.ps1` | Step 15 creates the system task managed identity, and gives the managed identity Role Based Access Control Administrator on the resource group with a condition. The managed identity cannot assign or remove Owner, User Access Administrator or Role Based Access Control Administrator, and can assign or remove every other role for service principals only |
| `Install-NeologikEnvironment.ps1` | The functions `New-NeologikSubscription` and `Get-UserInput` leave the onboarding script. No part of the onboarding script called either function. No step of the onboarding script changes |
| `Install-NeologikEnvironment.ps1` | The configuration file records the version of the onboarding kit in the field `KitVersion`, next to the field `ScriptVersion`. The value is the same as the tag `NeologikOnboardingKit` on the resource group |
| `docs/TECHNICAL-REFERENCE.md` and `docs/QUICK-REFERENCE.md` | The description of the configuration file names the version of the onboarding script and the version of the onboarding kit |
| `Install-NeologikEnvironment.ps1` | The description of each security group and of each federated credential that the onboarding script creates names each object in full, in plain English. When a security group exists with another description, the onboarding script writes the description of this version |
| `docs/QUICK-REFERENCE.md` | A new section lists each description that the onboarding script writes into the directory |
| `Install-NeologikEnvironment.ps1` | The onboarding script checks the Authenticode signature of each file that the onboarding script downloads. A downloaded PowerShell installer runs only with a valid signature of Microsoft Corporation. Each script file of each installed module needs a valid signature of Microsoft Corporation, and each library a valid signature. When a module fails the check, the onboarding script removes each module that the onboarding script installed in the run, and stops before the onboarding script imports any module |
| `docs/TECHNICAL-REFERENCE.md` and `docs/QUICK-REFERENCE.md` | A new section describes the signature checks. The changes to the workstation list the removal of a module that fails the check |
| `Install-NeologikEnvironment.ps1` | The signature check accepts a reference assembly with no signature, because .NET refuses to run the code of a reference assembly. The check also reads the modules that a manifest requires when the other values of the manifest depend on the edition of PowerShell |
| `Grant-NeologikAgentAccess.ps1` | Before the grants script loads a module that the grants script installed, the grants script checks the Authenticode signature of each file of the module. The check uses the rules of the onboarding script. When a file fails the check, the grants script removes each module that the grants script installed for the step, loads none of those modules and prints what to do. The Exchange Online module holds two reference assemblies with no signature, which pass the check |
| `Remove-NeologikDirectoryObjects.ps1` | Version 1.1. Before the script imports the module `Microsoft.Graph.Authentication` that the script installed, the script checks the Authenticode signature of each file of the module. When a file fails the check, the script removes the module and stops with exit code 1 |
| `Remove-NeologikDirectoryObjects.ps1` | `Get-Help` shows the synopsis and the description of the script. A blank line separates the line `#Requires -Version 7.4` from the help block. The script stays at version 1.1 |
| `Upgrade-TeamsAppInstallations.ps1` | Version v0.2.3. Before the script imports the Microsoft Graph modules that the script installed, the script checks the Authenticode signature of each file of each module. When a file fails the check, the script removes each module that the script installed in the run, and stops |
| `docs/GRANT-AGENT-ACCESS-SCRIPT-GUIDE.md`, `docs/UNINSTALL-GUIDE.md`, `docs/TEAMS-APP-UPGRADE-GUIDE.md` and `docs/TECHNICAL-REFERENCE.md` | Each document describes the signature check of the script that the document covers |
| The Neologik guest users | The onboarding script also finds a Neologik guest whose account holds the listed address among the other mail addresses of the account. An account first invited under another address holds the listed address there. The onboarding script sends that guest no second invitation. The same lookup finds each existing account that the onboarding script adds to the security groups. The questions, the answer file note and the documents describe the lookup |
| `Install-NeologikEnvironment.ps1` | The script runner managed identity holds Reader and Key Vault Secrets Officer on the resource group. `docs/QUICK-REFERENCE.md`, `docs/TECHNICAL-REFERENCE.md` and `docs/secure-overview.md` list the two roles |
| `Install-NeologikEnvironment.ps1` | After the Azure region, the onboarding script asks for the Azure region for document analysis. The question shows the Azure region of the environment as the default when that region is on the list of regions for document analysis. The answer must be a region from the list. The configuration file records the region in the field `ContentUnderstandingRegion` |
| `README.md`, `docs/PRE-ONBOARDING-INFO-GATHERING.md`, `docs/TECHNICAL-REFERENCE.md` and `docs/QUICK-REFERENCE.md` | Each document describes the Azure region for document analysis. `docs/PRE-ONBOARDING-INFO-GATHERING.md` lists the regions |
| `Install-NeologikEnvironment.ps1` | The onboarding script reports the version of the onboarding kit as the version of the onboarding script. The version printed at the start of a run, the field `ScriptVersion` of the configuration file and the tag `NeologikOnboardingKit` all read v5.2.0. The technical reference describes the one version |
| `Install-NeologikEnvironment.ps1` | Step 15 creates the agent registration identity again. The agent registration identity holds no Azure role and one Microsoft Graph application permission, `Application.ReadWrite.OwnedBy`, which changes only the application registrations that the agent registration identity owns. The script grants no `AgentRegistration.ReadWrite.All`. The script asks for the name of the agent registration identity again. As in version 5.1.14, the deployment identity receives no federated credential, and the script asks for no environment name |
| `README.md`, `docs/PRE-ONBOARDING-INFO-GATHERING.md`, `docs/QUICK-REFERENCE.md`, `docs/secure-overview.md` and `docs/TECHNICAL-REFERENCE.md` | Each document describes the agent registration identity and the one permission, and counts four managed identities. `docs/TECHNICAL-REFERENCE.md` describes the system task managed identity |
| `inputs-example.json` | The answer `directoryIdentityName` is back. Two answers are new: `systemTaskIdentityName` and `documentAnalysisRegion`. The answer `environmentName` stays gone |
| `Upgrade-TeamsAppInstallations.ps1` | Version v0.2.2. The function `Grant-AdminConsent` leaves the script, together with the application ids of Microsoft Graph PowerShell and Microsoft Graph that only the function read. No part of the script called the function. No step of the script changes |

## Version 5.1.14

**Date**: 2026-11-12

This version is on the line of Neologik Platform v5.1. The onboarding script no longer creates the agent registration identity, and no longer adds the federated credential `github-deployments-<environment name>` to the deployment identity. A Neologik deployment of version 5.1 signs in with the client secret, and needs neither item.

| Item | Change |
|---|---|
| `Install-NeologikEnvironment.ps1` | Step 15 creates two managed identities: the script runner managed identity and the SQL managed identity. The script creates no agent registration identity, and grants no Microsoft Graph application permission to such an identity. The script has no step 12d, so the deployment identity receives no federated credential. The script no longer asks for the name of the agent registration identity or for the environment name. The version of the onboarding kit is v5.1.14 |
| `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.1.14 |
| `inputs-example.json` | The answers `directoryIdentityName` and `environmentName` are gone. The script ignores either answer in an older answer file |
| The documents | `README.md`, `docs/CREATE-SP-GUIDE.md`, `docs/PRE-ONBOARDING-INFO-GATHERING.md`, `docs/QUICK-REFERENCE.md`, `docs/secure-overview.md` and `docs/TECHNICAL-REFERENCE.md` no longer describe the two items |

## Version 5.1.13

**Date**: 2026-11-11

This version is on the line of Neologik Platform v5.1. The onboarding script grants the agent registration identity one more Microsoft Graph application permission, `AgentRegistration.ReadWrite.All`. From version 5.2 of the Neologik Platform, the agent registration identity uses the permission to record each Neologik agent in the agent registry of the Microsoft 365 admin center, with a named owner.

| Item | Change |
|---|---|
| `Install-NeologikEnvironment.ps1` | The agent registration identity receives the Microsoft Graph application permissions `Application.ReadWrite.OwnedBy` and `AgentRegistration.ReadWrite.All`. The version of the onboarding kit is v5.1.13 |
| `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.1.13 |
| The documents | `docs/secure-overview.md` lists the new permission of the agent registration identity, with the reason. The summary of permissions in `docs/QUICK-REFERENCE.md` lists the same permission |

## Version 5.1.12

**Date**: 2026-11-11

This version is on the line of Neologik Platform v5.1. This version corrects the entry point of a Standard environment in the network guide and moves the version number. No step of any script changes.

| Item | Change |
|---|---|
| `docs/NETWORK-GUIDE.md` | The Standard row names the application routing gateway of the cluster as the entry point, behind a load balancer with a static public IP address. Before this version, the row named the NGINX ingress controller |
| `Install-NeologikEnvironment.ps1` and `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.1.12 |

## Version 5.1.11

**Date**: 2026-11-11

This version is on the line of Neologik Platform v5.1. The security overview and the summary of permissions list the Microsoft Graph application permission of the agent registration identity. No step of any script changes.

| Item | Change |
|---|---|
| The documents | `docs/secure-overview.md` lists the permission `Application.ReadWrite.OwnedBy` of the agent registration identity, with the reason. The summary of permissions in `docs/QUICK-REFERENCE.md` lists the same permission |
| `Install-NeologikEnvironment.ps1` | The version of the onboarding kit is v5.1.11 |
| `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.1.11 |

## Version 5.1.10

**Date**: 2026-11-11

This version is on the line of Neologik Platform v5.1. The documents and messages call the managed identity that manages the sign-in registrations of Neologik agents the agent registration identity. No step of any script changes, and the managed identity keeps the name `neologik-directory-managed-identity-<short name>`.

| Item | Change |
|---|---|
| The documents | `README.md`, `docs/QUICK-REFERENCE.md`, `docs/TECHNICAL-REFERENCE.md` and `docs/secure-overview.md` name the agent registration identity |
| `Install-NeologikEnvironment.ps1` | The question and the summary name the agent registration identity. The version of the onboarding kit is v5.1.10 |
| `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.1.10 |

## Version 5.1.9

**Date**: 2026-11-11

This version is on the line of Neologik Platform v5.1. The limited role of the deployment identity on the subscription now assigns two roles, and only to service principals.

| Item | Change |
|---|---|
| `Install-NeologikEnvironment.ps1` | The condition on Role Based Access Control Administrator on the subscription lets the deployment identity assign or remove two roles, Reader and Cost Management Reader, for service principals only. AppGw for Containers Configuration Manager leaves the list, because the deployment assigns that role inside the resource group of the environment. The version of the onboarding kit is v5.1.9 |
| `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.1.9 |
| The documents | `README.md`, `docs/QUICK-REFERENCE.md`, `docs/TECHNICAL-REFERENCE.md` and `docs/secure-overview.md` describe the two roles |

## Version 5.1.8

**Date**: 2026-11-10

This version is on the line of Neologik Platform v5.1. This version names the administration web application the Neologik Admin Tool, the name the application shows on screen. No step of any script changes.

| Item | Change |
|---|---|
| The documents | Each document names the Neologik Admin Tool |
| `Install-NeologikEnvironment.ps1` and `Grant-NeologikAgentAccess.ps1` | The messages name the Neologik Admin Tool. The version of the onboarding kit is v5.1.8 |

## Version 5.1.7

**Date**: 2026-11-10

This version is on the line of Neologik Platform v5.1. This version adds a guide to uninstalling the Neologik Platform, adds the script that the guide uses, and moves the version number. No step of the onboarding script changes.

| Item | Change |
|---|---|
| `docs/UNINSTALL-GUIDE.md` | New guide. An administrator removes the Neologik Platform completely from the Azure subscription and the Microsoft Entra tenant |
| `README.md` | Lists the new guide and the new script |
| `Remove-NeologikDirectoryObjects.ps1` | New script, version 1.0. Deletes the directory objects of one environment, after the administrator confirms the list |
| `Install-NeologikEnvironment.ps1` and `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.1.7 |

## Version 5.1.6

**Date**: 2026-11-05

This version is on the line of Neologik Platform v5.1. This version corrects one helper of the grants script and moves the version number. No step of the onboarding script changes.

| Item | Change |
|---|---|
| `Grant-NeologikAgentAccess.ps1` | The helper that reads a property of a Microsoft Graph response also reads a Microsoft Graph PowerShell dictionary, such as the additional properties of a directory object. Before this version, such a read failed with the message "Cannot find an overload for Contains". The version of the onboarding kit is v5.1.6 |
| `Install-NeologikEnvironment.ps1` | The version of the onboarding kit is v5.1.6 |

## Version 5.1.5

**Date**: 2026-11-03

This version is on the line of Neologik Platform v5.1. This version adds the choice of a Neologik-managed TLS certificate to the documents and to the next steps that the onboarding script prints. No step of the onboarding script changes.

| Item | Change |
|---|---|
| `README.md` | Step 3 offers two ways to provide the TLS certificate: a Neologik-managed certificate, which Neologik obtains from the certificate authority ZeroSSL and renews every 60 days, or your own certificate, imported as before. The onboarding overview and the document list say the same |
| `PFX-CERT-GUIDE.md` | The guide states that the guide applies to your own certificate only |
| `TECHNICAL-REFERENCE.md` | The TLS certificate section describes both sources, the HTTP proof of the host name and the CAA record a Neologik-managed certificate needs where a zone publishes CAA records |
| `PRE-ONBOARDING-INFO-GATHERING.md` | The information to gather includes the choice of certificate |
| `QUICK-REFERENCE.md` | The note on secrets describes both sources |
| `Install-NeologikEnvironment.ps1` | The next steps name the two ways to provide the TLS certificate. The version of the onboarding kit is v5.1.5 |
| `Grant-NeologikAgentAccess.ps1` | The version of the onboarding kit is v5.1.5 |

## Version 5.1.4

**Date**: 2026-11-03

This version is on the line of Neologik Platform v5.1. This version changes three documents and the version number of the onboarding kit.

| Item | Change |
|---|---|
| `README.md` | The section on the access of the deployment identity describes the federated credential that step 12d adds |
| `secure-overview.md` | The overview lists the federated credential of the deployment identity, and states that the federated credential holds no secret |
| `CREATE-SP-GUIDE.md` | The guide states that the onboarding script adds the federated credential to an application registration that you create |

## Version 5.1.3

**Date**: 2026-11-02

This version is on the line of Neologik Platform v5.1. This version prepares your environment for version 5.2 of the Neologik Platform, so the move to version 5.2 needs no further step from your administrator.

| Item | Change |
|---|---|
| `Install-NeologikEnvironment.ps1` | Step 15 creates a third managed identity, the directory managed identity. The managed identity holds no Azure role and one Microsoft Graph application permission, `Application.ReadWrite.OwnedBy` |
| `Install-NeologikEnvironment.ps1` | Step 12d adds one federated credential to the application registration of the deployment identity. The federated credential adds no permission |
| `Install-NeologikEnvironment.ps1` | Step 15c records this version of the onboarding kit on the resource group. A resource group that an earlier version prepared keeps the earlier version until step 15c |
| `inputs-example.json` | Two new answers: `directoryIdentityName` and `environmentName` |
| `README.md`, `QUICK-REFERENCE.md`, `TECHNICAL-REFERENCE.md` and `secure-overview.md` | The documents describe the new items |

## Version 5.1.2

**Date**: 2026-11-02

This version is on the line of Neologik Platform v5.1. This version changes one document and the version number of the onboarding kit.

| Item | Change |
|---|---|
| `docs/FINISHING-STEPS-GUIDE.md` | A new section gives the default update windows, and says that Neologik Support can change or disable a window |

## Version 5.1.1

**Date**: 2026-10-30

This version is on the line of Neologik Platform v5.1. This version changes the onboarding script and documents.

| Item | Change |
|---|---|
| `docs/AGENT-ACCOUNT-ACCESS-GUIDE.md` | Task 5 gives the steps that give the SharePoint application access to a SharePoint site |
| `docs/PRE-ONBOARDING-INFO-GATHERING.md` | The vCPU quota row and the quota check name the Dsv7 family. The deployment service principal row says how to give the client secret |
| `docs/AGENT-ACCOUNT-ACCESS-GUIDE.md` | The name of an agent account holds the account prefix and the short name of the environment. The labels of the **Access** tab match the screen |
| `docs/GRANT-AGENT-ACCESS-SCRIPT-GUIDE.md`, `docs/FINISHING-STEPS-GUIDE.md`, `README.md` | The documents say where each grants file comes from. The **Admin** page exports the agent grants file, and Neologik sends the mailbox grants file |
| `docs/QUICK-REFERENCE.md`, `docs/secure-overview.md`, `README.md` | The documents state what the three roles on the subscription change. The documents write Private Endpoint environment. The condition on the limited role names three roles |
| `docs/QUICK-REFERENCE.md` | The list in `resource-providers.txt` holds 34 resource providers. The log records the stack trace after a failure |
| `docs/TECHNICAL-REFERENCE.md` | After a failed upload of the configuration file, an administrator uploads the file in the Azure portal. The onboarding script lists a pending resource provider before the completion summary |
| `docs/NETWORK-GUIDE.md` | The deployment storage account is a data service of a Private Endpoint environment from the first deployment. You allocate an address block only when a default range must change |
| `README.md`, `docs/FINISHING-STEPS-GUIDE.md` | The documents give the on-screen name Neologik Admin Tool. The finishing steps name the **Outstanding tasks** section of the home page |
| `README.md`, `docs/GRANT-AGENT-ACCESS-SCRIPT-GUIDE.md`, `docs/PRE-ONBOARDING-INFO-GATHERING.md`, `docs/TECHNICAL-REFERENCE.md`, `docs/secure-overview.md` | The documents say what happens when you leave a step or a value out |
| `README.md`, `docs/PFX-CERT-GUIDE.md`, `docs/TECHNICAL-REFERENCE.md` | The documents state that Neologik copies the TLS certificate, with the private key, into Neologik's central Key Vault. The documents say who builds and imports a certificate from uploaded files |
| `docs/ANALYTICS-REPORTING-GUIDE.md` | The guide lists the operator account of a configuration change and the outstanding tasks. The guide also lists the automatic updates and the names in a fault. The guide states what an agreed log query does. The guide states the retention period and what the masking of message patterns replaces |
| `docs/GRANT-AGENT-ACCESS-SCRIPT-GUIDE.md`, `docs/AGENT-ACCOUNT-ACCESS-GUIDE.md`, `docs/NETWORK-GUIDE.md` | The documents state each fact at this version, with no comparison with an earlier version |
| `README.md`, `docs/secure-overview.md`, `docs/QUICK-REFERENCE.md` | The documents for Approvers state that Neologik copies the TLS certificate into Neologik's central Key Vault |
| `Install-NeologikEnvironment.ps1` | Version v5.0.15. Comments and on-screen text state each fact at this version. The onboarding script no longer asks for cost report recipients, and the answer file no longer takes the key `budgetCostReportEmailRecipients`. The onboarding script ignores that key in an older answer file. Nothing in the platform read the addresses, and the deployment sends no cost report. The configuration file no longer holds the two fields for the recipients. The onboarding script records the version `v5.1.1` on the resource group |
| `README.md`, `docs/PRE-ONBOARDING-INFO-GATHERING.md`, `docs/QUICK-REFERENCE.md`, `docs/TECHNICAL-REFERENCE.md`, `docs/secure-overview.md`, `inputs-example.json` | The documents no longer describe a cost report. The documents state what Cost Management Contributor does |
| `Grant-NeologikAgentAccess.ps1` | Comments, help text and on-screen messages state each fact at this version. `Compare-Code.ps1` proves the code unchanged. The grants script reports the onboarding kit version v5.1.1 |

## Version 5.1.0

**Date**: 2026-10-27

This version is on the line of Neologik Platform v5.1.

| Item | Change |
|---|---|
| `resource-providers.txt` | The list no longer holds `Microsoft.Automation`. The Neologik Platform no longer creates an Azure Automation account |
| `resource-providers.txt` | The comments name the infrastructure type Private Endpoint, as the guides do, where they said neo-secure |
| `ANALYTICS-REPORTING-GUIDE.md` | New document. What the environment reports to Neologik, what the environment never reports, the retention period and how to withdraw from reporting |
| `Install-NeologikEnvironment.ps1` | Version v5.0.14. After a failure, the onboarding script prints the closing messages: the path of the log, the permission that is missing, and how to resume. Before this version, the first error message stopped the onboarding script before the closing messages. A run that stops because a permission is missing ends with exit code 2 |
| `Install-NeologikEnvironment.ps1` | The stack trace of a failure goes to the log file only |
| `Install-NeologikEnvironment.ps1` | The onboarding script downloads the PowerShell installer of the latest release. Before this version, the address named one fixed version |
| `Install-NeologikEnvironment.ps1` | The configuration file records both roles of the deployment identity on the subscription: Reader and Cost Management Contributor |
| `Install-NeologikEnvironment.ps1` | A run resumed from the first checkpoint asks the questions, because the first checkpoint holds no configuration. A resumed run honours `-SkipGuestInvitation` from the command line |
| `Install-NeologikEnvironment.ps1` | The onboarding script creates the application registration of the deployment identity for a single tenant. The deployment signs in to your tenant only |
| `Install-NeologikEnvironment.ps1` | The help block of the onboarding script states no version. The onboarding script prints the version when a run starts. Version v5.0.13 of the onboarding script was not released |
| `Grant-NeologikAgentAccess.ps1` | The grants script signs in to Microsoft Graph and to Exchange Online in the browser of the workstation first. A device code is the second method. Before this version, a device code was the first method. An organisation that blocks the device code with a Conditional Access policy could not complete the sign-in |
| `Grant-NeologikAgentAccess.ps1` | When a Conditional Access policy refuses a sign-in, the grants script says so and tries the next method at once. The grants script reports the onboarding kit version v5.1.0 |
| `GRANT-AGENT-ACCESS-SCRIPT-GUIDE.md` | The document describes the browser sign-in, and the device code as the second method |
| `QUICK-REFERENCE.md` | The document describes the resume from the first checkpoint and exit code 2 |
| `TECHNICAL-REFERENCE.md` | The document says where to read the version of the onboarding script and the version of the onboarding kit, instead of stating a number |
| `PRE-ONBOARDING-INFO-GATHERING.md` | The vCPU quota row names the node sizes and the vCPU total of the family |
| Documents | The documents state why the Platform Sign-in application accepts accounts of more than one tenant: Neologik support staff can sign in with an account of the Neologik tenant, when you allow that tenant |
| `README.md` | A new requirement row under Before you start: a customer billed through a Cloud Solution Provider partner asks the partner to enable the cost visibility policy, so the platform's return on investment report can show running costs |
| `docs/NETWORK-GUIDE.md` | The Standard row names the container registry among the services that accept Microsoft Entra ID sign-in only. From Neologik Platform v5.1 the registry's admin user is off |
| `docs/NETWORK-GUIDE.md` | On a Private Endpoint environment the Video Indexer account is reached through a private endpoint, and the account's private DNS zone joins the table. The endpoint that collects the cluster's metrics accepts requests from the internet. On both deployment types the Log Analytics workspace, Application Insights and the storage account of the stop and start schedule accept Microsoft Entra ID sign-in only. These changes come with Neologik Platform v5.1 |

## Version 5.0.23

**Date**: 2026-10-21

| Item | Change |
|---|---|
| `.gitattributes` | Marks `docs/VERSION_HISTORY.md` `export-ignore`, so the zip of `main` leaves the version history out |
| `README.md` | The table of documents leaves out the version history |
| `Install-NeologikEnvironment.ps1` | No change to the script. The onboarding script records the version `v5.0.23` on the resource group |
| `Grant-NeologikAgentAccess.ps1` | No change to the script. The grants script reports the onboarding kit version v5.0.23 |

## Version 5.0.22

**Date**: 2026-10-21

| Item | Change |
|---|---|
| `docs/NETWORK-GUIDE.md` | Names every resource that accepts requests from the internet or an account key. On a Private Endpoint environment the monitoring resources accept requests from the internet. Where used, so do the Video Indexer account and the storage account of the cluster's stop and start schedule. On a Standard environment the schedule's storage account accepts an account key |
| `Install-NeologikEnvironment.ps1` | No change to the script. The onboarding script records the version `v5.0.22` on the resource group |
| `Grant-NeologikAgentAccess.ps1` | No change to the script. The grants script reports the onboarding kit version v5.0.22 |

## Version 5.0.21

**Date**: 2026-10-21

| Item | Change |
|---|---|
| `docs/NETWORK-GUIDE.md` | Names the two deployment types Standard and Private Endpoint. The guide lists the data services of a Private Endpoint environment, which refuse requests from the internet. The guide also names the three monitoring resources, which accept requests from the internet. The Standard row names the services that accept Microsoft Entra ID sign-in only, and the NGINX ingress controller. The reduced layout gives the workload pods a `/20`, enough to move the workload node pool to a new VM size |
| `docs/PRE-ONBOARDING-INFO-GATHERING.md` | Names the two deployment types Standard and Private Endpoint |
| `Install-NeologikEnvironment.ps1` | No change to the script. The onboarding script records the version `v5.0.21` on the resource group |
| `Grant-NeologikAgentAccess.ps1` | No change to the script. The grants script reports the onboarding kit version v5.0.21 |

## Version 5.0.20

**Date**: 2026-10-20

| Item | Change |
|---|---|
| `docs/NETWORK-GUIDE.md` | New guide, for the person who plans your networks. The guide states the address ranges that the deployment builds for each deployment type, and the private DNS zones of a `neo-secure` environment. The guide also states the two public addresses of an environment and the type of the public DNS record. The guide ends with the questions to answer before onboarding. Every range is a setting of your environment, chosen before the first deployment |
| `README.md` and `docs/PRE-ONBOARDING-INFO-GATHERING.md` | Link the network guide |
| `Install-NeologikEnvironment.ps1` | No change to the script. The onboarding script records the version `v5.0.20` on the resource group |
| `Grant-NeologikAgentAccess.ps1` | No change to the script. The grants script reports the onboarding kit version v5.0.20 |

## Version 5.0.19

**Date**: 2026-10-20

| Item | Change |
|---|---|
| `Install-NeologikEnvironment.ps1` | Version v5.0.12. The onboarding script now replaces an existing Role Based Access Control Administrator assignment on the subscription that lacks the three-role limit. The onboarding script removes the assignment and creates the assignment again with the limit. Before this version, the onboarding script updated the assignment, and Azure kept the earlier limit. The deployment identity then could not assign Cost Management Reader. A run on a new subscription is unchanged |
| `Grant-NeologikAgentAccess.ps1` | No change to the script. The grants script reports the onboarding kit version v5.0.19 |

## Version 5.0.18

**Date**: 2026-10-19

| Item | Change |
|---|---|
| `Install-NeologikEnvironment.ps1` | Version v5.0.11. The Role Based Access Control Administrator role that the deployment identity holds on the subscription is now limited to three roles instead of two: Reader, AppGw for Containers Configuration Manager and Cost Management Reader. The deployment assigns Cost Management Reader on the resource group that Azure Kubernetes Service creates for the nodes of the cluster to the identity of the configuration API of the Neologik Platform, which reads the daily cost of the nodes for the return on investment report. None of the three roles allows a change to an Azure resource. The onboarding script records the version `v5.0.18` on the resource group |
| `Grant-NeologikAgentAccess.ps1` | No change to the script. The grants script reports the onboarding kit version v5.0.18 |
| Guides | `README.md`, `docs/QUICK-REFERENCE.md`, `docs/TECHNICAL-REFERENCE.md` and `docs/secure-overview.md` describe the three roles |

## Version 5.0.17

**Date**: 2026-10-12

| Item | Change |
|---|---|
| `README.md` | The step "Confirm that Neologik has the configuration file" now matches the completion summary of the onboarding script: when the upload failed, upload the configuration file to the container `json` of the deployment storage account in the Azure portal. The earlier text asked you to send the file to support@neologik.ai |
| `Install-NeologikEnvironment.ps1` | Version v5.0.10. The onboarding script now counts a role only when the assignment is at the scope the script assigns it, with the condition the script gives it. Earlier versions also counted an assignment inherited from the subscription, so the limited Role Based Access Control Administrator on the subscription stood in for the unlimited role on the resource group, which was never assigned, and the first deployment of the environment failed. After the assignments, the onboarding script now reads the roles of the deployment identity back, records them in the configuration file and in the completion summary, and stops the run when a role is missing, naming the role and the scope. The onboarding script records the version `v5.0.17` on the resource group |
| `Grant-NeologikAgentAccess.ps1` | No change to the script. The grants script reports the onboarding kit version v5.0.17 |

## Version 5.0.16

**Date**: 2026-10-12

| Item | Change |
|---|---|
| `Install-NeologikEnvironment.ps1` | Version v5.0.9. The onboarding script submits the registrations of the five resource providers that the onboarding script needs after the check of the roles, as before. The onboarding script now submits the registrations of the other resource providers and the preview features at the end of the run, after the managed identities. The onboarding script then confirms every registration. The onboarding script records the version `v5.0.16` on the resource group |
| `Grant-NeologikAgentAccess.ps1` | No change to the script. The grants script reports the onboarding kit version v5.0.16 |
| `resource-providers.txt` | The notes at the top of the file describe the new order. The list is unchanged |
| Documents | `docs/QUICK-REFERENCE.md` and `docs/TECHNICAL-REFERENCE.md` describe the new order |

## Version 5.0.15

**Date**: 2026-10-08

| Item | Change |
|---|---|
| `Grant-NeologikAgentAccess.ps1` | New script, the grants script. The grants script applies the agent grants file and the mailbox grants file that the Neologik Context Engine exports: the grants to agent users, the Microsoft Graph application permissions of workload identities, the check of the SharePoint consent and the Exchange Online mailbox grants of the email channels. The grants script reads the tenant and the environment from the agent grants file, so the command names the files and nothing else. The grants script signs in to Microsoft Graph and, with a mailbox grants file, to Exchange Online. The grants script signs in to Azure never |
| `Grant-NeologikAgentAccess.ps1` | The sign-in to Microsoft Graph requests four delegated permissions at most: `Directory.Read.All`, `User.Read`, `AppRoleAssignment.ReadWrite.All` and, with an agent grants file, `DelegatedPermissionGrant.ReadWrite.All` |
| `Grant-NeologikAgentAccess.ps1` | The run writes the log file `NeologikAgentAccess_<date and time>.log` and the summary file `Neologik_AgentAccess_<date and time>.json`, and ends with the list `FILES TO SEND TO NEOLOGIK` |
| `Update-NeologikEnvironmentAccess.ps1` | Removed from the onboarding kit. The first run and the later run of an environment that moves to version 5 of the Neologik Platform are now the migration script, `Migrate-NeologikEnvironment.ps1`, which Neologik sends to a migrating customer as the Neologik migration package. The grants runs of the removed script are the grants script above |
| `GRANT-AGENT-ACCESS-SCRIPT-GUIDE.md` | New document. What the grants script applies, what the sign-in asks you to approve and what you receive |
| `ENVIRONMENT-ACCESS-SCRIPT-GUIDE.md` | Removed with the script that the document described |
| `Install-NeologikEnvironment.ps1` | No change to the script. The onboarding script records the version `v5.0.15` on the resource group |
| Documents | `README.md`, `FINISHING-STEPS-GUIDE.md` and `AGENT-ACCOUNT-ACCESS-GUIDE.md` name the grants script |
| `NeologikGuestUsers.txt` | One Neologik support account that no longer works for Neologik is removed from the list |
| Documents | The preparation steps of `README.md` name the inner folder of a zip downloaded from GitHub, lift the execution policy for the window with `Bypass` in place of `RemoteSigned`, and say what to do when Group Policy enforces the policy. The other guides use `Bypass` in the same step |
| Documents | The approver document, `docs/QUICK-REFERENCE.md`, states the two commands that the administrator runs before the first run. The first command removes the download mark from the scripts. The second command lifts the execution policy for the window. The onboarding script makes neither change |

## Version 5.0.14

**Date**: 2026-10-05

| Item | Change |
|---|---|
| `Update-NeologikEnvironmentAccess.ps1` | Step 5 assigns a third role on the subscription: Role Based Access Control Administrator, limited by a condition to two roles, Reader and AppGw for Containers Configuration Manager. The deployment needs the role for the identity of the ingress controller of a secure environment. That identity needs Reader on the resource group that Azure Kubernetes Service creates for the nodes of the cluster. That resource group is outside the resource group of the environment. The deployment identity can assign those two roles and no other. Step 5 and step 8 now confirm ten roles |
| `Update-NeologikEnvironmentAccess.ps1` | The deployment identity may already hold the role on the subscription without the limit. The first run then reports the assignment and keeps it. The later run writes the limit onto the assignment |
| `Update-NeologikEnvironmentAccess.ps1` | The environment access script records the version `v5.0.14` on the resource group |
| `Install-NeologikEnvironment.ps1` | Version v5.0.8. The onboarding script assigns the same limited role on the subscription, and records the version `v5.0.14` on the resource group |
| Documents | The documents list the limited role and the reason for it |

## Version 5.0.13

**Date**: 2026-10-05

| Item | Change |
|---|---|
| `Update-NeologikEnvironmentAccess.ps1` | Every run writes a snapshot file, `Neologik_EnvironmentAccess_Snapshot_Pre_<date and time>.json` after the first run and `..._Post_...` after the later run: the state of the application registrations, the security groups and the deployment identity as the run leaves them, with every item of the summary and no secret value. Neologik compares the two snapshots to confirm the upgrade |
| `Update-NeologikEnvironmentAccess.ps1` | The run ends with the list `FILES TO SEND TO NEOLOGIK`: the log file, the summary file and the snapshot file, each with its full path. The list also appears after a run that stopped before its steps |
| `Update-NeologikEnvironmentAccess.ps1` | The environment access script uploads the three files with your Azure session: first to the storage account that the onboarding script created (`stneodeploy...`, found through the configuration file or in the resource group), into the containers `logs` and `json` beside the files of the onboarding; else to the storage account that the new parameter `-UploadStorageAccountName` names, into the container `onboarding-access`. When a storage account refuses the first upload, the environment access script assigns the role Storage Blob Data Contributor on it to your account and tries again while the role takes effect. A storage account that cannot be reached from the workstation leaves the files listed |
| `Update-NeologikEnvironmentAccess.ps1` | The environment access script records the version `v5.0.13` on the resource group |
| `Install-NeologikEnvironment.ps1` | No change to the script. The onboarding script records the version `v5.0.13` on the resource group |
| `ENVIRONMENT-ACCESS-SCRIPT-GUIDE.md` | The document describes the snapshot file, the list of files and the upload |

## Version 5.0.12

**Date**: 2026-10-05

| Item | Change |
|---|---|
| `Update-NeologikEnvironmentAccess.ps1` | The first run removes nothing. The first run confirms the directory objects, grants the two Microsoft Graph application permissions and the nine Azure roles that the deployment identity needs, and records the version of the onboarding kit. The deployment identity keeps its wider access until the later run, so that Neologik can repair a failed first run or a failed deployment with that access |
| `Update-NeologikEnvironmentAccess.ps1` | New parameter `-LaterRun`. The later run applies the grants that the files list, when the command names a file, and then reduces the access of the deployment identity: the seven Microsoft Graph application permissions that the deployment identity no longer needs, Contributor and User Access Administrator on the subscription, the directory role Application Administrator, the membership of the Admin User Group, and every other Azure role, directory role and group membership. The later run needs `SubscriptionId` and `ResourceGroupName`, and a signed-in account with Owner or User Access Administrator on the subscription. A later command that names a grants file and not `-LaterRun` applies the file and nothing else, as before |
| `Update-NeologikEnvironmentAccess.ps1` | The sign-in of the first run no longer requests `RoleManagement.ReadWrite.Directory`. The sign-in of the later run with `-LaterRun` requests `RoleManagement.ReadWrite.Directory` and `GroupMember.ReadWrite.All` |
| `Update-NeologikEnvironmentAccess.ps1` | The environment access script writes the log file `NeologikEnvironmentAccess_<date and time>.log` beside the script from the first line of the run: every message, each failed request to Microsoft Graph with its status and request id, and the summary table. The log file holds no secret |
| `Update-NeologikEnvironmentAccess.ps1` | The summary file is written on every exit, a run that stopped before its steps included. The summary file names the version of the onboarding kit, the signed-in account, the log file and the reason a run stopped early |
| `Update-NeologikEnvironmentAccess.ps1` | The environment access script records the version `v5.0.12` on the resource group |
| `Install-NeologikEnvironment.ps1` | No change to the script. The onboarding script records the version `v5.0.12` on the resource group |
| `ENVIRONMENT-ACCESS-SCRIPT-GUIDE.md` | The document describes the two runs as they now are, the new parameter and the two files of a run |

## Version 5.0.11

**Date**: 2026-10-03

| Item | Change |
|---|---|
| `Update-NeologikEnvironmentAccess.ps1` | When the administrator who runs the environment access script is also a Neologik support account on the guest list, the first run adds the account to each security group once and reports the account as the signed-in administrator. Before this version, the first run added the account a second time, Microsoft Graph refused the second addition, and the summary reported `FAILED` although the membership was in place |
| `Update-NeologikEnvironmentAccess.ps1` | With `-Verify`, the closing line counts every item of the summary that reports a change, and reads `A run without -Verify would change N item(s)`. Before this version, the count left out the items of step 2 |
| `Update-NeologikEnvironmentAccess.ps1` | The environment access script records the version `v5.0.11` on the resource group |
| `Install-NeologikEnvironment.ps1` | No change to the script. The onboarding script records the version `v5.0.11` on the resource group |

## Version 5.0.10

**Date**: 2026-10-03

| Item | Change |
|---|---|
| `Update-NeologikEnvironmentAccess.ps1` | The first run has a new step 2. The environment access script confirms the four security groups of version 5 in your tenant and creates a group that is absent: `Neologik User Group`, `Neologik NCE Contributors`, `Neologik NCE Admins` and `Neologik Admin User Group`, each with the short name of the environment. The environment access script renames `Neologik NCE User Group` to `Neologik NCE Contributors`; the group keeps the id and the members. The environment access script confirms that each Neologik support account in `NeologikGuestUsers.txt` is a guest of your tenant, and invites an account that is absent. The environment access script confirms that each guest and the signed-in administrator are direct members of every group, and adds a membership that is absent. Nothing is removed. Before this version, an environment set up before version 5 kept its two groups, and nobody could administer the Neologik Context Engine after the upgrade |
| `Update-NeologikEnvironmentAccess.ps1` | Step 3 assigns the group `Neologik NCE Admins` to the Platform Sign-in application, beside the user group. The summary gains the items `Security groups`, `NCE Admins group`, `Neologik guest users`, `Group memberships`, `Signed-in administrator membership` and `Admin group assignment`. The summary file names the two role groups |
| `Update-NeologikEnvironmentAccess.ps1` | New parameter `-GuestUsersFile`. Without the parameter, the environment access script reads `NeologikGuestUsers.txt` from its own folder. Run the environment access script from the folder of the onboarding kit |
| `Update-NeologikEnvironmentAccess.ps1` | The first run requests two more delegated permissions at the sign-in: `Group.ReadWrite.All` and `User.Invite.All`. The environment access script records the version `v5.0.10` on the resource group |
| `Install-NeologikEnvironment.ps1` | No change to the script. The onboarding script records the version `v5.0.10` on the resource group |
| `ENVIRONMENT-ACCESS-SCRIPT-GUIDE.md` | The document describes the new step 2 and the permissions it needs |

## Version 5.0.9

**Date**: 2026-10-02

| Item | Change |
|---|---|
| `Update-NeologikEnvironmentAccess.ps1` | The first run now checks the sponsor of the agent identity blueprint. The sponsor is the person who is accountable for the agents of the environment. The summary names the sponsor in the item `Agent identity blueprint sponsor`. When the agent identity blueprint has no sponsor, the environment access script adds the signed-in Global Administrator as the sponsor. The environment access script records the version `v5.0.9` on the resource group |
| `Install-NeologikEnvironment.ps1` | Version v5.0.5. The agent identity blueprint can already exist with no sponsor. The onboarding script then adds the signed-in Global Administrator as the sponsor. The configuration file does not record the sponsor. Microsoft Entra ID holds the sponsor on the agent identity blueprint. The onboarding script records the version `v5.0.9` on the resource group |
| The Neologik Platform | Each agent identity that the Neologik Platform creates takes the sponsor of the agent identity blueprint. The Neologik Context Engine has no setting for the sponsor |
| `ENVIRONMENT-ACCESS-SCRIPT-GUIDE.md` | The document describes the check of the sponsor |
| `TECHNICAL-REFERENCE.md` | The document states how the agent identities take the sponsor |

## Version 5.0.8

**Date**: 2026-10-01

| Item | Change |
|---|---|
| `Update-NeologikEnvironmentAccess.ps1` | The first run now reads the SharePoint permissions in your tenant. When an earlier SharePoint application of Neologik holds a SharePoint permission, the environment access script grants `Sites.Selected` to the SharePoint application of the environment. When the SharePoint application of the environment already holds `Sites.Selected`, the environment access script changes nothing. When no application holds a SharePoint permission, the environment access script grants nothing. The environment access script records the version `v5.0.8` on the resource group |
| `Update-NeologikEnvironmentAccess.ps1` | The environment access script creates the service principal of the agent identity blueprint with the deployment identity as an owner. The first run requests the permission `AgentIdentityBlueprintPrincipal.ReadWrite.All`. With that permission, the environment access script adds the owner to a service principal that exists with no owner. Before this version, Microsoft Graph refused the owner and the summary reported `FAILED` |
| `Install-NeologikEnvironment.ps1` | Version v5.0.4. The onboarding script creates the service principal of the agent identity blueprint with the deployment identity as an owner. The interactive sign-in requests the permission `AgentIdentityBlueprintPrincipal.ReadWrite.All`. The onboarding script records the version `v5.0.8` on the resource group |
| `ENVIRONMENT-ACCESS-SCRIPT-GUIDE.md` | The document describes the grant of `Sites.Selected` and lists the new permission |
| `QUICK-REFERENCE.md` | The document lists the new permission of the interactive sign-in |

## Version 5.0.7

**Date**: 2026-09-28

| Item | Change |
|---|---|
| `Export-NeologikCertificate.ps1` | Version 1.1. The script deletes `private-clean.key`, the private key without encryption, after success and after a failure. Before this version, the file stayed on disk after a failure |
| `Install-NeologikEnvironment.ps1` | Version v5.0.3. The onboarding script records the version `v5.0.7` on the resource group |
| `Update-NeologikEnvironmentAccess.ps1` | The environment access script records the version `v5.0.7` on the resource group |

## Version 5.0.6

**Date**: 2026-09-28

| Item | Change |
|---|---|
| Documents | Every document is rewritten in plain English |
| Scripts | The comments, the help text and the messages of every script are rewritten in plain English. No script behaves differently |
| `Install-NeologikEnvironment.ps1` | Version v5.0.2. The onboarding script writes the value `NeologikPlatform` to the tag `ApplicationName` of each resource that the onboarding script creates. The deployment by Neologik writes the same value. The question about the host name now reads "Host name of the environment, fully qualified". The onboarding script records the version `v5.0.6` on the resource group |
| `Update-NeologikEnvironmentAccess.ps1` | The environment access script names each item of the summary in full, for example `Agent identity blueprint owner` instead of `Blueprint owner`. Each result reads `FAILED: <reason>` instead of `FAILED - <reason>`. The environment access script records the version `v5.0.6` on the resource group |
| `Upgrade-TeamsAppInstallations.ps1` | Version v0.2.1 |
| `TECHNICAL-REFERENCE.md` | The document lists the value of each standard tag |
| The zip of the onboarding kit | The zip holds the scripts, the documents and the supporting files only. The zip omits the repository files and the test folder |

## Version 5.0.3

**Date**: 2026-09-28

| Item | Change |
|---|---|
| `Install-NeologikEnvironment.ps1` | Version v5.0.1. The script runner managed identity holds three roles on the resource group: Reader, Key Vault Secrets Officer and Azure Bot Service Contributor Role. The script runner managed identity holds no role on the subscription. Before this version, the script runner managed identity held Contributor on the subscription. No identity that the onboarding script creates holds a role that gives control of a resource outside the resource group. The onboarding script records the version `v5.0.3` on the resource group |
| `Update-NeologikEnvironmentAccess.ps1` | The environment access script records the version `v5.0.3` on the resource group |
| Scripts | The comments, the help text and the messages of every script are revised. Plain text markers such as `[OK]` replace the symbols in the messages. `Get-Help` shows the help of every script. No script behaves differently, apart from the change of role above |
| Documents | Every guide and reference is revised. `FINISHING-STEPS-GUIDE.md` covers the DNS record for both deployment types and the administrator consent. `QUICK-REFERENCE.md` is the security reference of the onboarding script. `secure-overview.md` is the summary of `QUICK-REFERENCE.md` on one page |

## Version 5.0.2

**Date**: 2026-09-27

| Item | Change |
|---|---|
| `Install-NeologikEnvironment.ps1` | The onboarding script records the version of the onboarding kit on the resource group, in the tag `NeologikOnboardingKit`. The onboarding script keeps your other tags. An existing resource group receives the tag too |
| `Update-NeologikEnvironmentAccess.ps1` | The environment access script records the same tag as the last step of the permission reduction |

## Version 5.0.1

**Date**: 2026-09-25

| Item | Change |
|---|---|
| `NeologikGuestUsers.txt` | The list of Neologik support accounts is updated |

## Version 5.0.0

**Date**: 2026-09-25

Version 5.0.0 is the first release of the onboarding kit for version 5.0 of the Neologik Platform. The table lists what changed from version 1.10.1.

| Item | Change |
|---|---|
| Access of the deployment identity | The deployment identity holds the roles on the resource group. On the subscription the deployment identity holds Reader and Cost Management Contributor only. The deployment identity holds no Microsoft Entra directory role and is a member of no group. In Microsoft Graph the deployment identity holds `Application.ReadWrite.OwnedBy` and `AgentIdentityBlueprint.AddRemoveCreds.All` |
| Agent identity blueprint | The onboarding script creates the agent identity blueprint of the environment. The Neologik Platform creates the agent identities and the agent user accounts under the agent identity blueprint |
| Platform Sign-in application | The onboarding script creates the application that signs your users in to the Neologik Context Engine and to Apps. The onboarding script assigns the groups `Neologik NCE Contributors - <short name>` and `Neologik NCE Admins - <short name>` to the application |
| Security groups | Four groups: `Neologik User Group - <short name>`, `Neologik NCE Contributors - <short name>`, `Neologik NCE Admins - <short name>` and `Neologik Admin User Group - <short name>`. The Admin User Group holds the roles on the resource group and no role on the subscription |
| Resource providers | One list, `resource-providers.txt`. The onboarding script registers the whole list on every run. `Register-NeologikResourceProviders.ps1` confirms the registrations |
| Answer file | The answer file `inputs.json` can hold each value of a run. Each resource name can be a name of your choice |
| Accounts for Neologik support | Guest invitation is optional. You can create the accounts in your tenant instead |
| Deployment service principal | You can create the deployment service principal yourself, as described in `CREATE-SP-GUIDE.md` |
| Subscription | The parameter `-SubscriptionName` selects the subscription after the sign-in |
| Unattended run | The parameters `-NonInteractive` and `-AcceptTerms` run the onboarding script without questions |
| `Update-NeologikEnvironmentAccess.ps1` | New script. `ENVIRONMENT-ACCESS-SCRIPT-GUIDE.md` describes the script |
| `Export-NeologikCertificate.ps1` | New script. `PFX-CERT-GUIDE.md` describes the script |
| `Upgrade-TeamsAppInstallations.ps1` | New script. `TEAMS-APP-UPGRADE-GUIDE.md` describes the script |
| Agents | The onboarding script asks no question about agents. A platform operator creates agents in the Neologik Context Engine after the deployment |

## Earlier versions

| Version | Date | Change |
|---|---|---|
| 1.10.1 | 2026-06-29 | The check of the virtual machine quota is corrected |
| 1.10.0 | 2026-06-25 | The deployment identity and the Admin User Group hold no Contributor role on the subscription |
| 1.9.1 | 2026-06-18 | The documents match the onboarding script |
| 1.9.0 | 2026-01-15 | The onboarding script checks the Azure region against the regions that the subscription can use |
| 1.8.0 | 2026-01-12 | The onboarding script reads the Neologik support accounts from `NeologikGuestUsers.txt`. The onboarding script asks for the host name of the environment |
| 1.7.0 to 1.7.5 | 2025-11-17 | Corrections to the resource provider registration, to the error messages and to the handling of new directory objects |
| 1.6.5 to 1.6.9 | 2025-11-17 | Corrections to the guest invitation and to the log |
| 1.4.0 to 1.4.2 | 2025-11-17 | The onboarding script asks for the acceptance of the Terms of Use and the Privacy Policy before the run |
| 1.0.0 | 2025-11-15 | The first release |
