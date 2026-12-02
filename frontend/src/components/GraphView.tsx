import { useState, type KeyboardEvent } from "react";
import type { ActivityContent } from "../types/lesson";

type InspectedItem = { type: "node" | "edge"; id: string };

type GraphViewProps = {
  graph: NonNullable<ActivityContent["graph"]>;
  selected: string[];
  onToggle: (id: string) => void;
  selectable: boolean;
  selectionType?: "node" | "edge";
  currentNode?: string | null;
  visitedNodes?: string[];
  distances?: Record<string, string>;
  consideredEdges?: string[];
  selectedEdges?: string[];
};

export default function GraphView({
  graph,
  selected,
  onToggle,
  selectable,
  selectionType,
  currentNode,
  visitedNodes = [],
  distances = {},
  consideredEdges = [],
  selectedEdges = [],
}: GraphViewProps) {
  const nodes = graph.nodes || [];
  const edges = graph.edges || [];
  const nodeById = new Map(nodes.map((node) => [node.id, node]));
  const width = Math.max(500, ...nodes.map((node) => node.x + 55));
  const height = Math.max(300, ...nodes.map((node) => node.y + 50));
  const [inspectedItem, setInspectedItem] = useState<InspectedItem | null>(null);
  const exploring =
    !!currentNode ||
    visitedNodes.length > 0 ||
    Object.keys(distances).length > 0 ||
    consideredEdges.length > 0 ||
    selectedEdges.length > 0;

  function handleKeyDown(
    event: KeyboardEvent<SVGGElement>,
    type: InspectedItem["type"],
    id: string,
  ) {
    if (event.key === "Enter" || event.key === " ") {
      event.preventDefault();
      if (selectable && selectionType === type) {
        setInspectedItem(null);
        onToggle(id);
      } else {
        setInspectedItem({ type, id });
      }
    }
  }

  const inspectedNode =
    inspectedItem?.type === "node"
      ? nodes.find((node) => node.id === inspectedItem.id)
      : undefined;
  const inspectedEdge =
    inspectedItem?.type === "edge"
      ? edges.find((edge) => edge.id === inspectedItem.id)
      : undefined;
  const inspectedSource = inspectedEdge ? nodeById.get(inspectedEdge.source) : undefined;
  const inspectedTarget = inspectedEdge ? nodeById.get(inspectedEdge.target) : undefined;
  const inspectedDescription = inspectedNode
    ? `Node ${inspectedNode.name || inspectedNode.id}${
        distances[inspectedNode.id] === undefined
          ? ""
          : ` · tentative distance ${distances[inspectedNode.id]}`
      }${visitedNodes.includes(inspectedNode.id) ? " · finalized" : ""}${
        currentNode === inspectedNode.id ? " · current" : ""
      }`
    : inspectedEdge && inspectedSource && inspectedTarget
      ? `Edge ${inspectedSource.name || inspectedSource.id}–${
          inspectedTarget.name || inspectedTarget.id
        } · weight ${inspectedEdge.weight}`
      : "";
  const inspectionIsAnswer =
    !!inspectedItem && selectable && inspectedItem.type === selectionType;

  return (
    <div className={`graph-wrap ${exploring ? "explore-graph" : ""}`}>
      <svg
        viewBox={`0 0 ${width} ${height}`}
        className="graph"
        role="group"
        aria-label="Interactive weighted graph"
      >
        {edges.map((edge) => {
          const source = nodeById.get(edge.source);
          const target = nodeById.get(edge.target);
          if (!source || !target) return null;

          const x = (source.x + target.x) / 2;
          const y = (source.y + target.y) / 2;
          const isSelected = selected.includes(edge.id);
          const canSelect = selectable && selectionType === "edge";
          const isInspected =
            inspectedItem?.type === "edge" && inspectedItem.id === edge.id;

          return (
            <g
              key={edge.id}
              className={`edge ${isSelected ? "chosen" : ""} ${
                consideredEdges.includes(edge.id) ? "considered" : ""
              } ${selectedEdges.includes(edge.id) ? "selected" : ""} ${
                isInspected ? "inspected" : ""
              } interactive ${canSelect ? "pickable" : ""}`}
              onClick={() => {
                if (canSelect) {
                  setInspectedItem(null);
                  onToggle(edge.id);
                } else {
                  setInspectedItem({ type: "edge", id: edge.id });
                }
              }}
              onKeyDown={(event) => handleKeyDown(event, "edge", edge.id)}
              role="button"
              aria-label={`Edge ${source.name || source.id} to ${
                target.name || target.id
              }, weight ${edge.weight}${canSelect ? ", select to answer" : ", inspect"}`}
              aria-pressed={canSelect ? isSelected : isInspected}
              tabIndex={0}
            >
              <line
                x1={source.x}
                y1={source.y}
                x2={target.x}
                y2={target.y}
              />
              <line
                className="edge-hit-target"
                x1={source.x}
                y1={source.y}
                x2={target.x}
                y2={target.y}
                aria-hidden="true"
              />
              <rect x={x - 15} y={y - 13} width="30" height="25" rx="7" />
              <text x={x} y={y + 4} className="weight">{edge.weight}</text>
            </g>
          );
        })}
        {nodes.map((node) => {
          const isSelected = selected.includes(node.id);
          const canSelect = selectable && selectionType === "node";
          const isInspected =
            inspectedItem?.type === "node" && inspectedItem.id === node.id;
          return (
            <g
              key={node.id}
              className={`node ${isSelected ? "chosen" : ""} ${
                currentNode === node.id ? "current" : ""
              } ${visitedNodes.includes(node.id) ? "visited" : ""} ${
                isInspected ? "inspected" : ""
              } interactive ${canSelect ? "pickable" : ""}`}
              onClick={() => {
                if (canSelect) {
                  setInspectedItem(null);
                  onToggle(node.id);
                } else {
                  setInspectedItem({ type: "node", id: node.id });
                }
              }}
              onKeyDown={(event) => handleKeyDown(event, "node", node.id)}
              role="button"
              aria-label={
                canSelect
                  ? `Node ${node.name || node.id}${
                      distances[node.id] === undefined
                        ? ""
                        : `, tentative distance ${distances[node.id]}`
                    }${visitedNodes.includes(node.id) ? ", finalized" : ""}`
                  : `Node ${node.name || node.id}, inspect`
              }
              aria-pressed={canSelect ? isSelected : isInspected}
              tabIndex={0}
            >
              <circle cx={node.x} cy={node.y} r="24" />
              <text x={node.x} y={node.y + 5}>{node.name || node.id}</text>
              {distances[node.id] !== undefined && (
                <g className="node-distance" aria-hidden="true">
                  <rect x={node.x - 25} y={node.y + 28} width="50" height="19" rx="7" />
                  <text x={node.x} y={node.y + 41}>
                    {distances[node.id]}
                  </text>
                </g>
              )}
            </g>
          );
        })}
      </svg>
      {inspectedItem && !inspectionIsAnswer && inspectedDescription && (
        <div className="graph-inspection" role="status" aria-live="polite">
          <span>{inspectedDescription}</span>
          <button
            type="button"
            className="graph-inspection-clear"
            onClick={() => setInspectedItem(null)}
          >
            Clear
          </button>
        </div>
      )}
      <div className="graph-note">
        Weighted graph
        <span aria-hidden="true">·</span>
        {selectable
          ? `Select a ${selectionType} to answer; click other items to inspect`
          : "Click a node or edge to inspect it"}
      </div>
    </div>
  );
}
