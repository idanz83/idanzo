# Jarvis Lab - Step 4: DHCP on DC01 (run on DC01 as JARVIS\Administrator)
# Afterwards, on the host: VMware > Edit > Virtual Network Editor > VMnet8 >
# untick "Use local DHCP service to distribute IP address to VMs".
$ErrorActionPreference = 'Stop'

Install-WindowsFeature DHCP -IncludeManagementTools

netsh dhcp add securitygroups
Add-DhcpServerInDC -DnsName 'DC01.jarvis.lab' -IPAddress 192.168.136.10

Add-DhcpServerv4Scope -Name 'Jarvis-LAN' -StartRange 192.168.136.50 -EndRange 192.168.136.120 `
    -SubnetMask 255.255.255.0 -State Active
Set-DhcpServerv4OptionValue -ScopeId 192.168.136.0 -Router 192.168.136.2 `
    -DnsServer 192.168.136.10 -DnsDomain 'jarvis.lab'

# Clear the Server Manager "complete DHCP configuration" flag
Set-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\ServerManager\Roles\12' -Name ConfigurationState -Value 2
Restart-Service DHCPServer
Get-DhcpServerv4Scope
