# 06 — Code Search Patterns and Scanner Commands

Purpose: find security problems in a project zip quickly. Run everything inside the sandbox on an unzipped copy. This is read-only analysis: never run the project's own code, and never install its dependencies.

## 0. Setup
```
mkdir -p /tmp/audit_target && cd /tmp/audit_target
unzip -q /path/to/project.zip -d src
cd src
```
Then run the bundled script (file 09): `bash scripts/09-quick-scan.sh /tmp/audit_target/src`
It prints only `file:line` for secret-like matches, so secret values do not appear in the transcript.

## 1. Tools to try (use what can be installed or already exists)
| Purpose | Command | Notes |
|---|---|---|
| Secrets in files | `gitleaks detect --no-git --source . --redact` | `--redact` hides values |
| Secrets in git history | `gitleaks detect --source . --redact` or `trufflehog git file://. --no-verification` | Use `--no-verification` so found keys are never tested against providers |
| JS/Node dependencies | `npm i --package-lock-only --ignore-scripts` (only if no lockfile) then `npm audit --omit=dev` | `--ignore-scripts` keeps it safe |
| Any lockfile / requirements | `osv-scanner --lockfile package-lock.json` / `osv-scanner --lockfile requirements.txt` | Reads files, installs nothing |
| Python code | `bandit -r . -ll` | Medium+ issues only |
| Multi-language static analysis | `semgrep --config p/owasp-top-ten .` | Needs rule download; if the network blocks it, say so and mark UNVERIFIED |
| Infra files | `checkov -d .` | Dockerfile, Terraform, GitHub Actions |
If a tool is missing or blocked, state it in the report and mark the related checks UNVERIFIED instead of pretending they passed.

## 2. Pattern groups (ripgrep: `rg -n --hidden --no-ignore -g '!.git' -g '!node_modules' 'PATTERN' .`)
Note: where a pattern below shows `\|` it is only Markdown-table escaping. In a real command use a plain `|` for "or". The script `09-quick-scan.sh` already contains every pattern in working form, so prefer running it.

### Secrets (report location only, never the value)
| Looks for | Pattern |
|---|---|
| AWS access key | `AKIA[0-9A-Z]{16}` |
| Google API key | `AIza[0-9A-Za-z_-]{35}` |
| GitHub token | `gh[pousr]_[A-Za-z0-9]{36,}` |
| Slack token | `xox[baprs]-[A-Za-z0-9-]{10,}` |
| OpenAI/Anthropic-style key | `sk-[A-Za-z0-9_-]{20,}` |
| Stripe live key | `sk_live_[0-9A-Za-z]{10,}` |
| Telegram bot token | `[0-9]{8,10}:[A-Za-z0-9_-]{35}` |
| Private key block | `-----BEGIN [A-Z ]*PRIVATE KEY-----` |
| JWT | `eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}` |
| DB URL with password | `(mongodb(\+srv)?\|postgres(ql)?\|mysql)://[^/\s:]+:[^@\s]+@` |
| Generic assignment | `(password\|passwd\|secret\|api[_-]?key\|token)[A-Za-z_]*\s*[:=]\s*['"][^'"]{8,}['"]` (case-insensitive) |
| Supabase powerful key | `service_role` |
Also check: files named `.env*`, `*.pem`, `*.key`, `serviceAccount*.json`, `firebase-adminsdk*.json`, `*.sql`, `*.sqlite`, `*.db`, `*.bak`, `*.zip` inside the project. A Firebase **web** config (apiKey, projectId) is not a secret by itself; what protects the project is the Firestore/Storage rules, so those must be checked.

### Dangerous sinks (XSS, injection, execution)
`eval\(`, `new Function\(`, `setTimeout\(\s*['"`]`, `innerHTML`, `outerHTML`, `insertAdjacentHTML`, `document\.write`, `dangerouslySetInnerHTML`, `v-html`, `child_process`, `\bexec\(`, `execSync`, `os\.system`, `subprocess\.[A-Za-z]+\(.*shell\s*=\s*True`, `pickle\.loads`, `yaml\.load\(`, `unserialize\(`, `render_template_string`.

### SQL / NoSQL built from strings
`(SELECT|INSERT|UPDATE|DELETE)[^;\n]{0,100}(\+|\$\{|%s|\bf["'])`, `execute\(f["']`, `\.raw\(`, `\$where`, `mysqli_query\(.*\$_(GET|POST|REQUEST)`, Mongo filters using `req.body` directly.

### Auth, sessions, crypto
`localStorage\.setItem\(.*(token|jwt|password|session)`, `md5\(`, `sha1\(`, `createHash\(['"](md5|sha1)`, `Math\.random\(`, `jwt\.decode\(`, `algorithms?.*none`, `verify\s*=\s*False`, `rejectUnauthorized\s*:\s*false`, `NODE_TLS_REJECT_UNAUTHORIZED`, `httpOnly\s*:\s*false`, `secure\s*:\s*false`, `sameSite`, hardcoded `admin` / `admin123` / `password123`.

### CORS, headers, debug
`Access-Control-Allow-Origin`, `cors\(`, `origin\s*:\s*['"]?\*`, `helmet`, `Content-Security-Policy`, `X-Frame-Options`, `debug\s*=\s*True`, `DEBUG\s*=\s*True`, `app\.run\(.*debug`, `console\.log\(.*(password|token|secret|key)`.

### Database rules
`allow\s+(read|write)[^;]*if\s+true`, `allow read, write`, `\.rules` files, `ENABLE ROW LEVEL SECURITY` (absence matters), `service_role`, `0\.0\.0\.0/0`.

### Requests built from user input (SSRF, open redirect, traversal)
`redirect\(.*(req|request)\.`, `fetch\(.*(req|request)\.`, `requests\.(get|post)\(.*(request|input)`, `sendFile\(.*(req|request)\.`, `readFile.*(req|request)\.`, `path\.join\(.*(req|request)\.`, `open\(.*(request|input)`.

### Third-party and network
`<script[^>]+src=["']https?://` without `integrity=`; `target="_blank"` without `noopener`; `http://` links that are not localhost; wide `postMessage` listeners (`addEventListener\(['"]message`).

### Upload handlers
`multer`, `upload`, `FormData`, `\$_FILES`, `request\.files`: read each one for type/size/name/location checks.

### Bots, AI, games
`TELEGRAM`, `BOT_TOKEN`, `setWebhook`, `getUpdates`, `is_admin`, `ADMIN_ID`; `openai`, `anthropic`, `gemini`, `chat\.completions`, `messages\.create`; `localStorage\.setItem\(.*(score|coins|money|level|gold|gems)`, leaderboard `fetch`/`POST` code.

## 3. After the pattern hits
Pattern hits are leads, not findings. For each hit: open the file, read the surrounding code, decide FAIL / PASS / false positive, then map it to a catalog ID (files 01/02). Report only what you confirmed.

## 4. Live checks (only on the user's own live site)
Read-only requests. If the sandbox network blocks them, ask the user to run them and paste the output, or use the web fetch tool.
- Headers: `curl -sI https://SITE` — look for `Strict-Transport-Security`, `Content-Security-Policy`, `X-Content-Type-Options`, `Referrer-Policy`, `X-Frame-Options` or `frame-ancestors`.
- HTTP → HTTPS redirect: `curl -sI http://SITE`.
- Exposure check: `/.env`, `/.git/HEAD`, `/backup.zip`, `/admin`, `/config.json`, `/.DS_Store`, `/server-status` should all return 404 or 403, not content.
- Tools the user can open: securityheaders.com, SSL Labs (ssllabs.com/ssltest), Mozilla Observatory.
- Authorisation tests the user can do themselves with two of their own test accounts: while logged in as account A, try to open or change account B's record by changing the ID. If it works, that is an IDOR finding (W25).
- Do not run vulnerability scanners against hosts the user does not own.
