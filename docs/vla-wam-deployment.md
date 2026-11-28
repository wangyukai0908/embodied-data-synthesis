# VLA and WAM: offline training and online deployment

This note clarifies deployment boundaries for both model classes in the data pipeline. WAM is not one fixed architecture; real-time behavior depends on the concrete implementation.

## Conceptual difference

| Dimension | VLA | WAM |
|---|---|---|
| Primary role | Vision, language, and state → action | World representation or visual dynamics → action; may predict futures before decoding |
| Offline training inputs | Embodied trajectories with task text and actions | Trajectories, video features, state, and actions — depends on implementation |
| Online outputs | Action chunks executed on the control cycle | Direct action chunks, or world-model rollout then action |
| Relation to this casebook | GR00T is a validated consumer | WAM is a reference consumer; no end-to-end evidence here yet |

IDM points a different direction: it recovers pseudo-actions from multi-frame visual change for data production. VLA/WAM actions are control outputs to execute at inference.

## Offline training path

```text
video / state / language / action / time
        → schema and embodiment alignment
        → DataLoader
        → VLA or WAM training
        → checkpoint
        → offline error and data-quality checks
```

Offline training can finish without a robot connection, but action dim, control frequency, normalization statistics, and embodiment tags must be preserved. Falling loss only shows optimization is healthy; it does not show online control works.

## Online deployment path

```text
current observation + task language + proprioceptive state
        → local inference
        → action chunk
        → action-range / safety constraints
        → robot execution
        → new observation and next inference cycle
```

VLA usually uses an “observation → action chunk” online interface directly. A WAM that decodes world features straight into actions can do the same. If it must roll out the world model, compare candidate futures, then pick an action, VRAM, latency, and engineering complexity rise sharply.

## Deployment metrics that must be measured

1. Single-inference latency and end-to-end control cycle time.
2. Action-chunk length, execution fraction, and replan frequency.
3. Camera frame rate, timestamp delay, and drop handling.
4. Action dim, coordinate frames, normalization, and range limits.
5. Abnormal observations, model timeouts, and safe-stop policy.
6. Simulation rollout, real-robot success, robustness, and cross-scene generalization.

## How to read this casebook’s cases

- DreamGen → IDM → LeRobot → GR00T validates offline data intake and a 20k-step finetune interface.
- Cosmos action-conditioned validates the offline “real action conditions → future video” inference interface.
- Neither validates online real-robot control gains.
- WAM today is only an interface-design and follow-up validation target — not a deployed system claim.
