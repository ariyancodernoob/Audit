# 04 — Scoring Rubric (out of 100, maximum 99)

Follow this exactly so scores are consistent from audit to audit and the user can see why a score is what it is.

## 1. Severity levels
| Level | Meaning | Examples |
|---|---|---|
| **Critical** | Anyone on the internet can take over accounts, read/modify all data, or run code, with little effort | Database rules open to everyone with personal data; live secret/key committed or in frontend JS; SQL injection on login; admin panel with no auth; `service_role` key in client; remote code execution |
| **High** | Serious damage is likely but needs some condition (a logged-in account, user interaction, guessing) | IDOR exposing other users' data; stored XSS; no rate limit on login/OTP; webhook without signature check; bot admin commands open to everyone; passwords stored with MD5 |
| **Medium** | Real weakness that raises risk or helps other attacks | Missing CSP/HSTS; CORS too wide; cookies without HttpOnly/Secure; vulnerable dependency without a known exploit path; verbose errors; no CAPTCHA on a spam-prone form |
| **Low** | Hardening gap or small best-practice miss | Missing `rel="noopener"`; extra headers missing; no SRI on a low-risk CDN script; source maps public with no secrets |
| **Info** | Observation, no score impact | Suggestions, future improvements |
| **UNVERIFIED** | Evidence needed to judge is missing | DB rules not shown; host settings not shown; scanner could not run |

## 2. The 12 categories and weights (total = 100)
| # | Category | Weight | Typical catalog IDs |
|---|---|---|---|
| C1 | Secrets and configuration exposure | 12 | W36, W37, W39, M02, G01, CL02, L05, B04 |
| C2 | Authentication and sessions | 12 | W15–W24, A01–A07 |
| C3 | Authorization and access control (incl. database rules) | 14 | W25, W26, W27, W30, P01, P05, G02 |
| C4 | Input handling and injection | 12 | W01–W06, W09–W14, W33–W35, G05, L03, E04 |
| C5 | Data protection and database security | 10 | W38, W60, P02–P04, P06, P07, CL08 |
| C6 | Transport, headers, CORS, cookies | 8 | W07, W08, W40–W45, W59, M04 |
| C7 | File upload and storage | 5 | W31, W32, CL01 |
| C8 | Dependencies and supply chain | 6 | W52–W55, CL07, X04 |
| C9 | Abuse prevention and business logic | 7 | W28, W29, W48–W51, G04, G07–G11, L07, CL10, E02 |
| C10 | Hosting, domain, DNS, email, accounts | 5 | W46, W47, W56, W57, S01, S04, S05, E01, N04, N08, CL04 |
| C11 | Logging, backup, incident readiness | 4 | W61, P07 (logging side), monitoring and alerts and canary (file 12 sections 7–8), key-rotation plan |
| C12 | Project-type-specific controls | 5 | Everything from the matching checklist in file 08 (mobile, bot, game, AI, web3, IoT, desktop) |

If an ID fits two categories, count it once in the better fit. If a category does not apply to the project (for example no login → C2 and C3 may not apply), mark it **N/A with a one-line reason** and remove its weight (see step 5).

## 3. Category score
```
category_score = weight × max(0, 1 − total_penalty)
```
Penalty per finding: Critical 0.60 · High 0.35 · Medium 0.15 · Low 0.05 · UNVERIFIED item 0.05 (max 0.20 of UNVERIFIED penalty per category). Info = 0. Add the penalties of all findings in that category.

## 4. Total score
```
raw_total = sum(category_scores) / sum(applicable_weights) × 100
```

## 5. Caps (apply after the raw total; use the strictest cap that applies)
| Condition | Maximum total |
|---|---|
| No source code received | **NOT SCORED** — ask for the zip |
| Any Critical finding open | 49 |
| Project uses a database but no rules/policies/network evidence was given | 84 |
| Any High finding open | 79 |
| Three or more Medium findings open | 89 |
| Any UNVERIFIED item in C1, C2, C3 or C5 | 94 |
| Any Medium finding open | 94 |
| Latest-threat recheck (file 11) not done in this audit | 94 |
| Anything else | 99 |

```
final_score = floor(min(raw_total, strictest_cap))   # never above 99
```

## 6. Requirements for 99 (all must be true; otherwise list exactly which ones block it)
1. Zero Critical, High or Medium findings open.
2. No UNVERIFIED items in C1–C6.
3. Every relevant intake group in file 03 answered, and the required screenshots/exports received.
4. Secret scan ran on code and on git history, zero real secrets found (or all found secrets confirmed rotated).
5. Dependency audit ran, zero high/critical vulnerable packages left.
6. The matching checklist in file 08 is 100% PASS.
7. For a live site: HTTPS forced, security headers checked, `/.env` and `/.git/` not reachable.
8. At most two Low findings (the score formula will keep it at 97–99 anyway).
9. The latest-threat recheck (file 11) was done in this same audit, and no item marked APPLIES is still open.
10. Dynamic checks (security headers, rate limit, IDOR with two test accounts, input handling) either PASSED in the sandbox or are backed by evidence from the user's own test. If the project cannot run in the sandbox, those checks stay UNVERIFIED and block 99 until the user sends the evidence.
Never give 100.

## 7. Verdict
| Condition | Verdict |
|---|---|
| Any Critical | **DO NOT LAUNCH** |
| Any High | **FIX FIRST** |
| Score 90–99, no High/Critical | **SAFE TO LAUNCH** (with the listed small fixes) |
| Score 80–89, no High/Critical | **LAUNCH ONLY AFTER MEDIUM FIXES** |
| Anything below 80 | **FIX FIRST** |

## 8. Score meaning
| Score | Meaning |
|---|---|
| 99 | Excellent: no known issue found in the checked scope, with evidence |
| 90–98 | Strong: only minor hardening left |
| 80–89 | Acceptable but real weaknesses remain |
| 60–79 | Risky: do not share publicly with real users yet |
| 40–59 | Unsafe |
| below 40 | Dangerous. If it is live, assume it may already be abused: rotate every key and password, check logs, take it offline until fixed |

## 9. Worked example (static portfolio site, no login, no database)
Applicable: C1 (12), C4 (12), C6 (8), C8 (6), C9 (7), C10 (5), C11 (4) → weights total 54. C2, C3, C5, C7, C12 are N/A (no login, no data, no upload).
Findings: C6 — no CSP (Medium, 0.15) → 8 × 0.85 = 6.8. C8 — one CDN script without SRI (Low, 0.05) → 6 × 0.95 = 5.7. C9 — contact form without CAPTCHA (Low, 0.05) → 7 × 0.95 = 6.65. C10 — registrar 2FA UNVERIFIED (0.05) → 5 × 0.95 = 4.75. C1, C4, C11 clean → 12 + 12 + 4 = 28.
Sum = 28 + 6.8 + 5.7 + 6.65 + 4.75 = 51.9 → 51.9 / 54 × 100 = 96.1.
Caps: one open Medium → maximum 94. **Final = 94 — Strong, SAFE TO LAUNCH after the small fixes.** To reach 99: add a CSP, add SRI, add CAPTCHA, confirm registrar 2FA with a screenshot.

## 10. Honesty rules for scoring
- Do not round a score up to be kind. Do not lower it to look strict.
- If evidence is missing, the score reflects that (UNVERIFIED penalty and caps). Say which evidence would raise the score.
- A re-audit after fixes starts from the new evidence; old PASS results are re-checked if the code in that area changed.
- When evidence is missing, always show two numbers: **Score now** (with the UNVERIFIED penalties and caps) and **Score if the missing evidence passes** (assume every UNVERIFIED item turns out PASS, caps removed accordingly). Never present the second number as the real score.
