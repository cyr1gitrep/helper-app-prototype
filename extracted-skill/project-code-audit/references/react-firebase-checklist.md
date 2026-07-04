# React / Firebase / Firestore Checklist

Load this when the project is (or includes) a React frontend on a Firebase/Firestore backend. Use alongside `security-checklist.md` for the Firebase-specific security items — this file focuses on quality, performance, and architecture.

## React structure & state
- Prop drilling more than 2-3 levels deep — candidate for context or a state library, but only flag if it's actually causing pain (repeated boilerplate, hard-to-trace data flow), not just because it exists
- Mixed state-management approaches across the app (e.g. some features on Context, others on a state library, others on prop drilling) without a clear reason
- Components mixing data-fetching, business logic, and presentation in one file — harder to test and reuse, worth flagging when it's pervasive rather than occasional

## Performance
- Missing `useMemo`/`useCallback` where a component re-renders expensively on every parent render — but don't flag every instance; only where it's demonstrably on a hot path (large lists, frequent re-renders)
- Firestore listeners (`onSnapshot`) not unsubscribed on unmount — a real memory/cost leak, worth flagging every time it's found
- Large lists rendered without virtualization/pagination
- Images/assets not optimized or lazy-loaded

## Firestore data & query patterns
- N+1 query patterns: fetching a list, then looping to fetch related documents one at a time instead of a batched/joined read or denormalized field
- Unbounded queries (`.get()` with no `.limit()`) on collections that can grow large
- Missing composite indexes for queries that need them (check for `firestore.indexes.json` and whether it's actually kept in sync with the queries in code)
- Data modeling: is data denormalized sensibly for the app's read patterns, or is every screen doing several round-trips because the schema mirrors a relational mental model instead of Firestore's document model?
- Real-time listeners used where a one-time read would do (unnecessary open connections/cost)

## Cloud Functions (if present)
- Cold start sensitivity: heavy imports/initialization at module scope in functions that need to be fast
- Timeout/memory settings appropriate for what the function actually does
- Idempotency: functions triggered by Firestore writes that could double-fire (retries) and cause duplicate side effects (e.g. double-charging, duplicate emails)

## Environment & config
- Firebase config split correctly between environments (dev/staging/prod) rather than hardcoded to one project
- Build-time env vars (`REACT_APP_*` / `VITE_*` / etc.) used correctly — remember anything prefixed this way ships to the client, so it should never hold a real secret

## Accessibility (quick pass, not exhaustive)
- Interactive elements are actual buttons/links, not `div onClick`
- Images have alt text; forms have associated labels
- Color contrast isn't relied on as the only signal (e.g. error states)
