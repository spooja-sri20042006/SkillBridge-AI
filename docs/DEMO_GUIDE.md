# 10-Minute Project Presentation Guide — SkillBridge AI

1. **Landing Page** (`/`) — Explain the problem (peer learning restarts when mentors drop out) & click **Check System Health** (`database: UP`).
2. **Registration & Login** (`/register`, `/login`) — Show Show/Hide password toggle, starter **50 credits**, BCrypt security, and CSRF token.
3. **Skills & Availability** — Add a `LEARN`/`TEACH` skill and a weekly slot.
4. **Mentor Recommendation** — Select *Spring MVC*, click **Score & Rank Mentors**, explain the transparent formula (`40/20/15/10/10/5` — rule-based, NOT trained ML).
5. **Exchange Request** — Send request from Learner; accept as Mentor → auto-creates enrollment & ordered topic rows.
6. **Topic Progress & Atomic Credits** — Mark topics completed; show progress bar update and 5-credit transfer in the **Credit Wallet** ledger.
7. **Mentor Recovery (Main Differentiator)** — Open **Mentor Recovery**, show preserved completed topics vs remaining topics, assign replacement mentor, and show **Recovery Handoff History**.
8. **MCQ Practice Assessment** — Start timed quiz (one question at a time, Previous/Next, countdown timer, auto-submit) and view score + attempt history.
9. **Announcements, Notifications & Support** — Show unread bell badge, mark-as-read, announcements card, and support complaint form.
10. **Admin Console** (`/admin`) — Show KPI metrics, toggle user Active/Disable, add skill, publish announcement, resolve complaint, and download **CSV report** (`/api/v1/admin/reports/enrollments.csv`).
