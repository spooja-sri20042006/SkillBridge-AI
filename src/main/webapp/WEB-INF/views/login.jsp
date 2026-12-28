<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Sign In — SkillBridge AI</title>
    <%@ include file="fragments/head.jspf" %>
</head>
<body class="sb-body">
<div class="sb-auth-shell">
    <aside class="sb-auth-visual">
        <div><a class="sb-brand" href="<c:url value='/'/>">SkillBridge <span>AI</span></a></div>
        <div>
            <p class="sb-eyebrow mb-2">Peer Mentorship Platform</p>
            <h2 class="display-6 mb-3">Pick up right where you left off.</h2>
            <p class="sb-muted small mb-0">Intelligent mentor matching, structured topic checklists, and uninterrupted recovery across technical and soft skills.</p>
        </div>
    </aside>

    <main class="sb-auth-panel">
        <div class="sb-auth-card">
            <p class="sb-eyebrow mb-1">Welcome Back</p>
            <h1 class="h3 mb-4">Sign in to SkillBridge AI</h1>

            <c:if test="${not empty error}">
                <div class="sb-alert sb-alert-error mb-3" role="alert"><c:out value="${error}"/></div>
            </c:if>

            <form method="post" action="<c:url value='/login'/>">
                <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
                <div class="mb-3">
                    <label for="email" class="sb-label d-block">College Email</label>
                    <input type="email" id="email" name="email" class="form-control" placeholder="student@skillbridge.edu" required autocomplete="email">
                </div>
                <div class="mb-4">
                    <label for="password" class="sb-label d-block">Password</label>
                    <div class="sb-pw-toggle">
                        <input type="password" id="password" name="password" class="form-control pe-5" placeholder="Enter your password" required autocomplete="current-password">
                        <button type="button" class="sb-pw-btn" onclick="togglePw('password', this)">Show</button>
                    </div>
                </div>
                <button type="submit" class="btn btn-sb-primary w-100">Sign In</button>
            </form>

            <hr class="sb-divider">
            <p class="text-center sb-muted small mb-0">
                New student? <a href="<c:url value='/register'/>" class="fw-semibold text-decoration-none">Create an account</a>
            </p>
        </div>
    </main>
</div>
<script>
function togglePw(id, btn) {
    const el = document.getElementById(id);
    const show = el.type === 'password';
    el.type = show ? 'text' : 'password';
    btn.textContent = show ? 'Hide' : 'Show';
}
</script>
</body>
</html>
