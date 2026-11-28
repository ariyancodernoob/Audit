# 01 — Web Attack Catalog
Use as a checklist. For every ID that applies to the project, record PASS / FAIL / UNVERIFIED with evidence (file:line, screenshot, or setting). "N/A" is allowed only with a one-line reason.

## A. Injection and client-side attacks
- **W01 SQL injection** — Check: any query built with string concat, f-strings or template literals from user input; ORM `.raw()` / `.query()` with variables. Fix: parameterized queries or ORM bind parameters; least-privilege DB user.
- **W02 NoSQL injection** — Check: `req.body` / `req.query` passed straight into Mongo filters (`{ user: req.body.user }` lets `{"$ne": null}` through); `$where`. Fix: validate types (strings only), use a schema validator, strip `$` keys.
- **W03 OS command injection** — Check: `exec`, `system`, `shell=True`, backticks with user input. Fix: avoid shell; pass argument arrays; allowlist values.
- **W04 Template / LDAP / XPath injection (SSTI)** — Check: user input rendered as a template string (`render_template_string`, `ejs.render(userInput)`). Fix: never build templates from user input.
- **W05 Stored / reflected XSS** — Check: user text placed in HTML via `innerHTML`, `dangerouslySetInnerHTML`, `v-html`, `document.write`, unescaped template output. Fix: `textContent`, framework auto-escaping, DOMPurify for rich text, CSP.
- **W06 DOM-based XSS** — Check: `location.hash`, `location.search`, `document.referrer`, `postMessage` data flowing into `innerHTML`, `eval`, `setTimeout(string)`, `href`. Fix: same as W05 plus validate URL schemes (`https:` only).
- **W07 CSRF** — Check: cookie-based login plus state-changing requests (POST/PUT/DELETE, or GET that changes data) without CSRF token. Fix: CSRF token, `SameSite=Lax/Strict`, check `Origin` header.
- **W08 Clickjacking** — Check: no `frame-ancestors` / `X-Frame-Options`. Fix: `Content-Security-Policy: frame-ancestors 'self'`.
- **W09 Open redirect** — Check: `?next=`, `?redirect=`, `?url=` followed without validation. Fix: allowlist of internal paths.
- **W10 CRLF / header injection** — Check: user input placed into response headers or redirects. Fix: strip `\r\n`, use framework header APIs.
- **W11 HTTP parameter pollution** — Check: duplicate params handled differently by proxy and app. Fix: take the first/last value explicitly, validate.
- **W12 Prototype pollution** — Check: deep merge / `Object.assign` / `_.merge` of user JSON; keys `__proto__`, `constructor`. Fix: block those keys, `Object.create(null)`, update lodash.
- **W13 Reverse tabnabbing** — Check: `target="_blank"` without `rel="noopener noreferrer"`. Fix: add the rel attribute.
- **W14 postMessage / WebSocket cross-site abuse** — Check: `message` listener without `event.origin` check; WebSocket without Origin check or auth. Fix: verify origin, authenticate the socket.

## B. Authentication and session
- **W15 Brute force** — Check: login/OTP/reset endpoints without rate limit or lockout. Fix: rate limit per IP and per account, progressive delay, 2FA.
- **W16 Credential stuffing** — Check: same as W15 plus no breached-password check. Fix: 2FA, rate limit, bot protection.
- **W17 Session hijacking / fixation** — Check: session cookie without `HttpOnly`, `Secure`, `SameSite`; session ID not rotated after login; tokens in `localStorage` while XSS exists. Fix: HttpOnly + Secure + SameSite cookies, rotate ID on login, short expiry.
- **W18 Weak password reset / account recovery** — Check: guessable or non-expiring reset token, token in URL logged, security questions, reset link reusable. Fix: random 128-bit+ token, single use, expires in 15–60 min, same response whether the email exists or not.
- **W19 User enumeration** — Check: different message/timing for "user not found" vs "wrong password". Fix: generic message, constant-time-ish behaviour.
- **W20 JWT attacks** — Check: `alg: none` accepted, weak/hardcoded secret, `jwt.decode` used instead of `verify`, no expiry, token never revoked. Fix: fixed algorithm, strong secret from env, short expiry plus refresh.
- **W21 OAuth / social login misconfig** — Check: loose `redirect_uri`, missing `state`, implicit flow. Fix: exact redirect URI match, `state` + PKCE.
- **W22 MFA bypass / fatigue** — Check: MFA skippable by calling another endpoint, no limit on codes. Fix: enforce server-side on every sensitive action, limit attempts.
- **W23 CAPTCHA bypass** — Check: CAPTCHA validated only client-side. Fix: verify the token server-side.
- **W24 Weak password storage** — Check: plaintext, MD5, SHA1, unsalted SHA256. Fix: argon2id or bcrypt (cost 12+).

## C. Access control and logic
- **W25 IDOR** — Check: `/api/orders/123` returns data without checking the logged-in user owns it; sequential IDs. Fix: server-side ownership check on every read/write; unguessable IDs help but do not replace the check.
- **W26 Broken function-level access / client-side-only checks** — Check: admin routes guarded only by hiding a button or `if (isAdmin)` in front-end JS. Fix: enforce role on the server for every endpoint.
- **W27 Mass assignment** — Check: `User.update(req.body)` lets the user send `role: "admin"`. Fix: allowlist fields.
- **W28 Business logic flaws** — Check: price/quantity/score/discount taken from the client; negative numbers; coupon reuse; skipping steps. Fix: recompute on the server, validate ranges, state machine for flows.
- **W29 Race conditions** — Check: check-then-update without a transaction (double spend, double coupon, double vote). Fix: DB transactions, unique constraints, row locks, idempotency keys.
- **W30 Privilege escalation** — Check: user can change own role, or low role reaches admin APIs. Fix: roles stored server-side, least privilege.

## D. Server, files, data exposure
- **W31 Malicious file upload** — Check: no type/size check, original filename used, files saved inside the web root, SVG/HTML allowed. Fix: allowlist type by content not name, random filename, size cap, store outside webroot or in private bucket, serve with `Content-Disposition` / safe MIME.
- **W32 Path traversal / LFI** — Check: user input inside file paths (`../../`). Fix: resolve and verify the path stays inside the intended folder, use IDs instead of names.
- **W33 SSRF** — Check: server fetches a URL supplied by the user (image proxy, webhook tester, URL preview). Fix: allowlist hosts, block private IP ranges and cloud metadata addresses, no redirects.
- **W34 XXE** — Check: XML parsed with external entities enabled. Fix: disable DTD/external entities, prefer JSON.
- **W35 Insecure deserialization** — Check: `pickle.loads`, `yaml.load`, `unserialize`, Java `ObjectInputStream` on untrusted data. Fix: JSON only, `yaml.safe_load`.
- **W36 Misconfiguration** — Check: debug mode on, default credentials, directory listing, admin panel public, backup files (`.bak`, `.sql`, `.zip`), `.git` or `.env` reachable by URL. Fix: production config, deny dotfiles, remove backups, restrict admin by auth + IP.
- **W37 Exposed secrets** — Check: keys in JS bundle, repo, git history, `.env` deployed, source maps. Fix: keys only on the backend, rotate anything exposed, secret scanning, restrict keys (domain/IP/scope).
- **W38 Excessive data exposure** — Check: API returns whole DB rows (password hashes, emails, internal fields); `.select('*')` on a public API. Fix: return only needed fields via DTOs.
- **W39 Information disclosure** — Check: stack traces to users, verbose errors, server version banners, source maps, secrets in HTML comments. Fix: generic errors, log details server-side, remove maps in production.

## E. Transport, headers, network
- **W40 No HTTPS / MITM / SSL stripping** — Check: http reachable without redirect; mixed content; no HSTS. Fix: force HTTPS, HSTS (preload when ready), valid certificate.
- **W41 Missing or weak security headers / CSP** — Check: no CSP, `unsafe-inline` everywhere, no `X-Content-Type-Options`, no `Referrer-Policy`, no `Permissions-Policy`. Fix: set the headers; start CSP in report-only mode if needed.
- **W42 CORS misconfiguration** — Check: `Access-Control-Allow-Origin: *` together with credentials, or reflecting any Origin. Fix: explicit allowlist of origins.
- **W43 HTTP request smuggling / desync** — Check: custom proxy chains, mixed HTTP/1.1 and HTTP/2 handling. Fix: keep proxy and server updated, normalise requests, use a managed CDN/host.
- **W44 Web cache poisoning / deception** — Check: caching of authenticated pages or cache keys ignoring headers. Fix: `Cache-Control: private/no-store` on user data, correct cache keys.
- **W45 Host header injection** — Check: `Host` header used to build links (password reset emails). Fix: use a configured base URL.
- **W46 Subdomain takeover** — Check: DNS records (CNAME) pointing to deleted Vercel/Netlify/GitHub Pages/S3/Heroku apps. Fix: delete unused DNS records.
- **W47 Domain / DNS hijack and phishing clone** — Check: registrar account without 2FA, no domain lock, no DNSSEC. Fix: 2FA on registrar and DNS, registrar lock, monitor look-alike domains.

## F. Abuse and availability
- **W48 DDoS / resource exhaustion** — Check: no rate limit, no body size limit, expensive queries, ReDoS regex, zip bombs, unbounded loops or pagination. Fix: CDN/WAF (Cloudflare), rate limits, size/time limits, pagination caps.
- **W49 API abuse / scraping / spam** — Check: public endpoints without auth or limits; forms without bot protection. Fix: auth, per-user quotas, CAPTCHA/Turnstile, honeypot.
- **W50 GraphQL abuse** — Check: introspection on in production, no depth/complexity limit, batching, field-level auth missing. Fix: limits, disable introspection, auth per resolver.
- **W51 WebSocket abuse** — Check: no message rate limit, no auth, no size limit. Fix: auth on connect, limits, validation per message.

## G. Supply chain and third parties
- **W52 Vulnerable dependencies** — Check: `npm audit`, `pip-audit`, `osv-scanner`; very old pinned versions; no lockfile. Fix: update, lockfile, automated updates (Dependabot/Renovate).
- **W53 Dependency confusion / typosquatting / hallucinated packages** — Check: packages with odd names, packages that do not exist on the registry (AI-invented), private package names without a scope. Fix: verify each unfamiliar package, use scoped names, pin versions.
- **W54 Third-party script / CDN compromise / payment skimming** — Check: `<script src="https://...">` without `integrity` (SRI), many external scripts on checkout/login pages. Fix: SRI hashes, self-host critical scripts, fewer third-party scripts, CSP allowlist.
- **W55 CI/CD poisoning** — Check: GitHub Actions using `pull_request_target`, untrusted input in `run:`, secrets exposed to forks, unpinned third-party actions. Fix: least-privilege tokens, pin actions to commit SHA, protect main branch.
- **W56 Site defacement / injected malicious JS / SEO spam** — Check: unknown scripts in pages, hidden links, changed files; weak hosting/CMS admin passwords. Fix: file integrity monitoring, 2FA on hosting/CMS, keep CMS and plugins updated.
- **W57 Email spoofing of the domain** — Check: SPF, DKIM, DMARC records missing. Fix: publish all three; DMARC at least `p=quarantine`.

## H. Crypto misuse
- **W58 Weak randomness and crypto misuse** — Check: `Math.random()` / `random.random()` for tokens or OTPs, ECB mode, hardcoded IV/keys, home-made encryption, MD5/SHA1 for security, padding oracle, timing-unsafe comparison. Fix: `crypto.randomBytes` / `secrets`, AES-GCM, vetted libraries, constant-time compare.
- **W59 Downgrade / weak TLS** — Check: old TLS versions or weak ciphers enabled; `rejectUnauthorized: false`, `verify=False`. Fix: TLS 1.2+ only, certificate validation always on.

## I. Privacy and data lifecycle
- **W60 Sensitive data stored or logged unnecessarily** — Check: passwords/tokens/ID numbers in logs, analytics, error trackers, URLs. Fix: redact, minimise, retention limits.
- **W61 No backup / no recovery plan** — Check: no tested backup, backups public or unencrypted. Fix: automated encrypted backups, restore test.
