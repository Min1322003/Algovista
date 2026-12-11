import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import ActivityRenderer from "./ActivityRenderer";
import type { ActivityView } from "../types/lesson";

const graph = {
  nodes: [
    { id: "A", name: "A", x: 70, y: 80 },
    { id: "B", name: "B", x: 210, y: 80 },
  ],
  edges: [{ id: "A-B", source: "A", target: "B", weight: 2 }],
};

describe("interactive activities", () => {
  afterEach(cleanup);

  it("supports next, previous, and reset while exploring graph states", () => {
    const activity: ActivityView = {
      id: 21,
      position: 0,
      type: "EXPLORE",
      title: "Trace the shortest path",
      instruction: "Follow each update.",
      content: {
        graph,
        exploreSteps: [
          {
            title: "Initialize",
            explanation: "Start at A.",
            currentNode: "A",
            visitedNodes: [],
            distances: { A: "0", B: "∞" },
            consideredEdges: [],
            selectedEdges: [],
          },
          {
            title: "Visit A",
            explanation: "Check A's neighbors.",
            currentNode: "A",
            visitedNodes: ["A"],
            distances: { A: "0", B: "2" },
            consideredEdges: ["A-B"],
            selectedEdges: ["A-B"],
          },
          {
            title: "Visit B",
            explanation: "The path is complete.",
            currentNode: "B",
            visitedNodes: ["A", "B"],
            distances: { A: "0", B: "2" },
            consideredEdges: [],
            selectedEdges: ["A-B"],
          },
        ],
      },
    };

    render(
      <ActivityRenderer
        activity={activity}
        disabled={false}
        onSubmit={vi.fn()}
      />,
    );

    expect(screen.getByText("STEP 1 OF 3")).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: /Next/ }));
    expect(screen.getByText("STEP 2 OF 3")).toBeTruthy();
    expect(screen.getByText("Visit A")).toBeTruthy();

    fireEvent.click(screen.getByRole("button", { name: /Next/ }));
    expect(screen.getByText("STEP 3 OF 3")).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: /Previous/ }));
    expect(screen.getByText("STEP 2 OF 3")).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: "Reset" }));
    expect(screen.getByText("STEP 1 OF 3")).toBeTruthy();
  });

  it("lets learners inspect graph items and select only the requested item type", () => {
    const onSubmit = vi.fn();
    const activity: ActivityView = {
      id: 22,
      position: 1,
      type: "NODE_SELECTION",
      title: "Choose a node",
      instruction: "Select the destination.",
      content: { graph },
    };

    render(
      <ActivityRenderer
        activity={activity}
        disabled={false}
        onSubmit={onSubmit}
      />,
    );

    fireEvent.click(screen.getByRole("button", { name: /Edge A to B/ }));
    expect(screen.getByText(/Edge A–B · weight 2/)).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: /Node B/ }));
    expect(screen.getByRole("status").textContent).toContain("Selected: B");

    fireEvent.click(screen.getByRole("button", { name: /Check answer/ }));
    expect(onSubmit).toHaveBeenCalledWith(["B"]);
  });

  it("allows a learner to choose a distractor token in a code challenge", () => {
    const onSubmit = vi.fn();
    const activity: ActivityView = {
      id: 23,
      position: 2,
      type: "CODE_COMPLETION",
      title: "Complete the condition",
      instruction: "Choose the operator that keeps a cheaper route.",
      content: {
        lines: [{ text: "candidate " }, { blank: true }],
        tokens: [
          { id: "less-than", text: "<" },
          { id: "equal", text: "==" },
          { id: "greater-than", text: ">" },
        ],
      },
    };

    render(
      <ActivityRenderer
        activity={activity}
        disabled={false}
        onSubmit={onSubmit}
      />,
    );

    fireEvent.click(screen.getByRole("button", { name: "==" }));
    fireEvent.click(screen.getByRole("button", { name: /Check answer/ }));

    expect(onSubmit).toHaveBeenCalledWith(["equal"]);
  });

  it("shows the lesson-specific concept text", () => {
    const activity: ActivityView = {
      id: 24,
      position: 0,
      type: "EXPLANATION",
      title: "A route is more than its first street",
      instruction: "Compare complete trips.",
      content: {
        conceptTitle: "Count every street",
        concept: "Add each street before comparing the trips.",
      },
    };

    render(
      <ActivityRenderer
        activity={activity}
        disabled={false}
        onSubmit={vi.fn()}
      />,
    );

    expect(screen.getByRole("heading", { name: "Count every street" })).toBeTruthy();
    expect(screen.getByText("Add each street before comparing the trips.")).toBeTruthy();
  });
});
