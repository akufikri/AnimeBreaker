# Review protocol

For Draw copy assets/draw-review.json and assets/draw-lock.json instead of the generic templates. Name the project copies review.json and lock.json. Follow references/draw.md for image evidence and measurements. For other stages copy assets/review.json for each versioned unit. Set id to the take revision and unit to the stable scene, cut or export ID. Replace all example data. Use exactly four checks from the relevant row.

| Stage | Check keys | Evidence in key order |
|---|---|---|
| draw | construction, likeness, anatomy, finish | construction guides, matched angles, joints and grip, clean ink and material shading |
| pre | story, settei, board, timing | script cause and effect, reference traits, panel continuity, frame budget and dialogue room |
| motion | layout, identity, mechanics, spacing | perspective and silhouette, model comparison, contact and weight, pose progression |
| finish | color, background, composite, stability | lighting swatches, horizon and scale, masks and shadows, temporal line and texture changes |
| master | edit, sound, delivery, playback | cross-cut rhythm, verified cast, contact sync and credits or specified silence, measured streams, decoded playback |

Write a testable target and concise evidence with panel IDs, frames or timestamps. Example observation — “C002 f12–16, heel moves one tile under a stationary camera while the knee bends.” Leave uninspected evidence blank. Add each critical fault and location to blockers, including identity swaps, missing cuts, missing required speech, corrupted files and locked timing failures.

## Restricted checks

Create a separate baseline from the applicable lock template before each unit's production. Use the same project baseline version across units. Keep baseline, stage and unit identical across each lock and its review. Store these required expected fields as nonempty strings.

| Stage | Required fields |
|---|---|
| draw | silhouette, face, hands, costume, palette |
| pre | design, style, sequence, timing, reference |
| motion | design, style, entry, exit, action, frames, form, acting, contact |
| finish | design, style, entry, exit, lighting, frames, camera, effects |
| master | sequence, timing, size, audio |

For reference identify the actual sheet or the scoped design brief. For form cite overlay and deformation results, for acting cite pose and expression timing, and for contact cite physical evidence at entry, load and release. For camera and effects include the intended move or hold and the visible result before and after compositing. For an inapplicable feature such as facial acting in a landscape, lock the actual scene condition and verify it with shot evidence. Do not block a silent hold or require interactive controls for a film. Upgrade older locks with these fields in a new version and reassess before acceptance.

Use ordered cut IDs for sequence, duration and fps for timing, and a decimal frame count string for frames. Include other locked fields such as model, palette or camera when applicable. For an empty environment shot, define its actual design and motion constraints. Avoid generic placeholders.

For every expected field supply observed[field] with value and evidence. Use the same controlled vocabulary for equivalent states. Independently inspect the artifact before assigning a value. For instance, record "72" and "ffprobe counted 72 decoded video frames in C002-v03.mp4". Record deviations literally. Leave unknowns empty. The script compares strings exactly and checks evidence presence. It cannot verify the truth of notes or see video. Confirm visual claims by direct inspection. Check cross-cut agreement separately and add any unplanned mismatch to blockers on affected units. Archive reports by baseline, unit and take.

## Run from the skill directory

Set PROJECT to the absolute folder for the current unit and stage. On Apple Silicon with macOS 14+ and Python 3.11+, set up [Laya-MLX](https://github.com/mizorewww/laya-mlx) if needed.

```sh
python3 -m venv "$HOME/.venvs/animbreaker"
source "$HOME/.venvs/animbreaker/bin/activate"
python -m pip install laya-mlx
python scripts/check.py "$PROJECT/review.json" --lock "$PROJECT/lock.json"
```

First load downloads multilingual weights. Keep targets short. Split and reassess truncated evidence. Laya scores text observations only. Leave rating null. Never upload project assets to enable local scoring.

When unavailable, fill rating from independent inspection and run `python3 scripts/check.py "$PROJECT/review.json" --lock "$PROJECT/lock.json" --engine reviewer`. Disclose the fallback reason. If Laya was specifically required, leave its result pending. Only for explicitly requested Standard Mode replace the entire --lock argument and path with --mode standard.

Use levels 0 contradictory, 1 major defect, 2 partially satisfied, 3 meets, 4 fully meets with detailed evidence. Laya returns fractional expected levels per the [API](https://github.com/mizorewww/laya-mlx/blob/main/docs/USAGE.md). Score equals mean level × 25. These initial thresholds need human calibration before large-scale automation.

BLOCK overrides all scores for lock violations or critical faults. REVIEW covers missing rubric evidence, context loss or confidence below 0.60. REVISE covers any remaining level below 3. PASS requires all levels at least 3 and complete checks. Never average failures away across shots. Exit 1 with a JSON report means a non-passing decision. A command error without a report leaves review incomplete. Investigate findings even at high scores.
