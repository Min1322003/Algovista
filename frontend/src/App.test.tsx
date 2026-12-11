import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { cleanup, render, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import App from "./App";
import { lessonApi } from "./api/lessonApi";
import type { ActivityView, LessonSession, LessonSummary } from "./types/lesson";

vi.mock("./api/lessonApi", () => ({
  lessonApi: {
    auth: vi.fn(),
    list: vi.fn(),
    start: vi.fn(),
    session: vi.fn(),
    seek: vi.fn(),
    reviewActivity: vi.fn(),
    submit: vi.fn(),
    restart: vi.fn(),
    logout: vi.fn(),
  },
}));

const lesson: LessonSummary = {
  id: "dijkstra",
  title: "Shortest paths",
  description: "Explore a weighted graph.",
  learningStage: "CONNECT",
  totalActivities: 2,
  completedActivities: 0,
  status: "NOT_STARTED",
};

const firstActivity: ActivityView = {
  id: 101,
  position: 0,
  type: "MULTIPLE_CHOICE",
  title: "Choose the starting node",
  instruction: "Where does the search begin?",
  content: {
    options: [
      { id: "start", text: "Start node" },
      { id: "other", text: "Another node" },
    ],
  },
};

const nextActivity: ActivityView = {
  id: 102,
  position: 1,
  type: "EXPLANATION",
  title: "Explore shortest paths",
  instruction: "Review how distances change.",
  content: {},
};

const startedSession: LessonSession = {
  lessonId: "dijkstra",
  title: "Shortest paths",
  learningStage: "CONNECT",
  status: "IN_PROGRESS",
  totalActivities: 2,
  completedActivities: 0,
  currentActivity: firstActivity,
  activityTitles: [firstActivity.title, nextActivity.title],
};

const progressedSession: LessonSession = {
  ...startedSession,
  completedActivities: 1,
  currentActivity: nextActivity,
};

describe("lesson progression", () => {
  afterEach(cleanup);

  beforeEach(() => {
    vi.clearAllMocks();
    vi.mocked(lessonApi.auth).mockResolvedValue({
      authenticated: true,
      guest: true,
      googleLoginEnabled: false,
      displayName: "Local guest",
      email: null,
    });
    vi.mocked(lessonApi.list).mockResolvedValue([lesson]);
    vi.mocked(lessonApi.start).mockResolvedValue(startedSession);
    vi.mocked(lessonApi.session).mockResolvedValue(progressedSession);
    vi.mocked(lessonApi.seek).mockResolvedValue(startedSession);
    vi.mocked(lessonApi.submit).mockResolvedValue({
      result: {
        correct: true,
        feedback: {
          praiseMessage: "Correct!",
          clueMessage: null,
          explanation: "The search begins at the selected source.",
        },
      },
      totalActivities: 2,
      completedActivities: 1,
      lessonCompleted: false,
    });
  });

  it("starts a lesson, checks an answer, and advances to the next activity", async () => {
    const user = userEvent.setup();
    render(<App />);

    await user.click(await screen.findByRole("button", { name: /Start learning/ }));
    await screen.findByRole("heading", { name: firstActivity.title });
    await user.click(screen.getByRole("button", { name: "Start node" }));
    await user.click(screen.getByRole("button", { name: /Check answer/ }));

    expect(await screen.findByRole("heading", { name: nextActivity.title })).toBeTruthy();
    expect(lessonApi.submit).toHaveBeenCalledWith("dijkstra", 101, ["start"]);
    expect(lessonApi.session).toHaveBeenCalledWith("dijkstra");
  });

  it("explains how to enable local access when Google sign-in is unavailable", async () => {
    vi.mocked(lessonApi.auth).mockResolvedValue({
      authenticated: false,
      guest: false,
      googleLoginEnabled: false,
      displayName: null,
      email: null,
    });
    const user = userEvent.setup();
    render(<App />);

    await user.click(await screen.findByRole("button", { name: /Sign in to save progress/ }));

    expect(screen.getByRole("alert").textContent).toContain("./run-dev.sh");
  });

  it("rewinds progress when a completed activity is selected", async () => {
    const user = userEvent.setup();
    vi.mocked(lessonApi.list).mockResolvedValue([{
      ...lesson,
      completedActivities: 1,
      status: "IN_PROGRESS",
    }]);
    vi.mocked(lessonApi.start).mockResolvedValue(progressedSession);
    render(<App />);

    await user.click(await screen.findByRole("button", { name: /Continue learning/ }));
    await screen.findByRole("heading", { name: nextActivity.title });
    await user.click(screen.getByRole("button", {
      name: `Open activity 1: ${firstActivity.title}, completed`,
    }));

    expect(await screen.findByRole("heading", { name: firstActivity.title })).toBeTruthy();
    expect(lessonApi.seek).toHaveBeenCalledWith("dijkstra", 0);
    expect(screen.queryByText(/SELECTED/)).toBeNull();
  });
});
