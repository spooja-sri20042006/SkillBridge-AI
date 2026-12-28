package com.skillbridge;

import com.skillbridge.security.PasswordService;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class PasswordServiceTest {

    private final PasswordService passwordService = new PasswordService();

    @Test
    void hashesAndVerifiesPasswordWithBCrypt() {
        String hash = passwordService.hash("SkillBridge@123");
        assertNotEquals("SkillBridge@123", hash);
        assertTrue(hash.startsWith("$2a$"));
        assertTrue(passwordService.matches("SkillBridge@123", hash));
        assertFalse(passwordService.matches("WrongPassword", hash));
    }

    @Test
    void rejectsShortPassword() {
        assertThrows(IllegalArgumentException.class, () -> passwordService.hash("12345"));
    }
}
