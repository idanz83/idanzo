# Jarvis Lab - Step 8: verify the client end to end
# Sign in to CL01 as a department user (for example JARVIS\dlevi, initial password Welcome!2026,
# change it when asked), open a normal PowerShell and run this.

"User:      $(whoami)"
"Computer:  $env:COMPUTERNAME  Domain: $((Get-CimInstance Win32_ComputerSystem).Domain)"
"Logon DC:  $env:LOGONSERVER"

# Drive mapping from NETLOGON\map-drives.bat: expect P: = \\DC01\Public, S: = \\DC01\<department>
net use

# GPO: expect Jarvis-Users-ScreenLock under "Applied Group Policy Objects"
gpresult /r /scope user

# Screen lock values written by the GPO
Get-ItemProperty 'HKCU:\Software\Policies\Microsoft\Windows\Control Panel\Desktop' -ErrorAction SilentlyContinue |
    Select-Object ScreenSaveActive, ScreenSaverIsSecure, ScreenSaveTimeOut
