// Pass live Three.js objects after animation, IK and camera updates.
// One audit per continuous beat. The root follows actual character travel.
export function auditBeat({root, facing, camera, localForward, height, frames,
                           gait, screen, contacts = [], tolerance = .01}) {
  const valid = n => Number.isFinite(n) && n > 0;
  if (!valid(height) || !valid(tolerance) || !Number.isInteger(frames) || frames < 2 ||
      !['forward','backward','free'].includes(gait) ||
      !['left','right','free'].includes(screen) || !valid(localForward.length()))
    throw Error('Invalid motion contract');
  for (const c of contacts) {
    if (!c.marker || !Number.isInteger(c.start) || !Number.isInteger(c.end) ||
        c.start < 0 || c.end > frames || c.end - c.start < 2) throw Error('Invalid contact');
  }
  let count = 0, firstX, lastX, previous, distance = 0, worstSlip = 0;
  const issues = new Set(), anchors = new Map();
  const position = o => o.getWorldPosition(root.position.clone());
  function sample(i) {
    if (i !== count || i >= frames) throw Error('Expected consecutive local frames');
    camera.updateWorldMatrix(true,false);
    facing.updateWorldMatrix(true,false);
    const p = position(root);
    const projected = p.clone().project(camera);
    const dir = localForward.clone().transformDirection(facing.matrixWorld);
    if (![...p.toArray(), ...dir.toArray(), ...projected.toArray()].every(Number.isFinite))
      throw Error('Non-finite pose');
    if (screen !== 'free' && Math.abs(projected.z) > 1) issues.add('root outside camera depth');
    if (!count) firstX = projected.x;
    lastX = projected.x;
    if (previous && gait !== 'free') {
      const step = p.clone().sub(previous);
      step.y = dir.y = 0;
      const d = step.length();
      distance += d;
      if (d > height * 1e-5 && step.normalize().dot(dir.normalize()) *
          (gait === 'forward' ? 1 : -1) < .5) issues.add('travel/facing mismatch f' + i);
    }
    previous = p;
    for (const c of contacts) {
      if (i < c.start || i >= c.end) continue;
      const point = position(c.marker);
      if (c.surface) c.surface.worldToLocal(point);
      if (i === c.start) anchors.set(c, point.clone());
      const slip = point.distanceTo(anchors.get(c)) / height;
      if (!Number.isFinite(slip)) throw Error('Invalid foot position');
      worstSlip = Math.max(worstSlip, slip);
      if (slip > tolerance) issues.add('contact drift ' + c.marker.name + ' f' + i);
    }
    count++;
  }
  function finish() {
    if (count !== frames) throw Error('Incomplete samples');
    if (gait !== 'free' && distance < height * .001) issues.add('no measurable travel');
    const dx = lastX - firstX;
    if (screen !== 'free' && dx * (screen === 'right' ? 1 : -1) <= .001)
      issues.add('screen direction mismatch');
    return {frames:count, screenDelta:dx, maxSlipRatio:worstSlip,
            contacts:contacts.length, blockers:[...issues]};
  }
  return {sample, finish};
}
