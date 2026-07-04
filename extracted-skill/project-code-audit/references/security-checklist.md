# Security Checklist

Work through these categories. Not every category applies to every project — skip what's not relevant rather than forcing a finding.

## Secrets & credentials
- Any API keys, tokens, or credentials hardcoded in source (grep for common patterns: `API_KEY`, `SECRET`, `password =`, long base64-looking strings assigned to variables)
- `.env` files committed to git (check `.gitignore` covers them; check git history isn't already polluted if a `.git` folder is present)
- Client-side code shipping secrets that should be server-side only (e.g. a private API key referenced in frontend bundle code, not just build-time env vars)

## Authentication & authorization
- Are protected routes/endpoints actually checking auth, or just hiding UI (client-side-only gating is not security)
- Role/permission checks happening server-side, not just inferred from client state
- Session/token handling: expiry, refresh, storage location (localStorage vs httpOnly cookies — localStorage is readable by any injected script)
- Password handling: hashing (never plaintext or reversible encryption), no custom crypto

## Input validation & injection
- User input reaching a database query, shell command, or template without sanitization/parameterization
- File upload handling: type/size validation, path traversal risk in filenames
- XSS surface: unescaped user content rendered into the DOM (`dangerouslySetInnerHTML`, `v-html`, raw template interpolation of user strings)

## Firebase / Firestore specific
- Firestore/Realtime Database security rules: are they close to default-open (`allow read, write: if true`) anywhere it matters? Do rules actually enforce ownership (`request.auth.uid == resource.data.ownerId`) rather than just checking `request.auth != null`?
- Cloud Functions: are HTTP-triggered functions checking auth themselves (they don't inherit client SDK auth automatically)?
- Are Firebase config values (apiKey, etc.) mistaken for secrets? (Note: these are meant to be public in Firebase's model — the real security boundary is the security rules, not hiding the config. Flag *rules* issues, not the presence of a public config.)

## API & network
- CORS configuration: overly permissive (`*`) on endpoints that handle sensitive data or mutations
- Rate limiting / abuse protection on public-facing endpoints (signup, login, payment, anything costing money per call)
- Sensitive data in URLs (query strings get logged) rather than request bodies/headers

## Dependencies
- Known-vulnerable packages (via `npm audit`, `pip-audit`, or equivalent — see network access note in main SKILL.md)
- Packages with excessive/unnecessary permissions or postinstall scripts from low-trust sources

## Data exposure
- API responses returning more fields than the client needs (e.g. a `/users` endpoint returning password hashes or internal fields alongside display data)
- Error messages leaking stack traces, file paths, or internal implementation detail to end users in production
