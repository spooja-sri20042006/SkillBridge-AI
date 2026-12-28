package com.skillbridge.controller.api;

import com.skillbridge.model.RecoveryPlan;
import com.skillbridge.security.SessionAuthInterceptor;
import com.skillbridge.service.RecoveryService;
import jakarta.servlet.http.HttpSession;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/recovery")
public class RecoveryApiController {

    private final RecoveryService recoveryService;

    public RecoveryApiController(RecoveryService recoveryService) {
        this.recoveryService = recoveryService;
    }

    @GetMapping("/{enrollmentId}/plan")
    public RecoveryPlan getPlan(@PathVariable("enrollmentId") Long enrollmentId,
                                @RequestParam(name = "limit", defaultValue = "5") int limit) {
        return recoveryService.buildRecoveryPlan(enrollmentId, limit);
    }

    @PostMapping("/{enrollmentId}/trigger")
    public RecoveryPlan triggerRecovery(@PathVariable("enrollmentId") Long enrollmentId,
                                        @RequestBody(required = false) Map<String, Object> body,
                                        HttpSession session) {
        Long actorId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        String reason = (body != null && body.get("reason") != null) ? String.valueOf(body.get("reason")) : "Mentor unavailable";
        return recoveryService.markMentorUnavailableAndRecommend(enrollmentId, reason, actorId);
    }

    @PostMapping("/{enrollmentId}/assign")
    public ResponseEntity<Map<String, Object>> assignReplacement(@PathVariable("enrollmentId") Long enrollmentId,
                                                                 @RequestBody Map<String, Object> body,
                                                                 HttpSession session) {
        Long actorId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        Long newMentorId = ((Number) body.get("newMentorId")).longValue();
        String reason = body.get("reason") == null ? "Learner accepted replacement mentor" : String.valueOf(body.get("reason"));
        recoveryService.assignReplacementMentor(enrollmentId, newMentorId, reason, actorId);
        return ResponseEntity.ok(Map.of("message", "Replacement mentor assigned. Completed topics preserved."));
    }
}
