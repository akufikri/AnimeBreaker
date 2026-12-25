# Design fidelity, acting and responsive environments

Treat these choices as starting points. Tailor them to the storyboard, anatomy, material and shot size. Keep an audit trail from the drawing to the rendered frame.

## Bridge the drawing and the skinned mesh

1. Start with an actual 2D sheet. Separate identity references from examples of expression or style. Use the latter for acting range only. Preserve the subject's own ratios. With a single view mark inferred depth, hidden limbs and back details as provisional. Draw a compatible profile and three-quarter construction before committing the mesh. Resolve inconsistent perspective across drawings.
2. Match the reference pose, crop, projection and focal length. Align crown, chin and pelvis. Overlay the rendered silhouette at half opacity and compare a side-by-side view at delivery size. Record per-view offsets as fractions of head height for facial landmarks and body height for joints. Compare eye spacing, eyelid curve, cheek plane, jaw taper, ear height, clavicles, rib cage, pelvis, knees and ankle placement. Set tolerances from the sheet's line width and intended exaggeration. Correct the camera before editing anatomy. A good front view cannot compensate for a collapsed profile.
3. Build continuous sculpted or retopologized forms. Shape the jaw into the neck, shoulder into upper arm, forearm taper, wrist, palm, knuckles, calf and heel. Give cloth thickness and tension around attachment points. Keep edge flow around eyes, mouth, shoulders, hips and bending joints. Use gradient skin weights, twist distribution and corrective shapes for volume loss. Hide collision proxies. Reject a chain of balls, box limbs or decals substituting for visible anatomy unless explicitly designed that way.
4. Test a deep squat, asymmetric reach, shoulder lift, head turn, grip and wide mouth on the same exported rig. Check for collapsed elbows, inverted knees, teeth through lips, neck seams and cloth penetration. Save the matched views, expression grid and stress poses. Rebuild deficient geometry before final shading. For a text-only request, describe the tests and leave render verification pending.

## Direct the performance

Break each beat into intention, trigger, reaction and recovery. Draw a contact sheet on the same identity. For a featured face, explore neutral, suppressed laugh, surprise, focused curiosity, doubt, delight, disappointment, worry, alarm, resolve, asymmetric smile and realization. Select only those motivated by the scene. Judge recognition without labels at actual framing, with sound off. Keep a consistent skull and eye volume across expressions.

Use independent controls for gaze, upper/lower lids, inner/outer brows, cheeks, jaw, lip corners and lip shapes. Let lids follow gaze, preserve eye convergence, relax the cheeks on release and coordinate jaw with speech. Layer visemes and emotion on separate channels or mix once before writing final weights. Preserve lip closure. Avoid moving every feature to its peak at once. Eyes may lead a voluntary turn, while shoulders may lead an effort. Keep quiet poses alive with a motivated shift of focus or balance, not perpetual noise.

Example of restrained surprise at 24 fps. A cue at f4 redirects gaze, upper lids rise by f6, brows lift unevenly at f8, jaw opens by f11 as the head draws back, shoulders settle after f16. Map to the actual rig. Import faceTrack from scripts/performance.mjs, bind once, then sample after the body mixer. Frame units below are local.

```js
const react = faceTrack(faceMesh, {
  eyeWideLeft: [[0,0],[4,0],[6,.64],[14,.24],[23,.08]],
  eyeWideRight: [[0,0],[4,0],[6,.6],[14,.24],[23,.08]],
  browInnerUp: [[0,0],[5,0],[8,.72],[20,.22]],
  jawOpen: [[0,0],[7,0],[11,.38],[19,.08],[23,0]]
})
react(localFrame)
```

Drive pupils, head, breathing, shoulders and hands separately. Allow purposeful holds, overshoot and interrupted reactions. Check both the pose and the transition. For distant figures convey intention through spine, head angle, hand shape and weight. For props define pivot, mass, attachment, slack and damping. Compare the motion of a rigid buckle, loose sleeve and hanging bag after an abrupt stop. Do not assign them the same oscillation.

## Resolve contact before adding effects

- Choose authority per beat. For interactive movement on walkable terrain, start with a capsule and a swept controller with slope, step and edge handling. Use appropriate shapes for props and detailed contacts. Keep visual yaw separate from collision. For cinematic blocking use authored paths with collision probes and IK. Resolve proposed root deltas once. Never teleport a physics-owned body through obstacles.
- Normalize input only above unit length. For camera-relative control use flattened forward and right, caching the last valid heading near vertical pitch. Tune speed to world scale and stride. Separate acceleration, braking and stop threshold. Update horizontal velocity and vertical gravity independently at fixed ticks. Remove downward speed on confirmed support, retain ascending velocity and resume falling off ledges. Use in-place clips for controller travel and extract authored displacement once for root-driven beats.
- Resolve root, sample pose, probe sole and toe against actual surfaces, adjust pelvis and leg IK, then update world matrices. Feed final contacts to materials, attached props, secondary motion and VFX. Use support distance, surface normal, contact phase and load. Apply separate entry and release thresholds to avoid chatter. Never derive impact solely from proximity in XZ.
- For grass, sample heel and toe independently. Convert contact points into the patch's local XZ using patch.worldToLocal on a copy. Use a rigid unit-scale patch oriented to the ground. Call grassPatch from scripts/performance.mjs once on root-pivoted blade nodes sharing that parent. Example in meters for one sole sample per tick —

```js
const grass = grassPatch(bladeNodes)
function updateGrass(dt, point, supported, load) {
  const p = patch.worldToLocal(point.clone())
  grass.step(dt, [{x:p.x, z:p.z, grounded:supported, load, radius:.115}])
}
```

Pass all active contacts together, load in [0,1]. Continue stepping with [] after release. Reset and replay from a known state when seeking. This local visual approximation bends at the root. For macro shots distribute curvature up segmented stems, keep roots pinned and check clearance under the sole. For crowds use a spatial grid or persistent GPU contact field. Layer wind on a separate transform and attenuate it under pressure. Verify no response to airborne feet, maximum compression under load, gradual recovery and no motion in untouched areas. Check hand grasp and release in prop-local space. Use a different response for hard stone, wet mud and water.

## Light, camera and VFX

- Compare neutral, final-lit and effects-off renders. Use controlled cel bands and authored normals. Protect eyelid, cheek and nose readability through head turns. Separate hair, fabric and metal by highlight shape. Anchor contact shadows under feet and props. Check silhouette and outline thickness in motion, band flicker, shadow acne and clipped highlights.
- Choose a camera purpose per beat. Establish geography, follow intent, then hold for the reaction. Animate a damped look target independent of pelvis bob, retain lead room and consistent eyelines. Ease starts and stops. Check lens distortion, horizon, axis crossings, foreground obstruction and unintended reversals. Reset tracking and motion history at cuts. Use a locked camera when it communicates better.
- Trigger dust, droplets and displaced leaves once at contact onset using material, impact speed and normal. Scale emission by impulse, keep resting pressure separate from impact, seed particles and let trails decay. Match depth occlusion, light and wind. Inspect before, on and after contact. No sparks on soft grass without a story cause. Avoid blur, shake or bloom that hides poor acting or contact.
