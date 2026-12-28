package com.skillbridge.security;

import jakarta.servlet.http.HttpSession;

import java.security.SecureRandom;
import java.util.Base64;

public final class CsrfUtil {

    public static final String SESSION_TOKEN_ATTR = "CSRF_TOKEN";
    public static final String PARAM_NAME = "_csrf";
    private static final SecureRandom RANDOM = new SecureRandom();

    private CsrfUtil() {}

    public static String getOrCreateToken(HttpSession session) {
        Object existing = session.getAttribute(SESSION_TOKEN_ATTR);
        if (existing instanceof String token && !token.isBlank()) {
            return token;
        }
        byte[] bytes = new byte[24];
        RANDOM.nextBytes(bytes);
        String token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
        session.setAttribute(SESSION_TOKEN_ATTR, token);
        return token;
    }

    public static boolean isValid(HttpSession session, String submittedToken) {
        if (session == null || submittedToken == null || submittedToken.isBlank()) {
            return false;
        }
        Object expected = session.getAttribute(SESSION_TOKEN_ATTR);
        return expected instanceof String token && constantTimeEquals(token, submittedToken);
    }

    private static boolean constantTimeEquals(String a, String b) {
        if (a.length() != b.length()) {
            return false;
        }
        int result = 0;
        for (int i = 0; i < a.length(); i++) {
            result |= a.charAt(i) ^ b.charAt(i);
        }
        return result == 0;
    }
}
