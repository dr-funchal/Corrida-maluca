import { THREE, C, rnd, pick, setSeed, mat, gold, glow, box, ball, cyl, lathe, torus, tube, group, at, tree, bush, foliage, rock, wrap, mesh, taper, cloud } from './kit.js';
import { house, beastCastle } from './franca.js';
import { pagoda, panda, bamboo } from './china.js';
import { jaguar, kapok, palm } from './amazonia.js';
import { burger, softCone, donut } from './restaurante.js';
import { castle } from './reino.js';
const TAU = Math.PI * 2;
function island(r, top, dirt, seed) { setSeed(seed); const g = new THREE.Group(), geo = new THREE.SphereGeometry(1, 60, 40, 0, TAU, Math.PI * .5, Math.PI * .5), p = geo.attributes.position, col = []; for (let i = 0; i < p.count; i++) { const x = p.getX(i), y = p.getY(i), z = p.getZ(i), a = Math.atan2(z, x), q = 1 + .06 * Math.sin(a * 7 + y * 5) + .04 * Math.sin(a * 15 + y * 11), v = -y; p.setXYZ(i, x * q * r, -Math.pow(v, .8) * r * .62 * (1 + .1 * Math.sin(a * 5)), z * q * r * .5); const c = C(dirt).offsetHSL(0, 0, .07 * Math.sin(v * 22 + a * 2) - v * .1); col.push(c.r, c.g, c.b); } geo.setAttribute('color', new THREE.Float32BufferAttribute(col, 3)); geo.computeVertexNormals(); g.add(mesh(geo, mat('#fff', { vertexColors: true, roughness: .95, clearcoat: 0 }))); const t = cyl(r * 1.04, r * 1.05, .3, mat(top, { roughness: .9 }), 0, -.08, 0, 80); t.scale.z = .52; g.add(t); const im = new THREE.InstancedMesh(new THREE.ConeGeometry(.02, .11, 5), mat('#fff', { roughness: .8 }), 1500), d = new THREE.Object3D(); for (let i = 0; i < 1500; i++) { const a = rnd(0, TAU), q = i % 3 ? 1 : Math.sqrt(rnd()); d.position.set(Math.cos(a) * r * 1.03 * q, .1 - (q == 1 ? rnd(0, .06) : 0), Math.sin(a) * r * .53 * q); d.rotation.set(rnd(-.3, .3), 0, rnd(-.4, .4)); d.updateMatrix(); im.setMatrixAt(i, d.matrix); im.setColorAt(i, C(top).offsetHSL(rnd(-.02, .02), 0, rnd(-.08, .1))); } g.add(im); return g; }
const put = (g, o, x, y, z, s) => { at(o, x, y, z, s); g.add(o); };
// centros dos medalhoes na tela (px) -> mundo (100 px = 1); y do topo da ilha
const N = [[1.5, 2.0], [3.85, 3.2], [6.25, 2.0], [8.5, 3.2], [10.9, 2.0]];
export const layers = {
  ilhas: { w: 1280, h: 720, base: 0, sky: { sky: '#f3e2ff', groundC: '#9a78b8', sunI: 2.6, exposure: 1 }, build(s) {
    const I = N.map(([x, y], i) => { const g = island(i == 4 ? 1.55 : 1.15, ['#f2c98c', '#4fae48', '#8cc850', '#8fdc8c', '#a9c86a'][i], ['#a8643a', '#7a4c30', '#9a5a48', '#8d6a9e', '#7d7490'][i], i + 3); g.position.set(x, y - .22, 0); s.add(g); return g; });
    put(I[0], burger(.5), -.48, .06, -.3, .95); put(I[0], softCone(.85), .55, .06, -.3, 1); put(I[0], tree('#5fb04a', 1), -1.0, .06, 0, .42);
    put(I[1], kapok(2.2, '#2f9a4a', 4), -.35, .05, -.35, .62); put(I[1], palm(1.3), .85, .05, -.2, .8); put(I[1], jaguar(true), .52, .06, .05, .55);
    put(I[2], pagoda(4), -.3, .05, -.35, .55); put(I[2], panda(), .7, .06, 0, .52); put(I[2], bamboo(4, 1.2), .98, .05, -.35, .7);
    put(I[3], castle(), 0, .05, -.35, .42);
    put(I[4], beastCastle(), -.05, .05, -.4, .72); put(I[4], house({ w: 1, fl: 1, col: '#f2b84b' }), -1.12, .05, -.1, .45); put(I[4], tree('#4f9a55', 1), -.72, .05, 0, .4);
    const cs = ['#ff6f91', '#ffb04a', '#ffe76a', '#7fe09a', '#6fc4ff', '#a98bff']; for (let i = 0; i < 4; i++) { const [a, b] = N[i], [c, d] = N[i + 1], x0 = a + .62, x1 = c - .62; for (let k = 0; k < 6; k++) { const o = (k - 2.5) * .045; s.add(tube([[x0, b - .12 + o, -.55], [(x0 + x1) / 2, Math.max(b, d) + .42 + o, -.55], [x1, d - .12 + o, -.55]], .03, mat(cs[5 - k], { clearcoat: .8, emissive: cs[5 - k], emissiveIntensity: .15 }), 40)); } }
    for (const [x, y, k, i] of [[2.6, 1.0, .6, 1], [5.2, 4.9, .55, 2], [7.4, 1.0, .6, 3], [9.9, 5.4, .5, 4], [12.2, .8, .6, 5], [.5, 4.6, .5, 6]]) { setSeed(i * 9); const c = cloud(1); c.position.set(x, y, -2); c.scale.setScalar(k); s.add(c); }
  } },
};
