A reference/guide for managing Active Directory from PowerShell. Look up the task, copy the command, swap in the respective names for your environment.

## Quick Reference

| Task | Command | Details |
|---|---|---|
| Look someone up | `Get-ADUser` | [Finding objects](Finding-Objects.md) |
| Unlock an account | `Unlock-ADAccount` | [Users](User-Account-Administration.md#unlock-an-account) |
| Reset a password | `Set-ADAccountPassword` | [Users](User-Account-Administration.md#reset-a-password) |
| Create a user | `New-ADUser` | [Users](User-Account-Administration.md#create-a-user) |
| Disable an account | `Disable-ADAccount` | [Users](User-Account-Administration.md#disable-or-enable-an-account) |
| Check or change account options | `Get-ADUser`, `Set-ADUser` | [Users](User-Account-Administration.md#account-options) |
| Add someone to a group | `Add-ADGroupMember` | [Groups](Group-Administration-and-Membership.md#add-or-remove-members) |
| Manage a computer account | `Get-ADComputer` | [Computers](Computer-Account-Administration.md) |
| Create or change an OU | `New-ADOrganizationalUnit` | [OUs](Organizational-Unit-Administration.md) |
| Move an object | `Move-ADObject` | [Moving and deleting](Moving-and-Deleting-AD-Objects.md#move-an-object) |
| Restore a deleted object | `Restore-ADObject` | [Moving and deleting](Moving-and-Deleting-AD-Objects.md#restore-a-deleted-object) |
| Interpret an error | | [Troubleshooting](Troubleshooting.md) |
| Interpret a symbol in a command | | [Syntax reference](Syntax-Reference.md) |

For commands without explanations, use the [cheat sheet](Cheat-Sheet.md).

## Recommended reading order

| Step | Page | What it covers |
|---|---|---|
| 1 | [Active Directory basics](Active-Directory-Basics.md) | Domains, OUs, groups and distinguished names |
| 2 | [Before we begin](Before-We-Begin.md) | Installing and testing the module |
| 3 | [Basic command structure](Basic-Command-Structure.md) | How to read any AD command |
| 4 | [Your environment](Your-Environment.md) | Which values to replace, and how to find them |
| 5 | [Finding objects](Finding-Objects.md) | Searching, filtering and exporting. Read-only |
| 6 | [Making changes safely](Making-Changes-Safely.md) | Previewing and verifying changes |

## How the pages are organized

Each task shows the command first, followed by a table that explains its parts. Symbols that appear everywhere, such as `|` and `@{ }`, are explained in the [syntax reference](Syntax-Reference.md).

## Names used in the examples

All examples use the same fictional organization. Replace these values with your own.

| Example | Represents |
|---|---|
| `example.com`, `DC=example,DC=com` | The domain |
| `DC01` | A domain controller |
| `jsmith` | The username of Jane Smith |
| `bjones` | The username of a second user |
| `App-Users` | A group |
| `PC-012` | A computer |
| `OU=Staff,DC=example,DC=com` | The OU that holds user accounts |
