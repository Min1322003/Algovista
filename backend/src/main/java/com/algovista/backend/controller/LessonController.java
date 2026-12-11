package com.algovista.backend.controller;

import com.algovista.backend.auth.CurrentUserService;
import com.algovista.backend.lesson.LessonManager;
import com.algovista.backend.lesson.LessonSession;
import com.algovista.backend.lesson.LessonSummary;
import com.algovista.backend.lesson.ActivityView;
import com.algovista.backend.lesson.SubmitRequest;
import com.algovista.backend.lesson.SubmitResponse;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import java.util.List;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/lessons")
public class LessonController {

    private final LessonManager lessonManager;
    private final CurrentUserService currentUserService;

    public LessonController(LessonManager lessonManager, CurrentUserService currentUserService) {
        this.lessonManager = lessonManager;
        this.currentUserService = currentUserService;
    }

    @GetMapping
    public List<LessonSummary> list(Authentication authentication) {
        return lessonManager.listLessons(
                currentUserService.resolve(authentication).map(user -> user.id()).orElse(null));
    }

    @PostMapping("/{lessonId}/start")
    public LessonSession start(Authentication authentication, @PathVariable String lessonId) {
        return lessonManager.startLesson(currentUserService.requireUserId(authentication), lessonId);
    }

    @GetMapping("/{lessonId}/session")
    public LessonSession session(Authentication authentication, @PathVariable String lessonId) {
        return lessonManager.resumeLesson(currentUserService.requireUserId(authentication), lessonId);
    }

    @PostMapping("/{lessonId}/seek")
    public LessonSession seek(Authentication authentication, @PathVariable String lessonId,
            @Valid @RequestBody SeekRequest request) {
        return lessonManager.seekToActivity(
                currentUserService.requireUserId(authentication), lessonId, request.position());
    }

    @GetMapping("/{lessonId}/activities/{position}")
    public ActivityView reviewActivity(@PathVariable String lessonId, @PathVariable int position) {
        return lessonManager.reviewActivity(lessonId, position);
    }

    @PostMapping("/{lessonId}/submit")
    public SubmitResponse submit(Authentication authentication, @PathVariable String lessonId,
            @RequestBody SubmitRequest request) {
        return lessonManager.submitAnswer(currentUserService.requireUserId(authentication), lessonId, request);
    }

    @PostMapping("/{lessonId}/restart")
    public LessonSession restart(Authentication authentication, @PathVariable String lessonId) {
        return lessonManager.restartLesson(currentUserService.requireUserId(authentication), lessonId);
    }

    public record SeekRequest(@NotNull @Min(0) Integer position) {
    }
}
