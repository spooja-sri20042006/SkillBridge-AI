package com.skillbridge.controller.api;

import com.skillbridge.model.MatchResult;
import com.skillbridge.security.SessionAuthInterceptor;
import com.skillbridge.service.MatchingService;
import jakarta.servlet.http.HttpSession;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/matches")
public class MatchApiController {

    private final MatchingService matchingService;

    public MatchApiController(MatchingService matchingService) {
        this.matchingService = matchingService;
    }

    @GetMapping
    public List<MatchResult> findMentors(@RequestParam("skillId") Long skillId,
                                         @RequestParam(name = "limit", defaultValue = "10") int limit,
                                         @RequestParam(name = "excludeMentorId", required = false) Long excludeMentorId,
                                         HttpSession session) {
        Long learnerId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        return matchingService.findBestMentors(learnerId, skillId, excludeMentorId, limit);
    }
}
