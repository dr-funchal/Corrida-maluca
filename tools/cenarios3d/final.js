import { THREE, C, rnd, pick, setSeed, mat, gold, glow, box, ball, cyl, lathe, torus, tube, group, at, tree, bush, foliage, mesh, taper } from './kit.js';
import { castle } from './reino.js';
import { FontLoader } from 'three/addons/loaders/FontLoader.js';
import { TextGeometry } from 'three/addons/geometries/TextGeometry.js';
const TAU = Math.PI * 2, font = await new FontLoader().loadAsync('https://cdn.jsdelivr.net/npm/three@0.180.0/examples/fonts/helvetiker_bold.typeface.json');
// letras gordas douradas com contorno roxo; ^ antes da letra poe acento circunflexo
function word(txt, size, cx, y, arc = 0) {
  const g = new THREE.Group(), G = mat('#ffc22e', { metalness: .35, roughness: .22, clearcoat: 1, envMapIntensity: .7 }), P = mat('#5a1f8f', { roughness: .5 }), L = []; let x = 0, hat = false;
  for (const ch of txt) { if (ch === '^') { hat = true; continue; } if (ch === ' ') { x += size * .42; continue; } const o = (d, b) => { const t = new TextGeometry(ch, { font, size, depth: d, curveSegments: 14, bevelEnabled: true, bevelSize: b, bevelThickness: b * .8, bevelSegments: 6 }); t.computeBoundingBox(); return t; }; const a = o(size * .22, size * .035), b = o(size * .1, size * .11), w = a.boundingBox.max.x - a.boundingBox.min.x, k = new THREE.Group(); k.add(mesh(a, G, -a.boundingBox.min.x - w / 2, 0, 0), mesh(b, P, -a.boundingBox.min.x - w / 2, 0, -size * .2)); if (hat) { for (const q of [-1, 1]) for (const [m, t, z] of [[G, .13, .1], [P, .27, -.14]]) { const e = box(size * (.34 + t * .3), size * t, size * .2, m, q * size * .13, size * 1.2, size * z, size * .04); e.rotation.z = -q * .55; k.add(e); } hat = false; } k.position.x = x + w / 2; x += w + size * .17; L.push(k); g.add(k); }
  x -= size * .17; L.forEach(k => { const u = (k.position.x - x / 2) / (x / 2 || 1); k.position.x -= x / 2; k.position.y = -arc * u * u; k.rotation.z = -arc * u * .5; }); g.position.set(cx, y, 0); return g;
}
export function trophy() {
  const g = new THREE.Group(), G = gold(), R = mat('#5b2a86', { clearcoat: 1, roughness: .2 }); g.add(box(1.0, .3, .8, R, 0, .15, 0, .06), box(.8, .14, .62, mat('#7a3fb0', { clearcoat: 1 }), 0, .37, 0, .04), box(.5, .16, .03, G, 0, .15, .41, .02));
  g.add(lathe([[0, .44], [.3, .44], [.32, .5], [.14, .62], [.09, .8], [.15, .88], [.09, .96], [.2, 1.08], [.5, 1.35], [.62, 1.75], [.65, 2.15], [.7, 2.2], [.7, 2.27], [.62, 2.27], [.58, 2.1], [0, 1.6]], G));
  for (const q of [-1, 1]) g.add(taper([[q * .6, 2.05, 0], [q * .95, 2.12, 0], [q * 1.08, 1.8, 0], [q * .85, 1.45, 0], [q * .47, 1.36, 0]], [.05, .065, .07, .065, .05], G, 40)); g.add(torus(.655, .03, G, 0, 2.02, 0).rotateX(Math.PI / 2));
  const st = new THREE.Shape(); for (let i = 0; i < 10; i++) { const a = i / 10 * TAU + Math.PI / 2, r = i % 2 ? .14 : .31; st[i ? 'lineTo' : 'moveTo'](Math.cos(a) * r, Math.sin(a) * r); } g.add(mesh(new THREE.ExtrudeGeometry(st, { depth: .08, bevelSize: .03, bevelThickness: .03, bevelSegments: 5 }), mat('#ff4f7a', { clearcoat: 1, roughness: .15 }), 0, 1.72, .56));
  for (let i = 0; i < 9; i++) { const a = i / 9 * TAU, c = pick(['#ff4f7a', '#4fc3ff', '#7fe06a']); g.add(ball(.05, mat(c, { clearcoat: 1, roughness: .1 }), Math.cos(a) * .665, 2.13, Math.sin(a) * .665)); } return g;
}
export const layers = {
  final_festa: { w: 1280, h: 720, base: 90, sky: { sun: '#ffe2c4', sunI: 1.9, sky: '#9aa0ff', groundC: '#7a4a90', hemi: .7, rim: '#ff8ad0', rimI: 1.4, exposure: 1 }, build(s) {
    setSeed(3); const c = castle(); at(c, 6.4, .55, -4, .88); s.add(c);
    const hill = mesh(new THREE.SphereGeometry(1, 60, 30), mat('#3f8f5a', { roughness: .9 }), 6.4, -.6, -5); hill.scale.set(9, 1.5, 1.6); s.add(hill);
    s.add(box(16, .3, 5, mat('#8a6fc0'), 6.4, -.17, -.6, .03)); for (let r = 0; r < 9; r++) for (let i = 0; i < 26; i++) s.add(box(.53, .06, .53, mat((i + r) % 2 ? '#f3e2ff' : '#c9a8ec', { roughness: .15, clearcoat: 1 }), -.55 + i * .555, 0, -2.6 + r * .555, .02)); s.add(box(16, 2, .3, mat('#6a4aa0'), 6.4, -1.15, 2.0, .04)); for (let i = 0; i < 20; i++) s.add(ball(.1, gold(), .1 + i * .67, -.35, 2.17, 1, 1, .5));
    s.add(box(1.7, .05, 5.0, mat('#d8203f', { roughness: .8 }), 6.4, .05, -.4, .02)); for (const x of [5.6, 7.2]) s.add(box(.08, .06, 5.0, gold(), x, .055, -.4, .02));
    const st = (x, h, w, col, n) => { s.add(box(w, h, 1.3, mat(col, { clearcoat: .7, roughness: .25 }), x, h / 2 + .03, -.2, .06), box(w + .08, .1, 1.38, gold(), x, h, -.2, .03)); const k = mesh(new THREE.CircleGeometry(.0, 3), gold()); s.add(k); for (let i = 0; i < 7; i++) s.add(ball(.035, glow('#fff0b0', 1.4), x - w / 2 + w * (i + .5) / 7, .12, .47)); };
    st(3.1, .4, 1.6, '#3fa8f0'); st(9.7, .4, 1.6, '#3fa8f0'); st(4.7, .75, 1.6, '#ff6fa8'); st(8.1, .75, 1.6, '#ff6fa8'); st(6.4, 1.2, 1.8, '#8a4fe0'); const sr = new THREE.Shape(); for (let i = 0; i < 10; i++) { const a = i / 10 * TAU + Math.PI / 2, r = i % 2 ? .14 : .32; sr[i ? 'lineTo' : 'moveTo'](Math.cos(a) * r, Math.sin(a) * r); } s.add(mesh(new THREE.ExtrudeGeometry(sr, { depth: .05, bevelSize: .025, bevelThickness: .025 }), gold(), 6.4, .58, .46));
    for (const q of [-1, 1]) for (const [d, z, k, col] of [[3.4, -2.9, 1.0, '#3f9f5a'], [4.6, -2.4, 1.2, '#e8679f'], [5.8, -2.6, 1.15, '#4fae58']]) { const x = 6.4 + q * d, t = tree(col, 1); at(t, x, 0, z, k); for (let i = 0; i < 24; i++) t.add(ball(.035, glow(pick(['#ffe27a', '#ff9ad0', '#8fe3ff']), 1.6), rnd(-.45, .45), rnd(.7, 1.45), rnd(.3, .42))); s.add(t); }
    for (const q of [-1, 1]) { const x = 6.4 + q * 5.6; s.add(cyl(.07, .1, 3.2, gold(), x, 1.6, -1.0), ball(.2, glow('#fff0b0', 1.4), x, 3.35, -1.0)); for (let j = 0; j < 2; j++) { const P = Array.from({ length: 13 }, (_, i) => { const u = i / 12; return [x - q * u * (2.6 + j * .5), 3.15 - j * .5 - Math.sin(u * Math.PI) * .5 + u * .35, -1.0 - u * 2.2]; }); s.add(tube(P, .012, mat('#fff'))); P.forEach((p, i) => { if (!i) return; const f = mesh(new THREE.ConeGeometry(.1, .24, 3), mat(['#ff4f7a', '#ffd23e', '#4fc3ff', '#7fe06a', '#b07aff'][i % 5]), p[0], p[1] - .14, p[2]); f.rotation.x = Math.PI; s.add(f); }); } }
    for (const x of [5.2, 7.6]) { const l = new THREE.PointLight('#ffd08a', 9, 6); l.position.set(x, 2.2, 1.8); s.add(l); }
  } },
  final_trofeu: { w: 260, h: 270, base: 16, build(s) { const g = trophy(); g.position.x = 1.3; g.scale.setScalar(1.02); s.add(g); } },
  final_venceu: { w: 1100, h: 210, base: 50, build(s) { s.add(word('VOC^E VENCEU!', .8, 5.5, .1, .16)); } },
  final_fim: { w: 760, h: 330, base: 50, build(s) { s.add(word('FIM', 2.1, 3.8, .15, .1)); } },
};
