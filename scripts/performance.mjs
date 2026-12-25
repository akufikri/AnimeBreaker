// Absolute-time curves for named Three.js morph targets. Own only mapped channels.
export function faceTrack(mesh, curves) {
  const weights = mesh.morphTargetInfluences
  const tracks = Object.entries(curves).map(([name, keys]) => {
    const index = mesh.morphTargetDictionary?.[name]
    if (!Number.isInteger(index) || index < 0 || index >= weights.length ||
        !keys.length || keys.some(([t, v], i) => !Number.isFinite(t) ||
          !Number.isFinite(v) || v < 0 || v > 1 || (i && t <= keys[i-1][0])))
      throw Error('Check morph or ordered [time, weight] keys for ' + name)
    return {index, keys}
  })
  return time => {
    if (!Number.isFinite(time)) throw Error('Invalid pose time')
    for (const {index, keys} of tracks) {
      const b = keys.findIndex(k => k[0] >= time)
      if (b <= 0) weights[index] = keys[b === 0 ? 0 : keys.length - 1][1]
      else {
        const [t0, a] = keys[b-1], [t1, z] = keys[b]
        const u = (time - t0) / (t1 - t0)
        weights[index] = a + (z - a) * u * u * (3 - 2*u)
      }
    }
  }
}

// For grass blades modeled upright along local Y, origin at the fixed root.
// Inputs come from resolved support contacts in the same rigid patch space.
export function grassPatch(blades, {press = .035, recover = .32, angle = 1.32} = {}) {
  if (![press, recover, angle].every(x => Number.isFinite(x) && x > 0) ||
      angle >= Math.PI/2) throw Error('Invalid grass settings')
  const items = blades.map(node => ({node, rest:node.quaternion.clone(), x:0, z:0}))
  const axis = blades[0]?.position.clone()
  const delta = blades[0]?.quaternion.clone()
  function reset() {
    for (const b of items) {
      b.x = b.z = 0
      b.node.quaternion.copy(b.rest)
    }
  }
  function step(dt, contacts) {
    if (!(dt > 0 && Number.isFinite(dt))) throw Error('Invalid tick')
    const active = contacts.filter(c => c.grounded && c.load > 0)
    for (const c of active) {
      if (![c.x,c.z,c.radius,c.load].every(Number.isFinite) || c.radius <= 0 ||
          c.load > 1) throw Error('Invalid support contact')
    }
    for (const b of items) {
      let strength = 0, x = 0, z = 0
      for (const c of active) {
        const dx = b.node.position.x - c.x, dz = b.node.position.z - c.z
        const d = Math.hypot(dx,dz), u = Math.max(0,1-d/c.radius)
        const s = c.load * u*u*(3-2*u)
        if (s <= strength) continue
        strength = s
        x = d > 1e-6 ? dx/d : 0
        z = d > 1e-6 ? dz/d : 1
      }
      const k = -Math.expm1(-dt / (strength ? press : recover))
      b.x += (strength*x - b.x)*k
      b.z += (strength*z - b.z)*k
      const lean = Math.hypot(b.x,b.z)
      b.node.quaternion.copy(b.rest)
      if (lean > 1e-6) {
        axis.set(b.z/lean,0,-b.x/lean)
        b.node.quaternion.premultiply(delta.setFromAxisAngle(axis,angle*lean))
      }
    }
  }
  return {step,reset}
}
