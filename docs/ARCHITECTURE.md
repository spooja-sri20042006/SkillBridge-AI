# Architecture — SkillBridge AI

## Layered Design (Traditional Spring MVC)
```
Browser (JSP + JSTL + Bootstrap 5 + Vanilla JS)
   ├── Page Requests  ──► PageController / HomeController ──► /WEB-INF/views/*.jsp
   └── Fetch (JSON)   ──► /api/v1/* RestControllers ──► GlobalApiExceptionHandler
                                    │
                        SessionAuthInterceptor
                      (Auth + ADMIN Role Guard)
                                    │
                              Service Layer
        (AuthService, MatchingService, RecoveryService, CreditService)
                                    │
                         DAO Layer (JdbcTemplate)
           (UserDao, SkillDao, EnrollmentDao, PlatformDao)
                                    │
                         MySQL (HikariCP Pool)
```

## Rule-Based Weighted Matching Algorithm (`MatchingService`)
Total score = **100 points** (deterministic, explainable):
| Factor | Weight | Logic |
|--------|--------|-------|
| Skill match | 40 | Candidate actively teaches the requested skill |
| Proficiency | 20 | EXPERT=20, ADVANCED=18, INTERMEDIATE=14, BEGINNER=9 |
| Availability overlap | 15 | ≥2 overlapping slots=15, 1 slot=10.5, missing data=6 (neutral), 0=0 |
| Reliability score | 10 | `(reliability_score / 100) * 10` (fallback 7.5 if null) |
| Average rating | 10 | `(rating / 5) * 10` (neutral 3.5/5 if unrated) |
| Preferred language | 5 | Exact case-insensitive match = 5 |

## Mentor Recovery Flow (`RecoveryService`)
1. Enrollment marked `NEEDS_RECOVERY`; unavailable mentor reliability adjusted (`-2.5`).
2. `enrollment_topic_progress` splits into **completed** (preserved with original mentor ID) and **remaining** (`PENDING`/`IN_PROGRESS`).
3. `MatchingService` re-runs excluding both the learner and the unavailable mentor.
4. `recovery_events` audit entry + learner notification are saved in a single `@Transactional` boundary.
5. On assignment, only remaining topics are updated to the new mentor so learning continues without restarting.

## Security & Data Integrity
- BCrypt hashed passwords (`jBCrypt`, work factor 10).
- HttpOnly session cookies, server-side role checks (`STUDENT`, `ADMIN`), CSRF tokens on JSP forms.
- Prepared statements everywhere via `JdbcTemplate` (prevents SQL injection).
- Output escaping via JSTL `<c:out>` and JS `escapeHtml`.
- Atomic credit balance updates: `UPDATE users SET credits_balance = credits_balance + ? WHERE id = ? AND (credits_balance + ?) >= 0`.
