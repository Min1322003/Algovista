package com.algovista.backend.lesson;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.algovista.backend.config.ApiException;
import com.algovista.backend.feedback.FeedbackAnalyzer;
import com.algovista.backend.feedback.Feedback;
import com.algovista.backend.feedback.FeedbackResult;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class LessonManagerTest {

    private static final String USER_ID = "learner-1";
    private static final String LESSON_ID = "dijkstra";

    private final LessonRepository repository = mock(LessonRepository.class);
    private final FeedbackAnalyzer feedbackAnalyzer = mock(FeedbackAnalyzer.class);
    private final LessonManager manager = new LessonManager(repository, feedbackAnalyzer);
    private final Activity completedActivity = new Activity(
            12, 1, ActivityType.MULTIPLE_CHOICE, "First pick", "Choose a node",
            "{\"options\":[]}", null, "", "", "");

    @BeforeEach
    void setUp() {
        when(repository.findLesson(LESSON_ID))
                .thenReturn(Optional.of(new LessonInfo(LESSON_ID, "Dijkstra", "", LearningStage.EXPLORE)));
    }

    @Test
    void seekingToCompletedActivityRewindsAndReturnsItAsCurrent() {
        Activity targetActivity = new Activity(
                14, 2, ActivityType.MULTIPLE_CHOICE, "Revisit", "Choose",
                "{}", List.of("A"), "", "", "");
        when(repository.countActivities(LESSON_ID)).thenReturn(10);
        when(repository.findProgress(USER_ID, LESSON_ID))
                .thenReturn(
                        Optional.of(new LessonRepository.Progress(5, ProgressStatus.IN_PROGRESS)),
                        Optional.of(new LessonRepository.Progress(2, ProgressStatus.IN_PROGRESS)));
        when(repository.seekProgress(USER_ID, LESSON_ID, 5, 2)).thenReturn(true);
        when(repository.findActivityAt(LESSON_ID, 2)).thenReturn(Optional.of(targetActivity));
        when(repository.findActivityTitles(LESSON_ID)).thenReturn(List.of("One", "Two", "Revisit"));

        assertThat(manager.seekToActivity(USER_ID, LESSON_ID, 2))
                .satisfies(session -> {
                    assertThat(session.completedActivities()).isEqualTo(2);
                    assertThat(session.currentActivity()).isEqualTo(targetActivity.toView());
                    assertThat(session.learningStage()).isEqualTo(LearningStage.EXPLORE);
                });
        verify(repository).seekProgress(USER_ID, LESSON_ID, 5, 2);
    }

    @Test
    void seekingPastCompletedProgressIsRejected() {
        when(repository.countActivities(LESSON_ID)).thenReturn(10);
        when(repository.findProgress(USER_ID, LESSON_ID))
                .thenReturn(Optional.of(new LessonRepository.Progress(2, ProgressStatus.IN_PROGRESS)));

        assertThatThrownBy(() -> manager.seekToActivity(USER_ID, LESSON_ID, 3))
                .isInstanceOf(ApiException.class)
                .hasMessage("Cannot move progress to an incomplete activity");
        verify(repository, never()).seekProgress(USER_ID, LESSON_ID, 2, 3);
    }

    @Test
    void selectedActivityCanBeOpenedWithoutChangingProgress() {
        Activity selectedActivity = new Activity(
                16, 5, ActivityType.MULTIPLE_CHOICE, "Later", "Choose",
                "{\"options\":[]}", List.of("A"), "", "", "");
        when(repository.findActivityAt(LESSON_ID, 5)).thenReturn(Optional.of(selectedActivity));

        assertThat(manager.reviewActivity(LESSON_ID, 5))
                .isEqualTo(selectedActivity.toView());
        verify(repository, never()).advance(USER_ID, LESSON_ID, 1, 2, ProgressStatus.IN_PROGRESS);
        verify(repository, never()).resetProgress(USER_ID, LESSON_ID);
    }

    @Test
    void submittingSelectedFutureActivityChecksAnswerWithoutSkippingProgress() {
        Activity futureActivity = new Activity(
                16, 5, ActivityType.MULTIPLE_CHOICE, "Next", "Choose", "{}", List.of("A"), "", "", "");
        when(repository.findProgress(USER_ID, LESSON_ID))
                .thenReturn(Optional.of(new LessonRepository.Progress(2, ProgressStatus.IN_PROGRESS)));
        when(repository.countActivities(LESSON_ID)).thenReturn(10);
        when(repository.findActivityById(LESSON_ID, 16)).thenReturn(Optional.of(futureActivity));
        when(feedbackAnalyzer.analyzeAnswer(futureActivity, List.of("A")))
                .thenReturn(new FeedbackResult(true, new Feedback("Correct", null, "Good work")));
        assertThat(manager.submitAnswer(USER_ID, LESSON_ID, new SubmitRequest(16L, List.of("A"))))
                .satisfies(response -> {
                    assertThat(response.result().correct()).isTrue();
                    assertThat(response.completedActivities()).isEqualTo(2);
                    assertThat(response.lessonCompleted()).isFalse();
                });
        verify(repository, never()).advance(USER_ID, LESSON_ID, 2, 6, ProgressStatus.IN_PROGRESS);
    }

    @Test
    void submittingCurrentActivityAdvancesLessonProgress() {
        Activity currentActivity = new Activity(
                13, 2, ActivityType.MULTIPLE_CHOICE, "Current", "Choose", "{}",
                List.of("A"), "", "", "");
        when(repository.findProgress(USER_ID, LESSON_ID))
                .thenReturn(Optional.of(new LessonRepository.Progress(2, ProgressStatus.IN_PROGRESS)));
        when(repository.countActivities(LESSON_ID)).thenReturn(10);
        when(repository.findActivityById(LESSON_ID, 13)).thenReturn(Optional.of(currentActivity));
        when(feedbackAnalyzer.analyzeAnswer(currentActivity, List.of("A")))
                .thenReturn(new FeedbackResult(true, new Feedback("Correct", null, "Good work")));
        when(repository.advance(USER_ID, LESSON_ID, 2, 3, ProgressStatus.IN_PROGRESS)).thenReturn(true);

        assertThat(manager.submitAnswer(USER_ID, LESSON_ID, new SubmitRequest(13L, List.of("A")))
                .completedActivities()).isEqualTo(3);
        verify(repository).advance(USER_ID, LESSON_ID, 2, 3, ProgressStatus.IN_PROGRESS);
    }

    @Test
    void submittingEarlierActivityDoesNotMoveProgressBackward() {
        when(repository.findProgress(USER_ID, LESSON_ID))
                .thenReturn(Optional.of(new LessonRepository.Progress(5, ProgressStatus.IN_PROGRESS)));
        when(repository.countActivities(LESSON_ID)).thenReturn(10);
        when(repository.findActivityById(LESSON_ID, 12)).thenReturn(Optional.of(completedActivity));
        when(feedbackAnalyzer.analyzeAnswer(completedActivity, List.of("A")))
                .thenReturn(new FeedbackResult(true, new Feedback("Correct", null, "Good work")));

        assertThat(manager.submitAnswer(USER_ID, LESSON_ID, new SubmitRequest(12L, List.of("A")))
                .completedActivities()).isEqualTo(5);
        verify(repository, never()).advance(USER_ID, LESSON_ID, 5, 2, ProgressStatus.IN_PROGRESS);
    }

    @Test
    void submittingUnknownActivityIsRejected() {
        when(repository.findProgress(USER_ID, LESSON_ID))
                .thenReturn(Optional.of(new LessonRepository.Progress(2, ProgressStatus.IN_PROGRESS)));
        when(repository.countActivities(LESSON_ID)).thenReturn(10);

        assertThatThrownBy(() ->
                manager.submitAnswer(USER_ID, LESSON_ID, new SubmitRequest(999L, List.of("A"))))
                .isInstanceOf(ApiException.class)
                .hasMessage("Activity not found");
    }

    @Test
    void reviewRejectsNegativePositions() {
        assertThatThrownBy(() -> manager.reviewActivity(LESSON_ID, -1))
                .isInstanceOf(ApiException.class)
                .hasMessage("Activity position must be zero or greater");
    }

    @Test
    void selectedActivityMustExist() {
        assertThatThrownBy(() -> manager.reviewActivity(LESSON_ID, 10))
                .isInstanceOf(ApiException.class)
                .hasMessage("Activity not found");
    }
}
