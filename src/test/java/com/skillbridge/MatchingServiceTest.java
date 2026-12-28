package com.skillbridge;

import com.skillbridge.model.AvailabilitySlot;
import com.skillbridge.model.MatchResult;
import com.skillbridge.model.User;
import com.skillbridge.service.MatchingService;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.time.LocalTime;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class MatchingServiceTest {

    private final MatchingService matchingService = new MatchingService(null, null);

    @Test
    void perfectMatchScores100() {
        User learner = new User();
        learner.setPreferredLanguage("Tamil");

        User mentor = new User();
        mentor.setId(2L);
        mentor.setFullName("Arjun Kumar");
        mentor.setPreferredLanguage("Tamil");
        mentor.setReliabilityScore(new BigDecimal("100.00"));
        mentor.setAverageRating(new BigDecimal("5.00"));

        List<AvailabilitySlot> learnerSlots = List.of(
                new AvailabilitySlot(1, LocalTime.of(18, 0), LocalTime.of(20, 0)),
                new AvailabilitySlot(3, LocalTime.of(18, 0), LocalTime.of(20, 0))
        );
        List<AvailabilitySlot> mentorSlots = List.of(
                new AvailabilitySlot(1, LocalTime.of(18, 30), LocalTime.of(20, 30)),
                new AvailabilitySlot(3, LocalTime.of(18, 0), LocalTime.of(19, 30))
        );

        MatchResult result = matchingService.scoreCandidate(learner, learnerSlots, mentor, mentorSlots, "EXPERT");
        assertEquals(100.0, result.getTotalScore(), 0.01);
        assertEquals(2, result.getOverlappingSlots());
        assertTrue(result.getExplanation().contains("Score 100.0/100"));
    }

    @Test
    void handlesMissingAvailabilityAndNullRatingsGracefully() {
        User learner = new User();
        learner.setPreferredLanguage("English");

        User mentor = new User();
        mentor.setId(3L);
        mentor.setFullName("New Mentor");
        mentor.setPreferredLanguage(null);
        mentor.setReliabilityScore(null);
        mentor.setAverageRating(null);

        MatchResult result = matchingService.scoreCandidate(learner, List.of(), mentor, List.of(), null);
        assertTrue(result.getTotalScore() > 50.0 && result.getTotalScore() < 90.0);
        assertTrue(result.getExplanation().contains("neutral score"));
    }
}
