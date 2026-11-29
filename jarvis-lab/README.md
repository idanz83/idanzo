# Jarvis Lab

A small enterprise Windows network built at home on VMware Workstation: an Active Directory domain with DNS, DHCP, an OU and group model, permission-controlled file shares, logon scripts, Group Policy and a domain-joined Windows 11 client. Each step is a PowerShell script, so the lab can be rebuilt from scratch.

> Hebrew summary: [README.he.md](README.he.md)

## Architecture

```mermaid
flowchart LR
    Internet((Internet)) --- NAT[VMware NAT<br/>VMnet8 gateway<br/>192.168.136.2]
    NAT --- DC01
    NAT --- CL01
    subgraph LAN["192.168.136.0/24 - jarvis.lab"]
        DC01["DC01<br/>Windows Server 2022<br/>192.168.136.10<br/>AD DS - DNS - DHCP - File shares"]
        CL01["CL01<br/>Windows 11 Enterprise<br/>DHCP .50-.120"]
    end
    CL01 -- "DNS, Kerberos, GPO, SMB" --> DC01
```

| Item | Value |
|---|---|
| Domain | `jarvis.lab` (NetBIOS `JARVIS`), forest root, DNS integrated |
| DC01 | Windows Server 2022 Standard (Desktop Experience), 4 GB RAM, 2 vCPU, 60 GB, `192.168.136.10/24` |
| CL01 | Windows 11 Enterprise, 4 GB RAM, 2 vCPU, 64 GB, UEFI + Secure Boot + vTPM |
| Network | VMware NAT (VMnet8), gateway `192.168.136.2`; VMware's own DHCP disabled so DC01 is the only DHCP server |

## Directory design

```
jarvis.lab
└── OU=Jarvis
    ├── OU=Users
    │   ├── OU=IT        dlevi, ycohen
    │   ├── OU=HR        nmizrahi, aperetz
    │   ├── OU=Finance   mbiton, efriedman
    │   └── OU=Sales     sazulay, okatz
    ├── OU=Groups        GRP-IT, GRP-HR, GRP-Finance, GRP-Sales  (global security)
    └── OU=Computers     default location for newly joined computers (redircmp)
```

Access follows the AGDLP-style idea of granting rights to groups, never to individual users:

| Share | Share permission | NTFS permission | Mapped as |
|---|---|---|---|
| `\\DC01\IT`, `HR`, `Finance`, `Sales` | department group: Change; Domain Admins: Full | inheritance removed; department group: Modify; SYSTEM, Administrators: Full | `S:` for members of that department |
| `\\DC01\Public` | Domain Users: Change; Domain Admins: Full | Domain Users: Modify; SYSTEM, Administrators: Full | `P:` for everyone |

Group Policy: `Jarvis-Users-ScreenLock`, linked to `OU=Users,OU=Jarvis`, enforces a password-protected screen saver after 10 minutes.

## Build steps

| # | Script | Runs on | What it does |
|---|---|---|---|
| 1 | [`01-prepare-dc01.ps1`](scripts/01-prepare-dc01.ps1) | DC01 | Fixed IP (`.10` in the NAT subnet), AD DS role, rename to DC01, restart |
| 2 | [`02-promote-dc01.ps1`](scripts/02-promote-dc01.ps1) | DC01 | New forest `jarvis.lab` with DNS |
| 3 | [`03-ous-users-groups.ps1`](scripts/03-ous-users-groups.ps1) | DC01 | OU tree, department groups, 8 users, computer redirect |
| 4 | [`04-dhcp.ps1`](scripts/04-dhcp.ps1) | DC01 | DHCP role, AD authorization, scope `.50-.120` with router, DNS and domain options |
| 5 | [`05-shares.ps1`](scripts/05-shares.ps1) | DC01 | Department and public shares with share + NTFS permissions |
| 6 | [`06-drives-gpo.ps1`](scripts/06-drives-gpo.ps1) | DC01 | `NETLOGON\map-drives.bat` logon script (P:, S:) and the screen-lock GPO |
| 7 | [`07-join-cl01.ps1`](scripts/07-join-cl01.ps1) | CL01 | Checks DHCP lease and DNS, renames to CL01, joins `jarvis.lab` |
| 8 | [`08-verify-cl01.ps1`](scripts/08-verify-cl01.ps1) | CL01 | As a domain user: logon server, mapped drives, applied GPO |

Manual steps outside the scripts: create the VMs with the VMware wizard, install the OS and VMware Tools, and untick *Use local DHCP service* for VMnet8 in VMware's Virtual Network Editor after step 4.

Steps 1-6 were run on DC01 one command block at a time and each result was checked (domain, OUs, groups, users, DHCP scope, shares, NTFS ACL, GPO link). CL01 was joined through the GUI (`sysdm.cpl`, the equivalent of step 7) because copy/paste into the VM was not working; the step 7 checks (DHCP lease, DNS) were run by hand.

## Status

- [x] DC01 installed, VMware Tools
- [x] Fixed IP and AD DS role
- [x] Forest `jarvis.lab` (verified: `DNSRoot jarvis.lab`, `PDCEmulator DC01.jarvis.lab`)
- [x] OUs, groups, 8 users
- [x] DHCP scope active, VMware DHCP on VMnet8 disabled
- [x] 5 shares with NTFS permissions
- [x] Drive mapping logon script, screen-lock GPO linked
- [x] CL01 installed (Windows 11 Enterprise, vTPM, UEFI + Secure Boot)
- [x] CL01 got `192.168.136.50` from DC01's DHCP scope; `jarvis.lab` resolves
- [x] CL01 joined to `jarvis.lab`
- [x] Signed in as `JARVIS\dlevi` (IT): forced password change at first logon, `P:` = `\\DC01\Public` and `S:` = `\\DC01\IT` mapped automatically
- [x] Screen-lock GPO confirmed on CL01: `gpresult /r /scope user` as dlevi lists `Jarvis-Users-ScreenLock` under Applied Group Policy Objects

## Troubleshooting log

Problems hit while building the lab and how they were fixed:

| Symptom | Cause | Fix |
|---|---|---|
| VMware: *configuration file was created by a VMware product that is incompatible with this version* | Hand-written `DC01.vmx` declared a newer `virtualHW.version` than the installed Workstation supports | Lowered `virtualHW.version` |
| *No PCIe slot available for SCSI0 / Unable to allocate a PCI SCSI adapter* | The hand-written `.vmx` had no valid PCI bridge layout | Recreated the VM with the New Virtual Machine wizard instead of patching the file |
| VM opens the EFI Boot Manager instead of setup | The *Press any key to boot from CD/DVD* prompt timed out | Choose *EFI VMware Virtual SATA CDROM Drive* and press a key at the prompt |
| Windows 11 setup: *This PC doesn't currently meet Windows 11 system requirements - TPM 2.0* | No virtual TPM; adding one was greyed out because the VM was not encrypted | Options > Access Control > Encrypt (only TPM files), UEFI + Secure Boot, then Add > Trusted Platform Module |
| A second DHCP server on the same subnet | VMware NAT runs its own DHCP on VMnet8 | Disabled it in the Virtual Network Editor so clients get DC01 as DNS |

## Credentials

Lab-only passwords live in the build notes, not in the scripts, except the shared initial user password `Welcome!2026`, which every user must change at first logon. Never reuse lab passwords anywhere real.

## Not in this repository

ISO images and VM disk/config files (`*.iso`, `*.vmdk`, `*.vmx`, `*.nvram`, ...). They are large, licensed, and the encrypted VM files are machine-specific; see `.gitignore`.

## Next session

1. Take VMware snapshots of DC01 and CL01 named `Baseline - lab working` (VM > Snapshot > Take Snapshot).
2. Negative permission test: sign in to CL01 as `JARVIS\nmizrahi` (HR). Expect `S:` = `\\DC01\HR`, and opening `\\DC01\IT` must give *Access denied*.
3. Build DC02: a second domain controller for `jarvis.lab` (fixed IP, AD DS, promote as additional DC, check replication with `repadmin /replsummary`).
4. Later: more GPOs (USB storage block, corporate wallpaper, password policy), upload the original lab scripts and summaries from the PC for review.
