# Helper App — Investor / Stakeholder Demo Guide

This document describes how to access and walk through the demo flow for the Helper App prototype.

---

## Demo Credentials

The following pre-configured user credentials should be used for the walkthrough:

| Role | Email Address | Password |
|---|---|---|
| **Customer** | `demo.customer@helper.app` | `Password123!` |
| **Helper** | `demo.helper@helper.app` | `Password123!` |

---

## Setup & Seeding Demo Data

Before starting the walkthrough, you can seed the Firestore database with categories, reviews, and bookings in various states automatically.

1. Run the app in debug mode.
2. Log in using the **Customer** credentials above.
3. On the Customer Home Screen, click the **Floating Action Button** with the data object icon (looks like `{ }`) in the bottom-right corner.
4. A notification "Mock data seeded!" will appear. The Firestore database is now populated!

---

## Walkthrough Script

### Part 1: Customer Booking Request
1. Open the app to the **Splash Screen** (displays the animated Helper logo and tagline).
2. Wait 2.5 seconds or click to go to the **Login Screen**.
3. Sign in as **Customer** (`demo.customer@helper.app` / `Password123!`).
4. On the home page:
   - Click the **Search Bar** or select one of the category cards in the **Services** grid (e.g. **Plumbing** or **Cleaning**).
   - In the category feed, you will see list of available and verified helpers. Select **Demo Helper** or any helper to view their profile.
5. On the Helper Profile:
   - Tap **Book Now** to enter the 3-step booking flow.
   - **Step 1:** Enter booking description, hours, and date. Tap **Next**.
   - **Step 2:** Enter address. Tap **Next**.
   - **Step 3:** Review payment breakdown and tap **Confirm Booking**.
6. The booking is created, and you are shown the success screen. Tap **Track Booking** to view the **Active Booking Tracker** (currently showing "Pending").

### Part 2: Helper Dashboard & Job Acceptance
1. Sign out of the Customer profile (go to **Profile** tab in navbar -> tap **Log Out**).
2. Sign in as **Helper** (`demo.helper@helper.app` / `Password123!`).
3. In the **Helper Dashboard**:
   - The newly requested job will appear under **Active Gigs** with status "Pending".
   - Tap **Accept Gig** (status advances to "Accepted").
   - Tap **Start Job** (status advances to "In Progress").
   - Tap **Complete Job** (status advances to "Completed").

### Part 3: Customer Payment & Review
1. Sign out of the Helper dashboard (go to **Profile** tab in navbar -> tap **Log Out**).
2. Sign in again as the **Customer** (`demo.customer@helper.app` / `Password123!`).
3. Navigate to **Booking History** (tap the `+` icon or check profile tab -> **Booking History**).
4. Tap the active booking to view the tracker. Since the helper marked the job as completed, the tracker displays the **Proceed to Payment** button.
5. Tap **Proceed to Payment**. On the checkout screen, tap **Pay with GCash** (or Card). A loading indicator will simulate processing, and then automatically redirect you to the **Rate & Review** screen.
6. Rate the helper (e.g. 5 stars) and write a comment. Tap **Submit Review**.
7. You are returned to the home screen. The walkthrough is complete!
