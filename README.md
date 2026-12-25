# Animbreaker

[![Animbreaker cover — Dew, a 12-second original anime demo](assets/dew-cover.png)](Dew.mp4)

Animbreaker is an agent skill for creating, directing, revising and auditing original Three.js anime videos and MP4 exports end to end — character drawing, story, settei, e-konte, genga, douga, compositing, voice, sound and master. DRAW mode locks character construction and turnarounds before 3D modeling; Restricted Mode locks continuity through every stage. It ships with review scripts, sheet templates and the 12-second illustrated demo [Dew.mp4](Dew.mp4). Install it into Codex, Claude Code, Claude AI Studio, omp, OpenCode or any Agent Skills host with [breaker.sh](breaker.sh).

 Use it for:
 - Character design and DRAW mode: anatomical construction, line art, color, expressions, hands, turnarounds and 2D-to-3D fidelity checks before modeling.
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

## Landing page

Live at <https://akufikri.github.io/AnimeBreaker/>.

- `index.html` — landing page markup with Tailwind classes, tabbed Dew demo, DRAW mode section, demo stills, light/dark theme toggle and JSON-LD metadata.
- `styles.css` — Tailwind v4 source, light and dark design tokens, and component styles.
- `tailwind.css` — compiled CSS served by GitHub Pages.
- `package.json` — `npm run build:css` rebuilds `tailwind.css` from `styles.css`.
- `robots.txt` and `sitemap.xml` — crawler rules and image sitemap for the live page.

Rebuild after changing the page or tokens:

```bash
npm install
npm run build:css
```

## Install

One command installs the skill into Codex CLI, Claude Code, omp, OpenCode and the universal Agent Skills directory, and builds the Claude AI upload package:

```bash
curl -fsSL https://raw.githubusercontent.com/akufikri/AnimeBreaker/main/breaker.sh | bash
```

Or clone and run the installer locally:

```bash
git clone https://github.com/akufikri/AnimeBreaker.git
cd AnimeBreaker
./breaker.sh
```

Install selected targets only:

```bash
./breaker.sh --target codex,claude,omp
./breaker.sh --target claude-ai --zip ~/Desktop/animbreaker-claude-skill.zip
./breaker.sh --project          # install into the current repository
./breaker.sh --dir /path/to/skills/root
```

| Target | Install path | Agent |
| --- | --- | --- |
| `codex` | `~/.codex/skills/animbreaker` | Codex CLI |
| `claude` | `~/.claude/skills/animbreaker` | Claude Code |
| `omp` | `~/.omp/agent/skills/animbreaker` | omp / oh-my-pi |
| `opencode` | `~/.config/opencode/skills/animbreaker` | OpenCode |
| `agents` | `~/.agents/skills/animbreaker` | Universal Agent Skills hosts |
| `claude-ai` | `./animbreaker-claude-skill.zip` | Claude AI / Claude AI Studio (aliases: `claude-studio`, `claude-ai-studio`) |

Claude AI / Claude AI Studio: install produces `animbreaker-claude-skill.zip`; upload it at <https://claude.ai/customize/skills/yours> via **Add → Upload skill**. Other agents can use the universal `agents` target or `--dir PATH` for a custom skills root.

Run `./breaker.sh --help` for all options, including `--project`, `--backup`, `--dry-run` and `--uninstall`.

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

### DRAW mode

Mode: `DRAW` focuses on character design quality before 3D modeling and animation. It runs once per new or revised featured character. For a drawing-only request it delivers the character sheets and review, then stops. For a full video it runs automatically before modeling a new featured character, and the Three.js mesh is compared against the accepted sheets before production cuts render.

Flow: Text Description → Character Concept → Silhouette Exploration → Anatomical Construction → Base Sketch → Facial & Hand Details → Line Art & Inking → Color & Shading → Character Turnaround → Design Validation → Character Design Lock → Three.js Modeling → 2D vs 3D Validation → Animation Production. Failed Design Validation loops back to Base Sketch.

Construction rules:

- Head proportion: `N = B / H`, where `B` is full body height and `H` is head height without hair. A 1360 px body with a 200 px head gives 6.8 heads. Do not enforce that example across styles; chibi, stylized anime and semi-realistic values differ.
- Front face width: `W = 2M + 2E + G`, where `M` is outer margin, `E` is one eye aperture width and `G` is inter-eye gap.
- Three-quarter and profile views: compress the receding eye with the skull, let the nose occlude it when appropriate, and show more crown when looking down or more chin underside when looking up.
- Checked areas include skull volume and perspective, eyes (iris, pupil, sclera, lid, highlight), eyebrows, face planes, hair growth and clumps, hands (palm, thumb, knuckles, joints), rib cage, pelvis, limbs, clothing folds and seams, line weight and cel shading.
- Five mandatory sheet roles: construction, clean ink, final color, turnaround (front, three-quarter, profile, back) and detail studies (eyes, hands, expressions, head angles, hero prop, material swatches).
- Validation uses independently annotated landmarks normalised against each panel axis, so translation, rotation and uniform scale do not hide a proportion error. Default tolerances: front face `2.5%`, body proportion landmarks `2%`, three-quarter face `3%`. The helper checks sheet file presence and annotated coordinates only; visual inspection of the artwork is still required.
- Copy `assets/draw-lock.json` and `assets/draw-review.json` into the project before validation. Replace every sample coordinate, trait and sheet path. Missing sheets or landmarks block the review.

Example DRAW prompt:

```text
Use $animbreaker in DRAW mode with Restricted Mode on.

Create an original fire wizard character.
Style: Stylized 3D anime
Hair: Layered orange hair
Eyes: Amber with detailed iris highlights
Outfit: Crimson wizard cloak with gold embroidery
Personality: Confident and mischievous

Generate anatomical construction, base sketch, clean line art, final color,
character turnaround, facial expression sheet, hand anatomy sheet and costume details.
Validate character proportions and identity. Do not proceed to animation.
```

### Restricted Mode (default)

Enforces reference integrity and continuity before any PASS:

- Resolves existing references and the latest accepted project version first.
- Freezes a versioned baseline, reference set and timeline per stage and unit.
- Stores one lock file per stage/unit; never derives a baseline from the take under review.
 - Requires reference comparison plus baseline verification on every applicable check.
 - In DRAW mode, compares annotated landmark geometry against the frozen design lock and blocks missing sheets or out-of-tolerance proportions.
 - Keeps model version, references, aspect ratio, fps and supported generator settings recorded.
- Blocks completion on missing evidence, conflicting locks, failed timeline checks or unresolved defects.
- Reuses exit states across cuts and records intentional discontinuities with cut ID and cause.

### Standard Mode

Available only on explicit request. Keeps rubric checks and critical blockers but omits mandatory reference comparison. It cannot apply a lock file.

## Production workflow

| Stage | Work | Review keys |
| --- | --- | --- |
| Draw | Silhouette, anatomical construction, base sketch, line art, color, turnaround and detail sheets; 2D-to-3D fidelity gate | `draw`: `construction`, `likeness`, `anatomy`, `finish` |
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

DRAW reviews copy `assets/draw-review.json` and `assets/draw-lock.json` instead of the generic templates. `scripts/check.py` adds `scripts/draw.py` landmark comparison, reports `landmark_offsets` and `lock_errors`, and blocks missing sheets or annotations. The comparison works on manually annotated pixel coordinates; automatic pixel landmark detection is not included.

Options:
 - `--engine laya` (default): local [Laya-MLX](https://github.com/mizorewww/laya-mlx) review on Apple Silicon macOS. Requires `pip install laya-mlx`.
 - `--engine reviewer`: rubric reviewer path using supplied evidence and ratings; disclose the fallback.
 - `--mode restricted|standard` (default: `restricted`). Restricted requires `--lock <baseline.json>`.

### Laya-MLX reviewer

`scripts/check.py` uses [Laya-MLX](https://github.com/mizorewww/laya-mlx) by default for local rubric scoring on Apple Silicon macOS. Laya is an open-weight typed-decision runtime: it returns calibrated scores and confidence from one forward pass, with no text generation, PyTorch or cloud API. It runs natively on MLX and takes 7–14 ms per short decision on M3 Max.

Requirements: Apple Silicon, macOS 14+, Python 3.11+.

```bash
pip install laya-mlx
```

The default checkpoint is `aac6fef/laya-multilingual-mlx`. The first load downloads the weights; later inference runs locally. Use `--engine reviewer` when Laya is unavailable or when a deterministic rubric pass is needed, and disclose the fallback in the review report. Laya confidence does not guarantee task accuracy; visual and annotated evidence still determine DRAW and Restricted decisions.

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

 - `draw`: `silhouette`, `face`, `hands`, `costume`, `palette`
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
├── LICENSE                      # Personal use license
├── README.md                    # Overview, demo and usage
├── breaker.sh                   # Multi-agent installer
├── index.html                   # GitHub Pages landing page
├── styles.css                   # Tailwind v4 source and tokens
├── tailwind.css                 # Compiled landing CSS
├── package.json                 # Tailwind build scripts
├── robots.txt                   # Crawler rules and sitemap pointer
├── sitemap.xml                  # Page and image sitemap
├── Dew.mp4                      # 12-second demo video
├── agents/
│   └── openai.yaml              # OpenAI-compatible host metadata
 ├── references/
 │   ├── three.md                 # Three.js production and MP4 delivery
 │   ├── performance.md           # Design fidelity, acting, contact, lighting
 │   ├── draw.md                  # DRAW mode: construction, inking, sheets, landmarks
 │   ├── checker.md               # Review protocol and Restricted checks
 │   └── audio.md                 # Voice, Foley, mixing and credits
 ├── scripts/
 │   ├── timeline.py              # Cut list and CFR master validation
 │   ├── check.py                 # Stage review and lock enforcement
 │   ├── draw.py                  # DRAW landmark normalisation and tolerance compare
 │   ├── motion.mjs               # Motion and contact audit
 │   └── performance.mjs          # Face and grass helpers
 └── assets/
     ├── plan.json                # Silent timeline template
     ├── lock.json                # Restricted baseline lock sample
     ├── review.json              # Stage review sample
     ├── draw-lock.json           # DRAW landmark and design baseline template
     ├── draw-review.json         # DRAW sheet and landmark review template
     ├── audio.json               # Cast, dialogue and effects plan template
     ├── dew-cover.png            # Demo cover illustration
     ├── dew-poster.jpg           # Demo still
     └── icon.svg                 # Skill icon
```

## Requirements

- Node.js and npm to rebuild the landing CSS; `npm run build:css`.
- Bash, plus `curl` or `git`, for `breaker.sh`; `zip` or Python 3 to build the Claude upload package.
- Python 3.11+ for `check.py` and `draw.py`; Python 3 for `timeline.py`.
- Node.js for `motion.mjs` and `performance.mjs`.
- Three.js for production.
- `ffmpeg` and `ffprobe` for MP4 encoding and master verification.
- Optional: [Laya-MLX](https://github.com/mizorewww/laya-mlx) (`pip install laya-mlx`) on Apple Silicon macOS 14+ for local review; otherwise use `--engine reviewer` and disclose fallback.
- Optional accounts/services as required by the deliverable: ElevenLabs for voice, Freesound for licensed SFX and ambience.

## Delivery notes

- Web preview masters use H.264 MP4, `yuv420p`, with AAC when audio is present.
- Final reports state mode, baseline version, actual duration, engine, decisions, unresolved issues and editable assets.
- Missing render routes or missing required audio are disclosed explicitly; plans, stills, animatics and rendered animation are not conflated.
- Nothing is published without explicit instruction.

## FAQ

### What is Animbreaker?

Animbreaker is an agent skill for original Three.js anime production. It turns a brief or character description into production drawings and a short anime scene through DRAW mode, script, settei, e-konte, Three.js animation, compositing, voice, sound and MP4 mastering, with cut-by-cut continuity checks.

### What is DRAW mode?

DRAW mode produces the character design before 3D modeling: silhouette exploration, anatomical construction, base sketch, line art, color and shading, turnaround and detail sheets. It also validates annotated proportions against a frozen design lock with configurable tolerances (`2.5%` front face, `2%` body, `3%` three-quarter face). A drawing-only request stops after the sheets and review. A full video runs DRAW automatically before modeling a new featured character. Run it directly with `@animbreaker` and `Mode: DRAW`.

### Which AI agents are supported?

Codex CLI, Claude Code, Claude AI / Claude AI Studio, omp, OpenCode, and universal Agent Skills hosts. Install into a custom directory with `breaker.sh --dir PATH`. The Claude AI target builds `animbreaker-claude-skill.zip` for upload to Claude.

### How do I install it?

Run the one-line installer:

```bash
curl -fsSL https://raw.githubusercontent.com/akufikri/AnimeBreaker/main/breaker.sh | bash
```

Or clone the repository and run `./breaker.sh`. See [Install](#install) for targets and options.

### What is Dew.mp4?

Dew.mp4 is a 12-second original anime demo included in the repository: H.264, 960×540, 24 fps, 288 frames, silent. Three stills appear on the live landing page.

### Can I use Animbreaker commercially?

No. It is free for personal, non-commercial use under the [Animbreaker Personal Use License](LICENSE). Selling, reselling, paid distribution, client work, and commercial products need written permission.

### Does it need API keys?

Rendering uses Three.js and ffmpeg. Voice acting optionally uses ElevenLabs and sound effects optionally use Freesound, which need their own accounts when used. The core scripts need only Python and Node.js.

## License

[LICENSE](LICENSE) — Animbreaker Personal Use License 1.0.

Free for personal, non-commercial use. You may copy, modify and run the skill for your own projects. You may not sell, resell, or use it in commercial products, paid services, or client work without written permission. See [LICENSE](LICENSE) for full terms.
