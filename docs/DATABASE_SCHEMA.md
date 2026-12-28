# Database Schema — SkillBridge AI (`skillbridge_ai`)

All scripts are under `database/`:
1. `01_schema.sql` — 17 core InnoDB tables with foreign keys, CHECK constraints, and indexes.
2. `02_seed.sql` — Categories, skills, ordered topics, 5 demo users (BCrypt hash of `SkillBridge@123`), teach/learn skills, weekly availability.
3. `03_upgrade_v2.sql` — **Safe & idempotent** upgrade adding:
   - `departments`
   - `attendance`
   - `assessment_questions` (MCQ bank — answers never exposed before submit)
   - `assessment_attempts`
   - `announcements`
   - Non-technical skills (`Python Programming`, `HTML, CSS & JavaScript`, `Spoken English & Fluency`, `Public Speaking`, `UI Design Fundamentals`, `Quantitative Aptitude`)
   - Fixes ONLY the placeholder BCrypt hash on the 5 seeded demo accounts (never overwrites real user accounts).

## Core Relationships
- `users (1) ──< user_skills >── (1) skills`
- `skills (1) ──< skill_topics` (ordered syllabus for topic-wise tracking & recovery)
- `users (1) ──< availability_slots`
- `exchange_requests` → accepted → creates `enrollments` + seeds `enrollment_topic_progress`
- `enrollments (1) ──< recovery_events` (preserves completed topics, reassigns only unfinished topics)
- `users (1) ──< credit_transactions` (`CHECK (balance_after >= 0)`)
- `users (1) ──< reviews`, `notifications`, `complaints`, `audit_logs`
- `skills (1) ──< assessment_questions`, `assessment_attempts`
