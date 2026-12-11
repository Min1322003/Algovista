# Project Brief: Interactive, Bite-Sized Algorithm Learning Platform

## 1. Project Overview

We are building an interactive learning platform that teaches students computer science concepts, particularly algorithms and data structures, through short, progressive, hands-on lessons.

The goal is not simply to present information or make students memorize definitions. We want students to gradually develop an understanding of how concepts work, why they work, and how to apply them independently.

The platform should make difficult computer science concepts approachable by breaking them into small, manageable learning experiences.

The learning experience should feel:
- Bite-sized and easy to follow.
- Interactive rather than textbook-like.
- Progressive, with each activity building on previous knowledge.
- Encouraging, with meaningful feedback.
- Practical, allowing students to experiment and develop problem-solving skills.

## 2. Educational Philosophy: Our Adaptation of Bloom's Taxonomy

We use Bloom's Taxonomy as a design philosophy for structuring the learning experience, rather than rigidly separating lessons into traditional Bloom's categories.

Our general learning progression is:

1. **Connect:** Introduce a concept through something familiar in real life.
2. **Explore:** Let learners interact with a simple visual problem and develop intuition.
3. **Understand:** Introduce the underlying concepts and explain how they work.
4. **Remember:** Reinforce knowledge through short practice questions and repetition.
5. **Apply:** Gradually challenge learners to use what they have learned independently.

These stages do not need to correspond directly to individual lessons or database categories.

Instead, the entire lesson sequence should follow this progression naturally. A learner should move from recognizing a familiar problem to understanding the underlying theory and eventually applying the concept.

For example, when teaching Dijkstra's Algorithm:
- Begin with choosing between familiar routes, like Google Maps.
- Introduce a more complex network of connected locations.
- Explain graphs, nodes, edges, weights, and cumulative distances.
- Introduce Dijkstra's rules and decision-making process.
- Give learners increasingly challenging exercises to practice the algorithm.

Do not introduce advanced concepts before the learner has the foundational knowledge needed to understand them.

## 3. Lesson Design: Short and Bite-Sized

Lessons should be short, focused, and easy to complete.

Each lesson should teach one small concept or a closely related group of concepts. Avoid putting too much information into a single lesson.

Our preferred structure is:
- Around 3–5 short activities per lesson.
- Each activity should have one clear learning objective.
- Lessons should take only a few minutes to complete.
- Instructions should be concise and easy to understand.
- Introduce new terminology only when necessary and explain it immediately.
- Avoid unnecessary theoretical explanations.

A lesson should not attempt to teach an entire algorithm at once.

Instead, divide the algorithm into its fundamental ideas and gradually introduce them.

For example:

**Good lesson progression:**
- Finding the shortest route.
- Comparing different routes.
- Understanding graphs.
- Understanding edge weights.
- Calculating cumulative distances.
- Understanding how Dijkstra selects nodes.
- Learning how distances are updated.
- Tracing the complete algorithm.

**Avoid:**
- One extremely long lesson explaining every aspect of Dijkstra.
- Introducing pseudocode before students understand the algorithm's logic.
- Asking learners to solve complex graphs before they understand cumulative distances.

The learner should always feel that the next activity is a natural extension of what they just learned.

## 4. Activity Design: Different Ways to Learn

Lessons should contain different interactive activity types rather than relying entirely on multiple-choice questions.

Each activity type should serve a specific educational purpose.

Examples of activity types include:

### EXPLANATION
Introduce a new concept using concise explanations, visualizations, diagrams, or step-by-step demonstrations.

Use this when learners need to understand something before practicing it.

### MULTIPLE_CHOICE
Ask learners to identify the correct answer from several options.

Useful for:
- Checking conceptual understanding.
- Identifying misconceptions.
- Reinforcing terminology.
- Testing algorithm rules and decisions.

### NODE_SELECTION
Allow learners to select a node in a graph.

Useful for:
- Practicing graph traversal.
- Selecting the next node in Dijkstra.
- Understanding algorithm decision-making.

### EDGE_SELECTION
Allow learners to select an edge in a graph.

Useful for:
- Identifying connections.
- Comparing edge weights.
- Understanding which edge is being considered.

### CODE_COMPLETION
Let learners complete missing portions of code using provided tokens.

Useful for transitioning from algorithm understanding to implementation.

### EXPLORE
Allow learners to interact with a visualization and observe how an algorithm progresses step by step.

Useful for understanding dynamic processes that are difficult to explain through static text.

These are examples of the existing activity types. Use the appropriate types available in the project rather than inventing new ones without checking implementation support.

Activity variety is important, but it should never be added just for decoration. Every activity must contribute to learning.

## 5. Progressive Difficulty

Difficulty should increase gradually throughout the learning sequence.

We should increase difficulty in two ways:

**A. Increasing problem complexity**
- Start with simple examples.
- Introduce more nodes, edges, and possible paths.
- Introduce competing solutions.
- Eventually use more complex scenarios requiring multiple reasoning steps.

**B. Increasing conceptual depth**
- Begin with recognizing a concept.
- Move toward explaining why it works.
- Practice applying its rules.
- Eventually solve problems independently.

Do not increase several dimensions of difficulty at the same time unnecessarily.

For example, when introducing cumulative distance, use a familiar graph with simple weights. Do not simultaneously introduce complicated graph structures and unfamiliar algorithm rules.

Every new challenge should build on previously established knowledge.

## 6. Feedback System: Praise, Hints, and Explanations

Every interactive activity should include three feedback fields:

### Praise Message

Shown when the learner answers correctly.

Requirements:
- Be encouraging and positive.
- Acknowledge what the learner did correctly.
- Reinforce the concept whenever possible.
- Avoid generic feedback such as only saying "Correct!" or "Great job!"

Example:

"Exactly! The cumulative distance is 2 + 3 = 5. You correctly added the cost of reaching the current node and the next edge."

### Clue / Hint Message

Shown when the learner needs help.

Requirements:
- Guide the learner toward the answer without immediately revealing it.
- Focus on the reasoning process.
- Use simple language.
- Refer to relevant information in the question.
- Avoid simply restating the question.

Example:

"Start with the distance already traveled to reach C. Then add the weight of the edge connecting C to B."

### Explanation

Provides the educational reasoning behind the correct answer.

Requirements:
- Explain why the answer is correct.
- Include calculations when applicable.
- Reinforce the underlying concept.
- Correct likely misconceptions.
- Provide enough information for the learner to understand the reasoning independently.

Example:

"The candidate distance is 2 + 3 = 5. Since 5 is smaller than the existing tentative distance of 7, Dijkstra updates the distance to 5. This operation is called edge relaxation."

**Important distinction:**
- Praise encourages and reinforces.
- Hints help learners think through the problem.
- Explanations teach the underlying reasoning.

These three messages should not simply repeat one another.

## 7. Writing and Content Quality

All learning content should be written for students who may have little or no prior knowledge of the subject.

Writing requirements:
- Use simple, natural, professional English.
- Keep instructions short and direct.
- Avoid unnecessary jargon.
- Define technical terms before relying on them.
- Use consistent terminology throughout the lessons.
- Avoid ambiguous questions.
- Ensure every question has one clearly correct answer unless multiple answers are explicitly intended.
- Make incorrect options plausible but educationally meaningful.
- Avoid trick questions.

For technical subjects, correctness is essential.

Before finalizing content, verify:
- Every answer matches its options.
- Every explanation supports the correct answer.
- Every hint provides useful guidance without contradicting the explanation.
- All mathematical calculations are correct.
- Graph connections and weights are consistent.
- The difficulty progression makes sense.
- No activity depends on knowledge that has not yet been introduced.

Never sacrifice educational accuracy for making an activity entertaining.

## 8. Technical Implementation and Database Structure

The platform stores lessons and activities separately.

The existing database structure uses two main tables:

**lessons**
- id
- title
- description
- position
- published

**activities**
- lesson_id
- position
- type
- title
- instruction
- content (JSONB)
- answer (text array)
- praise_message
- clue_message
- explanation

Each lesson contains multiple activities, ordered by their position.

The activity's `content` field stores the information required by the frontend to render the activity. Depending on the activity type, this can include:
- Multiple-choice options.
- Graph nodes and their coordinates.
- Graph edges and their weights.
- Selection limits.
- Step-by-step explanations.
- Interactive visualization states.
- Code-completion tokens.

The `answer` field stores the expected answer identifiers, not necessarily the displayed answer text.

When generating SQL:
- Follow the existing database schema.
- Preserve existing activity type names.
- Use valid PostgreSQL syntax.
- Store structured activity content as valid JSONB.
- Escape apostrophes correctly.
- Keep option IDs and answer IDs consistent.
- Maintain lesson and activity ordering.
- Avoid unnecessary schema changes.

Do not assume that an activity type or frontend feature exists unless it is supported by the project implementation.

## 9. How to Work on This Project

Whenever asked to create a new algorithm or computer science learning sequence, follow this workflow:

1. Understand the concept being taught.
2. Identify the prerequisites students need.
3. Break the subject into small learning objectives.
4. Arrange the objectives in a logical progression inspired by Bloom's Taxonomy.
5. Create short lessons with approximately 3–5 activities each.
6. Choose suitable activity types for each learning objective.
7. Write the correct answers, praise messages, hints, and explanations.
8. Gradually increase problem complexity and conceptual depth.
9. Review the entire sequence for educational consistency.
10. Generate database-ready SQL that follows the existing schema.

Do not rush directly into generating questions. First design the learning progression.

When reviewing an existing lesson sequence, act as both:
- An instructional designer evaluating whether the material actually teaches the concept.
- A computer science educator checking technical accuracy.

The final product should be a cohesive learning experience, not simply a database filled with questions.

## 10. Overall Goal

Our ultimate goal is to help students move from:

**Familiarity → Exploration → Understanding → Retention → Independent Application**

We want learners to understand not only what an algorithm does, but also why it makes certain decisions and how they can eventually implement it themselves.

Every lesson, activity, visualization, and feedback message should contribute to that goal.