# Jarvis Lab - Step 6: drive mapping logon script + screen-lock GPO (run on DC01 as JARVIS\Administrator)
$ErrorActionPreference = 'Stop'
$domainDN = (Get-ADDomain).DistinguishedName
$usersOU  = "OU=Users,OU=Jarvis,$domainDN"

# Logon script: P: = Public, S: = the user's department share
@'
@echo off
net use P: \\DC01\Public /persistent:no >nul 2>&1
for %%D in (IT HR Finance Sales) do (
  whoami /groups | find /i "GRP-%%D" >nul && net use S: \\DC01\%%D /persistent:no >nul 2>&1
)
'@ | Set-Content -Path '\\jarvis.lab\NETLOGON\map-drives.bat' -Encoding ASCII

Get-ADUser -Filter * -SearchBase $usersOU | Set-ADUser -ScriptPath 'map-drives.bat'

# GPO: password-protected screen saver after 10 minutes, linked to Jarvis\Users
$gpo = 'Jarvis-Users-ScreenLock'
$key = 'HKCU\Software\Policies\Microsoft\Windows\Control Panel\Desktop'
New-GPO -Name $gpo | New-GPLink -Target $usersOU | Out-Null
Set-GPRegistryValue -Name $gpo -Key $key -ValueName 'ScreenSaveActive'    -Type String -Value '1'   | Out-Null
Set-GPRegistryValue -Name $gpo -Key $key -ValueName 'ScreenSaverIsSecure' -Type String -Value '1'   | Out-Null
Set-GPRegistryValue -Name $gpo -Key $key -ValueName 'ScreenSaveTimeOut'   -Type String -Value '600' | Out-Null

(Get-GPInheritance -Target $usersOU).GpoLinks | Select-Object DisplayName, Enabled
