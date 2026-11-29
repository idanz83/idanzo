# Jarvis Lab - סיכום בעברית

מעבדת רשת ארגונית ביתית על VMware Workstation: דומיין Active Directory עם DNS ו-DHCP, מבנה OU וקבוצות, שיתופי קבצים עם הרשאות, סקריפט כניסה, Group Policy, ומחשב Windows 11 שמצטרף לדומיין. כל שלב הוא סקריפט PowerShell, כך שאפשר לבנות את המעבדה מחדש.

## מה נבנה

- **DC01** - Windows Server 2022, כתובת `192.168.136.10`, שרת הדומיין `jarvis.lab` (AD DS + DNS + DHCP + שיתופים)
- **CL01** - Windows 11 Enterprise, קיבל כתובת `192.168.136.50` מ-DC01 והצטרף לדומיין
- **מבנה:** `OU=Jarvis` ← `Users` (IT, HR, Finance, Sales), `Groups`, `Computers`
- **קבוצות:** `GRP-IT`, `GRP-HR`, `GRP-Finance`, `GRP-Sales`
- **8 משתמשים**, שניים בכל מחלקה, סיסמה ראשונית שחייבים להחליף בכניסה הראשונה
- **DHCP:** טווח `192.168.136.50-120`, DNS = DC01. ה-DHCP של VMware כובה.
- **שיתופים:** תיקייה לכל מחלקה (רק הקבוצה שלה) + `Public` לכולם, הרשאות שיתוף והרשאות NTFS
- **כוננים:** `P:` ציבורי, `S:` המחלקה - נוצרים אוטומטית בכניסה
- **GPO:** נעילת מסך עם סיסמה אחרי 10 דקות

## סדר הסקריפטים

| # | סקריפט | איפה | מה עושה |
|---|---|---|---|
| 1 | `01-prepare-dc01.ps1` | DC01 | IP קבוע, תפקיד AD DS, שם DC01 |
| 2 | `02-promote-dc01.ps1` | DC01 | יצירת הדומיין jarvis.lab |
| 3 | `03-ous-users-groups.ps1` | DC01 | תיקיות, קבוצות, משתמשים |
| 4 | `04-dhcp.ps1` | DC01 | DHCP |
| 5 | `05-shares.ps1` | DC01 | שיתופים והרשאות |
| 6 | `06-drives-gpo.ps1` | DC01 | מיפוי כוננים ו-GPO |
| 7 | `07-join-cl01.ps1` | CL01 | בדיקת רשת והצטרפות לדומיין |
| 8 | `08-verify-cl01.ps1` | CL01 | בדיקה כמשתמש: כוננים ו-GPO |

שלבים 1-6 הורצו ונבדקו. CL01 צורף לדומיין דרך `sysdm.cpl`. כניסה כ-`JARVIS\dlevi` עבדה: החלפת סיסמה בכניסה ראשונה, וכוננים `P:` ו-`S:` (IT) הופיעו לבד. גם ה-GPO של נעילת המסך הגיע ל-CL01: `gpresult /r /scope user` מציג את `Jarvis-Users-ScreenLock`. המעבדה עובדת מקצה לקצה.

## תקלות שנפתרו בדרך

- קובץ `DC01.vmx` שנכתב ידנית לא עלה (גרסת חומרה, ואחר כך PCI) - המכונה נוצרה מחדש דרך האשף של VMware.
- Windows 11 דרש TPM - הופעלה הצפנה (רק קבצי TPM), UEFI + Secure Boot, ונוסף Trusted Platform Module.
- שני שרתי DHCP באותה רשת - כובה ה-DHCP של VMware ב-VMnet8.

הפירוט המלא באנגלית: [README.md](README.md)
