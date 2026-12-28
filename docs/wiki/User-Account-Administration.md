**On this page:** [Unlock](#unlock-an-account) | [Reset a password](#reset-a-password) | [Create](#create-a-user) | [Edit](#edit-a-user) | [Rename](#rename-a-user) | [Disable or enable](#disable-or-enable-an-account) | [Set an expiration date](#set-an-expiration-date) | [Account options](#account-options)

In every command, `-Identity jsmith` selects the user by username. Preview changes with `-WhatIf`, as described in [Making changes safely](Making-Changes-Safely.md).

## Unlock an account

AD locks an account after too many incorrect passwords, to prevent password guessing. The limit is set by the [password policy](Your-Environment.md#password-policy).

```powershell
Get-ADUser -Identity jsmith -Properties LockedOut
Unlock-ADAccount -Identity jsmith
```

| Line | Purpose |
|---|---|
| 1 | Displays the user. `-Properties` requests `LockedOut`, which is not shown by default. `LockedOut` is `True` if the account is locked |
| 2 | Clears the lockout. The password does not change |

If the account locks again shortly afterward, a device or service is probably still using an old password. Common sources are a phone's email app, a mapped network drive, a scheduled task, or a session left signed in on another computer.

## Reset a password

```powershell
$password = Read-Host -Prompt 'New password' -AsSecureString
Set-ADAccountPassword -Identity jsmith -Reset -NewPassword $password
Set-ADUser -Identity jsmith -ChangePasswordAtLogon $true
```

| Part | Meaning |
|---|---|
| `Read-Host -Prompt 'New password'` | Displays "New password" and waits for input |
| `-AsSecureString` | Hides the input and stores it in protected form, as password parameters require. It also keeps the password out of the command history |
| `$password =` | Stores the input in a variable |
| `Set-ADAccountPassword` | Changes the password of an account |
| `-Reset` | Performs an administrative reset, which does not require the current password |
| `-NewPassword $password` | Supplies the stored password |
| `Set-ADUser` | Modifies other settings of the user |
| `-ChangePasswordAtLogon $true` | Requires the user to choose a new password at the next sign-in, so that the administrator no longer knows it |

> **Note:** A password reset does not unlock an account. If the account is also locked, run `Unlock-ADAccount`. In addition, `-ChangePasswordAtLogon` cannot be used with accounts set to `PasswordNeverExpires`.

## Create a user

This example uses [splatting](Basic-Command-Structure.md#splatting): the settings are listed first, then passed to the command.

```powershell
$newUser = @{
    Name                  = 'Jane Smith'
    GivenName             = 'Jane'
    Surname               = 'Smith'
    DisplayName           = 'Jane Smith'
    SamAccountName        = 'jsmith'
    UserPrincipalName     = 'jsmith@example.com'
    Path                  = 'OU=Staff,DC=example,DC=com'
    AccountPassword       = Read-Host -Prompt 'Initial password' -AsSecureString
    ChangePasswordAtLogon = $true
    Enabled               = $true
}
New-ADUser @newUser
```

`$newUser` stores the list, and `@newUser` passes it to `New-ADUser`, which creates the account.

| Setting | Meaning | Depends on the environment? |
|---|---|---|
| `Name` | The name of the object in AD. The only setting that is always required. It must be unique within the OU | Format may vary |
| `GivenName`, `Surname` | First and last name | No |
| `DisplayName` | The name shown in address books | Format may vary |
| `SamAccountName` | The username. It must be unique in the domain, with a maximum of 20 characters | **Yes**, naming convention |
| `UserPrincipalName` | The sign-in name in email format | **Yes**, [suffix after the `@`](Your-Environment.md#sign-in-suffixes) |
| `Path` | The DN of the OU in which to create the user. If omitted, the [default location](Your-Environment.md#default-locations) is used | **Yes** |
| `AccountPassword` | The initial password, requested by `Read-Host` when the list is created | **Yes**, password policy |
| `ChangePasswordAtLogon` | Requires a new password at the first sign-in | No |
| `Enabled` | Whether the account can be used. Without a valid password, it remains disabled | No |

> **Important:** If the password does not meet the policy, an error is displayed but **the account is still created** in a disabled state. Running the command again fails because the account already exists. Instead, set a valid password and enable the account:

```powershell
$password = Read-Host -Prompt 'New password' -AsSecureString
Set-ADAccountPassword -Identity jsmith -Reset -NewPassword $password
Enable-ADAccount -Identity jsmith
```

## Edit a user

```powershell
Set-ADUser -Identity jsmith -Title 'Team Lead' -Department 'IT' -Office 'Headquarters'
Set-ADUser -Identity jsmith -Manager bjones
Set-ADUser -Identity jsmith -Clear title
```

| Part | Meaning |
|---|---|
| `-Title`, `-Department`, `-Office` | Replace the existing value with the new one. Properties that are not listed remain unchanged |
| `-Manager bjones` | Sets the manager, identified by username or DN |
| `-Clear title` | Removes the value and leaves the attribute empty |

### Attributes without their own parameter

`Set-ADUser` has parameters for common attributes only. Set any other attribute with `-Replace`:

```powershell
Set-ADUser -Identity jsmith -Replace @{ extensionAttribute1 = 'Contractor' }
```

| Part | Meaning |
|---|---|
| `-Replace` | Sets an attribute to a value, overwriting any existing value |
| `@{ }` | A list of names paired with values |
| `extensionAttribute1` | The attribute. This one exists only if Microsoft Exchange has extended the schema |
| `'Contractor'` | The new value |

`-Replace` and `-Clear` require the attribute's **LDAP name**, the internal name used by AD. It sometimes differs from the PowerShell name:

| PowerShell parameter | LDAP name |
|---|---|
| `-Title` | `title` |
| `-Surname` | `sn` |
| `-EmailAddress` | `mail` |
| `-Office` | `physicalDeliveryOfficeName` |

## Rename a user

A name is stored in several places, so a change of last name takes two commands:

```powershell
Set-ADUser -Identity jsmith -Surname 'Lee' -DisplayName 'Jane Lee'
Get-ADUser -Identity jsmith | Rename-ADObject -NewName 'Jane Lee'
```

| Part | Meaning |
|---|---|
| `-Surname`, `-DisplayName` | Update the last name and the address book name |
| `Get-ADUser ... \|` | Finds the user and passes it on. `Rename-ADObject` does not accept a username directly |
| `Rename-ADObject -NewName` | Changes the name of the object itself, and therefore its DN |

The username remains `jsmith`. Changing a username can affect email, user profiles and connected applications, so coordinate with the owners of those systems first.

## Disable or enable an account

```powershell
Disable-ADAccount -Identity jsmith
Enable-ADAccount -Identity jsmith
```

`Disable-ADAccount` prevents new sign-ins while keeping the account, its group memberships and its settings. `Enable-ADAccount` reverses it.

When an employee leaves, disabling is normally the first step, and [deletion](Moving-and-Deleting-AD-Objects.md#disable-or-delete) follows later, if at all.

> **Note:** Disabling an account does not end sessions that are already open. Access granted before the change can last for several hours. In urgent cases, also sign the user out of their devices and cloud services.

## Set an expiration date

An expiration date disables sign-in automatically, which is useful for contractors and temporary staff.

```powershell
Set-ADAccountExpiration -Identity jsmith -DateTime '2027-07-01'
Clear-ADAccountExpiration -Identity jsmith
```

| Part | Meaning |
|---|---|
| `Set-ADAccountExpiration` | Sets the date on which the account stops working |
| `-DateTime '2027-07-01'` | The moment of expiration. Without a time, it is midnight at the **start** of that day |
| `Clear-ADAccountExpiration` | Removes the date, so the account never expires |

To allow access through June 30, enter July 1, as shown above. The Active Directory Users and Computers console displays the same setting as "End of June 30," so the two appear one day apart.

## Account options

These settings correspond to the **Account** tab of a user in Active Directory Users and Computers (ADUC), the graphical console.

### Check the current options

```powershell
$options = @(
    'pwdLastSet', 'CannotChangePassword', 'PasswordNeverExpires',
    'AllowReversiblePasswordEncryption', 'LockedOut', 'AccountExpirationDate',
    'SmartcardLogonRequired', 'AccountNotDelegated', 'DoesNotRequirePreAuth', 'Enabled'
)
Get-ADUser -Identity jsmith -Properties $options | Format-List -Property $options
```

| Part | Meaning |
|---|---|
| `$options = @( )` | Stores a list of property names in a variable |
| `-Properties $options` | Retrieves those properties |
| `Format-List -Property $options` | Displays only those properties, one per line |

Most values are `True` or `False`. Two are different:

| Property | How to read it |
|---|---|
| `pwdLastSet` | `0` means that the user must change the password at the next sign-in. Any other number is the date of the last change, in an internal format |
| `AccountExpirationDate` | Blank means that the account never expires |

### Change an option

Each comment (`#`) is the name of the setting in ADUC. Run only the lines that are needed.

```powershell
# User must change password at next logon
Set-ADUser -Identity jsmith -ChangePasswordAtLogon $true

# User cannot change password
Set-ADUser -Identity jsmith -CannotChangePassword $true

# Password never expires
Set-ADUser -Identity jsmith -PasswordNeverExpires $true

# Store password using reversible encryption (leave this off)
Set-ADUser -Identity jsmith -AllowReversiblePasswordEncryption $false

# Unlock account
Unlock-ADAccount -Identity jsmith

# Account expires: End of January 23, 2027
Set-ADAccountExpiration -Identity jsmith -DateTime '2027-01-24'

# Account expires: Never
Clear-ADAccountExpiration -Identity jsmith

# Smart card is required for interactive logon
Set-ADUser -Identity jsmith -SmartcardLogonRequired $true

# Account is sensitive and cannot be delegated
Set-ADUser -Identity jsmith -AccountNotDelegated $true

# Do not require Kerberos preauthentication (leave this off)
Set-ADAccountControl -Identity jsmith -DoesNotRequirePreAuth $false

# Account is disabled
Disable-ADAccount -Identity jsmith
```

`$true` selects the option and `$false` clears it. `Set-ADAccountControl` modifies account security settings, including some that `Set-ADUser` does not offer.

| Parameter | Effect and typical use |
|---|---|
| `-ChangePasswordAtLogon` | Requires a new password at the next sign-in. Used after a reset |
| `-CannotChangePassword` | Prevents the user from changing the password. Used for shared or service accounts |
| `-PasswordNeverExpires` | Exempts the account from password expiration. Used for some service accounts, and generally avoided for people |
| `-AllowReversiblePasswordEncryption` | Stores the password in a form that can be decoded back to the original text. Required only by some older applications |
| `-DateTime` | The moment of expiration: midnight at the start of the given day. See [Set an expiration date](#set-an-expiration-date) |
| `-SmartcardLogonRequired` | Requires a smart card, a physical card used with a PIN, instead of a password |
| `-AccountNotDelegated` | Prevents services from acting on behalf of this account on other systems. Recommended for administrative accounts |
| `-DoesNotRequirePreAuth` | Turns off preauthentication, the step in which Kerberos (the AD sign-in protocol) verifies the password before replying. Without it, an attacker can request data for the account and attempt to guess its password offline, an attack known as **AS-REP roasting** |

> **Note:** `-ChangePasswordAtLogon $true` conflicts with `-CannotChangePassword $true` and `-PasswordNeverExpires $true`. Clear those options first.

> **Warning:** Turning on `-SmartcardLogonRequired` replaces the account's password with a random value. If the option is later turned off, the password must be reset before the user can sign in with one. Confirm that the user has a working smart card first.
