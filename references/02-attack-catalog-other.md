# 02 — Other Attack Catalog (non-web and cross-cutting)
Use the sections that match the project type. Each ID gets PASS / FAIL / UNVERIFIED / N/A (with a reason). The honest note: no list can contain every technique that will ever exist. These cover all major categories; for anything new, use MITRE ATT&CK, OWASP (Top 10, API, Mobile, LLM) and CWE Top 25 as the live reference.

## M. Mobile apps (Android APK, iOS, hybrid, PWA)
| ID | Attack | Check | Fix |
|---|---|---|---|
| M01 | APK reverse engineering / repackaging | Secrets or paid-feature logic inside the app | Move secrets and logic to the backend; code shrinking/obfuscation as a delay only |
| M02 | Hardcoded keys / URLs of admin APIs | Strings in source, `strings.xml`, JS bundle | Backend proxy, per-user tokens |
| M03 | Insecure local storage | Tokens/passwords in SharedPreferences, plain files, `localStorage` | Keystore/Keychain, EncryptedSharedPreferences |
| M04 | SSL pinning bypass / cleartext traffic | `usesCleartextTraffic=true`, custom TrustManager accepting all | HTTPS only, proper validation, pinning for high-risk apps |
| M05 | Deep link / intent hijack | Exported activities, unverified deep links | `android:exported=false`, App Links verification, validate intent data |
| M06 | Tapjacking / overlay | Sensitive screens without overlay protection | `filterTouchesWhenObscured` |
| M07 | Malicious or leaky SDK | Ad/analytics SDKs with broad permissions | Minimise SDKs, review permissions |
| M08 | Clipboard / screenshot / backup leakage | `allowBackup=true`, sensitive data in clipboard | Disable backup, `FLAG_SECURE`, avoid clipboard for secrets |
| M09 | Root / jailbreak abuse | Trust in client integrity for payments/scores | Server-side validation; Play Integrity / App Attest where needed |
| M10 | Insecure IPC / WebView | `setJavaScriptEnabled` + `addJavascriptInterface` with remote content, file access on | Load only trusted content, disable file access, validate bridges |
| M11 | Excess permissions | Permissions not needed by features | Remove them |
| M12 | PWA service-worker abuse | Caches sensitive responses, scope too wide, no update path | Cache only static assets, narrow scope, versioned updates |

## D. Desktop / native software (C/C++, Rust unsafe, Electron, installers)
| ID | Attack | Check | Fix |
|---|---|---|---|
| D01 | Buffer overflow / out-of-bounds | `strcpy`, `gets`, `sprintf`, unchecked indexes | Safe APIs, bounds checks, memory-safe language, ASAN in tests |
| D02 | Use-after-free / double free | Manual memory management | Smart pointers, RAII, memory-safe language |
| D03 | Integer overflow / format string | Arithmetic on sizes, `printf(userInput)` | Checked math, fixed format strings |
| D04 | DLL hijacking / search-order | Loading libraries by bare name | Absolute paths, signed libraries |
| D05 | Privilege escalation / unquoted service path | Services running as SYSTEM/root, weak file permissions | Least privilege, quoted paths, correct ACLs |
| D06 | TOCTOU race | Check then use on files | Atomic operations, file descriptors |
| D07 | Insecure auto-updater | Updates over HTTP or unsigned | Signed updates over HTTPS, verify signature |
| D08 | Electron risks | `nodeIntegration: true`, `contextIsolation: false`, remote content | Disable nodeIntegration, enable contextIsolation, CSP, sandbox |
| D09 | Code injection / plugin loading | Loading unsigned plugins/scripts | Signed plugins, allowlist |

## N. Network
| ID | Attack | Check | Fix |
|---|---|---|---|
| N01 | MITM, sniffing, SSL stripping | Plain HTTP/FTP/Telnet in use | TLS everywhere, HSTS |
| N02 | ARP/DNS spoofing, DNS poisoning | Local network trust, no DNSSEC | Segmentation, DNSSEC, encrypted DNS |
| N03 | DNS tunneling / exfiltration | Unusual DNS volume | DNS monitoring, egress filtering |
| N04 | Port scan / exposed services | DB (3306, 5432, 27017, 6379), SSH, RDP, admin ports open to the internet | Firewall, private network, VPN, bind to localhost |
| N05 | Replay attacks | Requests/tokens reusable | Nonces, timestamps, short expiry |
| N06 | SYN flood / amplification DDoS | Open resolvers, UDP services | Rate limiting, CDN, close unused services |
| N07 | BGP hijack / VLAN hopping | Infra-level | Provider-level controls, VLAN hygiene |
| N08 | Default credentials on devices | Routers, cameras, admin panels | Change defaults, disable remote admin |

## R. Wireless, Bluetooth, NFC, RFID
| ID | Attack | Check | Fix |
|---|---|---|---|
| R01 | Evil twin / rogue AP / deauth | Open Wi-Fi, no 802.11w | WPA3, strong passphrase, protected management frames |
| R02 | WPA handshake capture / WPS attack | WPS on, weak passphrase | WPS off, long random passphrase |
| R03 | Bluetooth attacks (bluejacking, bluesnarfing, BLE sniffing) | Discoverable device, no pairing security | Secure pairing, minimal discoverability |
| R04 | NFC relay / RFID cloning | Static-ID access cards | Cards with cryptographic auth, distance bounding |

## CL. Cloud and DevOps
| ID | Attack | Check | Fix |
|---|---|---|---|
| CL01 | Public storage bucket (S3, GCS, Firebase Storage, Supabase Storage) | Anonymous list/read/write | Private by default, signed URLs, tight rules |
| CL02 | Leaked IAM / service-account keys | Keys in code, CI logs, images | Rotate, short-lived credentials, least privilege |
| CL03 | Metadata service abuse | SSRF reaching `169.254.169.254` | IMDSv2, block link-local ranges |
| CL04 | Container escape / exposed Docker socket / K8s dashboard | Privileged containers, `/var/run/docker.sock` mounted | Non-root, drop capabilities, no socket mount, auth on dashboards |
| CL05 | CI/CD / GitHub Actions injection | See W55 | See W55 |
| CL06 | Terraform / IaC state leak | State files in repo or public bucket | Remote encrypted state, no secrets in code |
| CL07 | Dependency confusion / typosquat / malicious package | See W52–W53 | See W52–W53 |
| CL08 | Over-permissive database network access | MongoDB Atlas `0.0.0.0/0`, RDS public | IP allowlist, private networking |
| CL09 | Over-permissive CORS / API keys without restriction | Google/Maps/Firebase keys with no referrer or API restriction | Restrict keys by domain, API and quota |
| CL10 | Serverless function abuse | No auth/limits on public functions, big bills | Auth, quotas, budget alerts |

## A. Authentication, identity and cryptography (systems level)
| ID | Attack | Check | Fix |
|---|---|---|---|
| A01 | Password cracking / rainbow tables | Hash algorithm | argon2id/bcrypt with salt |
| A02 | Pass-the-hash / Kerberoasting / golden ticket | Windows/AD environments | Tiered admin, strong service account passwords, monitoring |
| A03 | MFA fatigue, SIM swap | SMS-only 2FA | App/hardware-key 2FA, number matching |
| A04 | Token theft | Long-lived tokens, tokens in URLs/logs | Short expiry, rotation, no tokens in URLs |
| A05 | Padding oracle / side channel / timing | Custom crypto, `==` on secrets | Vetted libraries, constant-time compare |
| A06 | Weak randomness | Non-crypto RNG for security values | CSPRNG |
| A07 | Downgrade attacks | Old protocol versions enabled | Disable legacy versions |

## S. Social engineering and human factors
| ID | Attack | Check | Fix |
|---|---|---|---|
| S01 | Phishing / spear phishing / smishing / vishing / QR phishing | Staff and users can be tricked into giving credentials | Awareness, 2FA with phishing-resistant keys, SPF/DKIM/DMARC |
| S02 | Business email compromise / pretexting | Payment or access changes by email/chat only | Out-of-band verification for payments and access |
| S03 | Deepfake voice/video | Voice-only approvals | Verification codes, second channel |
| S04 | Insider threat / over-broad access | Shared admin accounts, ex-members still have access | Least privilege, individual accounts, offboarding checklist |
| S05 | Account takeover of the developer | No 2FA on GitHub, hosting, domain, email, Telegram | 2FA everywhere, hardware key for the main email |

## X. Malware and endpoint (developer machine and users)
| ID | Attack | Check | Fix |
|---|---|---|---|
| X01 | Ransomware / trojan / RAT / spyware / infostealer / keylogger | Unknown downloads, cracked software, no backups | Updates, EDR/antivirus, offline backups, no cracked tools |
| X02 | Rootkit / worm / botnet / cryptojacking / fileless | Unexpected CPU, outbound traffic | Monitoring, minimal software |
| X03 | Malicious browser extension | Extensions with broad permissions on the dev browser | Minimal extensions, review permissions |
| X04 | Poisoned project dependencies or AI-suggested commands | Running unknown install scripts | Review before running, use sandboxes |
| X05 | Stolen browser sessions / saved tokens on dev machine | Dev machine unprotected | Disk encryption, screen lock, separate profiles |

## L. AI / LLM features
| ID | Attack | Check | Fix |
|---|---|---|---|
| L01 | Prompt injection (direct and via web pages, files, emails) | Untrusted text enters the prompt | Treat all input and retrieved content as untrusted, separate instructions from data |
| L02 | Jailbreak | System prompt as the only protection | Server-side policy checks, output filtering |
| L03 | Insecure output handling | Model output used in `eval`, SQL, shell, `innerHTML` | Treat output as untrusted, validate and escape |
| L04 | Excessive agent permissions / tool abuse | Tools can send mail, delete files, spend money without approval | Least privilege, human approval for risky actions |
| L05 | Secrets in prompts / system prompt leakage | API keys or private data in the prompt | Keep secrets out of prompts |
| L06 | Data leakage across users | Shared memory/context between users | Per-user isolation |
| L07 | Model/API key theft, cost abuse | Key in frontend, no per-user limit | Backend proxy, quotas, budget caps |
| L08 | Data poisoning / training-data leakage / model extraction | User-submitted data used for training or RAG without review | Review, access control on knowledge bases |
| L09 | Adversarial inputs / backdoored models | Unvetted model files (pickle) | Safe formats (safetensors), trusted sources |

## G. Games and bots (Telegram, Discord, browser games)
| ID | Attack | Check | Fix |
|---|---|---|---|
| G01 | Bot token leak | Token in code, repo, logs, client JS | Env variable, rotate via BotFather if leaked |
| G02 | Missing admin/permission check on commands | `/admin`, `/broadcast`, `/ban` runnable by anyone | Check user ID against an allowlist server-side |
| G03 | Webhook spoofing | Webhook URL without secret token/path | Telegram `secret_token`, verify signature, unguessable path |
| G04 | Command flood / spam / cost abuse | No per-user rate limit, expensive commands | Per-user limits, cooldowns, queues |
| G05 | Injection through user messages | Message text used in SQL/shell/HTML/eval | Parameterise, escape, never eval |
| G06 | Data exposure by bots | Bot reveals other users' data or logs | Scope data per user, minimise stored data |
| G07 | Client-side trust (score, coins, level, save files) | Values stored/sent by the client and believed | Server validates and recomputes; sanity limits; signed saves for offline games |
| G08 | Speed hack / memory edit / packet manipulation | Authoritative logic on the client | Server-authoritative logic for anything competitive or paid |
| G09 | Item duplication / replay | No idempotency, no transaction | Transactions, unique IDs |
| G10 | Leaderboard forgery | Scores posted by client without proof | Server-side validation, replay checks, rate limit |
| G11 | Auto-bot / macro | No behavioural checks | Rate and pattern limits, CAPTCHA at key points |
| G12 | Abuse of OSINT/lookup bots | Bot can be used to target private individuals | Legal and ethical limits, logging, abuse controls, remove features that expose private people |

## B. Blockchain / Web3
| ID | Attack | Check | Fix |
|---|---|---|---|
| B01 | Reentrancy | External calls before state updates | Checks-effects-interactions, reentrancy guards |
| B02 | Flash loan / oracle manipulation / front-running | Single-source price oracle | TWAP/multiple oracles, commit-reveal |
| B03 | Integer/overflow, access control bugs | Old compilers, missing `onlyOwner` | Solidity 0.8+, role checks, audits |
| B04 | Private key theft | Keys in code or `.env` on shared machines | Hardware wallet, multisig |
| B05 | Malicious approval phishing / drainers | Unlimited token approvals, fake sites | Limited approvals, domain protection |
| B06 | Bridge exploits / rug pull | Admin keys can drain funds | Timelocks, multisig, audits |

## H. Hardware / IoT
| ID | Attack | Check | Fix |
|---|---|---|---|
| H01 | Firmware extraction, UART/JTAG access | Debug ports left open | Disable debug, secure boot |
| H02 | Default credentials | Factory password unchanged | Unique per-device passwords |
| H03 | Rolling-code replay, BLE sniffing | Weak wireless protocol | Encrypted, authenticated protocols |
| H04 | BadUSB / evil maid / cold boot | Unlocked machines, no disk encryption | Disk encryption, port control, screen lock |
| H05 | Unsigned firmware updates | Update path accepts any file | Signed updates |

## P. Database and data handling
| ID | Attack | Check | Fix |
|---|---|---|---|
| P01 | Open DB rules (Firebase "test mode", Supabase RLS off, public Mongo) | Rules/policies screenshots | Deny by default; per-user rules; RLS on every table |
| P02 | Default/weak DB credentials, DB reachable from the internet | Connection settings, firewall | Strong unique passwords, private network, IP allowlist |
| P03 | Exposed backups and exports | Public bucket/URL with dumps | Private, encrypted, short-lived signed URLs |
| P04 | Unencrypted sensitive data at rest | Raw emails/phones/ID/photos | Encrypt sensitive fields, minimise collection |
| P05 | Over-privileged DB users / service keys in the client | `service_role` or admin SDK key in frontend | Client uses anon/limited key only |
| P06 | Data exfiltration / scraping / doxxing / metadata leaks | Public profiles, EXIF in uploads, enumerable IDs | Strip metadata, rate limit, privacy defaults |
| P07 | No audit log | Cannot tell who changed what | Log security-relevant events (without secrets) |

## E. Email
| ID | Attack | Check | Fix |
|---|---|---|---|
| E01 | Email spoofing | SPF/DKIM/DMARC | Publish and enforce |
| E02 | Email bombing / form abuse | Contact forms or signup mails with no limit | Rate limit, CAPTCHA, confirm-before-send |
| E03 | Malicious attachment / reply-chain hijack | Staff opening unknown attachments | Filtering, awareness |
| E04 | Header injection in mail forms | `To`/`Subject` built from input | Strip newlines, fixed recipients |

## Y. Physical
| ID | Attack | Check | Fix |
|---|---|---|---|
| Y01 | Stolen/lost device | No disk encryption or screen lock | Full-disk encryption, remote wipe |
| Y02 | Shoulder surfing / tailgating / dumpster diving / USB drop | Shared spaces, notes with passwords | Screen privacy, shred, no unknown USB |
