import { useCallback, useEffect, useState } from "react";
import { lessonApi, type AuthStatus } from "./api/lessonApi";
import ActivityRenderer from "./components/ActivityRenderer";
import type {
  ActivityView,
  Feedback,
  LearningStage,
  LessonSession,
  LessonSummary,
} from "./types/lesson";
import "./index.css";

type FeedbackState = { correct: boolean; feedback: Feedback } | null;

const learningStages: { id: LearningStage; title: string; description: string }[] = [
  { id: "CONNECT", title: "Connect", description: "Start with a familiar, real-world idea." },
  { id: "EXPLORE", title: "Explore", description: "Experiment and watch the algorithm in action." },
  { id: "UNDERSTAND", title: "Understand", description: "Build the concepts one step at a time." },
  { id: "REMEMBER", title: "Remember", description: "Bring the key ideas back to mind." },
  { id: "APPLY", title: "Apply", description: "Use what you learned to solve a new challenge." },
];

function errorText(error: unknown) {
  return error instanceof Error ? error.message : "Something went wrong. Please try again.";
}

function Progress({ done, total }: { done: number; total: number }) {
  const percentage = total ? Math.min(100, (done / total) * 100) : 0;

  return (
    <div className="progress">
      <div
        className="track"
        role="progressbar"
        aria-label="Lesson progress"
        aria-valuemin={0}
        aria-valuemax={total}
        aria-valuenow={done}
      >
        <div className="fill" style={{ width: `${percentage}%` }} />
      </div>
      <small>
        {done} of {total} complete
      </small>
    </div>
  );
}

function LessonCard({
  lesson,
  index,
  canStart,
  authReady,
  onOpen,
}: {
  lesson: LessonSummary;
  index: number;
  canStart: boolean;
  authReady: boolean;
  onOpen: (id: string, resume: boolean) => void;
}) {
  const started = lesson.status !== "NOT_STARTED";
  const complete = lesson.status === "COMPLETED";
  const action = !authReady
    ? "Checking sign-in…"
    : !canStart
    ? "Sign in to save progress"
    : complete
      ? "Review lesson"
      : started
        ? "Continue learning"
        : "Start learning";
  const status = complete ? "Completed" : started ? "In progress" : "Not started";

  return (
    <article className="lesson-card">
      <div className="card-top">
        <span className="card-icon" aria-hidden="true">⌘</span>
        <span className={`status-pill ${complete ? "done" : started ? "started" : ""}`}>
          {status}
        </span>
      </div>
      <span className="lesson-num">LESSON {String(index + 1).padStart(2, "0")}</span>
      <h3>{lesson.title}</h3>
      <p>{lesson.description}</p>
      <Progress done={lesson.completedActivities} total={lesson.totalActivities} />
      <button
        className="card-cta"
        type="button"
        disabled={!authReady}
        onClick={() => onOpen(lesson.id, canStart && started && !complete)}
      >
        {action}
        <span aria-hidden="true">→</span>
      </button>
    </article>
  );
}

export default function App() {
  const [lessons, setLessons] = useState<LessonSummary[]>([]);
  const [auth, setAuth] = useState<AuthStatus | null>(null);
  const [session, setSession] = useState<LessonSession | null>(null);
  const [selectedActivity, setSelectedActivity] = useState<ActivityView | null>(null);
  const [feedback, setFeedback] = useState<FeedbackState>(null);
  const [busy, setBusy] = useState(true);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState("");

  const load = useCallback(async () => {
    setBusy(true);
    setError("");
    try {
      setLessons(await lessonApi.list());
    } catch (requestError) {
      setError(errorText(requestError));
    } finally {
      setBusy(false);
    }
  }, []);

  useEffect(() => {
    let active = true;

    lessonApi.auth()
      .then((status) => {
        if (active) setAuth(status);
      })
      .catch((requestError: unknown) => {
        if (active) setError(errorText(requestError));
      });

    lessonApi.list()
      .then((items) => {
        if (active) setLessons(items);
      })
      .catch((requestError: unknown) => {
        if (active) setError(errorText(requestError));
      })
      .finally(() => {
        if (active) setBusy(false);
      });

    return () => {
      active = false;
    };
  }, []);

  async function openLesson(id: string, resume: boolean) {
    if (!auth?.authenticated) {
      if (auth?.googleLoginEnabled) {
        window.location.assign("/oauth2/authorization/google");
      } else {
        setError(
          "Google sign-in is not configured. Run ./run-dev.sh for local guest access, or configure Google credentials in .env.",
        );
      }
      return;
    }

    setBusy(true);
    setError("");
    setFeedback(null);
    setSelectedActivity(null);
    try {
      setSession(resume ? await lessonApi.session(id) : await lessonApi.start(id));
    } catch (requestError) {
      setError(errorText(requestError));
    } finally {
      setBusy(false);
    }
  }

  async function reviewActivity(position: number) {
    if (!session || busy) return;

    setBusy(true);
    setError("");
    setFeedback(null);
    setSelectedActivity(null);
    try {
      setSelectedActivity(await lessonApi.reviewActivity(session.lessonId, position));
    } catch (requestError) {
      setError(errorText(requestError));
    } finally {
      setBusy(false);
    }
  }

  async function openActivity(position: number) {
    if (!session || busy) return;
    if (position >= session.completedActivities) {
      await reviewActivity(position);
      return;
    }

    setBusy(true);
    setError("");
    setFeedback(null);
    setSelectedActivity(null);
    try {
      setSession(await lessonApi.seek(session.lessonId, position));
      await load();
    } catch (requestError) {
      setError(errorText(requestError));
    } finally {
      setBusy(false);
    }
  }

  async function submitAnswer(answer: string[]) {
    const activeActivity = selectedActivity ?? session?.currentActivity;
    if (!session || !activeActivity || submitting) return;

    setSubmitting(true);
    setError("");
    try {
      const result = await lessonApi.submit(
        session.lessonId,
        activeActivity.id,
        answer,
      );
      setFeedback({
        correct: result.result.correct,
        feedback: result.result.feedback,
      });
      if (result.result.correct && result.completedActivities > session.completedActivities) {
        setSelectedActivity(null);
        setSession(await lessonApi.session(session.lessonId));
        await load();
      }
    } catch (requestError) {
      setError(errorText(requestError));
    } finally {
      setSubmitting(false);
    }
  }

  async function backToLessons() {
    setSession(null);
    setSelectedActivity(null);
    setFeedback(null);
    await load();
  }

  async function restartLesson() {
    if (!session) return;

    setBusy(true);
    setFeedback(null);
    setSelectedActivity(null);
    try {
      setSession(await lessonApi.restart(session.lessonId));
      await load();
    } catch (requestError) {
      setError(errorText(requestError));
    } finally {
      setBusy(false);
    }
  }

  async function signOut() {
    setBusy(true);
    setError("");
    try {
      await lessonApi.logout();
      setAuth((current) => current
        ? { ...current, authenticated: false, guest: false, displayName: null, email: null }
        : current);
      setSession(null);
      setSelectedActivity(null);
      setFeedback(null);
      await load();
    } catch (requestError) {
      setError(errorText(requestError));
    } finally {
      setBusy(false);
    }
  }

  const activity = selectedActivity ?? session?.currentActivity;
  const isSelectedFromList = selectedActivity !== null;
  const complete =
    !!session &&
    (session.status === "COMPLETED" ||
      (!activity && session.completedActivities >= session.totalActivities));
  const activityTitles = session?.activityTitles ?? [];

  return (
    <div className="app">
      <header className="topbar">
        <button className="brand" type="button" onClick={() => void backToLessons()}>
          <span className="logo" aria-hidden="true">
            A<span>V</span>
          </span>
          <span>
            AlgoVista
            <small>ALGORITHM LEARNING LAB</small>
          </span>
        </button>
        <div className="top-right">
          {auth?.authenticated ? (
            <>
              <span className="live-dot" aria-hidden="true" />
              <span>{auth.guest ? "Local guest" : auth.displayName || auth.email || "Signed in"}</span>
              {!auth.guest && (
                <button className="auth-button" type="button" onClick={() => void signOut()}>
                  Sign out
                </button>
              )}
            </>
          ) : auth?.googleLoginEnabled ? (
            <a className="auth-button" href="/oauth2/authorization/google">
              Sign in with Google
            </a>
          ) : (
            <span>Browse lessons</span>
          )}
        </div>
      </header>

      {error && (
        <div className="error" role="alert">
          <strong>We couldn’t complete that request</strong>
          <span>{error}</span>
          <button type="button" aria-label="Dismiss error" onClick={() => setError("")}>
            ×
          </button>
        </div>
      )}

      {!session ? (
        <main className="home">
          <section className="hero">
            <div className="hero-copy">
              <span className="eyebrow">LEARN BY DOING</span>
              <h1>
                Algorithms make
                <br />
                <em>more sense</em> in motion.
              </h1>
              <p>
                Explore the logic behind algorithms, make predictions, and learn
                from every step. Start with shortest paths.
              </p>
              <div className="hero-highlights" aria-label="Learning features">
                <span><b aria-hidden="true">✓</b> Interactive activities</span>
                <span><b aria-hidden="true">✓</b> Helpful feedback</span>
                <span><b aria-hidden="true">✓</b> Learn at your pace</span>
              </div>
              {!auth?.authenticated && auth?.googleLoginEnabled && (
                <a className="primary hero-signin" href="/oauth2/authorization/google">
                  Sign in with Google to save progress
                </a>
              )}
            </div>
            <div className="hero-art" aria-hidden="true">
              <div className="art-ring" />
              <svg viewBox="0 0 400 270">
                <g className="art-lines">
                  <line x1="55" y1="130" x2="145" y2="55" />
                  <line x1="55" y1="130" x2="150" y2="220" />
                  <line x1="145" y1="55" x2="250" y2="125" />
                  <line x1="150" y1="220" x2="250" y2="125" />
                  <line x1="250" y1="125" x2="345" y2="195" />
                  <line x1="150" y1="220" x2="345" y2="195" />
                </g>
                <g className="art-weights">
                  <text x="90" y="83">4</text>
                  <text x="95" y="190">2</text>
                  <text x="205" y="77">3</text>
                  <text x="205" y="190">1</text>
                  <text x="300" y="150">5</text>
                  <text x="245" y="225">8</text>
                </g>
                {[[55, 130, "A"], [145, 55, "B"], [150, 220, "C"], [250, 125, "D"], [345, 195, "E"]].map(
                  ([x, y, label]) => (
                    <g
                      key={String(label)}
                      className={`art-node ${label === "C" ? "active" : ""}`}
                    >
                      <circle cx={Number(x)} cy={Number(y)} r="22" />
                      <text x={Number(x)} y={Number(y) + 5}>{label}</text>
                    </g>
                  ),
                )}
              </svg>
              <div className="floating">
                <b aria-hidden="true">✓</b>
                <span>
                  <strong>Shortest path found</strong>
                  <small>Distance updated successfully</small>
                </span>
              </div>
            </div>
          </section>

          <section className="lesson-list" aria-labelledby="lessons-heading">
            <div className="section-heading">
              <div>
                <span className="eyebrow">YOUR LEARNING PATH</span>
                <h2 id="lessons-heading">Pick up where curiosity starts.</h2>
              </div>
              {!busy && lessons.length > 0 && (
                <span className="lesson-count">
                  {lessons.length.toString().padStart(2, "0")}{" "}
                  {lessons.length === 1 ? "LESSON" : "LESSONS"}
                </span>
              )}
            </div>

            {busy ? (
              <div className="loading" role="status">Loading your lessons…</div>
            ) : lessons.length === 0 ? (
              <div className="empty">
                <h3>No published lessons yet</h3>
                <p>When lesson content is available, it’ll appear here.</p>
                <button className="secondary" type="button" onClick={() => void load()}>
                  Refresh lessons
                </button>
              </div>
            ) : (
              <div className="lesson-stages">
                {learningStages.map((stage) => {
                  const stageLessons = lessons.filter((lesson) => lesson.learningStage === stage.id);
                  if (stageLessons.length === 0) return null;

                  return (
                    <section className="stage-group" key={stage.id} aria-labelledby={`stage-${stage.id}`}>
                      <div className="stage-heading">
                        <div>
                          <span className="eyebrow">{stage.id}</span>
                          <h3 id={`stage-${stage.id}`}>{stage.title}</h3>
                        </div>
                        <p>{stage.description}</p>
                      </div>
                      <div className="cards">
                        {stageLessons.map((lesson) => (
                          <LessonCard
                            key={lesson.id}
                            lesson={lesson}
                            index={lessons.indexOf(lesson)}
                            canStart={auth?.authenticated === true}
                            authReady={auth !== null}
                            onOpen={(id, resume) => void openLesson(id, resume)}
                          />
                        ))}
                      </div>
                    </section>
                  );
                })}
              </div>
            )}
          </section>

          <footer className="home-footer">
            <span>ALGOVISTA © 2026</span>
            <span>Understand the why, not just the how.</span>
          </footer>
        </main>
      ) : (
        <main className="lesson-page">
          <div className="breadcrumb">
            <button type="button" onClick={() => void backToLessons()}>
              <span aria-hidden="true">←</span> All lessons
            </button>
            <span aria-hidden="true">/</span>
            <span>{session.title}</span>
          </div>

          <div className="workspace">
            <aside className="sidebar" aria-label="Lesson overview">
              <span className="eyebrow">LEARNING PATH</span>
              <h2>{session.title}</h2>
              <p>Build your understanding one decision at a time.</p>
              <Progress done={session.completedActivities} total={session.totalActivities} />

              <nav className="activity-map" aria-label="Lesson activities">
                {activityTitles.map((title, index) => (
                  <button
                    key={`${index}-${title}`}
                    className={`map-row map-row-button ${
                      index < session.completedActivities ? "finished" : ""
                    } ${
                      !isSelectedFromList &&
                      index === session.completedActivities &&
                      !complete
                        ? "current"
                        : ""
                    } ${selectedActivity?.position === index ? "selected" : ""}`}
                    type="button"
                    disabled={busy}
                    aria-current={
                      selectedActivity?.position === index
                        ? "step"
                        : !isSelectedFromList &&
                            index === session.completedActivities &&
                            !complete
                          ? "step"
                          : undefined
                    }
                    aria-label={`Open activity ${index + 1}: ${title}${
                      index < session.completedActivities ? ", completed" : ""
                    }`}
                    onClick={() => void openActivity(index)}
                  >
                    <b aria-hidden="true">
                      {index < session.completedActivities
                        ? "✓"
                        : String(index + 1).padStart(2, "0")}
                    </b>
                    <span>{title}</span>
                  </button>
                ))}
              </nav>

              <div className="tip">
                <strong><span aria-hidden="true">✦</span> Learning tip</strong>
                <p>Try to explain why an answer works, not just which answer is right.</p>
              </div>
            </aside>

            <section className="lesson-main" aria-label="Current activity">
              {busy ? (
                <div className="loading" role="status">Loading activity…</div>
              ) : complete && !isSelectedFromList ? (
                <div className="completion">
                  <div className="completion-mark" aria-hidden="true">✓</div>
                  <span className="eyebrow">LEARNING PATH COMPLETE</span>
                  <h1>You’ve found your way.</h1>
                  <p>
                    You completed all {session.totalActivities} activities in {session.title}.
                    Keep practising to make the algorithm feel natural.
                  </p>
                  <div className="completion-stats">
                    <div>
                      <b>{session.totalActivities}/{session.totalActivities}</b>
                      <small>Activities completed</small>
                    </div>
                    <div>
                      <b>100%</b>
                      <small>Lesson progress</small>
                    </div>
                  </div>
                  <div className="completion-actions">
                    <button className="primary" type="button" onClick={() => void restartLesson()}>
                      Practice again <span aria-hidden="true">↻</span>
                    </button>
                    <button className="secondary" type="button" onClick={() => void backToLessons()}>
                      Back to lessons
                    </button>
                  </div>
                </div>
              ) : activity ? (
                <>
                  <div className="activity-top">
                    <span>
                      {isSelectedFromList ? "SELECTED · " : ""}
                      ACTIVITY {String(activity.position + 1).padStart(2, "0")}
                      <i> / {String(session.totalActivities).padStart(2, "0")}</i>
                    </span>
                    {isSelectedFromList ? (
                      <span className="review-status">Opened from activity list</span>
                    ) : (
                      <span className="saved-status">
                        <i aria-hidden="true" /> Progress saved
                      </span>
                    )}
                  </div>
                  <ActivityRenderer
                    key={activity.id}
                    activity={activity}
                    disabled={submitting}
                    reviewing={isSelectedFromList}
                    onSubmit={(answer) => void submitAnswer(answer)}
                    onReturnToCurrent={() => setSelectedActivity(null)}
                  />
                  {feedback && (!isSelectedFromList || !feedback.correct) && (
                    <div
                      className={`feedback ${feedback.correct ? "success" : "retry"}`}
                      role="status"
                      aria-live="polite"
                    >
                      <b className="feedback-mark" aria-hidden="true">
                        {feedback.correct ? "✓" : "↻"}
                      </b>
                      <div>
                        <strong>
                          {feedback.correct
                            ? feedback.feedback.praiseMessage || "Correct answer!"
                            : "Not quite—try again."}
                        </strong>
                        <p>
                          {feedback.correct
                            ? feedback.feedback.explanation
                            : feedback.feedback.clueMessage ||
                              "Review the information and try again."}
                        </p>
                      </div>
                      <button
                        type="button"
                        aria-label="Dismiss feedback"
                        onClick={() => setFeedback(null)}
                      >
                        ×
                      </button>
                    </div>
                  )}
                  {submitting && (
                    <div className="submitting" role="status">
                      Checking your answer…
                    </div>
                  )}
                </>
              ) : (
                <div className="empty">
                  <h3>Activity unavailable</h3>
                  <p>The lesson doesn’t have a current activity right now.</p>
                  <button
                    className="secondary"
                    type="button"
                    onClick={() => void openLesson(session.lessonId, true)}
                  >
                    Reload session
                  </button>
                </div>
              )}
            </section>
          </div>
        </main>
      )}
    </div>
  );
}
