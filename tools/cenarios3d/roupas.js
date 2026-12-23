// Acessorios vistos de lado, para o heroi que corre para a direita (na loja e de frente vale icones/<id>.png).
// O ponto que encosta no heroi fica anotado em SIDE (data/costumes.gd).
import { THREE, mat, gold, ball, tube, mesh, taper } from './kit.js';
import { I } from './icones.js';
const G = (...k) => { const g = new THREE.Group(); k.flat().forEach(c => g.add(c)); return g; };
const M = (c, o = {}) => mat(c, { clearcoat: .8, roughness: .28, ...o });
const turn = (id, x, y, s, ry) => { const g = I[id](), o = G(g); o.rotation.y = ry; o.scale.setScalar(s); o.position.set(x, y, 0); return o; };
const ex = (h, m, z) => mesh(new THREE.ExtrudeGeometry(h, { depth: .05, bevelSize: .04, bevelThickness: .04, bevelSegments: 5, curveSegments: 40 }), m, 0, 0, z);
// asa de penas: raiz embaixo a direita, abre para tras e para cima
function wing(c, c2, k, z, da) {
  const g = G();
  for (const [n, a0, a1, l0, l1, w, dz, col] of [[8, 1.75, 3.35, 2.15, 1.15, .30, 0, c], [6, 1.80, 3.1, 1.35, .80, .27, .16, c2]])
    for (let i = 0; i < n; i++) { const u = i / (n - 1), a = a0 + (a1 - a0) * u + da, l = (l0 + (l1 - l0) * u) * k, f = ball(.5, mat(col, { roughness: .65 }), Math.cos(a) * l * .55, Math.sin(a) * l * .55, z + dz + i * .025, l * 1.05, w * k, .14); f.rotation.z = a; g.add(f); }
  g.add(taper([[0, 0, z + .3], [-.12 * k, .5 * k, z + .32], [-.42 * k, 1.0 * k, z + .28]], [.13, .16, .06], mat('#fff0cc')));
  return g;
}
function fly(k, z, dark) {
  const c = dark ? ['#6a38b8', '#c9367a', '#3f93c4', '#c99a1e'] : ['#8a4fe0', '#ff4f98', '#5cc8ff', '#ffc928'], g = G();
  const up = s => { const h = new THREE.Shape(); h.moveTo(0, 0); h.bezierCurveTo(-.1 * s, 1.1 * s, -.9 * s, 2.0 * s, -1.65 * s, 1.75 * s); h.bezierCurveTo(-2.2 * s, 1.5 * s, -1.9 * s, .35 * s, 0, 0); return h; };
  const dn = s => { const h = new THREE.Shape(); h.moveTo(0, 0); h.bezierCurveTo(-1.0 * s, .25 * s, -1.75 * s, 0, -1.6 * s, -.55 * s); h.bezierCurveTo(-1.4 * s, -1.15 * s, -.5 * s, -1.0 * s, 0, 0); return h; };
  g.add(ex(dn(k), M(c[1]), z), ex(up(k), M(c[0]), z + .04), ex(dn(k * .66), M(c[3]), z + .1), ex(up(k * .66), M(c[2]), z + .14));
  if (!dark) g.add(ball(.13, M('#fff'), -1.45 * k, 1.42 * k, z + .2, 1, 1, .4), ball(.08, M('#fff'), -1.65 * k, 1.12 * k, z + .2, 1, 1, .4), ball(.09, M('#fff'), -1.3 * k, -.5 * k, z + .16, 1, 1, .4));
  return g;
}
const at = (g, x, y, r = 0) => { g.position.set(x, y, 0); g.rotation.z = r; return g; };
export const layers = {
  v_cape: { w: 300, h: 260, base: 0, build(s) {
    const g = new THREE.PlaneGeometry(1, 1, 80, 50), p = g.attributes.position;
    for (let i = 0; i < p.count; i++) { const u = .5 - p.getX(i), v = .5 - p.getY(i), wv = Math.sin(u * 8.5 - v * 1.6) * .10 * u;   // u: do pescoco ate a ponta; v: de cima ate embaixo
      const top = 2.32 - .10 * u - .55 * u * u + wv, bot = 2.02 - 1.95 * Math.pow(u, .62) + wv * 1.4; p.setXYZ(i, 2.72 - 2.5 * u * (1 - .30 * v), top + (bot - top) * v, Math.sin(v * 15 + u * 3) * .15 * (.25 + u) + Math.sin(u * 8.5) * .12); }
    g.computeVertexNormals(); s.add(mesh(g, M('#e8203c', { side: THREE.DoubleSide, roughness: .5 })));
    const edge = []; for (let i = 0; i <= 14; i++) { const v = i / 14, wv = Math.sin(8.5 - v * 1.6) * .10, top = 1.67 + wv, bot = .07 + wv * 1.4; edge.push([2.72 - 2.5 * (1 - .30 * v), top + (bot - top) * v, Math.sin(v * 15 + 3) * .19 + .1]); } s.add(tube(edge, .045, gold()));
    s.add(tube([[2.62, 2.36, .1], [2.74, 2.2, .24], [2.70, 2.0, .16]], .085, gold()));
  } },
  v_angel: { w: 300, h: 300, base: 0, build(s) { s.add(at(wing('#9fb6e8', '#b9c9f0', .92, -.9, -.22), 2.62, .72), at(wing('#cfe0ff', '#ffffff', 1.05, 0, 0), 2.62, .62)); } },
  v_butterfly: { w: 300, h: 350, base: 0, build(s) { s.add(at(fly(1.0, -.6, true), 2.62, 1.32, -.30), at(fly(1.12, 0, false), 2.62, 1.22)); } },
  v_jetpack: { w: 220, h: 260, base: 0, build(s) { s.add(turn('jetpack', 1.1, .15, 1.08, -.95)); } },
  v_backpack: { w: 220, h: 240, base: 0, build(s) { s.add(turn('backpack', 1.1, .12, 1.05, -.75)); } },
  v_shell: { w: 220, h: 260, base: 0, build(s) { s.add(turn('shell', 1.15, .15, 1.1, -.85)); } },
  v_glasses: { w: 220, h: 140, base: 0, build(s) { s.add(turn('glasses', 1.1, -.35, .95, 1.1)); } },
  v_heartglasses: { w: 220, h: 140, base: 0, build(s) { s.add(turn('heartglasses', 1.1, -.35, .95, 1.1), tube([[.55, .72, .5], [.3, .74, .2], [.05, .66, 0]], .05, M('#ff3f62'))); } },
  v_starglasses: { w: 220, h: 140, base: 0, build(s) { s.add(turn('starglasses', 1.1, -.35, .95, 1.1), tube([[.55, .72, .5], [.3, .74, .2], [.05, .66, 0]], .05, M('#ffc928'))); } },
  v_mustache: { w: 200, h: 120, base: 0, build(s) { s.add(turn('mustache', 1.0, -.45, .95, 1.1)); } },
};
