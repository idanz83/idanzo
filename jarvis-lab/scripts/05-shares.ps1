# Jarvis Lab - Step 5: department file shares on DC01 (run as JARVIS\Administrator)
# Share access: department group = Change, Domain Admins = Full. Public: Domain Users = Change.
# NTFS: inheritance removed; SYSTEM + Administrators = Full, department group (or Domain Users) = Modify.
$ErrorActionPreference = 'Stop'
$depts = 'IT','HR','Finance','Sales'

($depts + 'Public') | ForEach-Object { New-Item -Path "C:\Shares\$_" -ItemType Directory -Force | Out-Null }

$depts | ForEach-Object {
    New-SmbShare -Name $_ -Path "C:\Shares\$_" -ChangeAccess "JARVIS\GRP-$_" -FullAccess 'JARVIS\Domain Admins' | Out-Null
    icacls "C:\Shares\$_" /inheritance:r /grant:r 'SYSTEM:(OI)(CI)F' 'Administrators:(OI)(CI)F' "JARVIS\GRP-$($_):(OI)(CI)M"
}
New-SmbShare -Name 'Public' -Path 'C:\Shares\Public' -ChangeAccess 'JARVIS\Domain Users' -FullAccess 'JARVIS\Domain Admins' | Out-Null
icacls 'C:\Shares\Public' /inheritance:r /grant:r 'SYSTEM:(OI)(CI)F' 'Administrators:(OI)(CI)F' 'JARVIS\Domain Users:(OI)(CI)M'

Get-SmbShare | Where-Object Path -like 'C:\Shares\*' | Select-Object Name, Path
