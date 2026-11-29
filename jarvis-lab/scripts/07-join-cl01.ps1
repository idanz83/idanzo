# Jarvis Lab - Step 7: join the Windows 11 client to jarvis.lab
# Run on the Windows 11 VM in an Administrator PowerShell (local user labadmin).
# Asks for the JARVIS\Administrator password, renames the PC to CL01, joins the domain and restarts.
$ErrorActionPreference = 'Stop'

# 1. The client must have an address from DC01's DHCP scope and use DC01 as DNS
Get-NetIPConfiguration | Where-Object IPv4DefaultGateway | ForEach-Object {
    "IP:  $($_.IPv4Address.IPAddress)  GW: $($_.IPv4DefaultGateway.NextHop)  DNS: $($_.DNSServer.ServerAddresses -join ', ')"
}

# 2. The domain must resolve through DC01
Resolve-DnsName jarvis.lab -Type A | Select-Object Name, IPAddress

# 3. Join
$cred = Get-Credential -UserName 'JARVIS\Administrator' -Message 'Domain admin password'
Add-Computer -DomainName 'jarvis.lab' -NewName 'CL01' -Credential $cred -Restart -Force
