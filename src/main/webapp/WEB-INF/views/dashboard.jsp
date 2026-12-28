<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Workspace — SkillBridge AI</title>
    <%@ include file="fragments/head.jspf" %>
</head>
<body class="sb-body">
<div class="sb-app-shell">
    <!-- Sidebar -->
    <aside class="sb-sidebar" aria-label="Dashboard navigation">
        <a class="sb-brand mb-4 d-inline-flex align-items-center" href="<c:url value='/dashboard'/>">
            <span class="sb-brand-mark" aria-hidden="true">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 2L2 7l10 5 10-5-10-5z"/><path d="M2 17l10 5 10-5"/><path d="M2 12l10 5 10-5"/></svg>
            </span>
            SkillBridge <span>AI</span>
        </a>

        <p class="sb-eyebrow px-2 mb-2">Workspace</p>
        <button type="button" class="sb-side-link active" data-section="sec-overview">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/></svg>
            Overview
        </button>
        <button type="button" class="sb-side-link" data-section="sec-discover">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/></svg>
            Discover Mentors
        </button>
        <button type="button" class="sb-side-link" data-section="sec-skills">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2v4M8 2v4M3 10h18"/></svg>
            Skills &amp; Schedule
        </button>
        <button type="button" class="sb-side-link" data-section="sec-requests">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><path d="M22 12h-6l-2 3h-4l-2-3H2"/><path d="M5.45 5.11 2 12v6a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-6l-3.45-6.89A2 2 0 0 0 16.76 4H7.24a2 2 0 0 0-1.79 1.11z"/></svg>
            Requests Inbox
        </button>
        <button type="button" class="sb-side-link" data-section="sec-progress">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><path d="M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"/><path d="M3 3v5h5"/><path d="M12 7v5l4 2"/></svg>
            Learning &amp; Recovery
        </button>
        <button type="button" class="sb-side-link" data-section="sec-assessments">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><path d="M9 11l3 3L22 4"/><path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/></svg>
            MCQ Assessments
        </button>
        <button type="button" class="sb-side-link" data-section="sec-wallet">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><path d="M21 12V7H5a2 2 0 0 1 0-4h14v4"/><path d="M3 5v14a2 2 0 0 0 2 2h16v-5"/><path d="M18 12a2 2 0 0 0 0 4h4v-4Z"/></svg>
            Credit Wallet
        </button>
        <button type="button" class="sb-side-link" data-section="sec-notifications">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9"/><path d="M10.3 21a1.94 1.94 0 0 0 3.4 0"/></svg>
            Alerts &amp; News
        </button>
        <button type="button" class="sb-side-link" data-section="sec-support">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><path d="M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3"/><path d="M12 17h.01"/></svg>
            Support
        </button>

        <div class="mt-auto pt-3 border-top border-secondary">
            <div class="small text-white fw-semibold px-1"><c:out value="${user.fullName}"/></div>
            <div class="small px-1 mb-3" style="color:#A5B4FC;"><c:out value="${user.creditsBalance}"/> credits • <c:out value="${user.role}"/></div>
            <form method="post" action="<c:url value='/logout'/>" class="m-0">
                <button type="submit" class="btn btn-sb-outline btn-sb-sm w-100">Sign Out</button>
            </form>
        </div>
    </aside>

    <!-- Main Content -->
    <main class="sb-main">
        <!-- Top Header Bar -->
        <header class="d-flex flex-wrap justify-content-between align-items-center gap-3 pb-3 mb-4 border-bottom" style="border-color: var(--sb-border) !important;">
            <div class="small sb-muted">SkillBridge AI / <span id="breadcrumbLabel" class="fw-semibold text-dark">Overview</span></div>
            <div class="d-flex align-items-center gap-2">
                <button type="button" class="btn btn-sb-outline btn-sb-sm" onclick="switchSection('sec-notifications')">
                    Notifications <span id="unreadBadge" class="sb-badge ms-1">0</span>
                </button>
                <span class="sb-badge"><c:out value="${user.creditsBalance}"/> credits</span>
            </div>
        </header>

        <div id="dashBanner" class="d-none" role="status" aria-live="polite"></div>

        <!-- 1. OVERVIEW -->
        <section id="sec-overview" class="dash-section">
            <div class="welcome-banner mb-4">
                <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 position-relative" style="z-index:1;">
                    <div>
                        <div class="small fw-semibold mb-1" style="color:#C4B5FD;letter-spacing:0.12em;text-transform:uppercase;">Student Workspace</div>
                        <h1 class="h2 fw-bold mb-1">Welcome back, <c:out value="${user.fullName}"/>.</h1>
                        <p class="small mb-0" style="color:#E2E8F0;max-width:520px;">
                            Track structured peer lessons, ask mentors doubts, practice concepts, and continue smoothly even if a mentor steps away.
                        </p>
                    </div>
                    <div class="d-flex flex-wrap gap-2">
                        <button type="button" class="btn btn-light btn-sm fw-semibold px-3 py-2" onclick="switchSection('sec-progress')">Continue Learning</button>
                        <button type="button" class="btn btn-outline-light btn-sm fw-semibold px-3 py-2" onclick="switchSection('sec-discover')">Find a Mentor</button>
                    </div>
                </div>
            </div>

            <div class="row g-3 mb-4">
                <div class="col-6 col-xl-3"><div class="sb-card p-3"><div class="sb-stat-head"><span class="small sb-muted">Skill Credits</span><span class="sb-stat-icon" aria-hidden="true"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="M12 7v10M9.5 9.5c0-1 1-1.5 2.5-1.5s2.5.6 2.5 1.7c0 2-5 1.5-5 3.6 0 1 1 1.7 2.5 1.7s2.5-.6 2.5-1.6"/></svg></span></div><div class="sb-stat-value"><c:out value="${user.creditsBalance}"/></div></div></div>
                <div class="col-6 col-xl-3"><div class="sb-card p-3"><div class="sb-stat-head"><span class="small sb-muted">Reliability</span><span class="sb-stat-icon" aria-hidden="true"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/><path d="m9 12 2 2 4-4"/></svg></span></div><div class="sb-stat-value"><c:out value="${user.reliabilityScore}"/>%</div></div></div>
                <div class="col-6 col-xl-3"><div class="sb-card p-3"><div class="sb-stat-head"><span class="small sb-muted">Peer Rating</span><span class="sb-stat-icon" aria-hidden="true"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg></span></div><div class="sb-stat-value"><c:out value="${user.averageRating}"/></div></div></div>
                <div class="col-6 col-xl-3"><div class="sb-card p-3"><div class="sb-stat-head"><span class="small sb-muted">Learning / Mentoring</span><span class="sb-stat-icon" aria-hidden="true"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg></span></div><div class="sb-stat-value"><c:out value="${learningEnrollments.size()}"/> / <c:out value="${mentoringEnrollments.size()}"/></div></div></div>
            </div>

            <div class="row g-4">
                <div class="col-lg-7">
                    <div class="sb-card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h2 class="h5 mb-0">Active Learning Paths</h2>
                            <button type="button" class="btn btn-link sb-primary-text small p-0 text-decoration-none" onclick="switchSection('sec-progress')">Manage →</button>
                        </div>
                        <c:choose>
                            <c:when test="${empty learningEnrollments}">
                                <div class="sb-empty">
                                    <div class="sb-empty-icon" aria-hidden="true">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/></svg>
                                    </div>
                                    <div class="fw-semibold text-dark mb-1">No active learning paths yet</div>
                                    <p class="small sb-muted mb-3">Match with a peer mentor to start tracking topics and earning progress.</p>
                                    <button type="button" class="btn btn-sb-primary btn-sb-sm" onclick="switchSection('sec-discover')">Find a Mentor</button>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="vstack gap-3">
                                    <c:forEach items="${learningEnrollments}" var="e">
                                        <div class="course-card">
                                            <div class="d-flex justify-content-between align-items-start gap-2 mb-2">
                                                <div class="d-flex align-items-center gap-2">
                                                    <span class="mentor-avatar" aria-hidden="true">${e.currentMentorName.substring(0,1)}</span>
                                                    <div>
                                                        <strong class="d-block"><c:out value="${e.skillName}"/></strong>
                                                        <span class="small sb-muted">Mentor: <c:out value="${e.currentMentorName}"/> • Recoveries: <c:out value="${e.recoveryCount}"/></span>
                                                    </div>
                                                </div>
                                                <span class="sb-badge"><c:out value="${e.status}"/></span>
                                            </div>
                                            <div class="d-flex justify-content-between small sb-muted mb-1">
                                                <span>Progress</span><strong class="text-dark"><c:out value="${e.progressPercent}"/>%</strong>
                                            </div>
                                            <div class="sb-progress mb-3"><div class="sb-progress-bar" style="width:${e.progressPercent}%"></div></div>
                                            <div class="d-flex flex-wrap gap-2">
                                                <button type="button" class="btn btn-sb-primary btn-sb-sm" onclick="openProgressModal(<c:out value='${e.id}'/>)">Continue Learning</button>
                                                <button type="button" class="btn btn-sb-warning btn-sb-sm" onclick="openRecoveryModal(<c:out value='${e.id}'/>)">Mentor Recovery</button>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
                <div class="col-lg-5">
                    <div class="sb-card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h2 class="h5 mb-0">Latest Announcements</h2>
                            <button type="button" class="btn btn-link sb-primary-text small p-0 text-decoration-none" onclick="switchSection('sec-notifications')">All →</button>
                        </div>
                        <div id="overviewAnnouncements"><div class="sb-empty">Loading announcements...</div></div>
                    </div>
                </div>
            </div>
        </section>

        <!-- 2. DISCOVER MENTORS -->
        <section id="sec-discover" class="dash-section d-none">
            <p class="sb-eyebrow mb-1">Explainable Rule-Based Intelligent Mentor Recommendation</p>
            <h2 class="h2 mb-3">Discover peer mentors</h2>
            <div class="sb-card p-4 mb-4">
                <div class="row g-3 align-items-end">
                    <div class="col-md-8">
                        <label for="matchSkillSelect" class="sb-label d-block">Target Skill</label>
                        <select id="matchSkillSelect" class="form-select">
                            <c:forEach items="${skills}" var="s">
                                <option value="<c:out value='${s.id}'/>"><c:out value="${s.name}"/> — <c:out value="${s.categoryName}"/></option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-md-4">
                        <button id="findMatchesBtn" type="button" class="btn btn-sb-primary w-100">Score &amp; Rank Mentors</button>
                    </div>
                </div>
            </div>
            <div id="matchResults" class="row g-3">
                <div class="col-12"><div class="sb-empty">Choose a skill to run the transparent weighted matching formula (Skill 40 • Proficiency 20 • Availability 15 • Reliability 10 • Rating 10 • Language 5).</div></div>
            </div>
        </section>

        <!-- 3. SKILLS & SCHEDULE -->
        <section id="sec-skills" class="dash-section d-none">
            <p class="sb-eyebrow mb-1">Profile Inventory</p>
            <h2 class="h2 mb-3">Skills &amp; availability</h2>
            <div class="row g-4">
                <div class="col-lg-6">
                    <div class="sb-card p-4">
                        <h3 class="h5 mb-3">Add or Update Skill</h3>
                        <form id="skillForm">
                            <div class="mb-3">
                                <label for="mySkillId" class="sb-label d-block">Skill</label>
                                <select id="mySkillId" class="form-select" required>
                                    <c:forEach items="${skills}" var="s">
                                        <option value="<c:out value='${s.id}'/>"><c:out value="${s.name}"/></option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="row g-2 mb-3">
                                <div class="col-6">
                                    <label for="mySkillRole" class="sb-label d-block">Role</label>
                                    <select id="mySkillRole" class="form-select">
                                        <option value="TEACH">Teach (Mentor)</option>
                                        <option value="LEARN">Learn (Student)</option>
                                    </select>
                                </div>
                                <div class="col-6">
                                    <label for="mySkillProf" class="sb-label d-block">Proficiency</label>
                                    <select id="mySkillProf" class="form-select">
                                        <option value="BEGINNER">Beginner</option>
                                        <option value="INTERMEDIATE">Intermediate</option>
                                        <option value="ADVANCED">Advanced</option>
                                        <option value="EXPERT">Expert</option>
                                    </select>
                                </div>
                            </div>
                            <div class="mb-3">
                                <label for="mySkillExp" class="sb-label d-block">Experience (Months)</label>
                                <input type="number" id="mySkillExp" class="form-control" min="0" value="6">
                            </div>
                            <button type="submit" class="btn btn-sb-primary btn-sb-sm">Save Skill</button>
                        </form>
                    </div>
                </div>
                <div class="col-lg-6">
                    <div class="sb-card p-4 mb-4">
                        <h3 class="h5 mb-3">Current Skill Portfolio</h3>
                        <div class="vstack gap-2">
                            <c:choose>
                                <c:when test="${empty userSkills}"><div class="sb-empty">No skills recorded yet.</div></c:when>
                                <c:otherwise>
                                    <c:forEach items="${userSkills}" var="us">
                                        <div class="sb-card-muted p-3 d-flex justify-content-between align-items-center">
                                            <span><c:out value="${us.skill_name}"/></span>
                                            <span class="sb-badge"><c:out value="${us.skill_role}"/> • <c:out value="${us.proficiency}"/></span>
                                        </div>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                    <div class="sb-card p-4">
                        <h3 class="h5 mb-3">Weekly Availability Slot</h3>
                        <form id="availabilityForm" class="row g-2 align-items-end">
                            <div class="col-4">
                                <label for="slotDay" class="sb-label d-block">Day</label>
                                <select id="slotDay" class="form-select">
                                    <option value="1">Mon</option><option value="2">Tue</option><option value="3">Wed</option>
                                    <option value="4">Thu</option><option value="5">Fri</option><option value="6">Sat</option><option value="7">Sun</option>
                                </select>
                            </div>
                            <div class="col-4"><label for="slotStart" class="sb-label d-block">Start</label><input type="time" id="slotStart" class="form-control" value="18:00" required></div>
                            <div class="col-4"><label for="slotEnd" class="sb-label d-block">End</label><input type="time" id="slotEnd" class="form-control" value="20:00" required></div>
                            <div class="col-12 mt-2"><button type="submit" class="btn btn-sb-outline btn-sb-sm">Save Slot</button></div>
                        </form>
                        <div id="availabilityList" class="small sb-muted mt-2"></div>
                    </div>
                </div>
            </div>
        </section>

        <!-- 4. REQUESTS INBOX -->
        <section id="sec-requests" class="dash-section d-none">
            <p class="sb-eyebrow mb-1">Exchange Inbox</p>
            <h2 class="h2 mb-3">Mentorship requests</h2>
            <div class="row g-4">
                <div class="col-lg-6"><div class="sb-card p-4"><h3 class="h5 mb-3">Incoming (As Mentor)</h3><div id="incomingRequests"><div class="sb-empty">Loading...</div></div></div></div>
                <div class="col-lg-6"><div class="sb-card p-4"><h3 class="h5 mb-3">Outgoing (As Learner)</h3><div id="outgoingRequests"><div class="sb-empty">Loading...</div></div></div></div>
            </div>
        </section>

        <!-- 5. LEARNING PROGRESS & RECOVERY -->
        <section id="sec-progress" class="dash-section d-none">
            <p class="sb-eyebrow mb-1">Milestones &amp; Continuity</p>
            <h2 class="h2 mb-3">Learning progress &amp; mentor recovery</h2>
            <c:choose>
                <c:when test="${empty learningEnrollments}">
                    <div class="sb-empty mb-4">No enrollments yet. Discover a mentor and send a request to begin.</div>
                </c:when>
                <c:otherwise>
                    <div class="row g-3 mb-4">
                        <c:forEach items="${learningEnrollments}" var="e">
                            <div class="col-md-6">
                                <div class="sb-card p-4 h-100">
                                    <div class="d-flex justify-content-between align-items-start mb-2">
                                        <div>
                                            <span class="sb-badge mb-2"><c:out value="${e.status}"/></span>
                                            <h3 class="h5 mb-1"><c:out value="${e.skillName}"/></h3>
                                        </div>
                                        <span class="sb-primary-text h5 mb-0"><c:out value="${e.progressPercent}"/>%</span>
                                    </div>
                                    <p class="small sb-muted mb-3">Current mentor: <c:out value="${e.currentMentorName}"/> • Recoveries: <c:out value="${e.recoveryCount}"/></p>
                                    <div class="sb-progress mb-3"><div class="sb-progress-bar" style="width:${e.progressPercent}%"></div></div>
                                    <div class="d-flex flex-wrap gap-2">
                                        <button type="button" class="btn btn-sb-primary btn-sb-sm" onclick="openProgressModal(<c:out value='${e.id}'/>)">Topic Checklist</button>
                                        <button type="button" class="btn btn-sb-warning btn-sb-sm" onclick="openRecoveryModal(<c:out value='${e.id}'/>)">Mentor Recovery</button>
                                        <button type="button" class="btn btn-sb-outline btn-sb-sm" onclick="openReviewModal(<c:out value='${e.id}'/>, <c:out value='${e.currentMentorId}'/>)">Rate Mentor</button>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
            <div class="sb-card p-4">
                <h3 class="h5 mb-3">Recovery Handoff History</h3>
                <div id="recoveryHistory"><div class="sb-empty">Loading recovery history...</div></div>
            </div>
        </section>

        <!-- 6. MCQ ASSESSMENTS -->
        <section id="sec-assessments" class="dash-section d-none">
            <p class="sb-eyebrow mb-1">Self-Check Practice</p>
            <h2 class="h2 mb-3">Skill MCQ Assessments</h2>
            <div class="row g-4">
                <div class="col-lg-7">
                    <div class="sb-card p-4 mb-3">
                        <div class="row g-2 align-items-end">
                            <div class="col-sm-6">
                                <label for="quizSkillSelect" class="sb-label d-block">Choose Skill</label>
                                <select id="quizSkillSelect" class="form-select">
                                    <c:forEach items="${skills}" var="s">
                                        <option value="<c:out value='${s.id}'/>"><c:out value="${s.name}"/></option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-sm-3">
                                <label for="quizMinutes" class="sb-label d-block">Timer (min)</label>
                                <input type="number" id="quizMinutes" class="form-control" min="1" max="60" value="5">
                            </div>
                            <div class="col-sm-3">
                                <button id="startQuizBtn" type="button" class="btn btn-sb-primary w-100">Start Quiz</button>
                            </div>
                        </div>
                    </div>
                    <div id="quizArea" class="sb-card p-4 d-none">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span id="quizCounter" class="sb-eyebrow">Question 1</span>
                            <span id="quizTimer" class="sb-badge sb-badge-amber">05:00</span>
                        </div>
                        <div class="sb-progress mb-3"><div id="quizProgressBar" class="sb-progress-bar" style="width:0%"></div></div>
                        <div id="quizNavPills" class="d-flex flex-wrap gap-1 mb-3"></div>
                        <h3 id="quizQuestionText" class="h5 mb-3"></h3>
                        <div id="quizOptions" class="vstack gap-2 mb-4"></div>
                        <div class="d-flex justify-content-between">
                            <button id="prevQBtn" type="button" class="btn btn-sb-outline btn-sb-sm">Previous</button>
                            <div class="d-flex gap-2">
                                <button id="nextQBtn" type="button" class="btn btn-sb-outline btn-sb-sm">Next</button>
                                <button id="submitQuizBtn" type="button" class="btn btn-sb-primary btn-sb-sm">Submit Quiz</button>
                            </div>
                        </div>
                    </div>
                    <div id="quizResultBox" class="sb-card p-4 d-none"></div>
                </div>
                <div class="col-lg-5">
                    <div class="sb-card p-4">
                        <h3 class="h5 mb-3">Attempt History</h3>
                        <div id="attemptHistory"><div class="sb-empty">No attempts yet.</div></div>
                    </div>
                </div>
            </div>
        </section>

        <!-- 7. CREDIT WALLET -->
        <section id="sec-wallet" class="dash-section d-none">
            <p class="sb-eyebrow mb-1">Atomic Virtual Ledger</p>
            <h2 class="h2 mb-3">Credit wallet</h2>
            <div class="row g-4">
                <div class="col-lg-4">
                    <div class="sb-wallet-card">
                        <div class="sb-eyebrow mb-2">Available Balance</div>
                        <div id="walletBalance" class="display-4 fw-bold mb-1"><c:out value="${user.creditsBalance}"/></div>
                        <div class="small sb-muted">Virtual learning credits (not real currency)</div>
                    </div>
                </div>
                <div class="col-lg-8">
                    <div class="sb-card p-4"><h3 class="h5 mb-3">Transaction History</h3><div id="walletLedger"><div class="sb-empty">Loading ledger...</div></div></div>
                </div>
            </div>
        </section>

        <!-- 8. NOTIFICATIONS & ANNOUNCEMENTS -->
        <section id="sec-notifications" class="dash-section d-none">
            <p class="sb-eyebrow mb-1">Updates</p>
            <h2 class="h2 mb-3">Notifications &amp; Announcements</h2>
            <div class="row g-4">
                <div class="col-lg-7"><div class="sb-card p-4"><h3 class="h5 mb-3">My Notifications</h3><div id="notificationsList"><div class="sb-empty">Loading...</div></div></div></div>
                <div class="col-lg-5"><div class="sb-card p-4"><h3 class="h5 mb-3">Announcements</h3><div id="announcementsFull"><div class="sb-empty">Loading...</div></div></div></div>
            </div>
        </section>

        <!-- 9. SUPPORT / COMPLAINTS -->
        <section id="sec-support" class="dash-section d-none">
            <p class="sb-eyebrow mb-1">Help Desk</p>
            <h2 class="h2 mb-3">Report an issue</h2>
            <div class="sb-card p-4" style="max-width:600px;">
                <form id="complaintForm" class="vstack gap-3">
                    <div><label for="compSubject" class="sb-label d-block">Subject</label><input type="text" id="compSubject" class="form-control" required></div>
                    <div><label for="compDesc" class="sb-label d-block">Description</label><textarea id="compDesc" class="form-control" rows="3" required></textarea></div>
                    <button type="submit" class="btn btn-sb-primary btn-sb-sm align-self-start">Submit to Admin</button>
                </form>
            </div>
        </section>
    </main>
</div>

<!-- Modals -->
<div class="modal fade workspace-modal" id="progressModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-xl modal-dialog-scrollable"><div class="modal-content sb-modal">
        <div class="modal-header">
            <div>
                <div class="sb-eyebrow mb-1">Interactive Learning Workspace</div>
                <h2 class="modal-title h4 mb-0" id="progressModalTitle">Topic Checklist</h2>
            </div>
            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
        </div>
        <div class="modal-body p-4" id="progressModalBody">Loading...</div>
    </div></div>
</div>
<div id="toastStack" class="toast-stack" aria-live="polite" aria-atomic="true"></div>

<div class="modal fade" id="recoveryModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-lg modal-dialog-scrollable"><div class="modal-content sb-modal">
        <div class="modal-header"><div><div class="sb-eyebrow">Progress Continuity</div><h2 class="modal-title h5 mb-0">Mentor Recovery Plan</h2></div><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button></div>
        <div class="modal-body" id="recoveryModalBody">Analyzing...</div>
    </div></div>
</div>

<div class="modal fade" id="reviewModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog"><div class="modal-content sb-modal">
        <div class="modal-header"><h2 class="modal-title h5 mb-0">Rate Mentor</h2><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button></div>
        <div class="modal-body">
            <form id="reviewForm" class="vstack gap-3">
                <input type="hidden" id="revEnrollmentId"><input type="hidden" id="revMentorId">
                <div><label for="revRating" class="sb-label d-block">Rating (1–5)</label>
                    <select id="revRating" class="form-select"><option value="5">5 — Excellent</option><option value="4">4 — Good</option><option value="3">3 — Average</option><option value="2">2 — Fair</option><option value="1">1 — Poor</option></select>
                </div>
                <div><label for="revComment" class="sb-label d-block">Feedback</label><textarea id="revComment" class="form-control" rows="2"></textarea></div>
                <button type="submit" class="btn btn-sb-primary btn-sb-sm">Submit Review</button>
            </form>
        </div>
    </div></div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="<c:url value='/assets/js/app.js'/>"></script>
<script>
const apiBase = '<c:url value="/api/v1"/>';
const banner = document.getElementById('dashBanner');
const sectionLabels = {
    'sec-overview':'Overview', 'sec-discover':'Discover Mentors', 'sec-skills':'Skills & Schedule',
    'sec-requests':'Requests Inbox', 'sec-progress':'Learning & Recovery', 'sec-assessments':'MCQ Assessments',
    'sec-wallet':'Credit Wallet', 'sec-notifications':'Alerts & News', 'sec-support':'Support'
};

function switchSection(id) {
    document.querySelectorAll('.dash-section').forEach(el => el.classList.add('d-none'));
    document.getElementById(id).classList.remove('d-none');
    document.getElementById('breadcrumbLabel').textContent = sectionLabels[id] || 'Workspace';
    document.querySelectorAll('.sb-side-link').forEach(btn => btn.classList.toggle('active', btn.dataset.section === id));
    if (id === 'sec-requests') loadRequests();
    if (id === 'sec-wallet') loadWallet();
    if (id === 'sec-notifications') { loadNotifications(); loadAnnouncements('announcementsFull'); }
    if (id === 'sec-skills') loadAvailability();
    if (id === 'sec-progress') loadRecoveryHistory();
    if (id === 'sec-assessments') loadAttempts();
}
document.querySelectorAll('.sb-side-link').forEach(btn => btn.addEventListener('click', () => switchSection(btn.dataset.section)));

// Initial loads
loadAnnouncements('overviewAnnouncements');
loadUnreadCount();

async function loadAnnouncements(targetId) {
    const el = document.getElementById(targetId);
    try {
        const list = await SkillBridge.api(apiBase + '/announcements');
        el.innerHTML = list.length
            ? list.map(a => '<div class="sb-card-muted p-3 mb-2"><div class="fw-semibold">' + SkillBridge.escapeHtml(a.title) + '</div><div class="small sb-muted">' + SkillBridge.escapeHtml(a.body) + '</div></div>').join('')
            : '<div class="sb-empty">No announcements yet.</div>';
    } catch (e) { el.innerHTML = '<div class="sb-empty">Announcements will appear after running 03_upgrade_v2.sql.</div>'; }
}

async function loadUnreadCount() {
    try {
        const list = await SkillBridge.api(apiBase + '/notifications');
        const unread = list.filter(n => !n.is_read).length;
        document.getElementById('unreadBadge').textContent = unread;
    } catch (e) {}
}

// Mentor Matching
document.getElementById('findMatchesBtn').addEventListener('click', async () => {
    const skillId = document.getElementById('matchSkillSelect').value;
    const out = document.getElementById('matchResults');
    out.innerHTML = '<div class="col-12 sb-muted small">Scoring eligible mentors...</div>';
    try {
        const list = await SkillBridge.api(apiBase + '/matches?skillId=' + encodeURIComponent(skillId));
        if (!list.length) { out.innerHTML = '<div class="col-12"><div class="sb-empty">No eligible mentors available right now.</div></div>'; return; }
        out.innerHTML = list.map(m =>
            '<div class="col-md-6"><article class="sb-card sb-card-interactive p-4 h-100">' +
            '<div class="d-flex justify-content-between align-items-start mb-2">' +
            '<div><h3 class="h5 mb-0">' + SkillBridge.escapeHtml(m.mentorName) + '</h3>' +
            '<div class="small sb-muted">' + SkillBridge.escapeHtml(m.department || 'Student') + ' • ' + SkillBridge.escapeHtml(m.proficiency || 'Peer') + '</div></div>' +
            '<span class="sb-badge">' + m.totalScore + ' / 100</span></div>' +
            '<p class="small sb-muted mb-3">' + SkillBridge.escapeHtml(m.explanation) + '</p>' +
            '<button type="button" class="btn btn-sb-primary btn-sb-sm" onclick="sendRequest(' + m.mentorId + ',' + skillId + ',' + m.totalScore + ')">Send Request</button>' +
            '</article></div>').join('');
    } catch (e) { SkillBridge.showBanner(banner, e.message, true); }
});

async function sendRequest(mentorId, skillId, score) {
    try {
        await SkillBridge.api(apiBase + '/requests', { method: 'POST', body: JSON.stringify({ mentorId, skillId, matchScore: score, message: 'Interested in peer learning.' }) });
        SkillBridge.showBanner(banner, 'Mentorship request sent.', false);
    } catch (e) { SkillBridge.showBanner(banner, e.message, true); }
}

// Skills & Availability
document.getElementById('skillForm').addEventListener('submit', async (ev) => {
    ev.preventDefault();
    try {
        await SkillBridge.api(apiBase + '/profile/skills', { method: 'POST', body: JSON.stringify({ skillId: Number(document.getElementById('mySkillId').value), skillRole: document.getElementById('mySkillRole').value, proficiency: document.getElementById('mySkillProf').value, experienceMonths: Number(document.getElementById('mySkillExp').value || 0), available: true }) });
        SkillBridge.showBanner(banner, 'Skill saved.', false); setTimeout(() => location.reload(), 500);
    } catch (e) { SkillBridge.showBanner(banner, e.message, true); }
});

async function loadAvailability() {
    try {
        const slots = await SkillBridge.api(apiBase + '/profile/availability');
        document.getElementById('availabilityList').textContent = slots.length ? 'Saved: ' + slots.map(s => SkillBridge.dayLabel(s.dayOfWeek) + ' ' + s.startTime + '-' + s.endTime).join(', ') : 'No weekly slots saved yet.';
    } catch (e) {}
}

document.getElementById('availabilityForm').addEventListener('submit', async (ev) => {
    ev.preventDefault();
    try {
        await SkillBridge.api(apiBase + '/profile/availability', { method: 'PUT', body: JSON.stringify([{ dayOfWeek: Number(document.getElementById('slotDay').value), startTime: document.getElementById('slotStart').value, endTime: document.getElementById('slotEnd').value }]) });
        SkillBridge.showBanner(banner, 'Availability saved.', false); loadAvailability();
    } catch (e) { SkillBridge.showBanner(banner, e.message, true); }
});

// Requests
async function loadRequests() {
    try {
        const data = await SkillBridge.api(apiBase + '/requests');
        document.getElementById('incomingRequests').innerHTML = data.incoming.length
            ? data.incoming.map(r => '<div class="sb-card-muted p-3 mb-2"><div class="d-flex justify-content-between"><strong>' + SkillBridge.escapeHtml(r.learner_name) + '</strong><span class="sb-badge">' + r.status + '</span></div><div class="small sb-muted mb-2">' + SkillBridge.escapeHtml(r.skill_name) + ' • Match ' + r.match_score + '</div>' + (r.status === 'PENDING' ? '<div class="d-flex gap-2"><button class="btn btn-sb-primary btn-sb-sm" onclick="respondReq(' + r.id + ',\'accept\')">Accept</button><button class="btn btn-sb-outline btn-sb-sm" onclick="respondReq(' + r.id + ',\'reject\')">Decline</button></div>' : '') + '</div>').join('')
            : '<div class="sb-empty">No incoming requests.</div>';
        document.getElementById('outgoingRequests').innerHTML = data.outgoing.length
            ? data.outgoing.map(r => '<div class="sb-card-muted p-3 mb-2"><div class="d-flex justify-content-between"><strong>' + SkillBridge.escapeHtml(r.mentor_name) + '</strong><span class="sb-badge">' + r.status + '</span></div><div class="small sb-muted">' + SkillBridge.escapeHtml(r.skill_name) + ' • Match ' + r.match_score + '</div></div>').join('')
            : '<div class="sb-empty">No outgoing requests yet.</div>';
    } catch (e) { SkillBridge.showBanner(banner, e.message, true); }
}
async function respondReq(id, action) {
    try { await SkillBridge.api(apiBase + '/requests/' + id + '/' + action, { method: 'POST' }); SkillBridge.showBanner(banner, 'Request ' + action + 'ed.', false); loadRequests(); }
    catch (e) { SkillBridge.showBanner(banner, e.message, true); }
}

// Progress & Recovery
async function openProgressModal(enrollmentId) {
    const modal = new bootstrap.Modal(document.getElementById('progressModal'));
    const body = document.getElementById('progressModalBody');
    body.innerHTML = '<div class="sb-muted small">Loading topic timeline...</div>'; modal.show();
    try {
        const e = await SkillBridge.api(apiBase + '/enrollments/' + enrollmentId);
        document.getElementById('progressModalTitle').textContent = e.skillName + ' — ' + e.progressPercent + '%';
        body.innerHTML = (e.topics || []).map(t => '<div class="sb-timeline-item ' + (t.status === 'COMPLETED' ? 'completed' : '') + '"><div class="d-flex flex-wrap justify-content-between align-items-center gap-2"><div><strong>' + t.topicOrder + '. ' + SkillBridge.escapeHtml(t.topicTitle) + '</strong><div class="small sb-muted">' + t.status + '</div></div><div class="d-flex gap-2"><button class="btn btn-sb-outline btn-sb-sm" onclick="openTopicWorkspace(' + enrollmentId + ',' + t.topicId + ',\'' + SkillBridge.escapeHtml(t.topicTitle).replace(/'/g, '') + '\')">Open Lesson</button>' + (t.status !== 'COMPLETED' ? '<button class="btn btn-sb-primary btn-sb-sm" onclick="markTopic(' + enrollmentId + ',' + t.topicId + ')">Complete</button>' : '<span class="sb-badge sb-badge-success">Completed</span>') + '</div></div></div>').join('') || '<div class="sb-empty">No topics defined.</div>';
    } catch (err) { body.innerHTML = '<div class="sb-alert sb-alert-error">' + SkillBridge.escapeHtml(err.message) + '</div>'; }
}
async function markTopic(enrollmentId, topicId) {
    try { await SkillBridge.api(apiBase + '/enrollments/' + enrollmentId + '/topics/' + topicId, { method: 'PUT', body: JSON.stringify({ status: 'COMPLETED', notes: 'Completed after lesson review' }) }); openProgressModal(enrollmentId); }
    catch (e) { SkillBridge.showBanner(banner, e.message, true); }
}

// Skill-specific inline SVG helper (no external assets)
function skillSvg(name) {
    const n = (name || '').toLowerCase();
    if (n.includes('java') && !n.includes('javascript')) return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><polyline points="4 17 10 11 4 5"/><line x1="12" y1="19" x2="20" y2="19"/></svg>';
    if (n.includes('spring')) return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><polygon points="12 2 2 7 12 12 22 7 12 2"/><polyline points="2 17 12 22 22 17"/><polyline points="2 12 12 17 22 12"/></svg>';
    if (n.includes('sql') || n.includes('mysql') || n.includes('data')) return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><ellipse cx="12" cy="5" rx="9" ry="3"/><path d="M21 12c0 1.66-4 3-9 3s-9-1.34-9-3"/><path d="M3 5v14c0 1.66 4 3 9 3s9-1.34 9-3V5"/></svg>';
    if (n.includes('html') || n.includes('css') || n.includes('web')) return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><rect x="3" y="4" width="18" height="16" rx="2"/><path d="M3 9h18"/></svg>';
    if (n.includes('python')) return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M8 9l-3 3 3 3"/><path d="M16 9l3 3-3 3"/><line x1="14" y1="5" x2="10" y2="19"/></svg>';
    return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/></svg>';
}

// 3-Column EdTech Learning Workspace Studio
async function openTopicWorkspace(enrollmentId, topicId, title) {
    const body = document.getElementById('progressModalBody');
    document.getElementById('progressModalTitle').textContent = title;
    body.innerHTML = '<div class="sb-empty">Loading learning studio...</div>';
    try {
        const [ws, enr] = await Promise.all([
            SkillBridge.api(apiBase + '/workspace/topics/' + enrollmentId + '/' + topicId),
            SkillBridge.api(apiBase + '/enrollments/' + enrollmentId)
        ]);
        const topics = enr.topics || [];
        const currIdx = topics.findIndex(t => Number(t.topicId) === Number(topicId));
        const currTopic = currIdx >= 0 ? topics[currIdx] : null;
        const prevTopic = currIdx > 0 ? topics[currIdx - 1] : null;
        const nextTopic = currIdx >= 0 && currIdx < topics.length - 1 ? topics[currIdx + 1] : null;
        const completedCount = topics.filter(t => t.status === 'COMPLETED').length;
        const remainingCount = Math.max(0, topics.length - completedCount);
        const pct = Math.round(Number(enr.progressPercent || 0));
        const isDone = currTopic && currTopic.status === 'COMPLETED';
        const l = ws.lesson;

        document.getElementById('progressModalTitle').textContent = (ws.skillName || 'Course') + ' — ' + title;

        const leftRail =
            '<aside class="ws-rail">' +
            '<div class="d-flex align-items-center gap-2 mb-3">' +
            '<span class="ws-skill-icon">' + skillSvg(ws.skillName) + '</span>' +
            '<div><div class="fw-bold small lh-sm">' + SkillBridge.escapeHtml(ws.skillName || '') + '</div>' +
            '<div class="small sb-muted">' + completedCount + ' of ' + topics.length + ' done</div></div></div>' +
            '<div class="sb-eyebrow mb-2">Course Topics</div>' +
            topics.map(t => {
                const active = Number(t.topicId) === Number(topicId);
                const dotCls = t.status === 'COMPLETED' ? 'done' : (active ? 'curr' : '');
                const safeTitle = SkillBridge.escapeHtml(t.topicTitle).replace(/'/g, '');
                return '<button type="button" class="ws-topic-btn ' + (active ? 'active' : '') + '" onclick="openTopicWorkspace(' + enrollmentId + ',' + t.topicId + ',\'' + safeTitle + '\')">' +
                    '<span class="ws-dot ' + dotCls + '"></span>' +
                    '<span>' + t.topicOrder + '. ' + SkillBridge.escapeHtml(t.topicTitle) + '</span></button>';
            }).join('') +
            '</aside>';

        const notesParts = [];
        if (l) {
            if (l.learning_objectives) notesParts.push('<div class="lesson-card"><div class="sb-eyebrow mb-1">What you will learn</div><div class="small">' + SkillBridge.escapeHtml(l.learning_objectives) + '</div></div>');
            if (l.simple_explanation) notesParts.push('<div class="lesson-card"><div class="sb-eyebrow mb-1">Concept explanation</div><div class="small">' + SkillBridge.escapeHtml(l.simple_explanation) + '</div></div>');
            if (l.detailed_explanation) notesParts.push('<div class="lesson-card"><div class="sb-eyebrow mb-1">Why this concept matters</div><div class="small">' + SkillBridge.escapeHtml(l.detailed_explanation) + '</div></div>');
            if (l.syntax_guide) notesParts.push('<div class="lesson-card"><div class="sb-eyebrow mb-1">Syntax</div><code class="small d-block p-2 rounded" style="background:#F1F5F9;color:#0F172A;">' + SkillBridge.escapeHtml(l.syntax_guide) + '</code></div>');
            if (l.code_example) notesParts.push('<div class="code-panel"><div class="code-panel-head"><span>Example Code</span><button type="button" class="btn btn-sm btn-outline-light py-0 px-2" onclick="copyCodeBlock(this)">Copy Code</button></div><pre>' + SkillBridge.escapeHtml(l.code_example) + '</pre>' + (l.expected_output ? '<div class="px-3 py-2 border-top small" style="border-color:#1E293B !important;color:#A5B4FC;">Expected Output: <strong>' + SkillBridge.escapeHtml(l.expected_output) + '</strong></div>' : '') + '</div>');
            const pair = [];
            if (l.real_world_example) pair.push('<div class="lesson-card h-100"><div class="sb-eyebrow mb-1">Real-world use case</div><div class="small">' + SkillBridge.escapeHtml(l.real_world_example) + '</div></div>');
            if (l.common_mistakes) pair.push('<div class="lesson-card h-100" style="border-left:3px solid #F59E0B;"><div class="sb-eyebrow mb-1" style="color:#B45309;">Common mistakes</div><div class="small">' + SkillBridge.escapeHtml(l.common_mistakes) + '</div></div>');
            if (pair.length) notesParts.push('<div class="ws-note-grid">' + pair.join('') + '</div>');
            if (l.interview_question) notesParts.push('<div class="lesson-card" style="background:#EEF2FF;border-color:#C7D2FE;"><div class="sb-eyebrow mb-1">Interview question</div><div class="small fw-semibold">' + SkillBridge.escapeHtml(l.interview_question) + '</div></div>');
            if (l.revision_summary) notesParts.push('<div class="lesson-card" style="background:#ECFDF5;border-color:#A7F3D0;"><div class="sb-eyebrow mb-1" style="color:#065F46;">Key takeaway</div><div class="small">' + SkillBridge.escapeHtml(l.revision_summary) + '</div></div>');
        }
        const notesHtml = notesParts.length
            ? '<div class="vstack gap-2">' + notesParts.join('') + '</div>'
            : '<div class="sb-empty">Detailed notes are not available for this topic yet. Check the Resources or Doubt Room tabs.</div>';

        const resHtml = (ws.resources || []).length
            ? '<div class="ws-note-grid">' + ws.resources.map(r => {
                const isOldOracle = String(r.url || '').includes('docs.oracle.com/javase/tutorial');
                return '<div class="resource-card d-flex flex-column justify-content-between"><div><div class="d-flex flex-wrap gap-1 mb-2"><span class="sb-badge">' + SkillBridge.escapeHtml(r.resource_type) + '</span><span class="sb-badge sb-badge-success">' + SkillBridge.escapeHtml(r.provider || 'Reference') + '</span>' + (isOldOracle ? '<span class="sb-badge sb-badge-amber">JDK 8 Tutorial</span>' : '<span class="sb-badge">Official</span>') + '</div><h3 class="h6 mb-1">' + SkillBridge.escapeHtml(r.title) + '</h3><p class="small sb-muted mb-3">' + SkillBridge.escapeHtml(r.description || '') + '</p></div><a class="btn btn-sb-outline btn-sb-sm align-self-start" href="' + SkillBridge.escapeHtml(r.url) + '" target="_blank" rel="noopener noreferrer">Open Resource ↗</a></div>';
            }).join('') + '</div>'
            : '<div class="sb-empty">No reference resources linked for this topic yet.</div>';

        const pracHtml = (ws.practice || []).length
            ? ws.practice.map(p => '<div class="practice-card mb-2"><span class="sb-badge mb-2">' + SkillBridge.escapeHtml(p.practice_type) + '</span><div class="fw-semibold small mb-1">' + SkillBridge.escapeHtml(p.prompt) + '</div>' + (p.starter_hint ? '<div class="small sb-muted mb-2">Hint: ' + SkillBridge.escapeHtml(p.starter_hint) + '</div>' : '') + '<textarea id="prac_' + p.id + '" class="form-control mb-2" rows="3" style="background:#0F172A;color:#F8FAFC;border-color:#1E293B;font-family:ui-monospace,Consolas,monospace;font-size:0.82rem;" placeholder="Write your answer or solution here..."></textarea><div class="d-flex flex-wrap justify-content-between align-items-center gap-2"><span class="small sb-muted">Text-based practice — answers are submitted for learning activity.</span><button class="btn btn-sb-primary btn-sb-sm" onclick="submitPractice(' + enrollmentId + ',' + topicId + ',' + p.id + ')">Submit Practice</button></div></div>').join('')
            : '<div class="sb-empty">No practice exercises added for this topic yet.</div>';

        const doubtHtml =
            '<div class="lesson-card mb-2"><div class="sb-eyebrow mb-2">Ask Your Mentor</div><textarea id="newDoubtText" class="form-control mb-2" rows="2" placeholder="Ask a question about this topic..."></textarea><button class="btn btn-sb-primary btn-sb-sm" onclick="askTopicDoubt(' + enrollmentId + ',' + topicId + ')">Send Question</button></div>' +
            ((ws.doubts || []).length
                ? ws.doubts.map(d => '<div class="lesson-card mb-2"><div class="d-flex justify-content-between align-items-center mb-1"><strong class="small">' + SkillBridge.escapeHtml(d.learner_name) + '</strong><span class="sb-badge ' + (d.status === 'ANSWERED' ? 'sb-badge-success' : 'sb-badge-amber') + '">' + d.status + '</span></div><div class="small mb-2">' + SkillBridge.escapeHtml(d.question) + '</div>' + (d.mentor_reply ? '<div class="small p-2 rounded" style="background:#EEF2FF;border-left:3px solid #4F46E5;"><strong>Mentor reply:</strong> ' + SkillBridge.escapeHtml(d.mentor_reply) + '</div>' : '<div class="small sb-muted">Waiting for mentor reply.</div>') + '</div>').join('')
                : '<div class="sb-empty">No doubts posted yet for this topic.</div>');

        const sessHtml = (ws.sessions || []).length
            ? ws.sessions.map(s => '<div class="live-session-card mb-2 d-flex flex-wrap justify-content-between align-items-center gap-2"><div class="d-flex align-items-center gap-2"><span class="mentor-avatar">' + SkillBridge.escapeHtml((ws.mentorName || 'M').substring(0, 1)) + '</span><div><strong class="small">' + SkillBridge.escapeHtml(s.scheduled_at) + '</strong> <span class="sb-badge ms-1">' + s.status + '</span><div class="small sb-muted">' + s.duration_minutes + ' min • ' + SkillBridge.escapeHtml(s.session_notes || 'Scheduled mentoring session') + '</div></div></div>' + (s.meeting_link ? '<a class="btn btn-sb-primary btn-sb-sm" href="' + SkillBridge.escapeHtml(s.meeting_link) + '" target="_blank" rel="noopener noreferrer">Join Live Class ↗</a>' : '') + '</div>').join('')
            : '<div class="sb-empty">No live class scheduled yet.</div>';

        const tbHtml = '<div class="lesson-card"><div class="sb-eyebrow mb-1">Teach Back</div><p class="small sb-muted mb-2">Learning becomes stronger when you explain it in your own words.</p><textarea id="tbExp" class="form-control mb-2" rows="3" placeholder="Explain this concept simply..."></textarea><input id="tbEx" class="form-control mb-2" placeholder="One real-world example"><button class="btn btn-sb-primary btn-sb-sm" onclick="submitTeachBack(' + enrollmentId + ',' + topicId + ')">Submit Teach Back</button></div>';

        const aiHtml = '<div class="ai-guidance-card"><div class="d-flex justify-content-between align-items-center mb-2"><span class="sb-eyebrow">Study Guidance</span><span class="sb-badge sb-badge-amber">Unavailable</span></div><p class="small mb-3">AI-powered guidance is currently unavailable. You can still use the study guide below.</p><button class="btn btn-sb-primary btn-sb-sm" onclick="askAiAssist(\'' + SkillBridge.escapeHtml(title).replace(/'/g, '') + '\')">View Study Guide</button><div id="aiAssistOut" class="small mt-3"></div></div>';

        const rightRail =
            '<aside class="ws-rail text-center">' +
            '<div class="ws-progress-ring" style="background:conic-gradient(#4F46E5 ' + pct + '%, #E2E8F0 0);"><span>' + pct + '%</span></div>' +
            '<div class="small fw-semibold mb-1">Course Progress</div>' +
            '<div class="small sb-muted mb-3">' + completedCount + ' completed • ' + remainingCount + ' remaining</div>' +
            '<hr class="sb-divider my-2">' +
            '<div class="d-flex align-items-center gap-2 text-start my-3">' +
            '<span class="mentor-avatar">' + SkillBridge.escapeHtml((ws.mentorName || 'M').substring(0, 1)) + '</span>' +
            '<div><div class="small fw-semibold">' + SkillBridge.escapeHtml(ws.mentorName || 'Peer Mentor') + '</div><div class="small sb-muted">Assigned Mentor</div></div></div>' +
            '<div class="text-start small vstack gap-1">' +
            '<div class="p-2 rounded bg-white border d-flex justify-content-between"><span>Lesson Status</span><span class="sb-badge ' + (isDone ? 'sb-badge-success' : 'sb-badge') + '">' + (isDone ? 'Completed' : 'Viewed') + '</span></div>' +
            '<button class="btn btn-sb-warning btn-sb-sm w-100 mt-2" onclick="openRecoveryModal(' + enrollmentId + ')">Mentor Recovery</button>' +
            '</div></aside>';

        const safePrev = prevTopic ? 'openTopicWorkspace(' + enrollmentId + ',' + prevTopic.topicId + ',\'' + SkillBridge.escapeHtml(prevTopic.topicTitle).replace(/'/g, '') + '\')' : '';
        const safeNext = nextTopic ? 'openTopicWorkspace(' + enrollmentId + ',' + nextTopic.topicId + ',\'' + SkillBridge.escapeHtml(nextTopic.topicTitle).replace(/'/g, '') + '\')' : '';

        const bottomBar =
            '<div class="ws-bottom-bar">' +
            '<button type="button" class="btn btn-sb-outline btn-sb-sm" ' + (prevTopic ? 'onclick="' + safePrev + '"' : 'disabled') + '>← Previous Topic</button>' +
            '<div class="d-flex gap-2">' +
            (isDone ? '<span class="sb-badge sb-badge-success align-self-center">✓ Completed</span>' : '<button type="button" class="btn btn-sb-primary btn-sb-sm" onclick="markTopicFromStudio(' + enrollmentId + ',' + topicId + ',\'' + SkillBridge.escapeHtml(title).replace(/'/g, '') + '\')">Mark Topic Complete</button>') +
            '<button type="button" class="btn btn-sb-outline btn-sb-sm" ' + (nextTopic ? 'onclick="' + safeNext + '"' : 'disabled') + '>Next Topic →</button>' +
            '</div></div>';

        const centerCol =
            '<section class="ws-center">' +
            '<ul class="nav workspace-tabs mb-3" role="tablist">' +
            '<li class="nav-item"><button class="nav-link active" data-bs-toggle="pill" data-bs-target="#tab-notes"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/></svg>Notes</button></li>' +
            '<li class="nav-item"><button class="nav-link" data-bs-toggle="pill" data-bs-target="#tab-res"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><polyline points="15 3 21 3 21 9"/><line x1="10" y1="14" x2="21" y2="3"/></svg>Resources</button></li>' +
            '<li class="nav-item"><button class="nav-link" data-bs-toggle="pill" data-bs-target="#tab-prac"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><polyline points="16 18 22 12 16 6"/><polyline points="8 6 2 12 8 18"/></svg>Practice</button></li>' +
            '<li class="nav-item"><button class="nav-link" data-bs-toggle="pill" data-bs-target="#tab-doubt"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg>Doubts</button></li>' +
            '<li class="nav-item"><button class="nav-link" data-bs-toggle="pill" data-bs-target="#tab-live"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><polygon points="23 7 16 12 23 17 23 7"/><rect x="1" y="5" width="15" height="14" rx="2"/></svg>Live Class</button></li>' +
            '<li class="nav-item"><button class="nav-link" data-bs-toggle="pill" data-bs-target="#tab-tb"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/></svg>Teach Back</button></li>' +
            '<li class="nav-item"><button class="nav-link" data-bs-toggle="pill" data-bs-target="#tab-ai"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M12 2v4M12 18v4M4.93 4.93l2.83 2.83M16.24 16.24l2.83 2.83M2 12h4M18 12h4"/></svg>Study Guide</button></li>' +
            '</ul>' +
            '<div class="tab-content">' +
            '<div class="tab-pane fade show active" id="tab-notes">' + notesHtml + '</div>' +
            '<div class="tab-pane fade" id="tab-res">' + resHtml + '</div>' +
            '<div class="tab-pane fade" id="tab-prac">' + pracHtml + '</div>' +
            '<div class="tab-pane fade" id="tab-doubt">' + doubtHtml + '</div>' +
            '<div class="tab-pane fade" id="tab-live">' + sessHtml + '</div>' +
            '<div class="tab-pane fade" id="tab-tb">' + tbHtml + '</div>' +
            '<div class="tab-pane fade" id="tab-ai">' + aiHtml + '</div>' +
            '</div>' + bottomBar + '</section>';

        body.innerHTML = '<div class="ws-shell">' + leftRail + centerCol + rightRail + '</div>';
    } catch (err) {
        body.innerHTML = '<div class="sb-alert sb-alert-error">Unable to load this lesson right now. Please try again.</div>';
    }
}

async function markTopicFromStudio(enrollmentId, topicId, title) {
    try {
        const res = await SkillBridge.api(apiBase + '/enrollments/' + enrollmentId + '/topics/' + topicId, {
            method: 'PUT', body: JSON.stringify({ status: 'COMPLETED', notes: 'Completed in learning studio' })
        });
        showToast(res.creditsTransferred ? 'Topic completed! Credits updated.' : 'Topic completed!');
        openTopicWorkspace(enrollmentId, topicId, title);
    } catch (e) { showToast(e.message || 'Could not complete topic.', true); }
}

async function submitPractice(enrollmentId, topicId, pId) {
    const text = document.getElementById('prac_' + pId).value;
    try { await SkillBridge.api(apiBase + '/workspace/activity', { method: 'POST', body: JSON.stringify({ enrollmentId, topicId, activityType: 'PRACTICE_SUBMITTED', responseText: text }) }); SkillBridge.showBanner(banner, 'Practice submission saved.', false); }
    catch (e) { SkillBridge.showBanner(banner, e.message, true); }
}
async function askTopicDoubt(enrollmentId, topicId) {
    const q = document.getElementById('newDoubtText').value;
    try { await SkillBridge.api(apiBase + '/workspace/doubts', { method: 'POST', body: JSON.stringify({ enrollmentId, topicId, question: q }) }); SkillBridge.showBanner(banner, 'Doubt sent to mentor.', false); openTopicWorkspace(enrollmentId, topicId, 'Topic'); }
    catch (e) { SkillBridge.showBanner(banner, e.message, true); }
}
async function submitTeachBack(enrollmentId, topicId) {
    try { await SkillBridge.api(apiBase + '/workspace/teach-back', { method: 'POST', body: JSON.stringify({ enrollmentId, topicId, explanation: document.getElementById('tbExp').value, example: document.getElementById('tbEx').value }) }); SkillBridge.showBanner(banner, 'Teach Back submitted.', false); }
    catch (e) { SkillBridge.showBanner(banner, e.message, true); }
}
function showToast(msg, isError) {
    const stack = document.getElementById('toastStack');
    if (!stack) return;
    const t = document.createElement('div');
    t.className = 'toast-notification' + (isError ? ' error' : '');
    t.textContent = msg;
    stack.appendChild(t);
    setTimeout(() => t.remove(), 3200);
}
function copyCodeBlock(btn) {
    const pre = btn.closest('.code-panel').querySelector('pre');
    if (!pre) return;
    navigator.clipboard.writeText(pre.textContent || '').then(() => {
        btn.textContent = 'Copied!';
        setTimeout(() => { btn.textContent = 'Copy Code'; }, 1500);
        showToast('Code copied to clipboard.');
    });
}
async function askAiAssist(topic) {
    const res = await SkillBridge.api(apiBase + '/workspace/ai-assist', { method: 'POST', body: JSON.stringify({ topic, mode: 'explain' }) });
    document.getElementById('aiAssistOut').innerHTML = '<div class="p-3 rounded bg-white border"><strong>' + SkillBridge.escapeHtml(res.label || 'Study Guidance') + '</strong><div class="mt-1 sb-muted">' + SkillBridge.escapeHtml(res.message) + '</div></div>';
}

async function openRecoveryModal(enrollmentId) {
    const modal = new bootstrap.Modal(document.getElementById('recoveryModal'));
    const body = document.getElementById('recoveryModalBody');
    body.innerHTML = '<div class="sb-muted small">Calculating preserved &amp; remaining topics...</div>'; modal.show();
    try {
        const plan = await SkillBridge.api(apiBase + '/recovery/' + enrollmentId + '/plan');
        const done = plan.completedTopics.map(t => '<span class="sb-badge sb-badge-success me-1 mb-1">✓ ' + SkillBridge.escapeHtml(t.topicTitle) + '</span>').join('') || '<span class="small sb-muted">None yet</span>';
        const rem = plan.remainingTopics.map(t => '<span class="sb-badge sb-badge-amber me-1 mb-1">' + SkillBridge.escapeHtml(t.topicTitle) + '</span>').join('') || '<span class="small sb-muted">All complete</span>';
        const alts = plan.recommendedMentors.length ? plan.recommendedMentors.map(m => '<div class="sb-card-muted p-3 mb-2 d-flex justify-content-between align-items-center gap-2"><div><strong>' + SkillBridge.escapeHtml(m.mentorName) + '</strong> <span class="sb-badge ms-1">' + m.totalScore + '/100</span><div class="small sb-muted">' + SkillBridge.escapeHtml(m.explanation) + '</div></div><button class="btn btn-sb-primary btn-sb-sm" onclick="assignMentor(' + enrollmentId + ',' + m.mentorId + ')">Assign</button></div>').join('') : '<div class="sb-empty">No eligible replacements available.</div>';
        body.innerHTML = '<div class="row g-3 mb-3"><div class="col-md-6"><div class="sb-card-muted p-3 h-100"><div class="sb-eyebrow mb-2">Preserved (' + plan.completedTopicsCount + ')</div>' + done + '</div></div><div class="col-md-6"><div class="sb-card-muted p-3 h-100"><div class="sb-eyebrow mb-2">Remaining (' + plan.remainingTopicsCount + ')</div>' + rem + '</div></div></div><h3 class="h6 mb-2">Recommended Replacement Mentors</h3>' + alts + '<hr class="sb-divider"><button class="btn btn-sb-outline btn-sb-sm" onclick="triggerRecovery(' + enrollmentId + ')">Mark Current Mentor Unavailable &amp; Notify</button>';
    } catch (err) { body.innerHTML = '<div class="sb-alert sb-alert-error">' + SkillBridge.escapeHtml(err.message) + '</div>'; }
}
async function triggerRecovery(id) {
    try { await SkillBridge.api(apiBase + '/recovery/' + id + '/trigger', { method: 'POST', body: JSON.stringify({ reason: 'Mentor unavailable' }) }); SkillBridge.showBanner(banner, 'Recovery logged & notification sent.', false); }
    catch (e) { SkillBridge.showBanner(banner, e.message, true); }
}
async function assignMentor(id, newMentorId) {
    try { await SkillBridge.api(apiBase + '/recovery/' + id + '/assign', { method: 'POST', body: JSON.stringify({ newMentorId, reason: 'Learner selected replacement' }) }); SkillBridge.showBanner(banner, 'Replacement mentor assigned. Completed topics preserved!', false); setTimeout(() => location.reload(), 600); }
    catch (e) { SkillBridge.showBanner(banner, e.message, true); }
}
async function loadRecoveryHistory() {
    try {
        const rows = await SkillBridge.api(apiBase + '/recovery/history');
        document.getElementById('recoveryHistory').innerHTML = rows.length
            ? '<div class="table-responsive"><table class="table sb-table"><thead><tr><th>Skill</th><th>Old Mentor</th><th>New Mentor</th><th>Preserved / Remaining</th><th>Status</th></tr></thead><tbody>' +
              rows.map(r => '<tr><td>' + SkillBridge.escapeHtml(r.skill_name) + '</td><td>' + SkillBridge.escapeHtml(r.old_mentor_name) + '</td><td>' + SkillBridge.escapeHtml(r.new_mentor_name || '—') + '</td><td>' + r.completed_topics_count + ' / ' + r.remaining_topics_count + '</td><td><span class="sb-badge">' + r.status + '</span></td></tr>').join('') + '</tbody></table></div>'
            : '<div class="sb-empty">No mentor recovery events recorded yet.</div>';
    } catch (e) {}
}

// Review modal
function openReviewModal(enrollmentId, mentorId) {
    document.getElementById('revEnrollmentId').value = enrollmentId;
    document.getElementById('revMentorId').value = mentorId;
    new bootstrap.Modal(document.getElementById('reviewModal')).show();
}
document.getElementById('reviewForm').addEventListener('submit', async (ev) => {
    ev.preventDefault();
    try {
        await SkillBridge.api(apiBase + '/reviews', { method: 'POST', body: JSON.stringify({ enrollmentId: Number(document.getElementById('revEnrollmentId').value), revieweeId: Number(document.getElementById('revMentorId').value), rating: Number(document.getElementById('revRating').value), comment: document.getElementById('revComment').value }) });
        SkillBridge.showBanner(banner, 'Review submitted!', false);
        bootstrap.Modal.getInstance(document.getElementById('reviewModal')).hide();
    } catch (e) { SkillBridge.showBanner(banner, e.message, true); }
});

// MCQ Assessment Quiz
let quizQuestions = [], quizAnswers = {}, quizIdx = 0, quizSkillId = null, quizInterval = null;
document.getElementById('startQuizBtn').addEventListener('click', async () => {
    quizSkillId = Number(document.getElementById('quizSkillSelect').value);
    const mins = Math.max(1, Number(document.getElementById('quizMinutes').value || 5));
    try {
        quizQuestions = await SkillBridge.api(apiBase + '/assessments/questions?skillId=' + quizSkillId);
        if (!quizQuestions.length) { SkillBridge.showBanner(banner, 'No MCQ questions available for this skill yet.', true); return; }
        quizAnswers = {}; quizIdx = 0;
        document.getElementById('quizResultBox').classList.add('d-none');
        document.getElementById('quizArea').classList.remove('d-none');
        startTimer(mins * 60);
        renderQuestion();
    } catch (e) { SkillBridge.showBanner(banner, 'Run database/03_upgrade_v2.sql to load MCQ questions.', true); }
});

function startTimer(sec) {
    clearInterval(quizInterval);
    let left = sec;
    const el = document.getElementById('quizTimer');
    const tick = () => {
        const m = String(Math.floor(left / 60)).padStart(2, '0'), s = String(left % 60).padStart(2, '0');
        el.textContent = m + ':' + s;
        if (left <= 0) { clearInterval(quizInterval); submitQuiz(); }
        left--;
    };
    tick(); quizInterval = setInterval(tick, 1000);
}

function renderQuestion() {
    const q = quizQuestions[quizIdx];
    document.getElementById('quizCounter').textContent = 'Question ' + (quizIdx + 1) + ' of ' + quizQuestions.length;
    document.getElementById('quizProgressBar').style.width = Math.round(((quizIdx + 1) / quizQuestions.length) * 100) + '%';
    document.getElementById('quizQuestionText').textContent = q.question_text;
    document.getElementById('quizNavPills').innerHTML = quizQuestions.map((item, i) => '<button type="button" class="btn btn-sm ' + (i === quizIdx ? 'btn-sb-primary' : (quizAnswers[item.id] ? 'btn-sb-outline' : 'btn-light border')) + '" onclick="quizIdx=' + i + ';renderQuestion();">' + (i + 1) + '</button>').join('');
    document.getElementById('quizOptions').innerHTML = ['A','B','C','D'].map(k => {
        const label = q['option_' + k.toLowerCase()];
        const checked = quizAnswers[q.id] === k ? 'checked' : '';
        return '<label class="sb-card-muted p-3 d-flex gap-2 align-items-center" style="cursor:pointer;"><input type="radio" name="qopt" value="' + k + '" ' + checked + ' onchange="quizAnswers[' + q.id + '] = \'' + k + '\'"> <strong>' + k + '.</strong> <span>' + SkillBridge.escapeHtml(label) + '</span></label>';
    }).join('');
    document.getElementById('prevQBtn').disabled = quizIdx === 0;
    document.getElementById('nextQBtn').disabled = quizIdx === quizQuestions.length - 1;
}
document.getElementById('prevQBtn').addEventListener('click', () => { if (quizIdx > 0) { quizIdx--; renderQuestion(); } });
document.getElementById('nextQBtn').addEventListener('click', () => { if (quizIdx < quizQuestions.length - 1) { quizIdx++; renderQuestion(); } });
document.getElementById('submitQuizBtn').addEventListener('click', () => { if (confirm('Submit your assessment now?')) submitQuiz(); });

async function submitQuiz() {
    clearInterval(quizInterval);
    try {
        const res = await SkillBridge.api(apiBase + '/assessments/submit', { method: 'POST', body: JSON.stringify({ skillId: quizSkillId, answers: quizAnswers }) });
        document.getElementById('quizArea').classList.add('d-none');
        const box = document.getElementById('quizResultBox');
        box.classList.remove('d-none');
        box.innerHTML = '<div class="sb-eyebrow mb-1">Result</div><h3 class="h3 mb-2">' + res.scorePercent + '% <span class="sb-badge ' + (res.passed ? 'sb-badge-success' : 'sb-badge-amber') + '">' + (res.passed ? 'Passed' : 'Keep Practicing') + '</span></h3><p class="small sb-muted mb-0">' + res.correctAnswers + ' of ' + res.totalQuestions + ' correct. ' + SkillBridge.escapeHtml(res.note) + '</p>';
        loadAttempts();
    } catch (e) { SkillBridge.showBanner(banner, e.message, true); }
}

async function loadAttempts() {
    try {
        const rows = await SkillBridge.api(apiBase + '/assessments/attempts');
        document.getElementById('attemptHistory').innerHTML = rows.length
            ? rows.map(a => '<div class="sb-card-muted p-3 mb-2 d-flex justify-content-between"><div><strong>' + SkillBridge.escapeHtml(a.skill_name) + '</strong><div class="small sb-muted">' + a.correct_answers + '/' + a.total_questions + ' correct</div></div><span class="sb-badge ' + (a.passed ? 'sb-badge-success' : 'sb-badge-amber') + '">' + a.score_percent + '%</span></div>').join('')
            : '<div class="sb-empty">No attempts yet.</div>';
    } catch (e) {}
}

// Wallet, Notifications & Support
async function loadWallet() {
    try {
        const data = await SkillBridge.api(apiBase + '/wallet');
        document.getElementById('walletBalance').textContent = data.balance;
        document.getElementById('walletLedger').innerHTML = data.transactions.length
            ? '<div class="table-responsive"><table class="table sb-table"><thead><tr><th>Type</th><th>Description</th><th class="text-end">Delta</th><th class="text-end">Balance</th></tr></thead><tbody>' +
              data.transactions.map(tx => '<tr><td><span class="sb-badge">' + tx.tx_type + '</span></td><td class="small sb-muted">' + SkillBridge.escapeHtml(tx.description) + '</td><td class="text-end fw-semibold">' + (tx.amount >= 0 ? '+' : '') + tx.amount + '</td><td class="text-end">' + tx.balance_after + '</td></tr>').join('') + '</tbody></table></div>'
            : '<div class="sb-empty">No credit transactions yet.</div>';
    } catch (e) {}
}

async function loadNotifications() {
    try {
        const list = await SkillBridge.api(apiBase + '/notifications');
        document.getElementById('unreadBadge').textContent = list.filter(n => !n.is_read).length;
        document.getElementById('notificationsList').innerHTML = list.length
            ? list.map(n => '<div class="sb-card-muted p-3 mb-2 d-flex justify-content-between align-items-center gap-2"><div><div class="fw-semibold">' + SkillBridge.escapeHtml(n.title) + '</div><div class="small sb-muted">' + SkillBridge.escapeHtml(n.message) + '</div></div>' + (!n.is_read ? '<button class="btn btn-sb-outline btn-sb-sm" onclick="markNotifRead(' + n.id + ')">Read</button>' : '<span class="small sb-muted">Read</span>') + '</div>').join('')
            : '<div class="sb-empty">No notifications yet.</div>';
    } catch (e) {}
}
async function markNotifRead(id) { await SkillBridge.api(apiBase + '/notifications/' + id + '/read', { method: 'POST' }); loadNotifications(); }

document.getElementById('complaintForm').addEventListener('submit', async (ev) => {
    ev.preventDefault();
    try {
        await SkillBridge.api(apiBase + '/complaints', { method: 'POST', body: JSON.stringify({ subject: document.getElementById('compSubject').value, description: document.getElementById('compDesc').value }) });
        SkillBridge.showBanner(banner, 'Issue submitted for admin review.', false); ev.target.reset();
    } catch (e) { SkillBridge.showBanner(banner, e.message, true); }
});
</script>
</body>
</html>
