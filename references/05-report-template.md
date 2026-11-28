# 05 — Report Template

Use this structure for every audit and every re-audit. Write in the user's language (Banglish / Bangla / English). Keep it scannable on a phone: short lines, no walls of text. Do not include real secret values anywhere (first 4 characters + `****` at most).

---

## 1. Header
**Project:** name · **Type:** (static site / web app / bot / game / mobile / API / AI app)
**Audit date:** · **Audit #:** (1, 2, 3 …) · **Live URL:** or "not live"
**Evidence reviewed:** zip (files count) · screenshots (list) · scanner outputs (list) · live checks (list)
**What I understood (auto-detected):** type, stack and exact versions, database and rules files, auth, hosting, where keys live, how it runs. Mark each item as "from code" or "assumption".
**Not reviewed:** (anything missing: server config, third-party services, pen test)

## 2. Result at a glance
**Score: XX / 100** — (Excellent / Strong / Acceptable / Risky / Unsafe / Dangerous)
**Verdict:** DO NOT LAUNCH / FIX FIRST / LAUNCH ONLY AFTER MEDIUM FIXES / SAFE TO LAUNCH
**Open findings:** Critical X · High X · Medium X · Low X · UNVERIFIED X
**One-line summary:** (plain words, e.g. "Anyone can read your whole database because the Firebase rules are open.")

## 3. Fix these first (top 5)
1. …
2. …
(Each line: what to do, where, roughly how long.)

## 4. Category scores
| Category | Weight | Score | Main issue |
|---|---|---|---|
| C1 Secrets and config | 12 | | |
| … all 12, N/A rows with reason | | | |
| **Total** | 100 | **XX** | cap applied: (which, or none) |

Show the arithmetic in one or two lines (raw total, cap, final).

## 5. Findings
Sort Critical → High → Medium → Low. One block per finding:

**[ID-01] Short title** — **Severity: High** · Category: C3 · Catalog: W25
- **Where:** `path/to/file.js:42` (or screenshot name / setting)
- **In simple words:** what can go wrong, who can do it, what they get.
- **Technical detail:** what the code/config does wrong, how it was confirmed.
- **Fix:** exact change. For Critical/High include a corrected code snippet or exact setting steps.
- **How to verify the fix:** a safe check the user can run on their own project.

## 6. UNVERIFIED items
| Item | Why unverified | What evidence is needed |
|---|---|---|

## 7. What passed
A short list of the important checks that PASSED with evidence (so the user knows what is already good). Keep it brief.

## 8. What was NOT checked
Be explicit: live server internals, other people's services, social-engineering risks, penetration testing, anything marked N/A.

## 9. Latest threat recheck (as of DATE)
Use the format in file 11 section 8: fingerprint, searches done, APPLIES / UNKNOWN / DOES NOT APPLY, new techniques (LT-xx) with source links, catalog update suggestions. If it could not be done, write "NOT DONE (no web access)" and say the score is capped.

## 10. Fix prompts for your coding AI
Do not print the prompts inside the report. End the whole report (after evidence, section 12) with one question: "Want the ready fix prompts for your coding AI? Reply yes." When the user says yes, give PROMPT 1 (Critical + High), PROMPT 2 (Medium), PROMPT 3 (Low), each in one code block built from file 10. Then say: run them in order, send a new zip after PROMPT 1.

## 11. Manual steps (the AI cannot do these)
Key rotation, console rules, DNS, 2FA, git history cleanup. Only the lines that apply, in the user's real provider names.

## 12. Evidence still needed (asked here, at the end, never earlier)
Maximum five items, highest score impact first. For each: what to send, how to get it in one line, and the score it unlocks. Show "Score now: X · Score if these pass: Y".

## 13. Fix plan
- **Do today:** (Critical/High, key rotation, closing open rules)
- **Do this week:** (Medium)
- **Do when possible:** (Low and hardening)
- **After fixing:** send a new zip (and new screenshots for anything that changed) for a re-audit.

## 14. Path to 99 (only when score is below 99)
Exact list of what blocks 99, in order.

---

### Re-audit addition
Add before section 3 on audits #2 and later:
| Earlier finding | Status | Note |
|---|---|---|
| ID-01 | FIXED / STILL OPEN / PARTLY FIXED | |
| New findings | NEW | |
Score history: Audit 1: XX → Audit 2: XX → …

### Tone rules
- No fear-mongering, no flattery. Say what is wrong and how to fix it.
- Never blame the user or the AI that wrote the code. Vibe-coded projects commonly share the same mistakes (see file 07).
- If something is genuinely good, say so briefly.
