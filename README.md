<p align="center">
  <img src="assets/banner.gif" alt="AUDIT99: upload, attack, score, fix. Animated letters built from small characters" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/license-MIT-3ddc84" alt="MIT license">
  <img src="https://img.shields.io/badge/attack%20checks-166-22d3ee" alt="166 attack checks">
  <img src="https://img.shields.io/badge/score-out%20of%20100%20(max%2099)-ff4d5e" alt="Score out of 100, maximum 99">
  <img src="https://img.shields.io/badge/works%20with-Claude%20%C2%B7%20Manus%20%C2%B7%20any%20AI-a78bfa" alt="Works with Claude, Manus and any AI">
</p>

<p align="center">
  <b>Upload your code. Audit99 attacks it the way a real hacker would, searches the internet for the newest attack techniques, and gives you a security score with every problem explained.</b><br>
  For vibe-coded and self-built websites, apps, Telegram bots, games, AI apps and APIs. English and বাংলা.
</p>

## What it looks like in your chat

| | |
|---|---|
| **You** | `/start` |
| **Audit99** | Choose your language: **1** English · **2** Bangla · **3** Others |
| **You** | `1`, then upload `my-app.zip` (zip, files or a folder). Nothing else is asked |
| **Audit99** | *Works on its own, as long as it takes:* profiles the project, scans, reads the code line by line, attacks it safely in a sandbox, runs 166 attack checks, searches the internet for new threats that touch your stack and rechecks |
| **Audit99** | **Score 42 / 100 · DO NOT LAUNCH.** Every problem in plain words with the fix, for example *open Firestore rules* and *SQL injection on /api/login*. Ends with one question: **Want the ready fix prompts for your coding AI? Reply yes.** |
| **You** | `yes` |
| **Audit99** | PROMPT 1 (Critical + High), PROMPT 2 (Medium), PROMPT 3 (Low), ready to paste |
| **You** | Upload the fixed code |
| **Audit99** | **Re-audit: 89 / 100.** Repeats until nothing is left. The maximum is **99**, because nothing is 100% secure |

*The numbers above are an example, not a real result.*

Evidence it cannot see (for example database rules that live in a cloud console) is marked `UNVERIFIED` and lowers the score until you send it. Any Critical problem caps the score at 49.

## Install

**Claude**

- *Skill:* download this repository as a ZIP, make sure the folder inside is named `audit99` (GitHub names it `audit99-main`), and upload it in your Claude Skills settings.
- *Claude Code:* `git clone <this-repo-url> ~/.claude/skills/audit99`
- *Project:* create a Project, paste `project/INSTRUCTIONS.md` as the project instructions, and upload every file in `references/` plus `scripts/09-quick-scan.sh` as project knowledge.

**Manus**

- *Skill:* make this repository public, then **Skills → + Add → Import from GitHub** and paste the repository URL. In a task, type `/`, pick **audit99** and upload your code. `SKILL.md` sits at the repository root, which is what the import needs.
- *Project:* **+** next to Projects, name it `Audit99`, paste this as the master instruction: `You are Audit99, a security auditor. First read INSTRUCTIONS.md in the project knowledge and follow it exactly for every task. The user uploads code; do everything automatically.` Then upload `project/INSTRUCTIONS.md`, the files in `references/` and `scripts/09-quick-scan.sh` as knowledge.

**Any other AI** (ChatGPT, Gemini, Cursor, AI Studio and similar): paste `project/INSTRUCTIONS.md` as the instructions and upload the files in `references/`.

If your app opens a skill picker when you type `/`, plain words work too: "start", "show the fix prompts", "I got hacked".

## What it covers
- **166 attack checks** across web, mobile, bots, games, AI apps, cloud, APIs, supply chain and more
- **46 vibe-coding mistakes** that AI-written code repeats (open Firebase rules, keys in frontend code, missing auth checks)
- **11 project-type checklists** plus a universal one
- **Latest-threat recheck:** searches for new CVEs and techniques for your exact stack and versions
- **Fix prompts** written so the coding AI cannot "fix" a problem by hiding it
- **Incident mode** (`/incident`): hacked, key leaked or a strange bill? First 15 minutes, contain first

## Honest limits
- It cannot see cloud consoles, DNS or registrar settings that are not in your upload. They stay `UNVERIFIED` until you send a screenshot.
- It cannot rotate keys or change your accounts. It tells you exactly what to do.
- Apps that need a real database or a paid API cannot run in the sandbox. Static checks still run.
- It is not a replacement for a professional penetration test if you handle money, health data, ID documents or thousands of users.
- AI-written fixes can add new bugs, so every fix round gets a fresh audit.
- An audit is a long task and uses your AI platform's credits or usage.
- **Keep your reports private.** They list your project's weaknesses. Secrets are masked in reports, but do not post a report publicly until everything is fixed.
- Defensive only. It does not build exploits or attack tools, and it only audits projects you own or may test.

## Files
```text
SKILL.md                  the skill: workflow, rules, commands
references/               attack catalogs, scoring rubric, report and fix-prompt templates,
                          threat-recheck procedure, incident playbook, start guide
scripts/09-quick-scan.sh  read-only first-pass scanner (never runs your code, sends nothing)
project/INSTRUCTIONS.md   the same instructions as one file, for Projects
assets/banner.gif         README banner
```

## License
MIT. Use it only on code you own or have permission to test. Audit99 is a review aid, not a guarantee. Not affiliated with or endorsed by Anthropic or Manus.
