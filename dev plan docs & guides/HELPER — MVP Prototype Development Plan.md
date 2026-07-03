**Document version:** 0.2.0 **Prepared by:** Cyrone Dumadag **Date:** June 23, 2026 **Scope:** Phase 2 — MVP Development **Changelog:** v0.2.0 — Track changelog template integration across 4 screens

---

## 1. Prototype Scope

The MVP prototype proves the core marketplace loop end-to-end: **Customer books a helper → Helper accepts → Service completes → Customer pays → Review left.**

Everything outside that loop is deferred post-pilot.

### In Scope

|Area|Features|
|---|---|
|Auth|Registration (customer + helper), login, role-based routing|
|Customer|Home/discovery, browse by category, helper profiles, booking flow (3 steps), active booking tracking, payment, review|
|Helper|Dashboard, job listings, accept/decline jobs, job status management, earnings summary|
|Admin|Basic dashboard — bookings overview, helper verification queue, platform activity log|
|Notifications|Push (FCM) for booking updates; in-app notification center|
|Payments|PayMongo — GCash primary, card secondary|

### Explicitly Deferred

- In-app chat/messaging
- Helper scheduling/availability calendar
- Advanced matching algorithm
- Business/enterprise accounts
- Mobile apps (iOS/Android) — web-first for MVP
- Background check integrations
- Referral program mechanics
- Featured listings / premium subscriptions

---

## 2. Screen Inventory

27 screens total across four user contexts.

### Auth / Onboarding (5)

1. Splash / Landing
2. Role Selection — Customer or Helper
3. Customer Registration
4. Helper Registration + Document Upload
5. Login (shared)

### Customer (12)

6. Home — categories, nearby helpers, recent activity
7. Service Category Listing
8. Helper Profile
9. Booking Step 1 — Service + Details
10. Booking Step 2 — Schedule
11. Booking Step 3 — Confirm + Summary
12. Booking Confirmation (success state)
13. **Active Booking Tracker** ← Track template
14. Payment Screen
15. Rate & Review (post-job)
16. **Booking History** ← Track template
17. Customer Profile + Settings

### Helper (7)

18. Helper Dashboard — stats + active job
19. Available Jobs List
20. Job Detail (with accept / decline)
21. **Active Job View** ← Track template (status progression)
22. **Job History** ← Track template
23. Helper Profile + Settings
24. Earnings Summary

### Admin (3)

25. Admin Dashboard — key metrics
26. Bookings Management Table
27. Helper Verification Queue

> **Note on Track template usage:** Screens 13, 16, 21, and 22 all share the same vertical-timeline data pattern. Build one adapter layer, drive four screens from it.

---

## 3. Template Asset — Track (Shadcn Studio)

### What it is

Track is a free changelog UI template from Shadcn Studio built entirely on shadcn/ui primitives. Its core structure is a vertical timeline of dated entries — each with a title, description, optional badge/tag, and a timestamp. That exact structure maps directly onto several HELPER data flows that are inherently chronological.

### Where it lives in the project

The downloaded template folder lives at:

```
X:\Systems\01_Projects\helper-app-prototype\development-docs\shadcn-nextjs-track-landing-page-2.0.0
```

Copy the relevant components from that location into the shared component tree — keep the original untouched as a reference:

```
helper-app/
├── src/
│   └── components/
│       └── track/              # adapted Track components live here
│           ├── Timeline.tsx
│           ├── TimelineEntry.tsx
│           ├── TimelineEntryBadge.tsx
│           └── index.ts
```

Work only from the copied/adapted versions in `src/components/track/`. The original template folder in `development-docs/` stays read-only.

### Adapting Track for HELPER

The template's changelog entry shape maps to a shared `TimelineEntry` type used across all four screens:

```ts
// src/types/timeline.ts
export type TimelineEntryStatus =
  | 'pending'
  | 'accepted'
  | 'in_progress'
  | 'completed'
  | 'cancelled'
  | 'paid'
  | 'review_left'

export interface TimelineEntry {
  id: string
  timestamp: Date
  title: string
  description?: string
  status: TimelineEntryStatus
  actor?: 'customer' | 'helper' | 'system'
  meta?: Record<string, string>   // flexible — booking ID, amount, rating, etc.
}
```

Each screen feeds this type differently:

|Screen|Data source|Entry =|
|---|---|---|
|13 Active Booking Tracker|`booking.statusLog[]`|Each status change on a single booking|
|16 Booking History|`bookings[]` by customerId|Each booking as one entry|
|21 Active Job View|`booking.statusLog[]`|Same as 13 — helper's POV|
|22 Job History|`bookings[]` by helperId|Each completed job as one entry|

### Status → badge color mapping

Override Track's default badge styles with HELPER's status colors via CSS variables in `globals.css`:

```css
/* Track badge overrides */
[data-track-status="pending"]     { --track-badge-bg: #FEF3C7; --track-badge-fg: #92400E; }
[data-track-status="accepted"]    { --track-badge-bg: #DBEAFE; --track-badge-fg: #1E40AF; }
[data-track-status="in_progress"] { --track-badge-bg: #EDE9FE; --track-badge-fg: #5B21B6; }
[data-track-status="completed"]   { --track-badge-bg: #D1FAE5; --track-badge-fg: #065F46; }
[data-track-status="cancelled"]   { --track-badge-bg: #FEE2E2; --track-badge-fg: #991B1B; }
[data-track-status="paid"]        { --track-badge-bg: #D1FAE5; --track-badge-fg: #065F46; }
```

### Firestore — statusLog subcollection

To drive the single-booking timeline (screens 13 and 21), add a `statusLog` subcollection to `bookings`:

```
bookings/{bookingId}/statusLog/{logId}
  - status: TimelineEntryStatus
  - actor: 'customer' | 'helper' | 'system'
  - note?: string
  - createdAt: Timestamp
```

Every time booking status changes (via tRPC mutation), a Cloud Function also writes a new `statusLog` entry. The timeline component listens to this subcollection in real time via `onSnapshot`.

---

## 4. Design System — Liquid Glass

Visual direction is Liquid Glass from `Visual_Design_Style_Direction` — translucent chrome that floats over cloud-like gradient backgrounds. Glass is navigation material, not content material.

### Color Tokens

```ts
// src/lib/tokens.ts
export const colors = {
  // Brand
  primary:   '#2563EB',  // Deep sky blue — CTA, active states
  secondary: '#6366F1',  // Indigo — accents, tags
  success:   '#22C55E',  // Confirmed, completed
  warning:   '#F59E0B',  // Pending, in-progress
  danger:    '#EF4444',  // Cancel, error

  // Glass surfaces
  glass:          'rgba(255,255,255,0.20)',
  glassBorder:    'rgba(255,255,255,0.35)',
  surface:        'rgba(255,255,255,0.65)',
  surfaceAlt:     'rgba(248,250,252,0.55)',

  // Gradient underlays (cloud-like)
  gradientA: '#BFDBFE',  // Sky blue
  gradientB: '#E0E7FF',  // Soft lavender
  gradientC: '#D1FAE5',  // Mint green

  // Text
  textPrimary:   '#0F172A',
  textSecondary: '#475569',
  textMuted:     '#94A3B8',
}
```

### Glass Component Recipe

```css
.glass-surface {
  background: rgba(255, 255, 255, 0.20);
  backdrop-filter: blur(16px) saturate(180%);
  -webkit-backdrop-filter: blur(16px) saturate(180%);
  border: 1px solid rgba(255, 255, 255, 0.35);
  border-radius: 20px;
  box-shadow:
    0 4px 24px rgba(0, 0, 0, 0.06),
    inset 0 1px 0 rgba(255, 255, 255, 0.5);
}
```

Blur depth scale: tooltips `blur(8px)` → cards `blur(16px)` → modal backdrops `blur(24px)`.

### Typography

```ts
fontFamily: {
  display: ['Plus Jakarta Sans', 'sans-serif'],  // Headlines
  body:    ['Inter', 'sans-serif'],              // UI text
  mono:    ['JetBrains Mono', 'monospace'],      // IDs, codes
}
```

### Track + Glass Integration

Track's timeline connector line and entry cards need to blend with the glass aesthetic. Override Track's default timeline rail in `src/components/track/Timeline.tsx`:

```tsx
// Replace Track's default connector with a glass-tinted vertical line
<div className="absolute left-4 top-0 bottom-0 w-px bg-gradient-to-b from-blue-200/60 via-indigo-200/40 to-transparent" />
```

Track entry cards should use `GlassCard` as their container rather than Track's default plain card — this makes them feel native to HELPER's visual system instead of a pasted-in widget.

### Page Background

```tsx
// src/components/layout/PageBackground.tsx
export function PageBackground() {
  return (
    <div className="fixed inset-0 -z-10 overflow-hidden">
      <div className="absolute -top-32 -left-32 w-96 h-96 rounded-full bg-blue-200/60 blur-3xl" />
      <div className="absolute top-1/3 -right-20 w-80 h-80 rounded-full bg-indigo-200/50 blur-3xl" />
      <div className="absolute bottom-0 left-1/4 w-72 h-72 rounded-full bg-emerald-100/60 blur-3xl" />
      <div className="absolute inset-0 bg-slate-50/80" />
    </div>
  )
}
```

---

## 5. Technical Architecture

### Project Structure

```
helper-app/
├── src/
│   ├── app/
│   │   ├── (auth)/
│   │   │   ├── login/
│   │   │   ├── register/
│   │   │   └── onboarding/
│   │   ├── (customer)/
│   │   │   ├── home/
│   │   │   ├── book/[helperId]/
│   │   │   ├── booking/[id]/
│   │   │   │   ├── page.tsx        # Active Booking Tracker — Track timeline
│   │   │   │   └── history/
│   │   │   │       └── page.tsx    # Booking History — Track timeline
│   │   │   └── profile/
│   │   ├── (helper)/
│   │   │   ├── dashboard/
│   │   │   ├── jobs/
│   │   │   │   ├── [id]/
│   │   │   │   │   └── page.tsx    # Active Job View — Track timeline
│   │   │   │   └── history/
│   │   │   │       └── page.tsx    # Job History — Track timeline
│   │   │   └── profile/
│   │   ├── (admin)/
│   │   │   ├── dashboard/
│   │   │   ├── bookings/
│   │   │   └── helpers/
│   │   └── api/trpc/[trpc]/
│   ├── components/
│   │   ├── ui/                     # shadcn/ui base components
│   │   ├── track/                  # Adapted Track components
│   │   │   ├── Timeline.tsx
│   │   │   ├── TimelineEntry.tsx
│   │   │   ├── TimelineEntryBadge.tsx
│   │   │   └── index.ts
│   │   ├── glass/                  # Liquid Glass wrappers
│   │   │   ├── GlassCard.tsx
│   │   │   ├── GlassSheet.tsx
│   │   │   ├── GlassNav.tsx
│   │   │   └── GlassModal.tsx
│   │   ├── booking/
│   │   ├── helper/
│   │   └── layout/
│   ├── server/
│   │   ├── trpc/routers/
│   │   │   ├── booking.ts
│   │   │   ├── helper.ts
│   │   │   ├── user.ts
│   │   │   └── review.ts
│   │   └── firebase/
│   ├── lib/
│   │   ├── firebase/
│   │   ├── paymongo/
│   │   └── validations/
│   ├── hooks/
│   ├── store/
│   └── types/
│       ├── timeline.ts             # Shared TimelineEntry type
│       └── index.ts
```

### Firestore Data Model

```
users/{uid}
  - uid: string
  - email: string
  - displayName: string
  - photoURL?: string
  - role: 'customer' | 'helper' | 'admin'
  - phone?: string
  - createdAt: Timestamp

helpers/{uid}
  - bio: string
  - categories: string[]
  - hourlyRate: number
  - location: GeoPoint
  - address: string
  - barangay: string
  - city: string
  - isVerified: boolean
  - isAvailable: boolean
  - rating: number              # denormalized average
  - completedJobs: number
  - idDocumentURL: string
  - status: 'pending' | 'verified' | 'suspended'

bookings/{bookingId}
  - customerId: string
  - helperId: string
  - categoryId: string
  - serviceDescription: string
  - scheduledAt: Timestamp
  - estimatedHours: number
  - totalAmount: number
  - platformFee: number
  - status: 'pending' | 'accepted' | 'in_progress' | 'completed' | 'cancelled'
  - paymentStatus: 'unpaid' | 'paid' | 'refunded'
  - paymongoPaymentId?: string
  - address: string
  - notes?: string
  - createdAt: Timestamp
  - updatedAt: Timestamp

bookings/{bookingId}/statusLog/{logId}      # ← drives Track timeline
  - status: TimelineEntryStatus
  - actor: 'customer' | 'helper' | 'system'
  - note?: string
  - createdAt: Timestamp

reviews/{reviewId}
  - bookingId: string
  - reviewerId: string
  - revieweeId: string
  - rating: number
  - comment: string
  - createdAt: Timestamp

categories/{categoryId}
  - name: string
  - icon: string
  - description: string
  - isActive: boolean

notifications/{notifId}
  - userId: string
  - type: 'booking_accepted' | 'booking_completed' | 'payment_received' | ...
  - title: string
  - body: string
  - bookingId?: string
  - isRead: boolean
  - createdAt: Timestamp
```

### Auth + Role Routing

```ts
// middleware.ts
export function middleware(req: NextRequest) {
  const token = req.cookies.get('__session')?.value
  const role = decodeRole(token)

  if (req.nextUrl.pathname.startsWith('/customer') && role !== 'customer')
    return NextResponse.redirect('/login')
  if (req.nextUrl.pathname.startsWith('/helper') && role !== 'helper')
    return NextResponse.redirect('/login')
  if (req.nextUrl.pathname.startsWith('/admin') && role !== 'admin')
    return NextResponse.redirect('/login')
}
```

### PayMongo Integration Flow

```
Customer confirms booking
  → tRPC mutation creates PayMongo payment intent (server-side only)
  → Customer redirected to PayMongo checkout / GCash deep link
  → PayMongo webhook fires on success
  → Firebase Function: booking.paymentStatus = 'paid', writes statusLog entry
  → FCM push to helper: "Payment received"
  → Customer sees payment confirmation
```

---

## 6. Development Milestones

### Milestone 0 — Foundation (Week 1)

**Goal:** Running project with design system, auth skeleton, and Track template integrated.

Tasks:

- Init Next.js 15 + TypeScript strict mode
- Firebase project setup (Auth, Firestore, Storage, Functions)
- Tailwind + shadcn/ui install, configure color tokens
- Plus Jakarta Sans + Inter via `next/font`
- Motion, tRPC, Zod, Zustand, TanStack Query
- `PageBackground` with gradient underlays
- `GlassCard`, `GlassSheet`, `GlassNav`, `GlassModal` base components
- **Track template integration:**
    - Copy template components from `X:\Systems\01_Projects\helper-app-prototype\development-docs\shadcn-nextjs-track-landing-page-2.0.0` → `src/components/track/`
    - Override timeline rail with glass-tinted gradient connector
    - Wrap entry cards with `GlassCard`
    - Define `TimelineEntry` type in `src/types/timeline.ts`
    - Build one `<BookingTimeline entries={[]} />` component that drives all four timeline screens
- Firebase Auth client + `useAuth` hook
- Middleware for role-based route protection
- Mobile-first layout shell (bottom nav for customer and helper views)

**Deliverable:** Blank app with working auth, glass design system, and a rendered Track timeline showing hardcoded mock entries. The timeline is production-ready before any real data exists.

---

### Milestone 1 — Auth & Onboarding (Week 2)

**Goal:** New users can register as customer or helper and reach their dashboard.

Tasks:

- Splash / landing with HELPER branding
- Role selection screen (animated toggle)
- Customer registration: name, phone, barangay/city
- Helper registration: same + categories, rate, bio
- Document upload: national ID → Firebase Storage, sets `status: 'pending'`
- Login screen (email+password + Google OAuth)
- Auth state persistence (`__session` cookie)
- Redirect post-onboarding to role dashboard
- Empty dashboard skeleton states

**Deliverable:** Full onboarding loop working. Helper registration writes to Firestore. Admin can see pending helpers.

---

### Milestone 2 — Customer Core (Weeks 3–4)

**Goal:** Customer can discover helpers and complete a booking request. Active booking tracker live with real status data.

Tasks:

**Home Screen**

- Category grid (6 initial categories with icons)
- "Helpers near you" horizontal scroll — `GlassCard` per helper
- Quick re-book from past bookings
- Search bar (client-side filter for MVP)

**Category + Discovery**

- Category listing: filter + sort by rating
- Helper profile page: avatar, bio, rating, reviews preview, rate/hr, availability flag

**Booking Flow (3-step)**

- Step 1: Service details + estimated hours
- Step 2: Date/time picker + address input
- Step 3: Confirm — summary card, fee breakdown (hours × rate + 12% platform fee)
- On submit: writes `bookings/{id}` with `status: 'pending'`, writes first `statusLog` entry, FCM push to helper

**Booking Confirmation**

- Success state with booking ID, helper info, scheduled time
- CTA → Active Booking Tracker

**Active Booking Tracker (Screen 13) — Track template**

- `<BookingTimeline>` subscribed to `bookings/{id}/statusLog` via `onSnapshot`
- Each status change appears as a new timeline entry in real time — no page refresh needed
- Helper contact (phone) visible only once status = `accepted`
- Cancel CTA visible only while status = `pending`
- Entry descriptions are human-readable: "Your helper accepted the booking", "Job is underway", etc.

**Booking History (Screen 16) — Track template**

- `<BookingTimeline>` fed with one entry per booking (not per status change)
- Each entry: service category, helper name, date, total paid, status badge
- Tap an entry → drills into that booking's full status timeline (Screen 13 re-used)

**Deliverable:** Full customer booking flow. Real-time status updates visible on the tracker.

---

### Milestone 3 — Helper Core (Weeks 5–6)

**Goal:** Helper can accept/decline jobs and progress them through completion. Timeline screens live.

Tasks:

**Dashboard**

- Active job card — prominent, quick status update CTA
- Daily earnings summary
- Completion rate + rating stats
- Pending jobs badge count

**Job Listings**

- Available tab: new requests sorted by scheduledAt
- My Jobs tab: accepted / in-progress / completed
- Job card: customer name, description, date, address, estimated pay

**Job Detail**

- Full booking info
- Accept / Decline
- On accept: `booking.status = 'accepted'`, writes `statusLog` entry, FCM to customer
- On start: `status = 'in_progress'`, `statusLog` entry
- On complete: `status = 'completed'`, `statusLog` entry, customer prompted to pay + review

**Active Job View (Screen 21) — Track template**

- Same `<BookingTimeline>` component as Screen 13, helper POV
- Shows same real-time status log — helper sees their own actions reflected
- Start Job / Complete Job CTAs contextually visible based on current status

**Job History (Screen 22) — Track template**

- One entry per completed job — date, customer name, service, earnings, rating received
- Tap → drills into full job status log

**Helper Profile Management**

- Edit bio, categories, rate, availability toggle
- View my reviews

**Earnings Summary**

- Completed bookings with payout per job (manual GCash transfer, noted in UI)
- Monthly total

**Deliverable:** Two-sided flow end-to-end. Both tracker screens live and real-time.

---

### Milestone 4 — Payments (Week 7)

**Goal:** Customer can pay via GCash / card through PayMongo.

Tasks:

- PayMongo account setup + API keys in Firebase env config
- Server-side payment intent creation via tRPC (secret key never client-side)
- Payment screen: order summary + PayMongo checkout redirect
- Webhook receiver: Firebase Function → `paymentStatus = 'paid'`, writes `statusLog` entry (`actor: 'system'`, status: `paid`)
- FCM to helper on payment confirmed
- Payment confirmation screen
- Error states: failed payment with retry CTA
- Booking/job history shows Paid badge

**Deliverable:** End-to-end payment flow in PayMongo test mode. Payment event appears as a new entry on the Track timeline.

---

### Milestone 5 — Reviews & Notifications (Week 8)

**Goal:** Post-booking review loop complete. Notifications working for key events.

Tasks:

**Reviews**

- Review prompt triggered when `booking.status` flips to `completed`
- Star rating (1–5) + comment textarea
- Submit: writes `reviews/{id}`, Cloud Function recalculates `helper.rating`
- Reviews displayed on helper profile (5 most recent)
- Successful review writes final `statusLog` entry (`status: 'review_left'`) — visible on Track timeline as a closing entry

**Notifications**

- FCM service worker for web push
- Notification center: inbox-style, mark-as-read
- Key triggers: new booking request (helper), booking accepted (customer), job started (customer), job completed (both), payment confirmed (both)

**Deliverable:** Complete feedback loop. Ratings update in real time. Every major event has a corresponding timeline entry.

---

### Milestone 6 — Admin & Polish (Weeks 9–10)

**Goal:** Admin can run platform operations. UI is polished and production-ready.

Tasks:

**Admin Dashboard**

- Metrics: total bookings, active helpers, revenue this month
- Bookings table: filter by status, search by customer/helper name
- Helpers verification queue: approve / suspend, view uploaded ID
- Simple user lookup

**Polish Pass**

- Loading states: skeleton screens on all data-fetched pages
- Empty states with actionable CTAs (e.g., "Find your first helper → Browse services")
- Error boundaries per route
- Toast notifications for all mutations
- Responsive audit: 390px / 430px / tablet
- `useReducedMotion` check wrapping all Motion animations
- GPU audit: ≤3 simultaneous `backdrop-filter` layers per viewport (Track timeline entries scroll out of view — no stacking issue, but verify)
- Firestore security rules: lock read/write per role
- Track template audit: confirm entry cards are readable in both light gradients (booking list) and any potential dark overlay states

**Deliverable:** Feature-complete MVP, ready for pilot.

---

### Milestone 7 — Deploy & Handoff (Week 11)

**Goal:** Live on Vercel, test-ready for Mariz.

Tasks:

- `.env.local` → Vercel environment variables
- Vercel project + domain setup
- Firebase Functions deploy
- Firestore compound indexes: `(customerId, createdAt)`, `(helperId, status)`, `(bookingId, statusLog.createdAt)`
- Firebase Storage rules: authenticated only, 5MB limit
- PayMongo test → live key swap (do last)
- Smoke test: full customer flow + helper flow + payment on live env
- Share test accounts + walkthrough with Mariz

**Deliverable:** HELPER is live. Pilot can begin.

---

## 7. Key Reusable Components

Build in Milestone 0–1. Everything downstream depends on these.

```
# Glass system
GlassCard           — base container for all content cards
GlassSheet          — bottom sheet / drawer
GlassNav            — bottom navigation bar
GlassModal          — modal overlay

# Track-adapted components
BookingTimeline     — wraps Track timeline, accepts TimelineEntry[]
TimelineEntry       — single entry with GlassCard + status badge
TimelineEntryBadge  — status-colored badge with data-track-status override

# Domain components
AvatarBadge         — avatar + online/verified indicator
StatusPill          — booking/payment status badge (reused outside timeline)
HelperCard          — listing card: avatar, name, rating, rate, categories
BookingSummaryCard  — booking detail summary used across booking flow + confirmation
StarRating          — interactive (review form) + display-only (profile, history)
StepIndicator       — 3-step booking progress bar
LoadingSkeleton     — shape-matched skeleton for each card type
```

---

## 8. Timeline Summary

|Milestone|Focus|Weeks|
|---|---|---|
|0|Foundation + design system + Track integration|1|
|1|Auth + onboarding|2|
|2|Customer flow — home, booking, tracker, history|3–4|
|3|Helper flow — dashboard, jobs, active view, history|5–6|
|4|Payments (PayMongo)|7|
|5|Reviews + notifications|8|
|6|Admin + polish|9–10|
|7|Deploy + handoff|11|

**Total: 11 weeks** (solo, design + dev combined)

Buffer: add 1–2 weeks for PayMongo webhook edge cases and Firebase Functions cold start issues — both consistently take longer to debug than expected.

---

## 9. Definition of Done — Prototype

- [ ] Customer can register, discover helpers, and complete a full booking
- [ ] Helper can register, accept a job, and progress it through completion
- [ ] Active Booking Tracker and Active Job View show real-time status updates via Track timeline
- [ ] Booking History and Job History render Track timeline with correct per-booking entries
- [ ] Every status change writes a `statusLog` entry and appears on the timeline
- [ ] Payment processes successfully in PayMongo test mode
- [ ] Payment event appears as a timeline entry
- [ ] Review is submitted and updates helper's public rating
- [ ] Final review entry appears as closing entry on the timeline
- [ ] Admin can verify a helper and browse all bookings
- [ ] Push notifications fire for the 3 most critical booking events
- [ ] App is responsive at 390px with no broken layouts
- [ ] Track timeline entries remain readable over glass/gradient backgrounds
- [ ] Firestore security rules prevent cross-user data access
- [ ] Deployed to Vercel and accessible via URL