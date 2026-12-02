import { useMemo, useState } from "react";
import type { ActivityContent, ActivityView } from "../types/lesson";
import GraphView from "./GraphView";
import "./ActivityRenderer.css";

function parseContent(raw: ActivityContent | string): ActivityContent {
  if (typeof raw !== "string") return raw || {};

  try {
    return JSON.parse(raw) as ActivityContent;
  } catch {
    return {};
  }
}

type ActivityRendererProps = {
  activity: ActivityView;
  disabled: boolean;
  reviewing?: boolean;
  onSubmit: (answer: string[]) => void;
  onReturnToCurrent?: () => void;
};

export default function ActivityRenderer({
  activity,
  disabled,
  reviewing = false,
  onSubmit,
  onReturnToCurrent,
}: ActivityRendererProps) {
  const content = useMemo(() => parseContent(activity.content), [activity.content]);
  const [selected, setSelected] = useState<string[]>([]);
  const [tokens, setTokens] = useState<string[]>([]);
  const [exploreIndex, setExploreIndex] = useState(0);

  function toggleSelection(id: string, maximum = 1) {
    setSelected((current) =>
      current.includes(id)
        ? current.filter((item) => item !== id)
        : maximum === 1
          ? [id]
          : current.length < maximum
            ? [...current, id]
            : current,
    );
  }

  const isCode = activity.type === "CODE_COMPLETION";
  const isExplanation = activity.type === "EXPLANATION";
  const isExplore = activity.type === "EXPLORE";
  const exploreSteps = content.exploreSteps ?? [];
  const exploreStep = exploreSteps[exploreIndex];
  const canSubmit = isExplanation || selected.length > 0 || tokens.length > 0;

  return (
    <section className="activity-card">
      <div className="activity-heading">
        <span className="eyebrow">{activity.type.replaceAll("_", " ")}</span>
        <h2>{activity.title}</h2>
        <p>{activity.instruction}</p>
      </div>

      {content.graph && (
        <GraphView
          graph={content.graph}
          selected={selected}
          onToggle={(id) => toggleSelection(id, content.maxSelections || 1)}
          selectable={activity.type === "EDGE_SELECTION" || activity.type === "NODE_SELECTION"}
          selectionType={
            activity.type === "EDGE_SELECTION"
              ? "edge"
              : activity.type === "NODE_SELECTION"
                ? "node"
                : undefined
          }
          currentNode={isExplore ? exploreStep?.currentNode : content.state?.currentNode}
          visitedNodes={isExplore ? exploreStep?.visitedNodes : content.state?.visitedNodes}
          distances={isExplore ? exploreStep?.distances : content.state?.distances}
          consideredEdges={isExplore ? exploreStep?.consideredEdges : undefined}
          selectedEdges={isExplore ? exploreStep?.selectedEdges : undefined}
        />
      )}

      {isExplanation && (
        <div className="concept">
          <h3>The idea behind Dijkstra</h3>
          <p>
            Dijkstra’s algorithm repeatedly visits the unvisited node with the
            smallest known distance, then checks whether travelling through it
            gives its neighbours a shorter path.
          </p>
          {content.steps?.map((step, index) => (
            <div className="step" key={step.title}>
              <b>{String(index + 1).padStart(2, "0")}</b>
              <div>
                <strong>{step.title}</strong>
                <p>{step.text}</p>
              </div>
            </div>
          ))}
        </div>
      )}

      {isExplore && exploreStep && (
        <div className="explore-panel">
          <div className="explore-summary" aria-label="Graph state legend">
            <span><i className="explore-current-key" />Current node</span>
            <span><i className="explore-final-key" />Finalized</span>
            <span><i className="explore-considered-key" />Being checked</span>
            <span><i className="explore-path-key" />Best-known paths</span>
          </div>
          <div className="explore-distances" aria-label="Tentative distances from A">
            {content.graph?.nodes.map((node) => (
              <div
                className={`explore-distance ${
                  exploreStep.currentNode === node.id ? "active" : ""
                }`}
                key={node.id}
              >
                <span>{node.name || node.id}</span>
                <strong>{exploreStep.distances[node.id] ?? "∞"}</strong>
              </div>
            ))}
          </div>
          <div className="explore-explanation" aria-live="polite">
            <span>
              STEP {exploreIndex + 1} OF {exploreSteps.length}
            </span>
            <h3>{exploreStep.title}</h3>
            <p>{exploreStep.explanation}</p>
          </div>
          <div className="explore-navigation" aria-label="Explore step navigation">
            <button
              type="button"
              className="secondary"
              disabled={disabled || exploreIndex === 0}
              onClick={() => setExploreIndex((index) => Math.max(0, index - 1))}
            >
              ← Previous
            </button>
            <button
              type="button"
              className="secondary"
              disabled={disabled || exploreIndex === 0}
              onClick={() => setExploreIndex(0)}
            >
              Reset
            </button>
            <button
              type="button"
              className="secondary"
              disabled={disabled || exploreIndex === exploreSteps.length - 1}
              onClick={() =>
                setExploreIndex((index) => Math.min(exploreSteps.length - 1, index + 1))
              }
            >
              Next →
            </button>
          </div>
        </div>
      )}

      {activity.type === "MULTIPLE_CHOICE" && (
        <div className="options" role="group" aria-label="Answer choices">
          {content.options?.map((option) => (
            <button
              type="button"
              key={option.id}
              disabled={disabled}
              aria-pressed={selected.includes(option.id)}
              className={`option ${selected.includes(option.id) ? "selected" : ""}`}
              onClick={() => toggleSelection(option.id)}
            >
              <span>{option.text}</span>
              <span className="check" aria-hidden="true">
                {selected.includes(option.id) ? "✓" : ""}
              </span>
            </button>
          ))}
        </div>
      )}

      {(activity.type === "EDGE_SELECTION" || activity.type === "NODE_SELECTION") && (
        <div className="selection-note" role="status">
          <span>
            {selected.length
              ? `Selected: ${selected.join(", ")}`
              : "Select an item in the graph above"}
          </span>
          <button
            type="button"
            className="link-button"
            disabled={disabled || selected.length === 0}
            onClick={() => setSelected([])}
          >
            Clear
          </button>
        </div>
      )}

      {isCode && (
        <div className="code-editor">
          <div className="code-title">
            <span aria-hidden="true">● ● ●</span> Dijkstra.java
          </div>
          <div className="code-lines">
            {content.lines?.map((line, index) => (
              <div className="code-line" key={index}>
                <span className="line-no">{index + 1}</span>
                {line.blank ? (
                  <div className="blank">
                    {tokens.length ? (
                      tokens.map((id, tokenIndex) => (
                        <button
                          type="button"
                          key={`${id}-${tokenIndex}`}
                          className="placed-token"
                          disabled={disabled}
                          onClick={() =>
                            setTokens((current) =>
                              current.filter((_, itemIndex) => itemIndex !== tokenIndex),
                            )
                          }
                        >
                          {content.tokens?.find((token) => token.id === id)?.text}
                        </button>
                      ))
                    ) : (
                      <span>Choose tokens below in code order</span>
                    )}
                  </div>
                ) : (
                  <code>{line.text}</code>
                )}
              </div>
            ))}
          </div>
          <div className="token-area">
            <strong>TOKEN BANK</strong>
            <div className="tokens">
              {content.tokens?.map((token) => (
                <button
                  type="button"
                  key={token.id}
                  disabled={disabled || tokens.includes(token.id)}
                  className="token"
                  onClick={() => setTokens((current) => [...current, token.id])}
                >
                  {token.text}
                </button>
              ))}
            </div>
            <button
              className="link-button"
              type="button"
              onClick={() => setTokens([])}
              disabled={disabled || tokens.length === 0}
            >
              Clear code
            </button>
          </div>
        </div>
      )}

      {reviewing ? (
        <div className="activity-actions review-actions">
          <span>
            Selected from the activity list. Answers are checked here; lesson progress
            advances in order.
          </span>
          <button
            className="secondary"
            type="button"
            onClick={onReturnToCurrent}
          >
            Return to current activity
            <b aria-hidden="true">→</b>
          </button>
          {!isExplore ? (
            <button
              className="primary"
              type="button"
              disabled={disabled || !canSubmit}
              onClick={() => onSubmit(isCode ? tokens : selected)}
            >
              {isExplanation ? "Continue" : "Check answer"}
              <b aria-hidden="true">→</b>
            </button>
          ) : exploreStep ? (
            <button
              className="primary"
              type="button"
              disabled={disabled || exploreIndex < exploreSteps.length - 1}
              onClick={() => onSubmit([])}
            >
              Finish exploring
              <b aria-hidden="true">→</b>
            </button>
          ) : null}
        </div>
      ) : !isExplore ? (
        <div className="activity-actions">
          <span>You can take your time. You’ll have another chance if needed.</span>
          <button
            className="primary"
            type="button"
            disabled={disabled || !canSubmit}
            onClick={() => onSubmit(isCode ? tokens : selected)}
          >
            {isExplanation ? "Continue" : "Check answer"}
            <b aria-hidden="true">→</b>
          </button>
        </div>
      ) : exploreStep ? (
        <div className="activity-actions">
          <span>Follow each state to see how the shortest distances are found.</span>
          <button
            className="primary"
            type="button"
            disabled={disabled || exploreIndex < exploreSteps.length - 1}
            onClick={() => onSubmit([])}
          >
            Finish exploring
            <b aria-hidden="true">→</b>
          </button>
        </div>
      ) : null}
    </section>
  );
}
