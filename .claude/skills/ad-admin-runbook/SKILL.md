---
name: ad-admin-runbook
description: Ready-to-use PowerShell recipes, each with a verification command, for everyday Windows Active Directory administration on a domain controller - creating or disabling users, resetting passwords, unlocking accounts, group membership, new OUs, file shares with share + NTFS permissions, logon-script drive mapping, creating and linking GPOs, DHCP scopes and reservations, DNS records, joining computers, and troubleshooting domain join, DNS, DHCP, GPO and replication. Use this skill whenever the user asks how to do an AD, DNS, DHCP, GPO or file-share admin task, or something in their domain "doesn't work", even if they don't say "Active Directory".
---

# AD admin runbook

Each recipe is a small block followed by a check. Run recipes on the domain controller in an elevated PowerShell as a domain admin unless the recipe says otherwise. Adapt names to the environment; in Jarvis Lab the domain is `jarvis.lab` (`JARVIS`), the DC is `DC01`, and user OUs live under `OU=Users,OU=Jarvis`.

Common setup for the blocks below:
```powershell
$d = (Get-ADDomain).DistinguishedName
```

Grant access to groups, never to individual users: it keeps permissions readable and lets a new hire get access by joining one group.

## Users

**New user**
```powershell
$p = Read-Host 'Initial password' -AsSecureString
New-ADUser -Name 'First Last' -GivenName 'First' -Surname 'Last' -SamAccountName 'flast' `
  -UserPrincipalName 'flast@jarvis.lab' -Department 'IT' -Path "OU=IT,OU=Users,OU=Jarvis,$d" `
  -AccountPassword $p -Enabled $true -ChangePasswordAtLogon $true -ScriptPath 'map-drives.bat'
Add-ADGroupMember 'GRP-IT' -Members 'flast'
```
Check: `Get-ADUser flast -Properties Department, MemberOf | Select-Object Name, Enabled, Department, MemberOf`

**Reset password / unlock**
```powershell
Set-ADAccountPassword flast -Reset -NewPassword (Read-Host 'New password' -AsSecureString)
Set-ADUser flast -ChangePasswordAtLogon $true
Unlock-ADAccount flast
```
Check: `Get-ADUser flast -Properties LockedOut, PasswordLastSet | Select-Object LockedOut, PasswordLastSet`

**Leaver: disable and move**
```powershell
Disable-ADAccount flast
Get-ADUser flast | Move-ADObject -TargetPath "OU=Disabled,OU=Jarvis,$d"   # create the OU first if missing
```
Check: `Search-ADAccount -AccountDisabled -UsersOnly | Select-Object SamAccountName`

## OUs and groups

```powershell
New-ADOrganizationalUnit -Name 'Marketing' -Path "OU=Users,OU=Jarvis,$d"
New-ADGroup -Name 'GRP-Marketing' -GroupScope Global -GroupCategory Security -Path "OU=Groups,OU=Jarvis,$d"
```
Check: `Get-ADOrganizationalUnit -Filter * | Select-Object Name` and `Get-ADGroupMember GRP-Marketing`

## File share for a group

```powershell
$n = 'Marketing'
New-Item "C:\Shares\$n" -ItemType Directory -Force | Out-Null
New-SmbShare -Name $n -Path "C:\Shares\$n" -ChangeAccess "JARVIS\GRP-$n" -FullAccess 'JARVIS\Domain Admins' | Out-Null
icacls "C:\Shares\$n" /inheritance:r /grant:r 'SYSTEM:(OI)(CI)F' 'Administrators:(OI)(CI)F' "JARVIS\GRP-$($n):(OI)(CI)M"
```
Check: `Get-SmbShareAccess $n` and `icacls C:\Shares\$n`. Then add `Marketing` to the `for` list in `NETLOGON\map-drives.bat` so members get `S:`.

## Group Policy

**New GPO with a registry setting, linked to an OU**
```powershell
$g = 'Jarvis-Example'
New-GPO -Name $g | New-GPLink -Target "OU=Users,OU=Jarvis,$d" | Out-Null
Set-GPRegistryValue -Name $g -Key 'HKCU\Software\Policies\...' -ValueName 'Name' -Type String -Value '1'
```
Check on the DC: `(Get-GPInheritance -Target "OU=Users,OU=Jarvis,$d").GpoLinks`
Check on a client, as the affected user, in a normal (not elevated) prompt: `gpupdate /force` then `gpresult /r /scope user` and look under *Applied Group Policy Objects*.

Useful examples:
- Block USB storage (computer policy, link to the Computers OU): key `HKLM\SYSTEM\CurrentControlSet\Services\USBSTOR`, value `Start`, DWord `4`.
- Password policy is domain-wide: `Set-ADDefaultDomainPasswordPolicy -Identity jarvis.lab -MinPasswordLength 12 -LockoutThreshold 5`; check with `Get-ADDefaultDomainPasswordPolicy`.

## DHCP and DNS

```powershell
Add-DhcpServerv4Reservation -ScopeId 192.168.136.0 -IPAddress 192.168.136.60 -ClientId '00-50-56-xx-xx-xx' -Name 'CL02'
Add-DnsServerResourceRecordA -ZoneName 'jarvis.lab' -Name 'files' -IPv4Address 192.168.136.10
```
Check: `Get-DhcpServerv4Lease -ScopeId 192.168.136.0`, `Get-DhcpServerv4Reservation -ScopeId 192.168.136.0`, `Resolve-DnsName files.jarvis.lab`

## Joining a computer

GUI (works without copy/paste): Win+R, `sysdm.cpl`, **Change...**, computer name, **Domain** `jarvis.lab`, credentials `JARVIS\Administrator`, restart.
PowerShell, on the client as local admin: `Add-Computer -DomainName jarvis.lab -NewName CL02 -Credential JARVIS\Administrator -Restart`
Check on the DC: `Get-ADComputer -Filter * | Select-Object Name, DistinguishedName`

## Troubleshooting

Work from the bottom of the stack up; most "AD is broken" problems are DNS.

| Symptom | Check | Usual fix |
|---|---|---|
| Client has 169.254.x.x or a `.128+` address | `ipconfig /all` on the client: DHCP Server should be the DC | DC01 is off, the scope is inactive, or VMware DHCP was re-enabled on VMnet8 |
| "An Active Directory Domain Controller could not be contacted" on join | `Resolve-DnsName jarvis.lab` on the client | Client DNS must point to the DC only, not to the router or 8.8.8.8 |
| Logon script drives missing | `net use` as the user; `Get-ADUser user -Properties ScriptPath`; is the user in the right `GRP-*`? | Set `ScriptPath`, fix group membership, sign out and back in |
| GPO not applied | `gpresult /r /scope user` (or `/scope computer`) | Wrong OU link (user policy linked to a computers OU or vice versa), security filtering, or `gpupdate /force` not yet run |
| Access denied on a share the user should reach | `whoami /groups` on the client | New group membership needs a sign-out/sign-in to take effect |
| Two DCs disagree | `repadmin /replsummary`, `dcdiag /q` | Time sync, DNS pointing, or a DC that was offline too long |
