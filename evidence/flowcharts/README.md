# Flowcharts

Mermaid sources (`.mmd`) and rendered PNGs used in the company report. Labels are English. After editing a `.mmd`, regenerate PNGs:

```bash
bash scripts/render_flowcharts.sh
```

| Folder | Contents |
|---|---|
| `muxi_flowcharts/` | Industry chain, method taxonomy, MimicGen, VLA readiness ladder, IDM/WAM direction |
| `page14_idm_gr00t_pipelines/` | DreamGen / IDM / GR00T / System1 / LeRobot pipelines |
| `page29_action_conditioned_bridge/` | Cosmos Bridge action-conditioned overview & official flows |

Related plot: [`../plots/gr00t_eval175_20k_loss.png`](../plots/gr00t_eval175_20k_loss.png) (20k-step training loss curve; **not** a success-rate claim).
