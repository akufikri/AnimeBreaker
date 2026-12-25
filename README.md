# Animbreaker

[![Animbreaker cover — Dew, a 12-second original anime demo](assets/dew-cover.png)](Dew.mp4)

Agent skill for producing, directing, revising and assessing original Three.js anime videos and MP4 exports, from story to master. Includes the 12-second illustrated demo [Dew.mp4](Dew.mp4).

Use it for:
- Full short-video production: script, settei, e-konte, animatic, animation, compositing, voice, sound and MP4 master.
- Audits of existing scripts, prompts, animatics or rendered exports.
- Single-stage deliverables such as a kyakuhon, shot prompt, continuity review or audio plan.

## Demo

[Dew.mp4](Dew.mp4) is a 12-second original anime demo for the skill:

| File | Details |
| --- | --- |
| `Dew.mp4` | H.264, 960×540, 24 fps, 288 frames, 12.0 s, silent |
| `assets/dew-cover.png` | README cover illustration |
| `assets/dew-poster.jpg` | Clean demo still |

## Install

Clone into your agent's skills directory. Example for Agent Skills hosts:

```bash
git clone https://github.com/akufikri/AnimeBreaker.git ~/.agents/skills/animbreaker
```

Other hosts read one of their own skill directories, such as `~/.claude/skills/animbreaker` or `~/.omp/agent/skills/animbreaker`. The repository includes `SKILL.md` and `agents/openai.yaml` for OpenAI-compatible hosts.

## Usage

Invoke the skill and state the deliverable, duration, aspect ratio, language and constraints:

```text
Use $animbreaker to create a 12-second original anime scene at 24 fps in 16:9.
A courier girl in an indigo coat stops on a rain-wet platform at night. Silent, no dialogue.
```

Prompt shapes:
- Production: "Produce a 12-second original anime..." in Restricted Mode.
- Audit: "Audit this master MP4 for identity drift, foot sliding and continuity errors."
- Script only: "Write the kyakuhon and e-konte for..."
- Standard Mode: "Use Standard Mode for a rubric-only review of..."

The skill responds in your language. Production instructions, prompt templates and internal records are written in English.

## Modes

### Restricted Mode (default)

Enforces reference integrity and continuity before any PASS:

- Resolves existing references and the latest accepted project version first.
- Freezes a versioned baseline, reference set and timeline per stage and unit.
- Stores one lock file per stage/unit; never derives a baseline from the take under review.
- Requires reference comparison plus baseline verification on every applicable check.
- Keeps model version, references, aspect ratio, fps and supported generator settings recorded.
- Blocks completion on missing evidence, conflicting locks, failed timeline checks or unresolved defects.
- Reuses exit states across cuts and records intentional discontinuities with cut ID and cause.

### Standard Mode

Available only on explicit request. Keeps rubric checks and critical blockers but omits mandatory reference comparison. It cannot apply a lock file.

## Production workflow

| Stage | Work | Review keys |
| --- | --- | --- |
| Pre-production | Kyakuhon, settei turnarounds, hero frame, e-konte, timed animatic | `pre`: `story`, `settei`, `board`, `timing` |
| Layout, genga, douga | Blocking, rough keys, cleanup, timing, Three.js shot motion | `motion`: `layout`, `identity`, `mechanics`, `spacing` |
| Shiage and satsuei | Backgrounds, lighting, compositing, camera and effects | `finish`: `color`, `background`, `composite`, `stability` |
| Editing and mastering | Edit, afureco, voice, SFX, mix, export and playback | `master`: `edit`, `sound`, `delivery`, `playback` |

Three.js is the required animation and rendering route; captured frames are encoded to MP4. Voice acting uses ElevenLabs, licensed non-musical SFX and ambience use Freesound, and original music uses Sound unless another permitted workflow is requested.

## Scripts and helpers

Run scripts from the skill directory.

### Timeline check

Validate a cut plan and optionally verify a rendered CFR master with `ffprobe`:

```bash
python3 scripts/timeline.py /path/plan.json
python3 scripts/timeline.py /path/plan.json /path/master.mp4
```

Cut ranges are zero-based and end-exclusive. The script checks planned frame count against target duration and, with a master, checks frame count, average fps, dimensions and audio stream presence.

### Stage review

```bash
python3 scripts/check.py /path/review.json --mode restricted --lock /path/lock.json
python3 scripts/check.py /path/review.json --mode standard
```

Options:
- `--engine laya` (default): local Laya-MLX review on Apple Silicon macOS. Requires the `laya_mlx` package.
- `--engine reviewer`: rubric reviewer path using supplied evidence and ratings; disclose the fallback.
- `--mode restricted|standard` (default: `restricted`). Restricted requires `--lock <baseline.json>`.

Exit code is `0` on `PASS`; non-zero on `REVISE`, `REVIEW` or `BLOCK`. Reported decisions:

| Decision | Meaning |
| --- | --- |
| `PASS` | All checks present, scores at or above threshold, no blockers or lock errors |
| `REVISE` | A check scored below threshold |
| `REVIEW` | Missing evidence, low confidence or truncated review context |
| `BLOCK` | Critical blocker or Restricted Mode lock failure |

Example review payload:

```json
{
  "id": "S01-C002-v01",
  "baseline": "courier-v01",
  "unit": "S01-C002",
  "stage": "motion",
  "blockers": [],
  "checks": {
    "layout": { "target": "...", "evidence": "...", "rating": 4 },
    "identity": { "target": "...", "evidence": "...", "rating": 4 },
    "mechanics": { "target": "...", "evidence": "...", "rating": 3 },
    "spacing": { "target": "...", "evidence": "...", "rating": 4 }
  },
  "observed": {
    "design": { "value": "Mira-v01, moon clip on anatomical left, indigo coat", "evidence": "..." },
    "style": { "value": "ink-v01, two-tone cel shading", "evidence": "..." },
    "entry": { "value": "running right, empty hands", "evidence": "..." },
    "exit": { "value": "stopped facing right, empty hands", "evidence": "..." },
    "action": { "value": "right heel planted from f20, scarf settles by f71", "evidence": "..." },
    "frames": { "value": "72", "evidence": "..." },
    "form": { "value": "Mira-v01 matching profile and intact bent knee", "evidence": "..." },
    "acting": { "value": "Eyes lead the stop, shoulders relax after braking", "evidence": "..." },
    "contact": { "value": "Right heel grips wet platform with no drift during braking", "evidence": "..." }
  }
}
```

Lock keys by stage:

- `pre`: `design`, `style`, `sequence`, `timing`, `reference`
- `motion`: `design`, `style`, `entry`, `exit`, `action`, `frames`, `form`, `acting`, `contact`
- `finish`: `design`, `style`, `entry`, `exit`, `lighting`, `frames`, `camera`, `effects`
- `master`: `sequence`, `timing`, `size`, `audio`

### Motion audit

`scripts/motion.mjs` audits one continuous Three.js beat after animation, IK and camera updates. Pass live objects; root follows actual character travel:

```js
import { auditBeat } from './scripts/motion.mjs'

const beat = auditBeat({
  root, facing, camera, localForward, height: 1.6,
  frames: 72, gait: 'forward', screen: 'right',
  contacts: [{ marker: 'rightHeel', start: 20, end: 72 }],
  tolerance: 0.01
})

for (let i = 0; i < 72; i++) {
  // update animation, IK and camera for local frame i here
  beat.sample(i)
}

const result = beat.finish()
// { frames, screenDelta, maxSlipRatio, contacts, blockers }
```

It rejects non-consecutive frames, non-finite poses and invalid contracts, and tracks contact slip. `finish()` returns blockers for travel, facing and screen-direction mismatches.

### Acting and surface helpers

`scripts/performance.mjs` exports:
- `faceTrack(mesh, curves)` — returns a pose function that evaluates ordered `[time, weight]` morph target curves with smoothstep interpolation.
- `grassPatch(blades, options)` — returns `{ step, reset }` to lean upright grass blades from grounded support contacts with press and recovery timing.

## Repository layout

```text
animbreaker/
├── SKILL.md                     # Main skill instructions
├── README.md                    # Overview, demo and usage
├── Dew.mp4                      # 12-second demo video
├── agents/
│   └── openai.yaml              # OpenAI-compatible host metadata
├── references/
│   ├── three.md                 # Three.js production and MP4 delivery
│   ├── performance.md           # Design fidelity, acting, contact, lighting
│   ├── checker.md               # Review protocol and Restricted checks
│   └── audio.md                 # Voice, Foley, mixing and credits
├── scripts/
│   ├── timeline.py              # Cut list and CFR master validation
│   ├── check.py                 # Stage review and lock enforcement
│   ├── motion.mjs               # Motion and contact audit
│   └── performance.mjs          # Face and grass helpers
└── assets/
    ├── plan.json                # Silent timeline template
    ├── lock.json                # Restricted baseline lock sample
    ├── review.json              # Stage review sample
     ├── audio.json               # Cast, dialogue and effects plan template
     ├── dew-cover.png            # Demo cover illustration
     ├── dew-poster.jpg           # Demo still
     └── icon.svg                 # Skill icon
```

## Requirements

- Python 3.11+ for `check.py`; Python 3 for `timeline.py`.
- Node.js for `motion.mjs` and `performance.mjs`.
- Three.js for production.
- `ffmpeg` and `ffprobe` for MP4 encoding and master verification.
- Optional: `laya_mlx` and Apple Silicon macOS for Laya-MLX review; otherwise use `--engine reviewer` and disclose fallback.
- Optional accounts/services as required by the deliverable: ElevenLabs for voice, Freesound for licensed SFX and ambience.

## Delivery notes

- Web preview masters use H.264 MP4, `yuv420p`, with AAC when audio is present.
- Final reports state mode, baseline version, actual duration, engine, decisions, unresolved issues and editable assets.
- Missing render routes or missing required audio are disclosed explicitly; plans, stills, animatics and rendered animation are not conflated.
- Nothing is published without explicit instruction.
