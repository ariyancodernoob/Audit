# 07 — Vibe-Coding Pitfalls (mistakes AI-generated projects make again and again)

Check every one of these on any project that was written fully or partly by AI (Manus, Claude, ChatGPT, Gemini, Cursor, AI Studio, Lovable, Bolt, Replit, etc.), and on hand-written code too. Each has a short test and a fix. Record the result with the catalog ID.

## A. Secrets and keys
1. **API key written directly in front-end JS or the single HTML file.** Anyone can press F12 and copy it. Test: search for key patterns in `*.js`, `*.html`. Fix: move the call to a backend/serverless function that holds the key; restrict and rotate the old key. (W37, CL09)
2. **`.env` committed to Git or uploaded to the host.** Test: look for `.env` in zip and in git history. Fix: add to `.gitignore`, rotate every key in it, purge history. (W37)
3. **Service-role / admin key used in the browser** (Supabase `service_role`, Firebase Admin SDK JSON, Mongo admin URI). Fix: browser uses only the public anon key plus strict rules. (P05)
4. **Bot token or webhook URL in source code.** Fix: environment variable; revoke token in BotFather if it was ever public. (G01)
5. **Keys with no restrictions** (Google/Firebase/Maps key with no domain or API limit, AI key with no spending cap). Fix: restrict by domain/API, set budget alerts. (CL09, L07)

## B. Database and rules
6. **Firebase left in test mode** (`allow read, write: if true` or a date-based open rule). Fix: deny by default, per-user rules (`request.auth.uid == resource.data.ownerId`). (P01)
7. **Supabase table with RLS disabled**, or RLS on with a policy `using (true)`. Fix: RLS on every table; policies per user. (P01)
8. **Public storage bucket** for private uploads. Fix: private bucket + signed URLs. (CL01)
9. **MongoDB Atlas open to `0.0.0.0/0`** with a weak password. Fix: IP allowlist, strong unique password, least-privilege user. (CL08)
10. **Data kept only in `localStorage`** but treated as "the database" for important or shared data. Fix: that data can be edited by the user; keep important state on a server. (G07)

## C. Authentication and authorization
11. **Admin check only in front-end JS** (`if (user.role === 'admin') showPanel()`), server/rules not checking. Fix: enforce on the server or in DB rules. (W26)
12. **Hardcoded credentials** (`admin / admin123`, shared password in code). Fix: real auth with hashed passwords, per-user accounts. (W24)
13. **Passwords or tokens saved in `localStorage` or plain text in the DB.** Fix: managed auth (Firebase Auth/Supabase Auth), hashed passwords, HttpOnly cookies. (W17, W24)
14. **Login with no rate limit** and no lockout. Fix: rate limit + 2FA. (W15)
15. **Trusting IDs from the client** (`/api/user/123`). Fix: take the user from the verified session; check ownership. (W25)
16. **Roles accepted from the request body** (`role: "admin"`). Fix: allowlist writable fields. (W27)

## D. Input handling
17. **`innerHTML` with user text** (usernames, chat messages, comments, bot messages shown on a web panel). Fix: `textContent` or sanitize with DOMPurify. (W05)
18. **`eval` / `new Function` on user or AI-generated text.** Fix: remove; use a safe parser. (W03, L03)
19. **SQL built by string concatenation** from AI-written "quick" code. Fix: parameterized queries. (W01)
20. **No server-side validation**: only HTML `required` or JS checks. Fix: validate type, length, range, format on the server. (W28)
21. **File upload accepting any file** and saving under the original name. Fix: allowlist by content, random name, size cap, private storage. (W31)

## E. Config and transport
22. **`debug=True`, verbose errors, stack traces to users.** Fix: production mode, generic error messages. (W36, W39)
23. **CORS `*`** copied from a tutorial to "fix an error". Fix: exact origin allowlist. (W42)
24. **No HTTPS redirect, no security headers.** Fix: force HTTPS, add CSP/HSTS/etc. (W40, W41)
25. **Source maps and comments left in production**, exposing logic or secrets. Fix: remove maps, strip comments. (W39)
26. **Server listening on `0.0.0.0` with admin/dev ports open** (Flask dev server, DB ports, Redis without password). Fix: reverse proxy, closed ports. (N04)

## F. Dependencies and supply chain
27. **Hallucinated or misspelled package names** (AI invents a package; an attacker registers it). Test: verify every unfamiliar package exists, is popular and maintained. (W53)
28. **Very old pinned versions, no lockfile, never audited.** Fix: update, lockfile, `npm audit` / `osv-scanner`. (W52)
29. **CDN scripts without SRI** and many external widgets. Fix: SRI, self-host, fewer scripts. (W54)
30. **Copy-pasted install commands** (`curl | bash`, unknown GitHub Actions). Fix: read before running; pin actions to a SHA. (W55, X04)

## G. Abuse and logic
31. **Price, score, coins, level, quantity decided by the client.** Fix: server recalculates and validates. (W28, G07)
32. **No rate limit or cost cap on AI/API endpoints** — a bot can run up a big bill. Fix: per-user limits, budget caps. (L07, W48)
33. **Contact/signup forms with no CAPTCHA or limit.** Fix: Turnstile/hCaptcha, honeypot, limits. (W49, E02)
34. **Bot commands anyone can run** (`/admin`, `/broadcast`, `/export`). Fix: allowlist of admin user IDs, checked in code. (G02)
35. **Webhook endpoints with no secret/signature** (Telegram, payments). Fix: secret token / signature verification. (G03, H)

## H. Single-file and "no backend" projects (common for games, PWAs, demos)
36. **Everything in one HTML file means every key and every rule is public.** Anything secret must live elsewhere. (W37)
37. **Save data and leaderboards in the browser can be edited.** Acceptable for offline single-player; not for ranked or rewarded features. (G07, G10)
38. **Service worker caches everything, including API responses with user data**, and has no update/versioning. Fix: cache static assets only; version caches. (M12)
39. **`postMessage` / iframe embedding without origin checks.** Fix: verify `event.origin`; set `frame-ancestors`. (W14, W08)

## I. AI features
40. **User text, files or web pages placed in the prompt with no separation**, model output then used to run actions. Fix: treat as untrusted, human approval for risky actions. (L01, L04)
41. **AI key in the browser.** Fix: backend proxy. (L07)
42. **System prompt contains secrets or private rules.** Fix: keep secrets out of prompts. (L05)

## I2. Sensitive-target features
43. **Features that look up private individuals** (OSINT-style bots, tracking, scraping personal data). These are a legal/ethical/abuse risk, not just a technical one. Flag them honestly: logging, access control, user consent, local-law limits, and whether the feature should exist in its current form. (G12, P06)

## J. Process mistakes
44. **"Fix it with AI" without re-testing.** AI fixes can remove one bug and add another. Re-run the audit after every large AI change.
45. **No one owns security.** Decide who rotates keys, who watches alerts, who removes access when someone leaves. (S04)
46. **Production and test share the same database/keys.** Fix: separate environments and keys.
