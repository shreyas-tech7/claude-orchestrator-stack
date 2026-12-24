---
name: "vibe-security-check"
description: "Pre-release security gate for AI-built web apps (Next.js, Supabase, Vercel): secrets, RLS, server validation, packages, auth, rate limits, CORS, uploads. Use before shipping or for \"is this safe to launch\"."
---

# Vibe Security Check

This checklist started from Nick Saraev's "Security For Vibe-Coded Apps" guide. It was rewritten, corrected and updated in November 2026.
Most security holes in AI-built apps come from five things: exposed secrets, missing or broken Row Level Security, no server-side validation, bad or outdated packages, and missing auth checks. Fix these five and the app is ahead of most vibe-coded apps. It is still not "100% secure". No app is.

## Which security tool, when
| Need | Tool |
|---|---|
| Fast gate before every release | this skill |
| Deep audit for apps with sign-in, personal data or payments, only on request | `security-audit` (cloudflare/security-audit-skill in a coding agent, or the SENTINEL audit skill in a chat app that accepts skills) |

Run this skill first. It is cheaper and catches most holes. Run the deep audit after the fixes, when the app handles accounts, money or personal data.

## Rules for this run
- Do not ask questions. Read the code, decide, and write your assumptions at the top of the report.
- Report first. Change code only when the request says "fix". Then fix on a new git branch, one finding at a time, and run the checks again after each fix.
- Scanner output counts more than your opinion. Run the free scanners in Step 2 when they are installed.
- "No finding" is not proof of safety. Mark what you could not verify as PARTIAL and say what would prove it.
- Never print a secret value in the report. Show the file, the line and the first 4 characters only.

## Step 1: Map the app (no findings yet)
1. If `graphify-out/GRAPH_REPORT.md` exists, read it first. If graphify is installed and there is no map, run `graphify update .`.
2. Record: framework and exact version (from package.json and the lockfile), database, auth provider, deploy target.
3. List every entry point: pages, API routes, route handlers, server actions, webhooks, cron jobs, edge functions.
4. Trace the data flow from user input to the database and back for the 3 most important flows.

## Step 2: Run the free scanners
Skip a scanner that is not installed and note it in the report. Do not install paid tools.
```bash
npm audit --omit=dev                 # or: pnpm audit, yarn npm audit, bun audit
gitleaks detect --source . --no-banner   # newer gitleaks: gitleaks git .
osv-scanner scan source -r .         # older osv-scanner: osv-scanner -r .
semgrep scan --config p/default --metrics=off --quiet
```
If the Supabase connector or CLI is available, also read the Supabase Security Advisor results (the `get_advisors` tool with type "security" in the Supabase connector, or the Advisors page in the dashboard).

## Step 3: Checklist
Give every item its own verdict: PASS (cite file:line), FAIL (full finding block), PARTIAL (say what is missing), N/A (say why). Do not group items.

### 1. Secrets
- 1.1 Hardcoded secrets in code, config, scripts or committed `.env` files. Search for `sk_live_`, `sk_test_`, `sk-`, `pk_live_`, `Bearer `, `eyJ`, `ghp_`, `gho_`, `github_pat_`, `xoxb-`, `xoxp-`, `AKIA`, and long random strings in quotes.
- 1.2 `.gitignore` covers `.env`, `.env.local`, `.env.production` and `.env*.local`. Check git history too (`git log --all --oneline -- '*.env*'` or the gitleaks result). A secret in history is exposed even after deletion. The fix is to rotate the key, not only to delete the file.
- 1.3 No server secret uses a public prefix (`NEXT_PUBLIC_`, `VITE_`, `REACT_APP_`). Public prefixes go into the browser bundle. Never public: service role keys, Stripe secret keys, OpenAI or Anthropic keys, SMTP passwords, any key with write or admin access. The Supabase URL and the publishable (anon) key are public by design, which is fine only when RLS is correct.
- 1.4 No `console.log` or error screen prints env values or secrets to the browser.
- 1.5 Production source maps are off (`productionBrowserSourceMaps`, Vite `build.sourcemap`).
- 1.6 The app fails fast at startup when a required env var is missing.
- Note: renaming variables to hide keys does not protect them. A key in client code is exposed no matter what the variable is called. Keep secrets on the server.

### 2. Database (Supabase, Firebase, or any database the browser can reach)
- 2.1 RLS is enabled on every table in every exposed schema, including tables made in the SQL editor or by migrations.
- 2.2 Every RLS table has policies. RLS with no policies returns empty results, which looks like a bug. "Click enable" is only half the fix. Write the policies.
- 2.3 Every INSERT and UPDATE policy has a `WITH CHECK` clause. Without it, a user can insert rows as someone else or move a row to another owner.
- 2.4 Policies get identity from `auth.uid()`, never from `auth.jwt()->'user_metadata'` (users can edit their own metadata).
- 2.5 The service role key is only in server code that truly needs to bypass RLS (admin jobs, webhooks). Never in a component or a client bundle.
- 2.6 Storage: Supabase buckets are private by default. Check that no bucket with user uploads is set to public, and that no broad SELECT policy on `storage.objects` lets anyone list or read other users' files.
- 2.7 No raw SQL built with string concatenation or template literals. Check `.rpc()` functions and any `pg` or `postgres.js` queries.
- 2.8 `SECURITY DEFINER` functions do not expose data or skip RLS by accident.

### 3. Authentication and sessions
- 3.1 Auth middleware exists and its matcher covers the protected paths. File name: `middleware.ts` on Next.js 15 and older, `proxy.ts` on Next.js 16 and newer.
- 3.2 Routing is default-deny: an allowlist of public routes, so new routes are protected automatically.
- 3.3 Server code checks identity with `supabase.auth.getClaims()` (current Supabase advice for protecting pages and data) or `getUser()`. It never trusts `getSession()` on the server, because that only reads the cookie without verifying it.
- 3.4 The Next.js version is patched for CVE-2025-29927 (middleware bypass with the `x-middleware-subrequest` header): 14.x must be 14.2.25 or newer, 15.x must be 15.2.3 or newer. Also confirm that each route handler and server action checks auth itself. Middleware alone is not enough.
- 3.5 The `/auth/callback` route exchanges the code safely, handles errors, and does not put tokens in URLs or logs.
- 3.6 Session tokens live in httpOnly cookies, not localStorage or sessionStorage.
- 3.7 Every API route that touches user data checks auth before it does anything. Look hardest at routes added late in the build.
- 3.8 OAuth validates callback URLs and uses the state parameter. Password reset tokens expire and work once.

### 4. Server-side validation
- 4.1 Every API route and server action validates input with a schema library (Zod, Valibot, Yup, ArkType) on the server. Frontend validation is UX, not security.
- 4.2 Write operations take the user ID from the verified session, never from the request body.
- 4.3 User content rendered as HTML is sanitized. Look for `dangerouslySetInnerHTML`, `v-html`, `[innerHTML]`.
- 4.4 State changes use POST, PUT, PATCH or DELETE, never GET.
- 4.5 Error responses do not leak stack traces, SQL errors, file paths or env var names.
- 4.6 Webhooks (Stripe, GitHub, others) verify the signature before doing anything.

### 5. Packages
- 5.1 Audit results from Step 2, grouped by severity.
- 5.2 No hallucinated or look-alike packages. For each dependency you do not recognize, run `npm view <name> time.created repository.url` and check the weekly downloads. New, low-download packages with near-miss names are a red flag (slopsquatting).
- 5.3 A lockfile is committed.
- 5.4 Auth, crypto and framework packages are not outdated (`npm outdated`).
- 5.5 No unused dependencies (each one is extra attack surface).

### 6. Rate limiting
- 6.1 Routes that call paid APIs (OpenAI, Anthropic, Stripe, email, SMS) are rate limited, so nobody can run up the bill.
- 6.2 Login, signup, password reset and OTP routes are rate limited.
- 6.3 Limits run on the server with a shared store (Upstash Redis free tier, or a Supabase table), not in memory that resets on every deploy.

### 7. CORS
- 7.1 Private API routes do not send `Access-Control-Allow-Origin: *`.
- 7.2 `Access-Control-Allow-Credentials: true` only appears with specific origins.

### 8. File uploads
- 8.1 Type and size are checked on the server by content (MIME sniffing), not only by file extension.
- 8.2 Public uploads (avatars) and private uploads (documents) use different buckets or policies.
- 8.3 Uploaded files cannot run on the server.

## Finding block (use for every FAIL)
```
FINDING #N  |  Severity: CRITICAL / HIGH / MEDIUM / LOW  |  Checklist item: 2.3
Location: path/to/file.ts:42        CWE: CWE-639 (Authorization Bypass Through User-Controlled Key)
What is wrong: plain-English description.
What an attacker can do: the real-world impact.
Vulnerable code:  (exact snippet)
Fix:              (corrected snippet, ready to paste)
Effort: about N minutes
```

## Final report
1. Posture rating: CRITICAL (active data exposure or auth bypass, fix now), NEEDS WORK, ACCEPTABLE, or STRONG, with one paragraph of why.
2. Critical and high findings.
3. Quick wins (under 10 minutes each).
4. Fix plan: all findings ordered by severity, then by effort, with time estimates.
5. What is already done right (so nobody breaks it).
6. One-line checklist summary, for example: `1.1 PASS  1.2 PASS  1.3 FAIL  1.4 PASS  1.5 PARTIAL ...`
7. Scanner summary: which ran, what they found, which were not installed.
8. Plain recap for the user: 3 to 5 short sentences on what matters most and what to do first.

## Before you finish
- Every checklist item has a verdict.
- Every FAIL has a fix snippet.
- No secret value appears in the report.
- If fixes were applied: the checks ran again and the report shows before and after.