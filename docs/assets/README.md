# Asset sources and usage boundaries

`docs/assets/` holds lightweight images, flowchart exports, and result keyframes used in the main text and presentation. Large videos, datasets, and checkpoints stay out of Git and are managed via [HF_UPLOAD.md](../HF_UPLOAD.md) and the artifact Dataset.

## File groups

| File pattern | Purpose | Notes |
|---|---|---|
| `pkg_image*.png/jpeg` | Architecture diagrams, data samples, and keyframes in the main text | Confirm source and redistribution rights before release |
| `slide_*.png` | PPT page render backups | Layout reference only, not a content source |

## Source rules

- Upstream architecture diagrams and screenshots should cite the project, paper, or official README on the citing page or in presentation notes.
- Locally generated curves, keyframes, and flowcharts should be traceable by experiment date, script, and input artifacts.
- Robot data, paper figures, and video frames without confirmed license must not be added to the public repo; prefer self-generated diagrams or links to the original source.
- Images do not mean the corresponding model training was completed in this repo; WAM reference images in particular are for interface explanation only.

## Known mappings

| Content | Repo evidence |
|---|---|
| IDM / GR00T pipelines | `evidence/flowcharts/page14_idm_gr00t_pipelines/` |
| Cosmos Bridge pipelines | `evidence/flowcharts/page29_action_conditioned_bridge/` |
| IDM/WAM direction diagram | `evidence/flowcharts/muxi_flowcharts/idm_wam_direction.mmd` |
| GR00T 20k loss | `evidence/plots/gr00t_eval175_20k_loss.png` |
