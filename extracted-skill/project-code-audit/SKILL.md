---
name: project-code-audit
description: Audits a code/development project folder — reviewing code quality, security vulnerabilities, performance issues, architecture consistency, and dependency health, and cross-checking the actual implementation against any project docs/plans found (README, architecture docs, specs, roadmaps, business plans) to flag drift between what was planned and what got built. Use this whenever the user asks to "audit", "review", or "check over" a codebase or project folder, wants a health check before a client handoff, launch, or investor/stakeholder demo, asks "is this code any good" or "what's wrong with this project" or "what am I missing", or wants to catch security/performance issues before shipping. Especially tuned for React/Firebase/Firestore stacks but works for any language or framework. Trigger even if the user doesn't say "audit" — e.g. "look through my project and tell me what needs fixing" or "sanity check this before I send it to the client" should also trigger this.
---

# Project Code Audit

A full-project review: not just a linter pass, but a check on whether the code is solid, safe, fast, coherently structured, and actually matches what the docs/plans say it should be.

## Why this matters

Most code reviews only look at the code. But a project also has an intent — captured in READMEs, architecture docs, business plans, roadmaps — and one of the most valuable (and most skipped) things an audit can do is catch when the code has drifted from that intent: a Phase 1 MVP doc describing a simple flow while the code has grown three unused abstraction layers, or a security-rules doc promising row-level access while the actual Firestore rules are wide open. Treat the docs as a source of truth to check *against*, not just background reading.

## Workflow

### 1. Scope the project

Confirm (or infer from context) the project folder path. If the user references a project you already have context on (e.g. from memory or earlier in the conversation), use that — don't ask for information you already have. Only ask a clarifying question if the path is genuinely ambiguous or missing.

### 2. Inventory pass

Before diving into files, get the lay of the land. Look for:
- **Stack signals**: `package.json`, `requirements.txt`, `Cargo.toml`, `firebase.json`, `.firebaserc`, framework config files
- **Docs/plans**: `README*`, `ARCHITECTURE*`, `PLAN*`, `ROADMAP*`, `docs/`, any business-plan or spec files sitting in the repo
- **Structure**: directory layout, where source lives, where tests live (if any)
- **Config/environment**: `.env*` files (don't read secret values — just note whether env vars are used correctly vs. hardcoded), CI config, `.gitignore`
- **Dependency manifests and lockfiles**

Use `bash` (`find`, `tree`, `grep`, `wc -l`) to build this picture efficiently rather than opening every file one by one. For large projects, sample strategically: skim entry points, core business logic, and anything touching auth/data/payments in full; spot-check the rest.

### 3. Read the docs/plans

Extract what the project *claims*: intended architecture, tech stack, current phase/roadmap position, and any explicit constraints or decisions (e.g. "no third-party auth providers", "must work offline-first"). Hold onto this — it's the baseline for the drift-check in step 5.

### 4. Run the checks

Work through the five lenses below. Load the relevant reference file only when it's useful for the stack you're looking at — don't load all of them for every audit.

- **Code quality** → `references/general-code-quality.md`
- **Security** → `references/security-checklist.md`
- **Performance** — covered inline below, plus framework-specific notes in the stack reference file
- **React/Firebase/Firestore specifics** (if detected) → `references/react-firebase-checklist.md`
- **Dependency health** — covered inline below

**Performance**, quickly: look for obvious N+1 patterns (queries/requests in loops), unbounded/unpaginated data fetches, missing memoization on expensive renders or computations, large unoptimized assets, and anything doing synchronous work that blocks a critical path (main thread, request handler, build).

**Dependency health**, quickly: check for known-vulnerable packages (run `npm audit` / `pip-audit` / equivalent if the toolchain is available in this environment — see Network access note below), abandoned or unmaintained packages doing heavy lifting, major version mismatches between related packages, and duplicate packages solving the same problem.

**Architecture consistency**: does the code follow one coherent pattern, or are there competing conventions from different points in time (e.g. half the components use hooks + context, half use a different state pattern)? Inconsistency itself is a finding — it raises the cost of every future change.

Network access note: this environment can reach `npmjs.org`/`registry.npmjs.org` and `pypi.org`, so `npm audit` and `pip-audit`-style checks against public registries are possible. If a project uses private registries or the check fails, note that dependency-vulnerability scanning was skipped and why, rather than silently omitting it.

### 5. Check for drift against the docs

Compare what you found in step 4 against what the docs in step 3 claimed. Call out mismatches explicitly — this is often the most useful section for a solo developer or freelancer who wrote the plan weeks ago and has since drifted from it under time pressure.

### 6. Write the report

Use the structure in `assets/report-template.md`. A few things that make an audit report actually useful instead of just a wall of observations:

- **Prioritize.** Lead with what actually matters (security holes, data-loss risks, broken user flows) before style nits. Use plain-text severity headers: Critical / High / Medium / Low — no emoji or color coding.
- **Be specific.** Cite file paths and line numbers or function names, not vague categories. "Error handling could be improved" helps no one; "`src/api/checkout.js:42` — the Stripe webhook handler doesn't verify the signature, so anyone can POST a fake `payment_succeeded` event" is actionable.
- **Give the fix, not just the problem.** Each finding should say what to do about it, briefly. If the fix is genuinely involved, say so and outline the approach rather than a one-liner.
- **Don't manufacture findings.** If a section is clean, say so plainly and move on — padding a report with minor nitpicks to look thorough wastes the reader's time and buries the findings that matter.

Save the report as a Markdown file to the outputs directory (see file-creation conventions) unless the user asks for something else (e.g. a Word doc for a client — in that case use the docx skill).

## A note on tone

This is a diagnostic tool, not a grading rubric. Findings should read like an experienced collaborator flagging real risk, not a checklist being dutifully filled out. If the project is in genuinely good shape, the report should say that clearly rather than hedging or inventing issues to seem thorough.
