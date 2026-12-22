// Pecas dos modos de jogo: voo livre, fuga do gigante e descida maluca (100 px = 1; x vai de 0 a w/100).
import { THREE, mat, gold, glow, box, ball, cyl, lathe, torus, tube, mesh, setSeed, rnd, cloud, foliage } from './kit.js';
import { palm } from './amazonia.js';
const TAU = Math.PI * 2, M = (c, o = {}) => mat(c, { clearcoat: .8, roughness: .28, ...o });
const G = (...k) => { const g = new THREE.Group(); k.flat().forEach(c => g.add(c)); return g; };
const on = (g, x, y, z = 0, s = 1) => { g.position.set(x, y, z); g.scale.setScalar(s); return g; };
const ex = (p, d, m, x = 0, y = 0, z = 0, b = .04) => mesh(new THREE.ExtrudeGeometry(new THREE.Shape(p.map(q => new THREE.Vector2(q[0], q[1]))), { depth: d, bevelSize: b, bevelThickness: b, bevelSegments: 5 }), m, x, y, z - d / 2);
const star = (R, r, d, m, x, y, z) => ex(Array.from({ length: 10 }, (_, i) => { const a = i / 10 * TAU + Math.PI / 2, q = i % 2 ? r : R; return [Math.cos(a) * q, Math.sin(a) * q]; }), d, m, x, y, z);
const eyes = (x, y, z, gap, r) => [-1, 1].flatMap(q => [ball(r, M('#ffffff'), x + q * gap, y, z, 1, 1.15, .6), ball(r * .55, M('#1c1430', { roughness: .05 }), x + q * gap, y - r * .1, z + r * .45, 1, 1.1, .6), box(r * 2.1, r * .5, r * .5, M('#3a3f63'), x + q * gap, y + r * 1.05, z + r * .4, .03)]);

function rocket() {
  const g = G(), b = lathe([[0, 1.15], [.1, 1.08], [.24, .82], [.33, .4], [.35, 0], [.33, -.4], [.24, -.75], [0, -.78]], M('#f4f6ff'));
  b.rotation.z = -Math.PI / 2; g.add(b);
  const n = lathe([[0, 1.18], [.11, 1.1], [.255, .81], [.27, .74], [0, .74]], M('#f0405a')); n.rotation.z = -Math.PI / 2; g.add(n);
  for (const x of [-.42, .38]) { const r = torus(.335, .045, gold(), x, 0, 0); r.rotation.y = Math.PI / 2; g.add(r); }
  const w = cyl(.17, .17, .1, glow('#7fd8ff', .5), .12, -.02, .32); w.rotation.x = Math.PI / 2; g.add(w, torus(.18, .04, gold(), .12, -.02, .36));
  g.add(ex([[-.35, 0], [-.95, .55], [-1.05, .5], [-.72, 0]], .08, M('#f0405a'), 0, .16, 0), ex([[-.35, 0], [-.95, -.5], [-1.05, -.45], [-.72, 0]], .08, M('#f0405a'), 0, -.16, 0), ex([[-.3, .1], [-.85, -.18], [-.95, -.1], [-.62, .16]], .08, M('#ff7f8f'), 0, -.05, .36));
  const noz = lathe([[.16, 0], [.24, -.2], [.2, -.2], [.12, 0]], M('#8a93b5', { metalness: .7 })); noz.rotation.z = -Math.PI / 2; noz.position.x = -.76; g.add(noz);
  g.add(ball(.3, M('#8a4f2a'), -.12, .32, 0, 1.25, .35, .8));
  return g;
}
function rider(c) {   // piloto de costas: macacao, capacete e cachecol na cor da pessoa
  const D = new THREE.Color(c).multiplyScalar(.6), g = G();
  g.add(ball(.42, M(c), .8, .52, 0, 1, 1.15, .75), ball(.14, M('#ffffff'), .8, .62, .3, 1, 1, .4));
  g.add(star(.13, .06, .03, gold(), .8, .62, .36));
  for (const q of [-1, 1]) g.add(tube([[.8 + q * .33, .78, 0], [.8 + q * .56, .58, -.05], [.8 + q * .58, .3, -.2]], .115, M(c)), ball(.14, M('#ffffff'), .8 + q * .58, .28, -.2));
  g.add(torus(.24, .09, M('#ffd23e'), .8, .98, 0)); g.children.at(-1).rotation.x = Math.PI / 2;
  g.add(ball(.44, M(c), .8, 1.34, 0, 1, .98, 1), ball(.445, M('#ffffff'), .8, 1.345, 0, .24, .985, 1.005), torus(.42, .045, M(D), .8, 1.18, 0)); g.children.at(-1).rotation.x = Math.PI / 2;
  g.add(tube([[.62, .95, .2], [.42, .84, .42], [.26, .98, .5]], .075, M('#ffd23e')));
  return g;
}
function pine(s) {
  const g = G(cyl(.13, .17, .5, mat('#7a4f33'), 0, .25, 0));
  for (let i = 0; i < 4; i++) { const r = .95 - i * .2, y = .45 + i * .55;
    g.add(mesh(new THREE.ConeGeometry(r, .95, 28), mat('#2f8a72'), 0, y + .47, 0), mesh(new THREE.ConeGeometry(r * .8, .72, 28), M('#f4fbff'), 0, y + .62, 0));
    for (let k = 0; k < 9; k++) { const a = k / 9 * TAU + i; g.add(ball(.13, M('#f4fbff'), Math.cos(a) * r * .86, y + .1, Math.sin(a) * r * .86, 1.2, .6, 1)); } }
  return on(g, 0, 0, 0, s);
}
const P = ['#3f86ff', '#e052c8', '#e0394a', '#3fc766'];
const pil = i => ({ build(s) { s.add(rider(P[i])); } });
export const layers = {
  foguete: { w: 250, h: 130, base: 0, build(s) { s.add(on(rocket(), 1.27, .62)); } },
  argola: { w: 130, h: 230, base: 0, build(s) { const r = G(torus(.98, .11, gold(), 0, 0, 0), torus(.98, .05, glow('#fff0a0', .9), 0, 0, .09)); r.scale.x = .5; r.position.set(.65, 1.15, 0); s.add(r); for (const a of [0, 1, 2, 3]) s.add(star(.13, .06, .05, glow('#ffe76a', .7), .65 + Math.cos(a * TAU / 4) * .49, 1.15 + Math.sin(a * TAU / 4) * .98, .16)); } },
  raio: { w: 190, h: 170, base: 0, build(s) {
    const K = '#5a6090', g = G([[0, 0, .42], [-.42, -.08, .32], [.44, -.06, .34], [-.2, .24, .34], [.24, .22, .32], [-.68, -.16, .19], [.7, -.14, .2]].map(([x, y, r]) => ball(r, M(K, { roughness: .6, clearcoat: .1 }), .95 + x, 1.12 + y, 0)));
    s.add(g, ...eyes(.93, 1.15, .4, .17, .11), tube([[.8, .92, .43], [.93, .98, .46], [1.06, .92, .43]], .03, M('#1c1430')));
    for (const [x, k] of [[.62, .8], [1.2, 1]]) s.add(ex([[.08, .42], [-.17, .02], [-.02, .02], [-.12, -.36], [.2, .1], [.04, .1], [.2, .42]].map(q => [q[0] * k, q[1] * k]), .07, glow('#ffd83a', .8), x, .5, .1, .025));
  } },
  bolaneve: { w: 400, h: 400, base: 0, build(s) {
    setSeed(7); s.add(ball(1.75, M('#eef6ff', { roughness: .75, clearcoat: .1 }), 2, 2, 0));
    for (let i = 0; i < 90; i++) { const a = rnd(0, TAU), u = rnd(-1, 1), q = Math.sqrt(1 - u * u); s.add(ball(rnd(.14, .34), mat('#ffffff', { roughness: .8 }), 2 + Math.cos(a) * q * 1.62, 2 + u * 1.62, Math.abs(Math.sin(a) * q) * 1.62)); }
    for (let i = 0; i < 9; i++) { const a = i / 9 * TAU, r = rnd(.6, 1.5), x = 2 + Math.cos(a) * r, y = 2 + Math.sin(a) * r, z = Math.sqrt(3.2 - r * r) + .05; s.add(tube([[x, y, z - .2], [x + rnd(-.25, .25), y + rnd(-.25, .25), z + .15]], .05, mat('#7a4f33')), ball(.09, M(['#e8283c', '#3fa56a', '#ffb52e'][i % 3]), x + .1, y - .1, z + .1)); }
    s.add(...eyes(2, 2.25, 1.72, .5, .3), ball(.42, M('#5a2038'), 2, 1.35, 1.55, 1.5, .8, .5)); for (const x of [-.32, 0, .32]) s.add(box(.22, .24, .12, M('#ffffff'), 2 + x, 1.6, 1.82, .05));
  } },
  portao: { w: 320, h: 460, base: 0, build(s) {
    const T = mat('#8f86b8', { roughness: .8 }), D = mat('#6f669c', { roughness: .85 });
    for (const x of [.36, 2.84]) { for (let i = 0; i < 9; i++) s.add(box(.62, .38, .62, i % 2 ? T : D, x, .2 + i * .39, 0, .07)); s.add(mesh(new THREE.ConeGeometry(.5, .7, 24), M('#f0405a'), x, 3.98, 0), ball(.1, gold(), x, 4.38, 0)); }
    s.add(box(2.0, .55, .6, T, 1.6, 3.3, 0, .07)); for (let i = 0; i < 4; i++) s.add(box(.32, .3, .6, D, .85 + i * .5, 3.72, 0, .06)); s.add(star(.24, .11, .08, gold(), 1.6, 3.3, .36));
  } },
  grade: { w: 210, h: 320, base: 0, build(s) { const A = M('#c98a3a', { metalness: .5 }); for (let i = 0; i < 5; i++) { s.add(cyl(.06, .06, 2.9, A, .17 + i * .44, 1.7, 0)); const c = mesh(new THREE.ConeGeometry(.1, .26, 14), A, .17 + i * .44, .13, 0); c.rotation.x = Math.PI; s.add(c); } for (const y of [.55, 1.3, 2.05, 2.8]) s.add(box(2.0, .15, .14, A, 1.05, y, 0, .04)); } },
  piloto_0: { w: 160, h: 190, base: 0, ...pil(0) },
  piloto_1: { w: 160, h: 190, base: 0, ...pil(1) },
  piloto_2: { w: 160, h: 190, base: 0, ...pil(2) },
  piloto_3: { w: 160, h: 190, base: 0, ...pil(3) },
  tras_treno: { w: 240, h: 130, base: 0, build(s) {
    s.add(box(1.7, .62, .14, M('#d83a4c'), 1.2, .72, 0, .12), box(1.4, .36, .06, M('#ffd23e'), 1.2, .72, .08, .08), star(.15, .07, .04, M('#ffffff'), 1.2, .72, .14));
    for (const q of [-1, 1]) s.add(tube([[1.2 + q * .78, .5, -.2], [1.2 + q * .84, .2, .1], [1.2 + q * .84, .1, .45]], .08, gold()), box(.16, .1, 1.0, gold(), 1.2 + q * .84, .09, 0, .04), ball(.12, gold(), 1.2 + q * .8, 1.06, 0));
  } },
  tras_boia: { w: 260, h: 130, base: 0, build(s) { for (let i = 0; i < 12; i++) { const a = torus(.8, .32, M(i % 2 ? '#ffffff' : '#ff7a3c'), 1.3, .48, 0, TAU / 12 + .01); a.rotation.set(Math.PI / 2 - .12, 0, i / 12 * TAU, 'XYZ'); s.add(a); } } },
  tras_nuvem: { w: 280, h: 140, base: 0, build(s) { setSeed(4); for (let i = 0; i < 26; i++) { const a = i / 26 * TAU; s.add(ball(rnd(.26, .38), M('#ffffff', { roughness: .7, clearcoat: .1 }), 1.4 + Math.cos(a) * .85, .52 + rnd(-.1, .12), Math.sin(a) * .5)); } s.add(star(.2, .09, .06, gold(), 1.4, .56, .9)); } },
  rampa: { w: 300, h: 120, base: 0, build(s) { s.add(ex([[.1, 0], [2.9, 0], [2.55, .85], [.45, .85]], .3, M('#ff8a2a'), 0, .08, 0)); for (let i = 0; i < 2; i++) s.add(ex([[-.42, -.1], [0, .16], [.42, -.1], [.42, .08], [0, .34], [-.42, .08]], .06, glow('#fff3a0', .5), 1.5, .26 + i * .3, .24, .015)); } },
  lado_neve: { w: 220, h: 310, base: 6, build(s) { const p = pine(1.05); p.position.set(1.1, 0, 0); s.add(p); } },
  lado_rio: { w: 300, h: 330, base: 6, build(s) { const p = palm(2.0); p.position.set(1.5, 0, 0); s.add(p); const b = foliage([[0, .2, 0, .34], [-.4, .13, 0, .24], [.42, .14, 0, .26]], '#3fae58', .07, 110); b.position.set(1.5, 0, .4); s.add(b); } },
  lado_ceu: { w: 260, h: 260, base: 0, build(s) { setSeed(3); const c = cloud(1.15, '#fff2fb'); c.position.set(1.3, .5, 0); s.add(c, star(.55, .26, .16, glow('#ffd83a', .45), 1.3, 1.6, 0), cyl(.05, .05, .7, gold(), 1.3, .85, -.05)); } },
};
