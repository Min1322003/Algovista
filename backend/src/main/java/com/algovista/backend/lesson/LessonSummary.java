package com.algovista.backend.lesson;

public record LessonSummary(
        String id,
        String title,
        String description,
        LearningStage learningStage,
        int totalActivities,
        int completedActivities,
        ProgressStatus status) {
}
