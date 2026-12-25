# Three.js production and MP4 delivery

## Prove the character before animation

- Turn each brief requirement into a visible test. For an original design without locked references, sketch two or three distinct black silhouettes. Change posture, mass distribution and negative space. Choose the one that communicates the role at shot size. Example: a courier protects a battered dispatch case with one elbow and keeps the other arm free. Remove random straps, generic glowing trim and ornaments without a story purpose.
- Record head-to-body ratio, eye line, jaw contour, hair masses, hand size, clothing construction, value groups and one asymmetric landmark. Compare the same model against reference views at matched camera angles. Add a grayscale thumbnail and a close-up expression test. For supplied designs, preserve their distinctive choices rather than redesigning them.
- Reuse one versioned skinned GLB or equivalent authored Three.js rig per identity. Use shaped eyelids, mouth controls and distinct hair clumps where visible. Check shoulders, elbows, hips and hand grips under deformation. Primitive mannequins are for blocking only unless specifically requested. No texture-plane puppets, detached joint balls, mirrored logos or automatic replacement of a missing hero asset. If fidelity is insufficient, label the result a blocking preview.
- Render front, profile, back and three-quarter views under neutral light, then a hero frame under final lighting. Inspect the actual images. Freeze model, materials, skeleton, retarget map and camera settings. Carry a labeled left/right marker through a turn. Never infer anatomical left from screen left.

## Prove the motion before long renders

Run a short diagnostic shot on the final rig at production fps with a grid, visible foot markers, local forward arrow and no VFX. Include a start, travel, stop and turn where applicable. Inspect at speed and frame by frame. Compare flat silhouettes of the key poses. For a quiet scene use a weight shift, gaze change and reach instead of forcing a walk.

1. Normalize units and Y-up once at import. Measure the model's actual local nose direction in bind pose and verify it after retargeting. Check rest pose offsets, bone hierarchy, twist axes, bend poles, left/right mapping and quaternion continuity. Correct import orientation on one parent. Avoid negative scale flips. Choose one travel owner, either extracted root motion or a path with in-place locomotion.
2. Block readable poses before smoothing. Transfer weight to the supporting leg before lift-off, release heel before toe, match stride to distance and solve planted IK after blending. Let pelvis initiate a step, chest counter-rotate and fabric settle later. Vary timing by intent. Avoid synchronized sine waves, constant-speed limbs and uniform easing. Check for reversed clip playback and wrong foot phase even if root direction passes.
3. Split turns, reversals and camera cuts into separate beats. Record intended travel versus facing and projected screen movement independently. A tracking camera can hold a runner centered. A retreat can have opposite travel and facing. For strafing and turns, use free gait and check signed lateral displacement or turn angle separately. Use free screen only where no lateral direction is required. Document every exemption.
4. Import scripts/motion.mjs into the project and run it on actual transforms. Example for a fixed side camera and a measured +Z rig with a planted heel during frames 20–35.

```js
import { auditBeat } from './motion.mjs'
const test = auditBeat({
  root: travelNode, facing: headingNode, camera,
  localForward: new THREE.Vector3(0,0,1), height: 1.68, frames: 48,
  gait: 'forward', screen: 'right',
  contacts: [{ marker: rightHeel, start: 20, end: 36 }]
})
for (let i = 0; i < 48; i++) {
  await evaluatePoseAndCamera(i / 24)
  scene.updateMatrixWorld(true)
  test.sample(i)
}
const result = test.finish()
review.blockers.push(...result.blockers)
```

Use a stable travel node, not bobbing hips. Measure height in world units. Add a rigid unit-scale surface for moving ground. Each contact covers a single pinned point, split heel and toe rolls. Defaults flag drift above 1% of height and horizontal travel more than 60 degrees off the intended heading. Tune to scale and style before testing. Screen checks use net projected displacement. Inspect intermediate reversals, occlusion, clipping, joint bends and acting visually. No contact samples means no foot test. Merge failures into the review before scoring. Save per-beat ranges and measurements with the take.

## Render deterministically

Pin Three.js and addon versions. Wait for assets, shaders and fonts. Lock drawing-buffer resolution, color pipeline and camera. Disable interactive controls and wall-clock updates. Reset simulation and random state. Evaluate each frame at i/fps, starting at zero. Advance stateful physics in fixed substeps. Keep camera and effects on the same timeline. Never apply an absolute mixer time and a second mixer delta for the same frame.

Render through Three.js in a browser and capture each completed canvas frame before the next update. Use a clean directory and zero-based PNG names. Verify contiguous frame count and compare repeated sample frames. Do not use real-time screen recording. Example for a silent six-second 24 fps shot with even dimensions, using a fresh output path.

```sh
ffmpeg -v error -framerate 24 -start_number 0 -i frames/%06d.png -frames:v 144 -c:v libx264 -crf 16 -pix_fmt yuv420p -movflags +faststart preview.mp4
ffmpeg -v error -xerror -i preview.mp4 -f null -
python3 scripts/timeline.py project/plan.json preview.mp4
```

Substitute actual frame count, paths and fps. Mux required authorized audio in sync without shortening video. Inspect the decoded result against source frames for color shifts, missing holds, timing and seams. Deliver editable Three.js sources with dependencies and assets plus verified MP4 for full renders. If encoding fails, preserve the source and report what remains.
