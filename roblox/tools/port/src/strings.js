// Kite lines, fishing lines, bow strings and balloon ribbons: short straight pieces laid end to end.
import { THREE, mat } from './core.js';
import { scene } from './stage.js';
const NS = 64, NQ = 8, V3 = THREE.Vector3, geo = new THREE.BoxGeometry(1, 1, 1), line = new THREE.InstancedMesh(geo, mat, NS * NQ);
for (let i = 0; i < NS * NQ; i++) line.setMatrixAt(i, new THREE.Matrix4().makeScale(0, 0, 0));
scene.add(line);
const m = new THREE.Matrix4(), q = new THREE.Quaternion(), a = new V3(), b = new V3(), d = new V3(), p = new V3(), s = new V3(), up = new V3(0, 1, 0), col = new THREE.Color(); let n = 0, was = 0;
export function strand(f, c, px, eye) { // f(u, out) gives a point for u in 0..1
  if (n >= NS) return; col.set(c); f(0, a);
  for (let k = 0; k < NQ; k++) { f((k + 1) / NQ, b); d.subVectors(b, a); const len = d.length(), i = n * NQ + k; p.addVectors(a, b).multiplyScalar(.5); const w = Math.max(.012, eye.distanceTo(p) * .0011 * px * 2); if (len > 1e-4) q.setFromUnitVectors(up, d.divideScalar(len)); line.setMatrixAt(i, m.compose(p, q, s.set(w, Math.max(len, .001) * 1.02, w))); line.setColorAt(i, col); a.copy(b); }
  n++;
}
export function endStrands() { for (let i = n * NQ; i < was * NQ; i++) line.setMatrixAt(i, m.makeScale(0, 0, 0)); was = n; n = 0; }
