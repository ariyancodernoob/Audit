#!/usr/bin/env bash
# 09-quick-scan.sh — read-only first-pass scanner for a project folder.
# Usage: bash 09-quick-scan.sh /path/to/unzipped/project
# - Never executes project code and installs nothing.
# - Secret-like matches print ONLY file:line (never the value).
# - Every hit is a LEAD to review by hand, not a confirmed finding.
# Uses ripgrep (rg) if available, otherwise GNU grep.

ROOT="${1:-.}"
[ -d "$ROOT" ] || { echo "Folder not found: $ROOT"; exit 1; }
cd "$ROOT" || exit 1

if command -v rg >/dev/null 2>&1; then
  _run() { rg -n --no-heading --hidden --no-ignore -g '!.git' -g '!node_modules' -g '!*.min.js' -g '!*.map' -g '!package-lock.json' -g '!yarn.lock' -g '!pnpm-lock.yaml' "$@" . 2>/dev/null; }
else
  _run() { grep -rnIE --exclude-dir=.git --exclude-dir=node_modules --exclude='*.min.js' --exclude='*.map' --exclude='package-lock.json' --exclude='yarn.lock' --exclude='pnpm-lock.yaml' "$@" . 2>/dev/null; }
fi

# hits "title" "pattern" [-i]   -> prints matching lines (trimmed to 200 chars)
hits() {
  local title="$1" pat="$2"; shift 2
  local out
  out=$(_run "$@" -e "$pat" | cut -c1-200 | head -n 25)
  if [ -n "$out" ]; then echo; echo "## $title"; echo "$out"; fi
}

# locs "title" "pattern" [-i]   -> prints file:line only (for secrets)
locs() {
  local title="$1" pat="$2"; shift 2
  local out
  out=$(_run -o "$@" -e "$pat" | cut -d: -f1,2 | sort -u | head -n 25)
  if [ -n "$out" ]; then echo; echo "## $title (location only)"; echo "$out"; fi
}

echo "=============================="
echo " QUICK SCAN: $(pwd)"
echo "=============================="

echo; echo "# 1. INVENTORY"
for f in package.json package-lock.json yarn.lock pnpm-lock.yaml requirements.txt Pipfile poetry.lock composer.json Dockerfile docker-compose.yml firebase.json firestore.rules storage.rules database.rules.json vercel.json netlify.toml _headers wrangler.toml; do
  [ -e "$f" ] && echo "found: $f"
done
ls .github/workflows 2>/dev/null | sed 's/^/workflow: /'
[ -d .git ] && echo ".git folder present (git history can be scanned for old secrets)"
if [ -f package.json ] && [ ! -f package-lock.json ] && [ ! -f yarn.lock ] && [ ! -f pnpm-lock.yaml ]; then
  echo "NOTE: package.json without a lockfile (versions not pinned)"
fi
echo "File counts by extension (top 12):"
find . \( -path ./node_modules -o -path ./.git \) -prune -o -type f -print | sed -n 's/.*\.\([A-Za-z0-9]\{1,8\}\)$/\1/p' | sort | uniq -c | sort -rn | head -n 12

echo; echo "# 2. SENSITIVE-LOOKING FILES"
find . \( -path ./node_modules -o -path ./.git \) -prune -o -type f \( -name '.env*' -o -name '*.pem' -o -name '*.key' -o -name 'id_rsa*' -o -name '*.p12' -o -name 'serviceAccount*.json' -o -name '*firebase-adminsdk*.json' -o -name '*.sqlite' -o -name '*.sqlite3' -o -name '*.db' -o -name '*.sql' -o -name '*.bak' -o -name '*.zip' -o -name '*.log' -o -name '.DS_Store' -o -name '*.map' \) -print | head -n 50

echo; echo "# 3. SECRET-LIKE STRINGS"
Q="[\"']"
locs "AWS access key" 'AKIA[0-9A-Z]{16}'
locs "Google API key" 'AIza[0-9A-Za-z_-]{35}'
locs "GitHub token" 'gh[pousr]_[A-Za-z0-9]{36,}'
locs "Slack token" 'xox[baprs]-[A-Za-z0-9-]{10,}'
locs "sk- style API key (OpenAI/Anthropic/etc.)" 'sk-[A-Za-z0-9_-]{20,}'
locs "Stripe live key" 'sk_live_[0-9A-Za-z]{10,}'
locs "Telegram bot token" '[0-9]{8,10}:[A-Za-z0-9_-]{35}'
locs "Private key block" '-----BEGIN [A-Z ]*PRIVATE KEY-----'
locs "JWT" 'eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}'
locs "Database URL with password" '(mongodb(\+srv)?|postgres(ql)?|mysql)://[^/ :]+:[^@ ]+@'
locs "Generic secret assignment" "(password|passwd|secret|api[_-]?key|token)[A-Za-z_]*\s*[:=]\s*${Q}[^\"']{8,}${Q}" -i
hits "Supabase service_role mentioned" 'service_role'

echo; echo "# 4. DANGEROUS CODE PATTERNS (XSS / injection / execution)"
hits "eval" 'eval\('
hits "new Function" 'new Function\('
hits "HTML injection sinks" 'innerHTML|outerHTML|insertAdjacentHTML|document\.write|dangerouslySetInnerHTML|v-html'
hits "Command execution" 'child_process|execSync|\bexec\(|os\.system|shell=True'
hits "Unsafe deserialization / template" 'pickle\.loads|yaml\.load\(|unserialize\(|render_template_string'
hits "SQL built from strings (uppercase SQL + concat)" '(SELECT|INSERT|UPDATE|DELETE).{0,100}(\+ *[A-Za-z_]|\$\{)'
hits "SQL f-string / raw / NoSQL operators" 'execute\(f|\.raw\(|\$where|mysqli_query\(.*\$_(GET|POST|REQUEST)'

echo; echo "# 5. AUTH / SESSION / CRYPTO"
hits "Token or password in localStorage" 'localStorage\.setItem\(.{0,40}(token|jwt|password|session)' -i
hits "Weak hashing" 'md5\(|sha1\(|createHash\(.(md5|sha1)' -i
hits "Math.random near token/secret" '(token|otp|secret|session|password|nonce).*Math\.random|Math\.random.*(token|otp|secret|session|password|nonce)' -i
hits "JWT decode without verify / alg none" 'jwt\.decode\(|alg(orithms?)?.{0,10}none' -i
hits "TLS verification disabled" 'verify\s*=\s*False|rejectUnauthorized\s*:\s*false|NODE_TLS_REJECT_UNAUTHORIZED'
hits "Insecure cookie flags" 'httpOnly\s*:\s*false|secure\s*:\s*false'
hits "Default-looking credentials" 'admin123|password123|admin:admin' -i

echo; echo "# 6. CORS / HEADERS / DEBUG"
hits "CORS settings" 'Access-Control-Allow-Origin|cors\(|origin\s*:\s*.?\*'
hits "Security headers present (informational)" 'helmet|Content-Security-Policy|X-Frame-Options|frame-ancestors|Strict-Transport-Security'
hits "Debug mode" 'debug\s*=\s*True|DEBUG\s*=\s*True|app\.run\(.*debug'
hits "Secrets printed to console/logs" 'console\.log\(.*(password|token|secret|key)' -i

echo; echo "# 7. DATABASE RULES / NETWORK"
hits "Open database rules" 'allow +(read|write)[^;]*if +true|allow read, *write'
hits "Open to all IPs" '0\.0\.0\.0/0'
if _run -l -e 'CREATE TABLE' >/dev/null 2>&1 && [ -n "$(_run -l -e 'CREATE TABLE')" ]; then
  if [ -z "$(_run -l -e 'ENABLE ROW LEVEL SECURITY')" ]; then
    echo; echo "## SQL tables found but no ENABLE ROW LEVEL SECURITY anywhere (check Supabase RLS in the dashboard)"
  fi
fi

echo; echo "# 8. USER INPUT REACHING SENSITIVE CALLS (SSRF / redirect / traversal)"
hits "Redirect from request data" 'redirect\(.*(req|request)\.'
hits "Fetch/requests with request data" 'fetch\(.*(req|request)\.|requests\.(get|post)\(.*(request|input)'
hits "File access with request data" 'sendFile\(.*(req|request)\.|readFile.*(req|request)\.|path\.join\(.*(req|request)\.|open\(.*request\.'
hits "postMessage listeners (check event.origin)" 'addEventListener\(.message'

echo; echo "# 9. THIRD-PARTY CODE AND LINKS"
out=$(_run -e '<script[^>]*src=.https?://[^>]*>' | grep -v 'integrity=' | cut -c1-200 | head -n 25)
[ -n "$out" ] && { echo; echo "## External scripts without integrity (SRI)"; echo "$out"; }
out=$(_run -e 'target=.?_blank' | grep -v 'noopener' | cut -c1-200 | head -n 25)
[ -n "$out" ] && { echo; echo "## target=_blank without noopener"; echo "$out"; }
out=$(_run -e 'http://[A-Za-z0-9]' | grep -vE 'localhost|127\.0\.0\.1|0\.0\.0\.0|w3\.org|schemas\.|xmlns' | cut -c1-200 | head -n 25)
[ -n "$out" ] && { echo; echo "## Plain http:// references"; echo "$out"; }

echo; echo "# 10. UPLOADS, BOTS, AI, GAMES"
hits "Upload handlers (review each)" 'multer|\$_FILES|request\.files|type=.file'
hits "Bot / admin command code" 'BOT_TOKEN|TELEGRAM|setWebhook|getUpdates|is_admin|ADMIN_ID' -i
hits "AI API usage (key must be server-side)" 'openai|anthropic|gemini|chat\.completions|messages\.create' -i
hits "Client-side game values saved locally" 'localStorage\.setItem\(.{0,40}(score|coins|money|level|gold|gems)' -i

echo; echo "# 11. NEXT COMMANDS (not run by this script)"
echo "gitleaks detect --source . --redact          # secrets incl. git history"
echo "osv-scanner --lockfile package-lock.json     # or requirements.txt"
echo "npm i --package-lock-only --ignore-scripts && npm audit --omit=dev"
echo "semgrep --config p/owasp-top-ten .           # needs rule download"
echo
echo "Scan finished. Review every lead manually before reporting."
