# General Code Quality Checklist

Applies regardless of language/framework. The goal isn't stylistic purity — it's flagging things that will cost real time or cause real bugs down the line.

## Structure & readability
- Function/component size: anything doing five+ distinct things is a candidate for splitting
- Naming: does a name tell you what a thing does/holds without needing to open it? Vague names (`data`, `temp`, `handleStuff`) are a mild but real cost, worth a mention if pervasive
- Duplication: the same logic copy-pasted in multiple places (a real maintenance risk) vs. superficially similar but distinct code (not actually duplication — don't flag this)
- Dead code: unused files, commented-out blocks left in, unreferenced exports

## Error handling
- Are errors caught where they can realistically happen (network calls, parsing, file I/O), or does a failure crash/silently no-op?
- Are caught errors actually handled (logged, surfaced to the user, retried) or swallowed with an empty `catch`?
- Consistent error handling pattern across the codebase, or a different approach in every file?

## Consistency
- One lint/format config actually being followed, or is there drift (mixed quote styles, inconsistent indentation, some files using async/await and others raw promise chains for no functional reason)?
- Consistent patterns for the same kind of problem across the codebase (e.g. one way of doing API calls, one way of managing form state) — competing patterns from different development eras are a real cost even if each one is individually fine

## Testing
- Is there a test suite at all? For what fraction of critical logic?
- Do tests actually assert meaningful behavior, or are they superficial ("renders without crashing")?
- Note the absence of tests as a finding for anything touching money, auth, or data integrity — it's lower priority for a solo prototype but worth flagging at increasing severity as the project matures toward production/client use

## Documentation vs. reality
- Does the README's setup/run instructions actually work as written?
- Do inline comments describe what the code actually does, or are they stale relative to a since-changed implementation? Stale comments are worse than no comments — they actively mislead.

## Git hygiene (if a `.git` folder is present)
- Commit messages: do they describe intent, or are they all `fix`, `update`, `wip`?
- Anything large/binary/generated committed that shouldn't be (build output, `node_modules`, large media files)
