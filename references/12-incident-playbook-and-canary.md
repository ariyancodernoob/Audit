# 12 — Incident Playbook and Canary Alerts

Used for the `/incident` command, and as the checklist behind rubric category C11 (logging, backup, incident readiness). Sections 7 and 8 (monitoring and canaries) are also checked during every audit.

## 1. Golden rules
1. **Contain first, investigate second.** Stop the damage, then find out how it happened.
2. **Assume the leaked or stolen thing was already used.** Rotate it; do not wait to "see if anyone used it".
3. **Work from a clean device.** If your own phone or PC may be infected, use a different device to change passwords and revoke sessions.
4. **Keep evidence, but never keep a live secret exposed for it.** Export or screenshot logs first (takes a minute), then rotate immediately.
5. **Write a timeline as you go** (section 6 has a template).
6. **No hack-back.** Do not attack, scan or "test" the attacker's systems.
7. **Never paste real secrets into the chat.** Describe the secret by name and the first 4 characters at most.

## 2. First 15 minutes (any incident)
1. Write down the time you noticed and exactly what you saw.
2. Change the password and sign out all sessions of the affected account; turn on 2FA (from a trusted device).
3. Revoke / rotate every exposed key or token. Revoke the old one, then create the new one (provider steps: file 10, section 4).
4. If users can be harmed right now, take the site or bot offline: pause the deployment on the host, show a static maintenance page, or revoke the bot token.
5. Save evidence: screenshots, log exports, the exact URL / file / commit involved.
6. Ask: what else could the same key or account reach? Other projects using the same key or password? Change those too.
7. Type `/incident` and describe it (no secrets) so the next steps can be tailored.

## 3. Scenario cards
Each card: **Signs → Do now → Check → Recover → Prevent.**

### A. Leaked API key or token (GitHub, front-end JS, screenshot, chat)
- **Signs:** alert email from GitHub / Google / the provider; unknown usage; the key seen in a public place.
- **Do now:** revoke and regenerate; put restrictions (domain, API scope) and a spending cap on the new key; store it only in environment variables.
- **Check:** the provider's usage and billing page for the whole period since the leak; what else the key could access (storage, database, other projects).
- **Recover:** remove from the code; clean git history (git filter-repo or BFG) only after rotation; redeploy; confirm the old key now returns "invalid".
- **Prevent:** gitleaks in CI, GitHub secret scanning with push protection, a server-side proxy for paid APIs.

### B. Telegram / Discord bot token leaked or bot hijacked
- **Signs:** messages you did not send, commands you did not add, changed bot settings, an unknown webhook URL.
- **Do now:** BotFather `/revoke` and use the new token; check the current webhook and reset it with a secret token; remove unknown admins.
- **Check:** bot logs; who ran admin commands; what stored user data the bot could reach.
- **Recover:** redeploy with the new token from environment variables; review the admin ID allowlist.
- **Prevent:** token in env only, webhook `secret_token`, admin allowlist in code, per-user rate limits.

### C. Website defaced or malicious script injected
- **Signs:** changed pages, redirects, unknown scripts, hidden links or SEO spam, a "deceptive site" warning from the browser or Google.
- **Do now:** take it offline or serve a static maintenance page; change the host, CMS, GitHub and registrar passwords and enable 2FA; revoke deploy tokens.
- **Check:** git log for unknown commits or authors; the host's deploy history; the list of changed files; third-party scripts and dependency changes; who has access.
- **Recover:** redeploy from a known-clean commit; rebuild from scratch if the clean state cannot be proven; request a review in Google Search Console if the site was flagged.
- **Prevent:** 2FA everywhere, branch protection, SRI, CSP, minimal collaborators.

### D. Database found open or data exposed
- **Signs:** open Firebase / Supabase rules, a public bucket, a database reachable from the internet; someone tells you; data appears online; unknown reads in the logs.
- **Do now:** lock the rules (deny all) immediately even if the app breaks; make buckets private; restrict network access; rotate database credentials.
- **Check:** access logs and usage for the exposure window; exactly what data was there (personal data, password hashes, ID or photos); whether it was copied.
- **Recover:** restore correct per-user rules; reset sessions and passwords if credentials were in the data.
- **Notify:** if real people's data was exposed, tell them (section 5) and check the legal duties that apply to you; for serious cases get professional and legal help.
- **Prevent:** deny-by-default rules, per-user rules, usage alerts.

### E. Account takeover (GitHub, host, domain registrar, email, database console)
- **Signs:** login alerts from unknown places, changed email or password, unknown tokens, SSH keys or collaborators, DNS changes.
- **Do now:** from a clean device change the **email account** password first (it controls every reset), then enable app or hardware-key 2FA, sign out all sessions, and remove unknown tokens, SSH keys, OAuth apps and collaborators; lock the domain at the registrar.
- **Check:** the security or audit log of each service; DNS records; deployment history; mail forwarding rules.
- **Recover:** rotate every key that account could see; redeploy from clean source.
- **Prevent:** hardware key or app 2FA, unique passwords from a password manager, minimal collaborators.

### F. Unexpected bill, DDoS or API / AI key abuse
- **Signs:** usage spike, cost alert, slow or down site, many rate-limit hits.
- **Do now:** rotate the abused key; set a hard spend cap or quota; turn on the CDN's attack mode or rate-limit rules (for example Cloudflare); block abusive IPs temporarily; disable the abused endpoint.
- **Check:** which endpoint or key was used and whether authentication was missing; the logs.
- **Recover:** add authentication, per-user limits and budget alerts before re-enabling.
- **Prevent:** server-side proxy, quotas, budget alerts.

### G. Malicious dependency / supply chain
- **Signs:** an advisory about a package you use; unexpected network calls; new install scripts; strange files; CI secrets used by someone else.
- **Do now:** pin a known-good version or remove the package; treat the machine or CI that installed it as compromised and rotate every secret available there; clear CI caches.
- **Check:** lockfile diff; install logs; outbound connections; the package's version history.
- **Recover:** reinstall from a clean lockfile in a clean environment.
- **Prevent:** lockfile, `--ignore-scripts`, verifying package names, Dependabot / OSV alerts.

### H. Domain or DNS hijack
- **Signs:** the site shows a different page, emails bounce, DNS records changed, unexpected registrar emails.
- **Do now:** recover the registrar account, lock the domain, reset DNS to known-good records, enable 2FA, contact registrar support.
- **Check:** DNS history; certificate transparency logs for certificates you did not request (crt.sh).
- **Recover:** reissue certificates if needed; warn users about phishing that uses your domain.
- **Prevent:** registrar lock, 2FA, DNSSEC, DNS change alerts.

### I. Malware or stolen sessions on your own phone or PC
- **Signs:** unknown logins soon after installing cracked software, an unknown APK or a browser extension.
- **Do now:** disconnect the device; use a different clean device to change passwords and revoke sessions and tokens in this order: email → GitHub → host → registrar → database; then wipe or reset the infected device.
- **Check:** installed apps, extensions and recently run installers.
- **Prevent:** no cracked software, minimal extensions, disk encryption, a separate browser profile for developer accounts.

## 4. What to give Audit99 in `/incident`
- What you saw and when; which project and service; what you already did.
- Evidence with secrets removed: log lines, error messages, screenshots with values hidden.
- What data the system holds, and whether real users' data may be involved.
Audit99 will: give prioritised containment steps, then look for the root cause in the code, write a fix prompt (file 10), and finish with a normal audit (`/reaudit`). Audit99 cannot see your live systems, so it cannot confirm whether data was accessed; it will say so.

## 5. Telling users (only if real people may be affected)
Be quick, honest, specific and short. Say what happened, what data, what you did, what they should do, and how to reach you. No blame, no guessing.
- **English:** "On {date} we found that {what happened}. The data involved: {types of data}. We have {what you did}. What you should do: {change your password / watch for suspicious messages}. Questions: {contact}."
- **বাংলা:** "{তারিখ} তারিখে আমরা জানতে পারি যে {কী ঘটেছে}। যে তথ্য জড়িত: {তথ্যের ধরন}। আমরা {কী করেছি}। আপনি যা করবেন: {পাসওয়ার্ড বদলান / সন্দেহজনক মেসেজ থেকে সাবধান থাকুন}। যোগাযোগ: {যোগাযোগের মাধ্যম}।"
If the incident involves extortion or ransom: keep all evidence, do not pay or negotiate without advice, and report it to the cybercrime authority in your country.

## 6. After the incident
Answer five questions: (1) How did it start (root cause)? (2) Why was it not caught earlier? (3) What stopped it getting worse? (4) What changes now (rule, 2FA, monitoring, code)? (5) What will the next audit check? Then run `/reaudit`.
Timeline template:
```
Time (local) | What happened / what I saw | Who | Action taken | Evidence saved
```

## 7. Monitoring and alerts (cheap baseline; the audit checks these)
- Uptime monitor on the site and the bot (for example UptimeRobot or Better Stack free tier).
- Budget and usage alerts on every paid service (AI API, cloud, Firebase / Supabase).
- GitHub: secret scanning with push protection on, Dependabot alerts on, email notifications on.
- New-login and new-device alerts on GitHub, host, registrar and email.
- Deploy notifications from the host, so an unknown deploy is noticed.
- Google Search Console for security-issue warnings and the site's search status.
- Bot: log every admin command and send yourself a message on each admin action.
- Domain: DNS-change alert and certificate-transparency alert for your domain.
- Error tracking that does not store personal data or secrets.

## 8. Canary / honeytoken alerts (detect snooping and leaks early)
A canary is a fake secret, URL or record that no real user or code ever touches. If it is touched, something is wrong. It detects; it does not block.

Pick two or three:
1. **canarytokens.org (free):** generate a fake AWS key, a web-bug URL, a fake document or a fake email address, enter the email you watch, and you get a message when it is used. Audit99 cannot create these for you (it needs your email and the service), so Audit99 gives you the steps.
2. **Bait route in your own app:** for example `/admin-backup` or `/.env.bak` that returns a harmless fake response, logs time and IP, and alerts you. Rules: no real values in it, rate-limit it, never echo the request back.
3. **Honey account or record:** a fake user such as `admin_backup@yourdomain` or a fake database document with a bait name. Any login attempt, or any read by code that should never touch it, triggers an alert.
4. **Hidden form field (honeypot):** real users never fill it, bots do. Count and block.
5. **Bait key in a private place** an intruder with partial access would look (a private server's `.env.backup`, a private repo note). Do **not** put bait keys in public repos: scanners hit them constantly, so you get noise instead of signal.

Rules: send alerts to an email or Telegram chat you actually read; keep the number of canaries small; trigger each one yourself once to confirm the alert arrives; never put real secrets inside a canary.

Prompt snippet for the coding AI (use inside file 10 prompts when the user wants it):
"Add a bait route `/admin-backup` that returns a generic 404-looking response, logs timestamp, IP and user agent, rate-limits itself, and sends me an alert (email or Telegram) on each hit. Add a hidden honeypot field named `website` to the public forms; if it is filled, reject the request and count it. Do not include any real secret or personal data in these features."

## 9. Boundaries
- Audit99 cannot investigate live systems, confirm data theft, or contact anyone on your behalf.
- For incidents involving money, health data, ID documents, many users, or legal duties, get a professional incident-response or legal contact in addition to this playbook.
- After any incident, run `/reaudit` so the root cause is closed and the score reflects reality.
