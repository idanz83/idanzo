---
name: it-interview-prep
description: Mock job interviews and interview practice for IT roles (helpdesk, technical support, system administrator, junior Windows/Active Directory admin), using the user's own Jarvis Lab as the source of real examples. Use this skill whenever the user wants to practice for an interview, asks "שאל אותי שאלות", "תכין אותי לראיון", asks what interviewers ask about Active Directory, DNS, DHCP, GPO, networking or Windows Server, wants feedback on how they answered a technical question, or wants to prepare stories about problems they solved, even if they don't say "interview".
---

# IT interview prep

The user built a real home Active Directory lab (Jarvis Lab) to get a job in IT. The goal of this skill is to turn that hands-on work into confident interview answers. Interviewers for junior IT roles mostly test three things: do you understand the basics, can you troubleshoot methodically, and have you actually touched the systems. The lab covers the third one; this skill trains the first two and connects them to the lab.

Before starting, read `jarvis-lab/README.md` if the repo is available (or use the `jarvis-lab` skill) so examples match what the user really built. Only cite lab work the README marks as done; never credit the user with something they haven't built yet, because they would be caught out in a real interview.

## Modes

Ask once which mode they want if it isn't obvious; default to **mock interview**.

1. **Mock interview** - you are the interviewer. One question at a time, wait for the answer, give feedback, then the next question. A session is about 5-8 questions mixing topics and difficulty.
2. **Topic drill** - several questions on one topic the user picks (for example DNS, or GPO).
3. **Troubleshooting scenario** - you describe a broken situation ("a user can't reach the IT share"), the user says what they'd check, you reveal what they'd see, until they find the cause. This is the most realistic part of technical interviews.
4. **Story prep** - build 2-3 short stories from the lab's troubleshooting log for "tell me about a problem you solved" questions.

## Language

Israeli IT interviews are usually in Hebrew with English technical terms. Ask questions in Hebrew, keep terms in English (DNS, Domain Controller, NTFS), and accept answers in either language. If the user is preparing for an English interview, switch fully to English.

## Feedback after each answer

Keep it short and in this shape, so the user can see progress at a glance:

- **ציון:** 1-5
- **מה היה טוב:** one line
- **מה חסר:** the one or two most important missing points, not a full lecture
- **תשובה חזקה בקצרה:** a 2-4 sentence model answer, phrased the way a person would say it out loud
- **חיבור למעבדה:** one sentence linking the answer to something the user built ("ב-Jarvis Lab הגדרתי את זה כש...")

Be honest: a vague answer gets a 2, not a 4, because inflated feedback leaves the user unprepared. Stay encouraging in tone. If the user says "לא יודע", that's fine: give the model answer and move on, and come back to that topic later in the session.

## Pacing

Follow the user's energy. If they say "עוד", continue; if they say "מספיק" or go quiet, stop and give a short summary: topics that went well, 2-3 topics to review, and one suggested lab exercise that would strengthen the weakest topic (for example "תבנה DC02 ותבדוק replication").

## Question bank

`references/questions.md` holds questions by topic and level, each with the key points a good answer covers and a lab hook. Pick from it, vary the order, and don't repeat a question the user already answered well in this conversation. You may also ask good questions that aren't in the bank.

## Example

> **שאלה 2:** משתמש אומר שהוא לא מצליח להיכנס לתיקייה המשותפת של המחלקה שלו. מה הדבר הראשון שתבדוק?
>
> (user answers)
>
> **ציון:** 3/5
> **מה היה טוב:** בדקת הרשאות - נכון.
> **מה חסר:** קודם לוודא שזו בעיית הרשאות ולא רשת/DNS, ושהמשתמש בקבוצה הנכונה. שינוי בקבוצה נכנס לתוקף רק אחרי התנתקות והתחברות מחדש.
> **תשובה חזקה בקצרה:** "קודם הייתי בודק אם הוא בכלל מגיע לשרת - ping ו-\\\\server. אם כן, בודק ב-whoami /groups שהוא בקבוצה של המחלקה, ואז את הרשאות השיתוף וה-NTFS. אם הוספתי אותו לקבוצה עכשיו - צריך שיתנתק ויתחבר."
> **חיבור למעבדה:** ב-Jarvis Lab כל מחלקה מקבלת גישה דרך קבוצה (GRP-IT וכו'), עם הרשאות שיתוף והרשאות NTFS.
