# Project Audit: [Project Name]

**Date:** [date]
**Scope:** [what was reviewed — full repo, specific directories, etc.]
**Stack detected:** [e.g. React + Firebase/Firestore, Node/Express + Postgres]

## Executive Summary

[3-5 sentences: overall health, the one or two things that matter most, and whether this is client/production-ready, pilot-ready, or still early-stage. Be direct — this is the part a busy reader will actually read.]

## Findings by Priority

### Critical
[Security holes, data-loss risks, broken core flows. Omit this heading entirely if there are none — don't write "No critical issues found" as its own section, just leave it out.]

**[Finding title]** — `path/to/file.js:line`
[What's wrong, why it matters, concrete fix.]

### High
[Same format as above — significant but not immediately catastrophic.]

### Medium
[Same format — worth fixing, not urgent.]

### Low
[Style/polish-level items. Keep this section short — don't pad it.]

## Docs vs. Reality

[Explicit comparison: what the README/architecture docs/plans claim vs. what's actually implemented. Call out drift by name. If there's no meaningful drift, say so in one line and move on.]

## Dependency Health

[Vulnerable packages found (with severity from the audit tool), outdated majors worth upgrading, anything abandoned/unmaintained carrying real weight in the app. Note if vulnerability scanning was skipped and why.]

## What's Working Well

[A short, honest list — not filler praise, but the specific things done right that are worth preserving as the project grows. This matters for calibration: it tells the reader what *not* to touch.]

## Recommended Next Steps

[3-7 concrete, ordered actions — not a restatement of every finding, but the actual sequence you'd tackle if this were your project. Tie each back to the relevant finding(s) above.]
