import { THREE, W, C, rnd, pick, setSeed, mat, gold, glow, box, ball, cyl, lathe, torus, tube, group, at, roof, flag, windowArch, tree, bush, foliage, rock, cloud, terrain, wrap, face, mesh, taper, sign, awning, person, spots } from './kit.js';
const TAU = Math.PI * 2, S = x => Math.sin(x / W * TAU);

function tower(r, h, rh, wall, roofC, flagC) {
  const g = new THREE.Group(), m = mat(wall, { roughness: .6 });
  g.add(lathe([[r * 1.16, 0], [r * 1.12, .08], [r, .16], [r * .97, h - .16], [r * 1.02, h - .13], [r * 1.22, h - .02], [r * 1.22, h + .05], [r * 1.05, h + .06]], m));
  g.add(torus(r * 1.03, .022, gold(), 0, .19, 0).rotateX(Math.PI / 2), torus(r * 1.21, .024, gold(), 0, h + .02, 0).rotateX(Math.PI / 2));
  g.add(roof(r * 1.3, rh, roofC, 0, h + .04, 0)); if (flagC) g.add(flag(0, h + rh + .02, 0, flagC, .85));
  const n = Math.floor(h / .62); for (let i = 0; i < n; i++) g.add(windowArch(r * .55, r * .95, 0, .36 + i * .6, r * .965, '#f6dfa6'));
  for (let i = 0; i < 26; i++) { const a = rnd(.1, 3.0), y = rnd(.2, h - .2); const b = box(.13, .055, .02, mat(C(wall).multiplyScalar(rnd(.86, .97))), Math.cos(a) * r * .985, y, Math.sin(a) * r * .985, .012); b.rotation.y = -a + Math.PI / 2; g.add(b); }
  return g;
}
export function castle() {
  setSeed(11); const g = new THREE.Group(), w = '#fbeef5', w2 = '#f6dcea', bl = '#3f63d8', pk = '#ee5f9d', add = (o, x, y, z) => { o.position.set(x, y, z); g.add(o); };
  g.add(box(3.3, .95, .8, mat(w2), 0, .47, .1, .05), box(1.5, 1.6, .9, mat(w), 0, .8, -.1, .05));
  for (let i = 0; i < 15; i++) if (Math.abs(i - 7) > 1) g.add(box(.13, .15, .16, mat(w2), -1.56 + i * .223, 1.02, .42, .025));
  g.add(box(3.36, .05, .06, gold(), 0, .88, .5, .02));
  add(tower(.27, 1.35, .85, w, pk, '#ffd23e'), -1.72, 0, .22); add(tower(.27, 1.35, .85, w, pk, '#ffd23e'), 1.72, 0, .22);
  add(tower(.3, 2.0, 1.05, w, bl, '#ff6fa8'), -.98, 0, -.05); add(tower(.3, 2.0, 1.05, w, bl, '#ff6fa8'), .98, 0, -.05);
  add(tower(.4, 2.75, 1.45, w, bl, '#ffd23e'), 0, 0, -.35);
  add(tower(.17, .75, .6, w2, pk), -.48, 1.55, .12); add(tower(.17, .75, .6, w2, pk), .48, 1.55, .12);
  // portao com arco dourado
  g.add(windowArch(.56, .82, 0, .02, .5, '#f0b93b', '#7a3f66')); for (let i = 0; i < 4; i++) g.add(cyl(.012, .012, .7, gold(), -.18 + i * .12, .36, .56));
  const rose = torus(.2, .035, gold(), 0, 1.28, .37); g.add(rose, mesh(new THREE.CircleGeometry(.19, 40), glow('#8fe3ff', .6), 0, 1.28, .37));
  for (let i = 0; i < 6; i++) { const a = i / 6 * TAU, q = box(.018, .19, .02, gold(), Math.cos(a) * .1, 1.28 + Math.sin(a) * .1, .385, .006); q.rotation.z = a - Math.PI / 2; g.add(q); }
  for (const x of [-1.3, -.62, .62, 1.3]) g.add(windowArch(.17, .32, x, .32, .5, '#f6dfa6'));
  for (const x of [-2.1, -1.35, -.6, .62, 1.4, 2.1]) { const b = bush(pick(['#4fae58', '#63bd5c', '#e8679f']), 1.15); b.position.set(x, 0, .72); g.add(b); }
  return g;
}
function balloon(a, b) {
  const g = new THREE.Group(), n = 12;
  for (let i = 0; i < n; i++) { const o = mesh(new THREE.SphereGeometry(.42, 10, 32, i / n * TAU, TAU / n, 0, Math.PI * .84), mat(i % 2 ? a : b, { roughness: .4, clearcoat: .6 })); o.scale.y = 1.16; g.add(o); }
  g.add(torus(.2, .025, gold(), 0, -.42, 0).rotateX(Math.PI / 2));
  for (const x of [-1, 1]) g.add(tube([[x * .19, -.42, .05], [x * .12, -.72, .05]], .008, mat('#7a5233')));
  g.add(lathe([[.0, -.94], [.11, -.94], [.14, -.74], [.15, -.72], [.12, -.72], [.1, -.9]], mat('#b9793f', { roughness: .9 }))); return g;
}
function carousel() {
  const g = new THREE.Group(), pk = '#f0649e', cr = '#fff3dc';
  g.add(cyl(.78, .84, .1, mat(pk), 0, .05, 0), torus(.79, .03, gold(), 0, .1, 0).rotateX(Math.PI / 2), cyl(.16, .18, .95, mat(cr), 0, .55, 0));
  for (let i = 0; i < 16; i++) { const o = mesh(new THREE.ConeGeometry(.9, .5, 6, 1, false, i / 16 * TAU, TAU / 16), mat(i % 2 ? pk : cr, { side: 2 }), 0, 1.3, 0); g.add(o); }
  g.add(cyl(.86, .86, .12, mat('#7cc7f5'), 0, 1.06, 0), torus(.87, .025, gold(), 0, 1.11, 0).rotateX(Math.PI / 2), ball(.07, gold(), 0, 1.58, 0));
  for (let i = 0; i < 18; i++) { const a = i / 18 * TAU; g.add(ball(.025, glow('#ffe58a', 1.3), Math.cos(a) * .88, 1.05, Math.sin(a) * .88)); }
  for (let i = 0; i < 6; i++) {
    const a = i / 6 * TAU + .35, x = Math.cos(a) * .58, z = Math.sin(a) * .58, y = .42 + .08 * (i % 2), h = new THREE.Group(), m = mat('#ffffff', { clearcoat: .8 }), k = mat(['#f0649e', '#7a6cf0', '#ffb13d'][i % 3]);
    g.add(cyl(.012, .012, .95, gold(), x, .55, z));
    h.add(ball(.1, m, 0, 0, 0, 1.45, .9, .75), ball(.055, m, .14, .12, 0, .8, 1.5, .8), ball(.055, m, .2, .2, 0, 1.4, .85, .8), ball(.05, k, -.02, .06, 0, 1.4, .8, 1.5), ball(.035, k, .09, .17, 0, .7, 2, .7), ball(.035, k, -.17, .0, 0, .8, 1.7, .8));
    for (const q of [-.08, .09]) h.add(tube([[q, -.05, .03], [q + .05, -.14, .03], [q + .01, -.19, .03]], .018, m)); h.position.set(x, y, z); h.rotation.y = -a + Math.PI / 2; g.add(h);
  }
  return g;
}
// balao com orelhinhas, topiaria, elefante voador, carruagem e fogos
const ears = (r, m, k = 1) => group(ball(r, m, 0, 0, 0), ball(r * .62, m, -r * .82, r * .86, 0, 1, 1, .55 * k + .2), ball(r * .62, m, r * .82, r * .86, 0, 1, 1, .55 * k + .2));
function earBalloons() { const g = new THREE.Group(); [[-.42, 1.75, '#ff4f6a'], [.0, 2.0, '#3f8ff0'], [.42, 1.72, '#ffc92e'], [-.2, 1.4, '#a06af0'], [.24, 1.36, '#38c08a']].forEach(([x, y, c], i) => { const b = ears(.17, mat(c, { clearcoat: 1, roughness: .1 })); b.position.set(x, y, i * .03); g.add(b, tube([[x, y - .17, i * .03], [x * .4, 1.0, .05], [.22, .72, .08]], .006, mat('#fff'), 14)); }); g.add(person({ skin: '#f0bd98', shirt: '#e8322a', pants: '#fff6e6', hair: '#5a3119', arms: [[-.24, .42], [.22, .7]], extra(q) { q.add(ears(.1, mat('#1d1a26'), .3)); q.children[q.children.length - 1].position.set(0, 1.0, -.03); q.children[q.children.length - 1].scale.set(1.15, 1, .8); q.add(ball(.02, mat('#ffd23e'), 0, .5, .13), ball(.02, mat('#ffd23e'), 0, .42, .14)); } })); return g; }
function topiary() { const g = foliage([[0, .55, 0, .3], [-.27, .86, 0, .19], [.27, .86, 0, .19]], '#3f9f45', .045, 210); return group(g, cyl(.05, .06, .3, mat('#7a4f33'), 0, .12, 0), lathe([[0, -.05], [.2, -.05], [.26, .12], [0, .12]], mat('#fff3dc')), torus(.25, .02, gold(), 0, .11, 0).rotateX(Math.PI / 2)); }
function elephant(c = '#9fb2d6') { const m = mat(c, { roughness: .6 }), p = mat('#ffb4c8'), g = group(ball(.3, m, .12, 0, 0, 1.2, .95, .9), ball(.23, m, -.28, .16, .06), taper([[-.42, .12, .16], [-.6, -.02, .2], [-.62, .16, .22]], [.08, .055, .04], m, 20)); for (const [q, z] of [[-1, -.16], [1, .2]]) { const e = ball(.34, m, -.12 + q * .06, .36, z, 1, .8, .1), i = ball(.26, p, -.12 + q * .06, .36, z + .025, 1, .8, .1); e.rotation.z = i.rotation.z = .5; g.add(e, i); } for (const x of [-.05, .12, .3]) g.add(taper([[x, -.16, .1], [x + .05, -.32, .12]], [.09, .075], m, 8)); g.add(ball(.05, mat('#fff', { clearcoat: 1 }), -.36, .22, .25), ball(.028, mat('#17131d', { clearcoat: 1 }), -.375, .22, .29), mesh(new THREE.ConeGeometry(.12, .24, 24), mat('#ffc92e'), -.24, .48, .04), ball(.04, mat('#ff4f6a'), -.24, .62, .04), ball(.2, mat('#e8426a'), .14, .22, .02, 1.1, .35, 1.1)); return g; }
function coach() { const g = new THREE.Group(), w = mat('#fff6ea', { clearcoat: 1, roughness: .15 }); for (let i = 0; i < 12; i++) { const a = i / 12 * TAU, o = ball(.42, mat('#ff9a3c', { clearcoat: .9, roughness: .2 }), Math.cos(a) * .24, .88, Math.sin(a) * .2, .5, 1.02, .5); g.add(o); } g.add(windowArch(.32, .46, 0, .66, .42, '#f2b233', '#ffe9b0')); for (const q of [-1, 1]) { for (const [r, x, z] of [[.27, q * .52, .3]]) { g.add(torus(r, .03, gold(), x, .28, z)); for (let k = 0; k < 4; k++) { const s = cyl(.012, .012, r * 2, gold(), x, .28, z); s.rotation.z = k * Math.PI / 4; g.add(s); } g.add(ball(.05, gold(), x, .28, z + .02)); } g.add(tube([[q * .2, .5, .2], [q * .6, .52, .22], [q * .78, .78, .22], [q * .66, .88, .22]], .024, gold())); } g.add(tube([[0, 1.3, 0], [.06, 1.45, 0], [.18, 1.48, 0]], .04, mat('#5d8f3c')), ball(.07, gold(), 0, 1.33, 0)); const h = new THREE.Group(); h.add(ball(.2, w, 0, .62, 0, 1.5, .9, .8), ball(.1, w, -.3, .84, 0, .9, 1.7, .8), ball(.1, w, -.42, 1.02, .02, 1.5, .85, .8), ball(.02, mat('#17131d'), -.44, 1.06, .1), taper([[-.24, 1.08, 0], [-.18, .86, 0], [-.14, .68, 0]], [.06, .07, .03], mat('#ffd9a0'), 14), taper([[.28, .7, 0], [.44, .6, 0], [.42, .32, 0]], [.05, .06, .015], mat('#ffd9a0'), 14), ball(.06, mat('#ff6fa8'), -.36, 1.2, 0, .6, 1.6, .6), box(.34, .12, .33, mat('#7a5cf0'), .02, .74, 0, .05)); for (const [x, y] of [[-.18, .1], [-.06, .02], [.18, .02], [.28, .02]]) h.add(taper([[x, .54, .06], [x - .03, .3, .08], [x, y + .03, .08]], [.06, .035, .035], w, 12)); h.position.set(-1.3, 0, .1); g.add(h, tube([[-1.0, .62, .22], [-.5, .5, .24]], .015, gold())); return g; }
function teacups() { const g = group(cyl(1.0, 1.05, .1, mat('#8f7af0', { clearcoat: .6 }), 0, .05, 0), torus(1.0, .025, gold(), 0, .1, 0).rotateX(Math.PI / 2)); [[-.55, .25, '#ff8fbd'], [.55, .25, '#7fd0ff'], [0, -.45, '#ffd06a'], [0, .55, '#9fe6b0']].forEach(([x, z, c]) => { const m = mat(c, { clearcoat: 1, roughness: .15 }), q = group(lathe([[0, 0], [.2, 0], [.34, .1], [.38, .34], [.36, .34], [.3, .14], [0, .1]], m), torus(.37, .014, gold(), 0, .34, 0).rotateX(Math.PI / 2), torus(.09, .025, m, .39, .2, 0)); for (let i = 0; i < 6; i++) { const a = i / 6 * TAU; q.add(ball(.035, mat('#fff'), Math.cos(a) * .355, .22, Math.sin(a) * .355, 1, 1, .5)); } q.position.set(x, .1, z); g.add(q); }); return g; }
function spark(c, R) { const g = new THREE.Group(), m = glow(c, .9); for (let i = 0; i < 26; i++) { const a = i / 26 * TAU, r = R * (i % 2 ? 1 : .72); g.add(taper([[Math.cos(a) * R * .22, Math.sin(a) * R * .22, 0], [Math.cos(a) * r, Math.sin(a) * r - r * .06, 0]], [.008, .016], m, 8, 8), ball(.032, m, Math.cos(a) * r, Math.sin(a) * r - r * .06, 0)); } return g; }
const hFar = (x, z) => .75 + .32 * S(x * 2 + 1) + .16 * S(x * 5 + 2) + (z + 4) * -.12, hMid = (x, z) => .42 + .2 * S(x * 3 + 2) + .09 * S(x * 7) - (z + 1.5) * .16 + .05 * Math.sin(z * 2 + 6 * S(x));

export const layers = {
  longe: { w: 1280, h: 620, base: 90, sky: { sky: '#e6dcff', groundC: '#b6a4e0', sunI: 2.3, exposure: 1.0 }, build(s) {
    s.add(terrain({ z0: -6, z1: -2, h: hFar, low: '#58b08a', high: '#a4dc8c', grass: 9000, blade: .06 }));
    wrap(s, castle, 6.3, .95, -3.6, .73, 0, 2.5);
    { const P = []; for (let i = 0; i <= 60; i++) { const a = Math.PI * (1.02 - .98 * i / 60); P.push([6.3 + Math.cos(a) * 2.45, 1.25 + Math.sin(a) * 3.0, -4.6]); } s.add(taper(P, [.004, .02, .035, .05], glow('#fff4b8', 1), 120, 10)); const e = P[60]; s.add(ball(.09, glow('#ffffff', 1.4), ...e)); setSeed(77); for (let i = 0; i < 60; i++) { const p = P[Math.floor(rnd(8, 60))]; s.add(ball(rnd(.012, .035), glow(pick(['#fff4b8', '#ffd86b', '#ffffff']), 1.2), p[0] + rnd(-.13, .13), p[1] + rnd(-.16, .1), -4.5)); } }
    wrap(s, () => spark('#ff5f97', .52), 3.6, 3.75, -5, .9); wrap(s, () => spark('#ffd23e', .4), 8.95, 3.85, -5, 1); wrap(s, () => spark('#5fd8ff', .36), 4.35, 2.75, -5, .75);
    wrap(s, () => elephant(), 9.7, 3.1, -2.5, .82); wrap(s, () => elephant('#c3a8dc'), .55, 3.55, -2.5, .7);
    setSeed(5); [[1.0, -3.4, .75, '#5fbd84'], [1.9, -4.2, .62, '#7fcf8f'], [2.7, -3.3, .8, '#f48dbd'], [3.5, -3.0, .6, '#5fbd84'], [9.2, -3.1, .66, '#f48dbd'], [10.0, -3.5, .85, '#5fbd84'], [11.1, -4.0, .66, '#7fcf8f'], [12.0, -3.2, .72, '#f48dbd']].forEach(([x, z, k, c]) => wrap(s, () => tree(c, 1), x, hFar(x, z) - .03, z, k));
    wrap(s, () => ears(.42, mat('#e8324a', { clearcoat: 1, roughness: .12 })), 2.2, 4.05, -3, 1); wrap(s, () => balloon('#6fb8ff', '#fff0b8'), 3.05, 3.2, -3, .62); wrap(s, () => balloon('#ffc04a', '#ff8a6b'), 11.0, 4.0, -3, .9); wrap(s, () => ears(.3, mat('#3f7ff0', { clearcoat: 1, roughness: .12 })), 12.05, 3.4, -3, 1);
  } },
  meio: { w: 1280, h: 400, base: 60, sky: { sky: '#e4e8ff', groundC: '#6f8f6a' }, build(s) {
    s.add(terrain({ z0: -3.2, z1: .6, h: hMid, low: '#2f8f45', high: '#84cf45', grass: 26000, blade: .085, flowers: ['#ff7fb4', '#ffffff', '#ffd84a', '#a98bff'], nflowers: 260 }));
    setSeed(9); [[.9, -1.5, .95, '#4bab53'], [4.2, -1.8, 1.0, '#f08abb'], [5.6, -1.2, .8, '#5cb857'], [8.9, -1.6, 1.0, '#4bab53'], [12.1, -1.3, .85, '#f08abb']].forEach(([x, z, k, c]) => wrap(s, () => tree(c, 1), x, hMid(x, z) - .04, z, k));
    wrap(s, carousel, 2.6, hMid(2.6, -1) - .03, -1, .95); wrap(s, teacups, 10.7, .46, -.75, .95); wrap(s, coach, 7.35, .42, -.45, 1.0, 0, 2.3); wrap(s, earBalloons, 4.35, .42, -.25, 1.0); wrap(s, topiary, 1.25, .44, -.25, 1.0); wrap(s, topiary, 9.15, .42, -.25, .9); wrap(s, topiary, 12.35, .46, -.3, .8);
    [[1.6, -.3, '#e9689f'], [3.7, -.4, '#4fae58'], [6.9, -.6, '#e9689f'], [7.5, -.3, '#5cb857'], [9.6, -.4, '#8a78ee'], [11.8, -.3, '#5cb857']].forEach(([x, z, c]) => wrap(s, () => bush(c), x, hMid(x, z) - .02, z, 1.1));
    [[6.3, -.2, .16], [4.7, -.1, .12], [8.2, -.2, .14]].forEach(([x, z, r]) => wrap(s, () => group(rock(r, '#a7a2bd', 0, 0, 0)), x, hMid(x, z), z));
  } },
  chao: { w: 1280, h: 160, base: 128, sky: { sky: '#f0e8ff', groundC: '#7a5c9a', tilt: .34 }, build(s) {
    setSeed(21); const g = new THREE.Group(), cols = ['#f3dfc4', '#ecd0b8', '#f7e7d2', '#e9c9c4', '#e2cde6'];
    g.add(box(W + 6, 3, 1.1, mat('#8d6a9e', { roughness: .95, clearcoat: 0 }), W / 2, -1.56, -.05, .04), box(W + 6, .06, 1.2, mat('#b48fae', { roughness: .9 }), W / 2, -.06, 0, .02));
    let x = 0; const P = []; for (let row = 0; row < 3; row++) { x = row * .17; while (x < W + row * .17 - .02) { let w = Math.min(rnd(.36, .56), W + row * .17 - x); if (W + row * .17 - x - w < .2) w = W + row * .17 - x; P.push([x, w, row, pick(cols), rnd(-.008, .012)]); x += w; } }
    for (const [px, w, row, c, dy] of P) for (const dx of [-W, 0, W]) { if (px + dx > W + .6 || px + dx < -.8) continue; g.add(box(w - .03, .13, .36, mat(c, { roughness: .6, clearcoat: .35 }), px + w / 2 + dx, -.035 + dy, -.42 + row * .39, .05)); }
    for (let i = 0; i < 46; i++) { const px = rnd(0, W), y = rnd(-1.2, -.3), r = rnd(.04, .1), c = pick(['#a583b6', '#7a588c', '#b795c4', '#9fd6f2']); for (const dx of [-W, 0, W]) g.add(rock(r, c, px + dx, y, .5)); }
    for (let i = 0; i < 26; i++) { const px = (i + rnd(0, .7)) / 26 * W, c = pick(['#4fae58', '#66c05a', '#58b567']); for (const dx of [-W, 0, W]) for (let k = 0; k < 7; k++) { const b = mesh(new THREE.ConeGeometry(.022, rnd(.12, .24), 5), mat(c), px + dx + (k - 3) * .035, -.02, .62); b.rotation.set(rnd(.2, .7), 0, -(k - 3) * .16); g.add(b); } }
    s.add(g);
  } },
  teacup: { w: 150, h: 130, base: 16, obj: 1, build(s) {
    const g = new THREE.Group(), m = mat('#ff8fbd', { clearcoat: 1, roughness: .22 });
    g.add(lathe([[0, .02], [.3, .02], [.46, .075], [.47, .095], [.3, .06], [0, .05]], mat('#fff2d8', { clearcoat: 1, roughness: .2 })), torus(.465, .012, gold(), 0, .09, 0).rotateX(Math.PI / 2));
    g.add(lathe([[0, .06], [.2, .06], [.2, .1], [.3, .19], [.375, .38], [.4, .6], [.41, .62], [.375, .61], [.35, .5], [0, .5]], m), torus(.392, .016, gold(), 0, .615, 0).rotateX(Math.PI / 2), mesh(new THREE.CircleGeometry(.36, 40), mat('#7a3d1c', { clearcoat: 1, roughness: .1 }), 0, .56, 0).rotateX(-Math.PI / 2));
    const h = torus(.14, .038, m, .42, .37, 0, Math.PI * 1.2); h.rotation.z = -Math.PI * .6; g.add(h); face(g, .38, .35, .12, .085, .065);
    for (const x of [-.24, .24]) g.add(ball(.04, mat('#ff5f97'), x, .28, .29, 1, .7, .4)); g.position.x = .72; s.add(g);
  } },
  hat: { w: 150, h: 150, base: 16, obj: 1, build(s) {
    const g = new THREE.Group(), m = mat('#4148cf', { roughness: .5, clearcoat: .4 });
    g.add(lathe([[0, .05], [.3, .05], [.48, .02], [.52, .05], [.48, .09], [.3, .12], [0, .12]], m));
    const N = 9; let px = 0; for (let i = 0; i < N; i++) { const t = i / N, r = .32 * Math.pow(1 - t, .9), r2 = .32 * Math.pow(1 - (i + 1) / N, .9) + .01; const o = cyl(r2, r, .125, m, px, .16 + i * .115, 0); px += .035 * t * 2; o.rotation.z = -.16 * t; g.add(o); }
    g.add(ball(.06, gold(), px + .02, 1.2, 0), cyl(.325, .335, .1, gold(), 0, .17, 0)); face(g, .47, .24, .1, .075, .055);
    for (const [x, y, z, r] of [[.17, .28, .28, .035], [-.2, .3, .26, .03], [.12, .78, .15, .03], [-.02, .7, .2, .024]]) g.add(ball(r, glow('#ffe26b', 1), x, y, z)); g.position.x = .75; s.add(g);
  } },
  pumpkin: { w: 150, h: 130, base: 16, obj: 1, build(s) {
    const g = new THREE.Group(), geo = new THREE.SphereGeometry(.42, 96, 48), p = geo.attributes.position;
    for (let i = 0; i < p.count; i++) { const x = p.getX(i), y = p.getY(i), z = p.getZ(i), a = Math.atan2(z, x), q = 1 - .1 * Math.pow(Math.abs(Math.cos(a * 5)), 6), f = .8 - .1 * Math.exp(-(x * x + z * z) * 40); p.setXYZ(i, x * q * 1.08, y * f, z * q); }
    geo.computeVertexNormals(); g.add(mesh(geo, mat('#ff8a1f', { clearcoat: .7, roughness: .35 }), 0, .33, 0), tube([[0, .62, 0], [.02, .74, 0], [.1, .82, 0]], .045, mat('#5d8f3c')), tube([[.06, .68, .05], [.24, .76, .1], [.3, .66, .14], [.4, .72, .12], [.36, .6, .16]], .013, mat('#6fb04a')));
    g.add(ball(.12, mat('#6fb04a'), -.13, .68, .08, 1.2, .3, .8)); face(g, .38, .36, .14, .09, .075); g.position.x = .75; s.add(g);
  } },
  lamp: { w: 160, h: 130, base: 16, obj: 1, build(s) {
    const g = group(lathe([[0, 0], [.2, 0], [.22, .04], [.08, .1], [.1, .15], [.33, .26], [.36, .36], [.24, .46], [0, .5]], gold()), lathe([[0, .47], [.17, .47], [.12, .56], [.04, .6], [0, .6]], gold()), ball(.05, mat('#e8324a', { clearcoat: 1 }), 0, .65, 0), taper([[-.26, .32, .02], [-.5, .36, .04], [-.62, .52, .04]], [.12, .075, .05], gold()));
    const h = torus(.15, .032, gold(), .34, .36, 0, Math.PI * 1.2); h.rotation.z = -Math.PI * .6; g.add(h); face(g, .33, .33, .11, .075, .06); const c = mat('#5fc8ff', { roughness: .4, emissive: '#2f8fff', emissiveIntensity: .35 });
    for (const [x, y, r] of [[-.62, .62, .06], [-.56, .74, .08], [-.64, .88, .09], [-.52, .98, .07]]) g.add(ball(r, c, x, y, .04)); for (let i = 0; i < 5; i++) g.add(ball(.018, glow('#fff4b8', 1.2), -.6 + .12 * Math.cos(i * 2), .85 + .15 * Math.sin(i * 2), .14)); g.position.x = .86; s.add(g);
  } },
  nuvem: { w: 220, h: 120, base: 45, build(s) { const c = cloud(1.15); c.position.set(1.1, .12, 0); s.add(c); } },
};
