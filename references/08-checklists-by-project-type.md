# 08 — Checklists by Project Type

Use the Universal list for every project, then the list that matches the project type. Each line is PASS / FAIL / UNVERIFIED / N/A. For a score of 99, the matching list must be 100% PASS (N/A allowed only with a reason). This file feeds category C12 in the rubric and supports every other category.

## Universal (every project)
- [ ] No secret in source, in front-end bundles, or in git history (scanner ran on both).
- [ ] No `.env`, key file, backup, dump or `.git` folder reachable from the public site.
- [ ] HTTPS only; HTTP redirects to HTTPS; HSTS set (when live).
- [ ] Security headers set: CSP, `X-Content-Type-Options`, `Referrer-Policy`, `frame-ancestors` / `X-Frame-Options`.
- [ ] All user input validated on the server (type, length, range, format).
- [ ] All output escaped; no `innerHTML`/`eval` with untrusted data.
- [ ] Authorization checked on the server for every read and write.
- [ ] Database rules/policies deny by default; evidence (screenshot/export) reviewed.
- [ ] Passwords handled by a managed auth service or hashed with argon2id/bcrypt.
- [ ] Rate limits on login, signup, reset, OTP, forms, and expensive endpoints.
- [ ] Dependencies audited; lockfile present; no unknown packages.
- [ ] Third-party scripts minimal; SRI where possible.
- [ ] Errors do not leak internals; debug off in production.
- [ ] Backups exist and a restore has been tested.
- [ ] 2FA enabled on email, GitHub, host, domain registrar, database console, Telegram/BotFather account.
- [ ] Access list reviewed (no old collaborators).
- [ ] A plan exists to rotate keys quickly, and the owner knows the first-15-minutes steps (file 12 section 2).
- [ ] Basic monitoring and alerts are on: uptime, budget/usage on paid services, GitHub secret scanning and Dependabot, new-login alerts (file 12 section 7).
- [ ] At least one canary or honeypot exists and has been tested once (file 12 section 8).

## 1. Static website / portfolio (no backend)
- [ ] No API key or secret anywhere in HTML/JS.
- [ ] Contact form uses a trusted service with CAPTCHA/Turnstile and rate limiting (or no form).
- [ ] External scripts/fonts/analytics listed and justified; SRI on scripts.
- [ ] `target="_blank"` links have `rel="noopener noreferrer"`.
- [ ] CSP set at the host (Vercel `vercel.json` headers, Netlify `_headers`, Cloudflare rules).
- [ ] Domain: registrar 2FA, lock on, no dangling DNS records (subdomain takeover check).
- [ ] SPF/DKIM/DMARC set if the domain sends email.
- [ ] Hosting account and GitHub repo protected with 2FA.

## 2. Web app with backend / API
- [ ] Server-side auth middleware on every protected route (list the routes and confirm).
- [ ] Object-level authorization (no IDOR); tested with two accounts.
- [ ] Parameterized queries / ORM; no string-built SQL; Mongo input type-checked.
- [ ] Mass assignment blocked; field allowlists.
- [ ] Session cookies: `HttpOnly`, `Secure`, `SameSite`; session rotates on login; short expiry.
- [ ] CSRF protection for cookie-based sessions.
- [ ] CORS allowlist; no `*` with credentials.
- [ ] Request size limits; pagination caps; timeouts.
- [ ] Uploads: type by content, size cap, random names, private storage.
- [ ] Password reset tokens: random, single-use, expiring.
- [ ] Logs free of secrets and personal data; error tracking configured.
- [ ] Admin area behind auth + role check (+ IP restriction or 2FA).

## 3. Firebase or Supabase apps
- [ ] Firestore/Realtime DB/Storage rules are not open, not "test mode"; per-user ownership rules; reviewed from screenshot/export.
- [ ] Supabase: RLS enabled on every table in exposed schemas; policies are not `true`; storage buckets private unless intentionally public.
- [ ] Frontend uses only public anon/web keys; no service-role/Admin SDK key anywhere in the repo.
- [ ] Authorized domains list contains only your domains.
- [ ] API keys restricted (HTTP referrer, API restrictions); budget alerts on.
- [ ] Cloud Functions / Edge Functions verify auth and validate input.
- [ ] Sensitive fields are not readable by other users (check what a different logged-in user can read).
- [ ] Email enumeration and signup abuse settings reviewed (email confirmation, rate limits).

## 4. Telegram / Discord bot
- [ ] Token only in environment variables; rotated if ever exposed.
- [ ] Webhook uses `secret_token` / signature and an unguessable path; HTTPS only.
- [ ] Admin/dangerous commands check a server-side allowlist of user IDs.
- [ ] Per-user rate limits and cooldowns; flood protection; queue for heavy jobs.
- [ ] No `eval`, shell calls or SQL string building with message text.
- [ ] User data minimised; stored securely; deletable on request.
- [ ] Logs do not contain tokens or private messages.
- [ ] External API keys (OSINT, AI, payment) kept server-side with spending caps.
- [ ] Features that look up private individuals are reviewed for abuse, legality and consent; abuse logging and limits exist.
- [ ] Bot hosting account and server hardened (SSH keys only, firewall, auto-updates).

## 5. Android app / APK / PWA
- [ ] No secrets or admin endpoints inside the app package.
- [ ] Tokens/personal data in Keystore/EncryptedSharedPreferences (not plain storage or `localStorage`).
- [ ] `usesCleartextTraffic` off; certificate validation never disabled.
- [ ] `allowBackup=false` for sensitive apps; screenshots blocked on sensitive screens (`FLAG_SECURE`).
- [ ] Exported components and deep links validated; only necessary permissions.
- [ ] WebView: JavaScript bridge minimal, file access off, only trusted URLs loaded.
- [ ] Server validates everything; the app is not trusted for payments/scores/roles.
- [ ] PWA service worker caches only static assets; versioned; narrow scope; HTTPS only.
- [ ] Release build signed; signing key stored safely; debug build never distributed.

## 6. Browser game / single-file Three.js project
- [ ] No keys or private URLs inside the HTML/JS file.
- [ ] Offline single-player: local save tampering accepted (state this plainly).
- [ ] Online leaderboard, rewards or purchases: server validates scores/actions; rate limits; no client-side trust.
- [ ] Player names/chat rendered with `textContent` (no `innerHTML`).
- [ ] Asset and CDN scripts pinned with SRI or self-hosted.
- [ ] Service worker/PWA caching reviewed; no sensitive data cached.
- [ ] `postMessage`/iframe embedding restricted.
- [ ] Analytics/ads SDKs reviewed for data collection.
- [ ] Any account system follows list 2 or 3.

## 7. AI / LLM app
- [ ] AI provider key only on the backend; per-user rate limits; monthly spend cap.
- [ ] Untrusted text (user input, web pages, files, emails) kept separate from instructions.
- [ ] Model output never passed to `eval`, shell, SQL, or `innerHTML` without validation.
- [ ] Tools/agents have least privilege; risky actions need human approval.
- [ ] No secrets or other users' data in the prompt/context; per-user isolation for memory/RAG.
- [ ] Uploaded documents scanned/limited; RAG sources access-controlled.
- [ ] Logs of prompts avoid sensitive data; retention limited.
- [ ] Abuse and jailbreak handling enforced by server-side checks, not only by the system prompt.

## 8. Desktop / Electron / native
- [ ] Electron: `nodeIntegration: false`, `contextIsolation: true`, sandbox on, remote content not loaded with privileges.
- [ ] Auto-update uses HTTPS and signature verification.
- [ ] Native code: no unsafe string/memory functions; fuzzed or reviewed; memory-safe language where possible.
- [ ] Installer and app signed; no writable executable paths; no DLL search-order issues.
- [ ] Local data encrypted when sensitive.

## 9. Web3 / smart contract
- [ ] Reentrancy guards; checks-effects-interactions; Solidity 0.8+.
- [ ] Access control on every privileged function; multisig/timelock for admin.
- [ ] Price oracles resistant to manipulation.
- [ ] Private keys never in code; hardware wallet/multisig used.
- [ ] External audit for contracts holding value; test coverage including attack scenarios.
- [ ] Front-end shows exact approvals; domain protected against phishing clones.

## 10. IoT / hardware
- [ ] No default or shared passwords; unique per device.
- [ ] Debug ports (UART/JTAG) disabled in production; secure boot; signed firmware updates.
- [ ] Encrypted and authenticated wireless protocols.
- [ ] Update path and key rotation defined.

## 11. Self-hosted server / VPS
- [ ] SSH key-only login, root login off, fail2ban or similar, non-default firewall rules.
- [ ] Only ports 80/443 (and SSH from restricted IPs) open; databases bound to localhost or private network.
- [ ] Automatic security updates; services run as non-root users.
- [ ] Reverse proxy with TLS (Caddy/Nginx) and rate limits; app not exposed on its dev port.
- [ ] Backups off-server and encrypted; monitoring/alerts on.
