# Diagram selection

| Need | Preferred format | Typical template |
|---|---|---|
| README architecture overview | Mermaid | `system-architecture.mmd` |
| Business or processing flow | Mermaid or PlantUML | `request-flow.mmd`, `request-activity.puml` |
| Data movement or ETL | Mermaid or TikZ | `data-flow.mmd`, `data-flow.tex` |
| Data lineage with many datasets | DOT | `data-lineage.dot` |
| Service/module dependencies | DOT | `service-dependencies.dot`, `module-clusters.dot` |
| API interaction over time | PlantUML or Mermaid | `request-sequence.puml`, `request-sequence.mmd` |
| Formal UML/domain model | PlantUML | `domain-class.puml` |
| Runtime infrastructure | PlantUML | `deployment-topology.puml` |
| Complex state machine | DOT or Mermaid | `order-state.dot`, `order-state.mmd` |
| Paper/report figure | TikZ | nearest `.tex` example |

Prefer one canonical source format per diagram. Maintain parallel versions only when publication and interactive documentation genuinely need different renderers.
