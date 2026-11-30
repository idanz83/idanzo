# Question bank

Levels: **B** basic (helpdesk), **M** medium (junior sysadmin), **A** advanced (sysadmin). Each entry: the question, the points a good answer covers, and a lab hook (only use the hook if the README shows that part as done).

## Contents
- Active Directory
- DNS
- DHCP
- Group Policy
- Permissions and file shares
- Networking basics
- Windows client and helpdesk
- Troubleshooting scenarios
- Behavioral / "tell me about"

## Active Directory

- **B** What is Active Directory and why do companies use it?
  Points: central directory of users, computers, groups; single sign-on; central management and policy; authentication (Kerberos).
  Lab: built `jarvis.lab` on DC01 with 8 users in 4 departments.
- **B** What is a Domain Controller?
  Points: server running AD DS that stores the directory and authenticates logons; usually also DNS; organizations run at least two.
  Lab: DC01; DC02 planned for redundancy.
- **B** What is an OU, and how is it different from a group?
  Points: OU = container for organizing objects and linking GPOs and delegating admin; group = collection used to grant permissions or distribute email; a user is in one OU but can be in many groups.
  Lab: OUs per department under `OU=Jarvis`, plus `GRP-*` groups for share access.
- **M** Security group vs distribution group; global vs domain local vs universal.
  Points: security groups can get permissions; distribution only for email. Global = members from own domain, used for people by role; domain local = used on resources; universal = forest-wide. AGDLP.
  Lab: department groups are global security groups.
- **M** What happens when a user logs on to a domain computer?
  Points: client finds a DC through DNS (SRV records), Kerberos authentication, gets a ticket, computer and user GPOs apply, logon script runs, drives map.
  Lab: dlevi logon on CL01 - password change, P: and S: mapped, GPO applied.
- **M** What are FSMO roles? Name some.
  Points: single-master operations; PDC Emulator (time, password changes), RID Master, Infrastructure Master, Schema Master, Domain Naming Master.
  Lab: `Get-ADDomain` shows DC01 as PDCEmulator.
- **A** How does AD replication work and how do you check it?
  Points: multi-master, sites, KCC; check with `repadmin /replsummary`, `repadmin /showrepl`, `dcdiag`.
  Lab: planned with DC02.

## DNS

- **B** What does DNS do?
  Points: translates names to IP addresses; AD depends on it to find domain controllers.
- **M** Why must domain clients use the DC as their DNS server and not 8.8.8.8?
  Points: public DNS doesn't know the internal domain or its SRV records, so the client can't find a DC; DC forwards external queries.
  Lab: DHCP gives clients DNS 192.168.136.10; `Resolve-DnsName jarvis.lab` worked on CL01.
- **M** What are A, CNAME, MX, SRV and PTR records?
  Points: A name-to-IPv4; CNAME alias; MX mail server; SRV service location (used by AD); PTR reverse lookup.
- **B** Commands to troubleshoot DNS?
  Points: `nslookup`, `Resolve-DnsName`, `ipconfig /flushdns`, `ipconfig /all` to see which DNS server is used.

## DHCP

- **B** What is DHCP and what does a client get from it?
  Points: automatic IP address, subnet mask, default gateway, DNS servers, domain name, lease time.
  Lab: scope `Jarvis-LAN` .50-.120 with router and DNS options; CL01 got .50.
- **B** Explain DORA.
  Points: Discover, Offer, Request, Acknowledge.
- **M** Why must a DHCP server be authorized in AD?
  Points: prevents rogue DHCP servers in the domain from handing out wrong settings.
  Lab: `Add-DhcpServerInDC`.
- **M** What happens with two DHCP servers on the same network?
  Points: clients take whichever answers first, may get wrong gateway/DNS and fail to join or find the domain.
  Lab: disabled VMware's DHCP on VMnet8 for exactly this reason.
- **B** A PC has a 169.254.x.x address. What does it mean?
  Points: APIPA, no DHCP response; check cable/network, DHCP server up, scope not full.
- **M** What is a DHCP reservation?
  Points: fixed address for a specific MAC, managed centrally; used for printers and servers.

## Group Policy

- **B** What is a GPO? Give examples.
  Points: centrally applied settings for users or computers; password policy, screen lock, drive maps, software, USB blocking.
  Lab: `Jarvis-Users-ScreenLock`.
- **M** In what order are GPOs applied?
  Points: LSDOU - Local, Site, Domain, OU; later wins; Enforced and Block Inheritance change that.
- **M** User vs computer configuration - what's the difference and where do you link each?
  Points: user settings follow the user and apply from the OU the user is in; computer settings apply from the computer's OU.
  Lab: screen lock is a user setting linked to the Users OU.
- **B** How do you check which policies applied and force an update?
  Points: `gpresult /r` (or `/h report.html`), `gpupdate /force`, Resultant Set of Policy.
  Lab: verified with `gpresult /r /scope user` on CL01 as dlevi.
- **A** A GPO isn't applying. What do you check?
  Points: linked to the right OU, user/computer in that OU, security filtering, WMI filter, link enabled, replication/SYSVOL, `gpresult`, event logs.

## Permissions and file shares

- **B** Share permissions vs NTFS permissions?
  Points: share permissions apply only over the network; NTFS applies locally and over the network; effective access over the network is the most restrictive of the two.
  Lab: department shares with both share and NTFS permissions.
- **M** Why grant permissions to groups instead of users?
  Points: easier to manage and audit; onboarding/offboarding by group membership; AGDLP.
  Lab: GRP-IT etc. own their department share.
- **M** What does disabling inheritance do on a folder?
  Points: stops permissions flowing from the parent so you can restrict the folder; you choose to copy or remove inherited entries.
  Lab: `icacls /inheritance:r` on each department folder.
- **B** How do you map a network drive for many users?
  Points: GPO drive maps (Group Policy Preferences) or logon script; `net use` manually.
  Lab: `map-drives.bat` in NETLOGON, P: and S: by group.

## Networking basics

- **B** IP address, subnet mask, default gateway - explain each.
  Lab: DC01 192.168.136.10/24, gateway .2.
- **B** What is NAT?
  Points: many private addresses share one public address; VMware NAT does the same for the lab VMs.
- **B** Difference between TCP and UDP; give a port example for each.
  Points: TCP reliable/connection (HTTPS 443, RDP 3389, SMB 445); UDP fast/connectionless (DNS 53, DHCP 67/68).
- **M** Ports AD uses?
  Points: DNS 53, Kerberos 88, LDAP 389, SMB 445, LDAPS 636, Global Catalog 3268.

## Windows client and helpdesk

- **B** A user forgot their password / is locked out. What do you do?
  Points: verify identity, unlock and/or reset, require change at next logon, check why it locked (old password on phone, mapped drive).
  Lab: users created with change-at-logon.
- **B** How do you join a computer to a domain, and what has to be true first?
  Points: DNS pointing to the DC, network reachability, admin credentials, unique name; System Properties or `Add-Computer`; restart.
  Lab: CL01 joined via `sysdm.cpl` after checking DHCP and DNS.
- **B** A user has no internet. Walk me through your steps.
  Points: physical/link, `ipconfig` (APIPA?), ping gateway, ping an IP outside, DNS resolution, proxy/browser.
- **M** Why might a new group membership not work immediately?
  Points: group membership is in the Kerberos ticket created at logon; user must sign out and in (or `klist purge`).

## Troubleshooting scenarios

For mode 3. Reveal results only as the user asks to check them.

1. **"I can't log in to my computer - 'The trust relationship failed'"**. Cause: computer account password out of sync (restored snapshot). Fix: rejoin or `Test-ComputerSecureChannel -Repair`.
2. **New PC can't join the domain: "domain controller could not be contacted"**. Checks: `ipconfig /all` shows DNS 8.8.8.8 because it got an address from the wrong DHCP. Fix: point DNS to the DC / remove the rogue DHCP.
3. **HR user sees `S:` but gets Access denied on files**. Checks: share permission fine, NTFS on a subfolder was broken by someone. Fix: restore NTFS for GRP-HR.
4. **Screen-lock policy doesn't apply to one user**. Checks: `gpresult` shows the user is in a different OU (created in the default Users container). Fix: move the user to the right OU.
5. **Everyone lost their mapped drives this morning**. Checks: DC01 reachable? Share exists? Logon script path in NETLOGON? Cause: the file server was rebooting / NETLOGON script edited.

## Behavioral / "tell me about"

- **Tell me about a technical problem you solved.**
  Build a short STAR story (Situation, Task, Action, Result) from the lab troubleshooting log, for example:
  - Windows 11 refused to install (TPM 2.0). Found that VMware needs the VM encrypted before it can add a vTPM; enabled TPM-only encryption, UEFI, Secure Boot, added the TPM, install succeeded.
  - A hand-written VM config wouldn't boot (hardware version, then PCI slots). Instead of patching endlessly, recreated the VM with the wizard - faster and reliable.
  - Two DHCP servers on one network: disabled VMware's so clients get the DC as DNS and can join the domain.
- **Why do you want to work in IT? / Why this role?** Help the user connect it honestly to building the lab on their own time.
- **What would you do if you don't know the answer to a ticket?** Points: reproduce, check documentation/logs, search, escalate with what you tried, document the fix.
