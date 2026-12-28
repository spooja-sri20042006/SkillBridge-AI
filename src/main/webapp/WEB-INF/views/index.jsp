<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>SkillBridge AI — Learn together. Grow without limits.</title>
    <%@ include file="fragments/head.jspf" %>
</head>
<body class="sb-body">
<%@ include file="fragments/public-nav.jspf" %>

<header class="sb-hero">
    <div class="container">
        <div class="row align-items-center g-5">
            <div class="col-lg-7">
                <span class="sb-badge mb-3">Intelligent Peer Skill Exchange Platform</span>
                <h1 class="sb-hero-title mb-3">Learn together.<br><em>Grow without limits.</em></h1>
                <p class="sb-hero-subtitle mb-4">
                    Exchange skills, discover the right peer mentors using explainable weighted matching,
                    track topic-by-topic progress, and continue learning even when plans change.
                </p>
                <div class="d-flex flex-wrap gap-3 align-items-center">
                    <a href="<c:url value='/register'/>" class="btn btn-sb-primary">Get Started Free</a>
                    <a href="#how-it-works" class="btn btn-sb-outline">How It Works</a>
                    <button id="checkHealthBtn" type="button" class="btn btn-link sb-primary-text text-decoration-none small px-1">
                        Check System Health →
                    </button>
                </div>
                <div id="healthResult" class="mt-3 small sb-muted" role="status" aria-live="polite"></div>
            </div>
            <div class="col-lg-5">
                <div class="sb-card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <span class="sb-eyebrow">Mentor Recovery Demo</span>
                        <span class="sb-badge sb-badge-success">Progress Saved</span>
                    </div>
                    <h2 class="h5 mb-2">Never restart from topic 1.</h2>
                    <p class="small sb-muted mb-3">When a mentor steps away after 6 of 10 topics, SkillBridge AI preserves completed milestones and recommends replacements strictly for topics 7–10.</p>
                    <div class="sb-progress mb-2"><div class="sb-progress-bar" style="width:60%"></div></div>
                    <div class="d-flex justify-content-between small sb-muted">
                        <span>6 completed</span><span>4 remaining</span>
                    </div>
                </div>
            </div>
        </div>
    </div>
</header>

<main>
    <section id="how-it-works" class="container py-5">
        <div class="text-center mb-5">
            <p class="sb-eyebrow mb-1">How It Works</p>
            <h2 class="h1 mb-2">Built for uninterrupted peer learning</h2>
            <p class="sb-muted mb-0">Deterministic rule-based matching • Atomic credit ledger • Real Spring MVC 6</p>
        </div>
        <div class="row g-4">
            <div class="col-md-4">
                <article class="sb-card sb-card-interactive p-4 h-100">
                    <div class="sb-step-num mb-3">1</div>
                    <h3 class="h5 mb-2">Explainable Matching</h3>
                    <p class="sb-muted small mb-0">Scores mentors out of 100 using skill (40), proficiency (20), availability (15), reliability (10), rating (10), and language (5).</p>
                </article>
            </div>
            <div class="col-md-4">
                <article class="sb-card sb-card-interactive p-4 h-100">
                    <div class="sb-step-num mb-3">2</div>
                    <h3 class="h5 mb-2">Topic-Wise Progress</h3>
                    <p class="sb-muted small mb-0">Ordered topic checklists calculate completion automatically and transfer virtual learning credits inside atomic SQL transactions.</p>
                </article>
            </div>
            <div class="col-md-4">
                <article class="sb-card sb-card-interactive p-4 h-100">
                    <div class="sb-step-num mb-3">3</div>
                    <h3 class="h5 mb-2">Automatic Recovery</h3>
                    <p class="sb-muted small mb-0">If a mentor becomes unavailable, completed work stays intact and top alternative mentors are ranked for the remaining topics.</p>
                </article>
            </div>
        </div>
    </section>

    <section id="mentors" class="container pb-5">
        <div class="row g-3">
            <div class="col-sm-6 col-lg-3"><div class="sb-card p-3"><span class="sb-badge mb-2">Programming</span><h3 class="h6 mb-1">Core Java &amp; Python</h3><div class="small sb-muted">OOP, Collections, scripting</div></div></div>
            <div class="col-sm-6 col-lg-3"><div class="sb-card p-3"><span class="sb-badge mb-2">Web &amp; Backend</span><h3 class="h6 mb-1">Spring MVC &amp; SQL</h3><div class="small sb-muted">REST APIs, JdbcTemplate, MySQL</div></div></div>
            <div class="col-sm-6 col-lg-3"><div class="sb-card p-3"><span class="sb-badge sb-badge-amber mb-2">Communication</span><h3 class="h6 mb-1">Spoken English &amp; Talks</h3><div class="small sb-muted">Fluency &amp; public speaking</div></div></div>
            <div class="col-sm-6 col-lg-3"><div class="sb-card p-3"><span class="sb-badge sb-badge-success mb-2">Placement Prep</span><h3 class="h6 mb-1">Aptitude &amp; UI Design</h3><div class="small sb-muted">Quantitative &amp; visual craft</div></div></div>
        </div>
    </section>
</main>

<%@ include file="fragments/footer.jspf" %>
<script>
document.getElementById('checkHealthBtn').addEventListener('click', async () => {
    const out = document.getElementById('healthResult');
    out.textContent = 'Checking platform health...';
    try {
        const data = await SkillBridge.api('<c:url value="/api/v1/health"/>');
        out.textContent = 'Status: ' + data.status + ' • Database: ' + data.database + ' • v' + data.version;
    } catch (e) {
        out.textContent = 'Unable to reach health endpoint.';
    }
});
</script>
</body>
</html>
