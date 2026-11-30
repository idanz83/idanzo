---
name: jarvis-lab
description: Context and working method for Jarvis Lab, the user's home Active Directory lab on VMware Workstation (domain jarvis.lab, DC01 = Windows Server 2022 at 192.168.136.10, CL01 = Windows 11 Enterprise). Use this skill whenever the user mentions Jarvis Lab, DC01, DC02, CL01, jarvis.lab, the lab VMs, VMware snapshots of the lab, "continue the lab", "next step in the lab", or asks to add users, shares, GPOs, servers or clients to their home lab, even if they don't name the lab explicitly.
---

# Jarvis Lab

A home enterprise Windows lab built on VMware Workstation and documented in the `jarvis-lab/` folder of the GitHub repo `idanz83/idanzo`. Read `jarvis-lab/README.md` first when the repo is available: its **Status** and **Next session** sections are the source of truth for where the lab is. If they disagree with this skill, trust the README, because it is updated after every verified step.

## Current state (as of the last session)

| Item | Value |
|---|---|
| Domain | `jarvis.lab`, NetBIOS `JARVIS` |
| DC01 | Windows Server 2022 Standard (Desktop Experience), `192.168.136.10/24`, gateway `192.168.136.2`; AD DS, DNS, DHCP, file shares |
| CL01 | Windows 11 Enterprise (vTPM, UEFI, Secure Boot), DHCP lease from DC01, joined to the domain |
| Network | VMware NAT (VMnet8). VMware's own DHCP on VMnet8 is **disabled**: DC01 is the only DHCP server, so DC01 must be on for other VMs to get an address |
| DHCP scope | `Jarvis-LAN` 192.168.136.50-120, router .2, DNS .10, domain jarvis.lab |
| OUs | `OU=Jarvis` > `Users` (IT, HR, Finance, Sales), `Groups`, `Computers` (redircmp target) |
| Groups | `GRP-IT`, `GRP-HR`, `GRP-Finance`, `GRP-Sales` (global security) |
| Users | dlevi, ycohen (IT); nmizrahi, aperetz (HR); mbiton, efriedman (Finance); sazulay, okatz (Sales). Initial password `Welcome!2026`, change at logon |
| Shares | `\\DC01\IT`, `HR`, `Finance`, `Sales` (department group only), `\\DC01\Public` (Domain Users); NTFS matches |
| Logon script | `NETLOGON\map-drives.bat`: `P:` Public, `S:` department |
| GPO | `Jarvis-Users-ScreenLock` on `OU=Users,OU=Jarvis` (locked screen saver after 10 min), verified on CL01 |
| VM files | `C:\Users\idanz\Documents\AI-Projects\jarvis\career\lab\vms\` (DC01, CL01) |

Lab passwords are not stored in the repo. Ask the user if you need one; don't invent or "remember" one.

## Planned next steps

1. VMware snapshots of DC01 and CL01 named `Baseline - lab working`.
2. Negative permission test: sign in to CL01 as `JARVIS\nmizrahi` (HR); `S:` must be HR and `\\DC01\IT` must give Access denied.
3. DC02: second domain controller (fixed IP, AD DS, promote as additional DC, `repadmin /replsummary`).
4. More GPOs (USB storage block, wallpaper, password policy).

## How to work on the lab

The cloud session usually cannot reach the user's PC, so the user is your hands. That changes how to work:

- **Say which machine.** Every command block must say where it runs: the host PC, DC01, or CL01, and as which user (`JARVIS\Administrator`, `labadmin`, a department user). Running on the wrong machine was the most common mistake.
- **One small step, then wait.** Give one command block, say what output to expect, and ask for a screenshot. Only move on after seeing the result. Big multi-part blocks overwhelmed the user.
- **Expect no copy/paste into or out of VMs.** Prefer GUI routes (`sysdm.cpl`, Server Manager, Virtual Network Editor) or very short commands the user can type. When a command must be typed, spell it out piece by piece with the spaces called out.
- **Results come as screenshots.** Read them carefully: a missing new prompt line means the command did not finish; `^C` means it was cancelled.
- **Verify, then record.** After a step is confirmed, update `jarvis-lab/README.md` (Status), `README.he.md`, and the matching numbered script in `jarvis-lab/scripts/` so it reflects what was actually run. Mark anything not yet run as not run.
- **Scripts are numbered** `NN-description.ps1`; the next free number continues the sequence (09, 10, ...).

For the coaching style itself (Hebrew, pacing, wording), use the `step-by-step-coach` skill. For ready-made admin commands, use the `ad-admin-runbook` skill.

## Known pitfalls (already hit once)

- Hand-written `.vmx` files fail (`virtualHW.version`, PCI slots). Always create VMs with the VMware New Virtual Machine wizard.
- Missed "Press any key to boot from CD or DVD" lands in the EFI Boot Manager: choose *EFI VMware Virtual SATA CDROM Drive*, Enter, then press a key.
- Windows 11 needs a vTPM: Options > Access Control > Encrypt (only TPM files), Advanced > UEFI + Secure Boot, then Hardware > Add > Trusted Platform Module.
- Ctrl+Alt+Del inside a VM: VM > Send Ctrl+Alt+Del.
- A department user opening an elevated prompt is asked for admin credentials. That is correct; use a normal prompt (Win+R, `cmd`).
