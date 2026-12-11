package com.algovista.backend;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.boot.test.context.SpringBootTest;

@SpringBootTest
class AlgovistaBackendApplicationTests {

	@Autowired
	private JdbcClient jdbc;

	@Test
	void contextLoads() {
	}

	@Test
	void dijkstraCourseUsesShortStagedLessonsAndCodeDistractors() {
		Integer lessonCount = jdbc.sql("SELECT count(*) FROM lessons WHERE id LIKE 'dijkstra%'")
				.query(Integer.class)
				.single();
		Integer activityCount = jdbc.sql("SELECT count(*) FROM activities WHERE lesson_id LIKE 'dijkstra%'")
				.query(Integer.class)
				.single();
		Integer longestLesson = jdbc.sql("""
				SELECT max(activity_count)
				FROM (
				    SELECT count(*) AS activity_count
				    FROM activities
				    WHERE lesson_id LIKE 'dijkstra%'
				    GROUP BY lesson_id
				) lesson_sizes
				""")
				.query(Integer.class)
				.single();
		Integer shortestLesson = jdbc.sql("""
				SELECT min(activity_count)
				FROM (
				    SELECT count(*) AS activity_count
				    FROM activities
				    WHERE lesson_id LIKE 'dijkstra%'
				    GROUP BY lesson_id
				) lesson_sizes
				""")
				.query(Integer.class)
				.single();
		Integer codeChallengesWithDistractors = jdbc.sql("""
				SELECT count(*)
				FROM activities
				WHERE lesson_id LIKE 'dijkstra%'
				  AND type = 'CODE_COMPLETION'
				  AND jsonb_array_length(content -> 'tokens') > cardinality(answer)
				""")
				.query(Integer.class)
				.single();
		Integer unansweredQuestions = jdbc.sql("""
				SELECT count(*)
				FROM activities
				WHERE lesson_id LIKE 'dijkstra%'
				  AND type NOT IN ('EXPLANATION', 'EXPLORE')
				  AND (answer IS NULL OR cardinality(answer) = 0)
				""")
				.query(Integer.class)
				.single();
		Integer finalWalkthroughs = jdbc.sql("""
				SELECT count(*)
				FROM activities
				WHERE lesson_id = 'dijkstra-07'
				  AND position = 1
				  AND type = 'EXPLORE'
				  AND content #>> '{exploreSteps,5,title}' = 'Reach Stadium through Market'
				""")
				.query(Integer.class)
				.single();
		Integer stageCount = jdbc.sql("""
				SELECT count(DISTINCT learning_stage)
				FROM lessons
				WHERE id LIKE 'dijkstra%'
				""")
				.query(Integer.class)
				.single();
		Integer stepThroughLessons = jdbc.sql("""
				SELECT count(*)
				FROM activities
				WHERE lesson_id = 'dijkstra-walkthrough'
				  AND position = 0
				  AND type = 'EXPLORE'
				  AND jsonb_array_length(content -> 'exploreSteps') >= 5
				""")
				.query(Integer.class)
				.single();

		assertThat(lessonCount).isEqualTo(9);
		assertThat(activityCount).isEqualTo(37);
		assertThat(longestLesson).isLessThanOrEqualTo(5);
		assertThat(shortestLesson).isGreaterThanOrEqualTo(4);
		assertThat(codeChallengesWithDistractors).isGreaterThanOrEqualTo(2);
		assertThat(unansweredQuestions).isZero();
		assertThat(finalWalkthroughs).isEqualTo(1);
		assertThat(stageCount).isEqualTo(5);
		assertThat(stepThroughLessons).isEqualTo(1);
	}

}
