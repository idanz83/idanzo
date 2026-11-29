# Jarvis Lab

Home enterprise lab on VMware Workstation.

## Plan

| Item | Value |
|---|---|
| Domain | `jarvis.lab` (NetBIOS `JARVIS`) |
| DC01 | Windows Server 2022 Standard (Desktop Experience), 4 GB RAM, 2 vCPU, 60 GB |
| DC01 IP | `<NAT subnet>.10`, gateway = VMware NAT gateway (written to `C:\jarvis-lab-network.txt` on DC01) |
| DC01 IP (actual) | `192.168.136.10/24`, gateway `192.168.136.2` |
| Network | VMware NAT (VMnet8) |

## Steps

1. Create DC01 with the VMware New Virtual Machine wizard and install Windows Server 2022.
   The original hand-written `DC01.vmx` would not start (unsupported hardware version, then broken PCI slot layout), so it was replaced with a wizard-created VM.
2. Install VMware Tools (VM > Install VMware Tools) so copy/paste works.
3. Run `scripts/01-prepare-dc01.ps1` in an Administrator PowerShell on DC01: fixed IP, AD DS role, rename to DC01, restart.
4. Run `scripts/02-promote-dc01.ps1`: creates the `jarvis.lab` forest with DNS, restarts.
5. Run `scripts/03-ous-users-groups.ps1` as `JARVIS\Administrator`: OU tree under `OU=Jarvis`, `GRP-<Dept>` groups, 8 sample users (initial password `Welcome!2026`, must change at logon), new computers redirected to `Jarvis\Computers`.
6. Run `scripts/04-dhcp.ps1`: DHCP authorized in AD, scope `Jarvis-LAN` 192.168.136.50-120 (router .2, DNS .10, domain jarvis.lab). Then disable the VMware DHCP service on VMnet8.
7. Run `scripts/05-shares.ps1`: `\\DC01\IT`, `HR`, `Finance`, `Sales` (department group only) and `\\DC01\Public` (all domain users), with matching NTFS permissions.
8. Run `scripts/06-drives-gpo.ps1`: `NETLOGON\map-drives.bat` (P: Public, S: department) set as every user's logon script, and GPO `Jarvis-Users-ScreenLock` (locked screen saver after 10 min) linked to `Jarvis\Users`.
9. Next: Windows 11 Enterprise client CL01, join jarvis.lab, verify DHCP, drives and GPO.

## Status

- [x] DC01 VM recreated, Windows Server 2022 installed
- [x] VMware Tools
- [x] Step 1 - prepare
- [x] Step 2 - promote to DC (verified: jarvis.lab / JARVIS / DC01.jarvis.lab)
- [x] Step 3 - OUs, groups, users (run step by step, 8 users verified)
- [x] Step 4 - DHCP (scope active, VMnet8 DHCP disabled)
- [x] Step 5 - shares (5 shares, NTFS verified on IT)
- [x] Step 6 - drive mapping / GPO (configured; verify from client)
- [ ] Step 7 - Windows 11 client join
