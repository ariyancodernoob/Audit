# 03 — Auto-Detection Map and Evidence Ladder

**Rule: the user only uploads the code. Do NOT run an interview and do NOT ask the questions below upfront.** This file is (1) a map of what to detect from the code yourself, and (2) the short list of things you may ask for AT THE END of the report. Every question in groups A–P is also a thing to detect: if the answer is visible in the code, config files or the live site, take it from there and never ask.

## Evidence ladder (a score is always given; missing evidence lowers it)
1. **Code received** → full audit and a score now. No code → NOT SCORED, ask for the upload.
2. **Found in the code** (`firestore.rules`, `storage.rules`, `firebase.json`, `supabase/migrations`, `vercel.json`, `netlify.toml`, `_headers`, `Dockerfile`, `.github/workflows`, `package.json`, lockfiles, `.env.example`): use it as evidence.
3. **Not in the code** (rules that live only in a console, host settings, DNS, registrar 2FA, Atlas network access): mark UNVERIFIED, apply the caps in file 04, and list it under "Evidence still needed" with: what to send, how to get it (one line), and the score it would unlock ("Score now: X · if this passes: Y").
4. At most five evidence requests per report, highest score impact first. Never ask for secrets.

## How to ask (end of report only)
Simple words, in the user's language, one line per item, answerable with a screenshot or one word. "I don't know" → UNVERIFIED plus a one-line way to find out.

## What the zip should contain
- Include: all source code, config files, `package.json` / `requirements.txt` and lockfiles, `firebase.json`, rules files, `vercel.json` / `netlify.toml`, `Dockerfile`, `.github/workflows`, `.env.example`.
- Exclude: `node_modules`, build output, the real `.env` (replace values with `XXXX`), real keys, user data dumps.
- Keep `.git` if the user is comfortable: it lets the audit find secrets that were committed in the past. If not, ask the user to confirm they never committed a key.
- If the real `.env` was already uploaded by mistake: tell the user to rotate every key in it.

## A. Project basics
1. Project name and one-line purpose?
2. Who will use it (only you, friends, public)? Roughly how many users?
3. What is the most valuable or sensitive thing in it (accounts, photos, chats, payments, location, ID info, nothing)?
4. Is it already live, or only on your device?
5. Did you write it yourself, or was most of it written by AI (Manus, Claude, ChatGPT, Gemini, Cursor, AI Studio, Lovable, Bolt, etc.)?

## B. Stack
1. Type: static website, web app, PWA, Android app, desktop app, Telegram/Discord bot, game, API, AI app, smart contract?
2. Languages and frameworks (HTML/JS, React, Next.js, Python/Flask/Django/FastAPI, Node/Express, PHP, Three.js, etc.)?
3. Is there a backend? If no backend: does any file contain an API key, or call a paid/private API directly?
4. Which external services do you use (Firebase, Supabase, MongoDB Atlas, Cloudflare, Stripe/bKash/Nagad/SSLCommerz, OpenAI/Anthropic/Gemini, Google Maps, EmailJS, Telegram, etc.)?

## C. Hosting and deployment
1. Where is it hosted (Vercel, Netlify, GitHub Pages, Cloudflare Pages, VPS, shared hosting, Render, Railway, Replit, own PC)?
2. Own domain? Where was the domain bought? Is 2FA on the registrar and on the host?
3. Does the site force HTTPS? Is Cloudflare or another CDN in front?
4. Who can deploy (only you, team)? Is the code in a public or private GitHub repo?
5. Screenshots to request: host environment-variables page (names only, hide values), domain/DNS records page, Cloudflare SSL/security settings if used, GitHub repo visibility and Actions settings.

## D. Login and users
1. Is there a login? Which kind (email+password, Google, phone OTP, Telegram login, admin password only, none)?
2. Where are passwords stored and how (plain, hashed, handled by Firebase/Supabase Auth)?
3. Are there roles (user, admin, moderator)? Where is the admin check done: in the browser JS or on the server?
4. Password reset: how does it work?
5. Is 2FA available? Is there a limit on wrong login attempts?
6. Can a user see or change another user's data by changing an ID in the URL or request? (Ask permission to describe how to test this on their own site safely.)

## E. Database and data (most important)
1. Where is the data kept (Firebase Firestore/Realtime DB, Supabase, MongoDB, MySQL/Postgres, SQLite file, JSON file, `localStorage` only, Google Sheets)?
2. Who can read the data? Who can write it? (Anyone / any logged-in user / only the owner of the record / only server.)
3. What personal data is stored (name, email, phone, address, photos, location, chat messages, NID)?
4. Are the database rules/policies written by you, by AI, or still the default/test mode?
5. Screenshots or exports to request by database:
   - Firebase Firestore / Realtime DB / Storage: the **Rules** tab for each. Also Authentication → Settings → Authorized domains.
   - Supabase: Table editor showing "RLS enabled" per table; Authentication → Policies; Storage → bucket public/private setting. Confirm which key the frontend uses (anon vs service_role) without showing the key.
   - MongoDB Atlas: Network Access list (is `0.0.0.0/0` there?), Database Access users and roles (no key/password in the screenshot).
   - MySQL/Postgres on a VPS: which port is open to the internet, whether a DB user other than root is used (give the output of the firewall rules, not passwords).
   - SQLite/JSON files: where the file lives and whether it can be downloaded by URL.
6. Are there backups? Where are they stored and who can access them?

## F. Files and uploads
1. Can users upload files or images? What types, what size limit?
2. Where are uploads stored (server folder, Firebase Storage, Supabase Storage, Cloudinary, S3)? Is that storage public?
3. Are uploaded files shown to other users?

## G. Secrets and keys
1. List the names of all keys/tokens you use (names only, not values).
2. Where does each live: `.env`, hosting settings, inside the code, inside the browser JS?
3. Are keys restricted (by domain, IP, API scope, spending limit)?
4. Has a key ever been pasted in a public place (GitHub, chat, screenshot, Discord)?

## H. Payments (if any)
1. Which provider? Is the payment confirmed by the server/webhook or by the browser redirect?
2. Does the server check the amount, or does the browser send the price?
3. Is the webhook signature verified?

## I. Third-party code
1. Which external scripts and CDNs are loaded (analytics, fonts, libraries, chat widgets, ads)?
2. Do you use any package you do not recognise or that AI suggested?
3. Do you have `package-lock.json` / `yarn.lock` / `requirements.txt` with versions?

## J. Telegram / Discord bots
1. Polling or webhook? Is there a webhook secret?
2. Who is allowed to use admin commands? How is that checked (user ID allowlist)?
3. What user data does the bot store? Does any command look up private individuals?
4. Is there a per-user rate limit?
5. Is the bot token only in an environment variable? Has it ever been shared?

## K. Mobile apps and PWAs
1. Android/iOS/PWA? How is it distributed (Play Store, APK file, website)?
2. Permissions requested? Any API key inside the app?
3. Does the app store tokens or personal data on the device? Where?
4. Is there a service worker? What does it cache?

## L. Games
1. Single-player offline or online with scores/accounts/purchases?
2. Are scores, coins, levels saved on the device or on a server?
3. Is there a leaderboard? How are scores submitted?
4. Any real-money or reward element?

## M. AI / LLM features
1. Which model/API? Is the API key in the frontend or the backend?
2. What goes into the prompt (user text, files, web pages, private data)?
3. What can the AI do (just answer, or call tools: send messages, run code, change data)?
4. Is there a per-user limit and a spending cap?

## N. Operations
1. Do you get any alert if something strange happens (errors, login spikes, big bills)?
2. Are logs kept? Do they contain passwords, tokens or personal data?
3. Is there a way to quickly take the site down or rotate keys if something goes wrong?
4. Who else has access (team members, freelancers, old collaborators)? Is access removed when someone leaves?

## O. Legal and privacy (brief)
1. Does the project collect personal data of other people? Is there a privacy notice?
2. Does any feature let someone find information about private individuals? (If yes, flag it and discuss the risk and legal side honestly.)

## P. Running and testing the project (automatic)
Detect the start command and port from `package.json` scripts, README, Dockerfile or the main file. If the project can start with dummy environment values, run the safe sandbox test automatically (SKILL.md, Phase 3). Create dummy accounts yourself for the access-control test if the project has its own login. Ask the user only if the project cannot start and one missing detail blocks the test, and then ask at the end of the report. If it cannot run, those checks stay UNVERIFIED and you give a safe test list the user can run.

## After the audit
Do not wait for confirmation. Put "What I understood (auto-detected)" at the top of the report: type, stack and versions, database, auth, hosting, where keys live, how it runs, and which parts came from the code and which are assumptions. If the user corrects something, re-audit that part.
