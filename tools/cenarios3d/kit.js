// Pecas 3D reutilizaveis para os cenarios (three.js). 1 unidade = 100 pixels do jogo.
import * as THREE from 'three';
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';
export { THREE, RoundedBoxGeometry };
export const W = 12.8;
let seed = 7;
export const setSeed = s => { seed = s; };
export const rnd = (a = 0, b = 1) => { seed = (seed * 16807) % 2147483647; return a + (b - a) * (seed / 2147483647); };
export const pick = a => a[Math.floor(rnd(0, a.length * 0.9999))];
export const C = c => new THREE.Color(c);

export function mat(color, o = {}) {
  return new THREE.MeshPhysicalMaterial({ color, roughness: 0.55, metalness: 0, clearcoat: 0.25, clearcoatRoughness: 0.4, envMapIntensity: 0.22, ...o });
}
export const gold = () => mat('#f2b233', { metalness: 0.75, roughness: 0.28, envMapIntensity: 1.1 });
export const glow = (c, k = 1.6) => new THREE.MeshStandardMaterial({ color: c, emissive: c, emissiveIntensity: k, roughness: 0.4 });

export function mesh(geo, m, x = 0, y = 0, z = 0) {
  const o = new THREE.Mesh(geo, m); o.position.set(x, y, z); o.castShadow = o.receiveShadow = true; return o;
}
export const box = (w, h, d, m, x, y, z, r = 0.03) => mesh(new RoundedBoxGeometry(w, h, d, 4, Math.min(r, w / 2.01, h / 2.01, d / 2.01)), m, x, y, z);
export const ball = (r, m, x, y, z, sx = 1, sy = 1, sz = 1) => { const o = mesh(new THREE.SphereGeometry(r, 40, 28), m, x, y, z); o.scale.set(sx, sy, sz); return o; };
export const cyl = (a, b, h, m, x, y, z, n = 40) => mesh(new THREE.CylinderGeometry(a, b, h, n), m, x, y, z);
export const lathe = (pts, m, x = 0, y = 0, z = 0, n = 48) => mesh(new THREE.LatheGeometry(pts.map(p => new THREE.Vector2(p[0], p[1])), n), m, x, y, z);
export const torus = (R, r, m, x, y, z, arc = Math.PI * 2) => mesh(new THREE.TorusGeometry(R, r, 18, 60, arc), m, x, y, z);
export function tube(pts, r, m, seg = 40) {
  return mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts.map(p => new THREE.Vector3(...p))), seg, r, 14), m);
}
export function group(...k) { const g = new THREE.Group(); k.forEach(c => g.add(c)); return g; }
export function at(o, x, y, z, s = 1, ry = 0) { o.position.set(x, y, z); o.scale.setScalar(s); o.rotation.y = ry; return o; }

// telhado conico com barriga e fileiras de telhas
export function roof(r, h, color, x, y, z) {
  const g = new THREE.Group(), rows = Math.max(5, Math.round(h * 9));
  const prof = t => r * Math.pow(1 - t, 1.18) + 0.012;
  g.add(lathe(Array.from({ length: 24 }, (_, i) => [prof(i / 23) * 0.96, h * i / 23]), mat(C(color).multiplyScalar(0.75))));
  const tile = new THREE.SphereGeometry(1, 10, 8), n = [];
  for (let j = 0; j < rows; j++) {
    const t = j / rows, R = prof(t), c = Math.max(6, Math.round(R * 2 * Math.PI / 0.085));
    for (let i = 0; i < c; i++) n.push([(i + (j % 2) * 0.5) / c * Math.PI * 2, R, h * t, Math.PI * 2 * R / c]);
  }
  const im = new THREE.InstancedMesh(tile, mat('#ffffff', { roughness: 0.4, clearcoat: 0.5 }), n.length), d = new THREE.Object3D();
  n.forEach(([a, R, yy, w], i) => {
    d.position.set(Math.cos(a) * R, yy + 0.03, Math.sin(a) * R); d.rotation.set(0, -a + Math.PI / 2, 0); d.rotateX(0.35);
    d.scale.set(w * 0.62, h / rows * 0.95, 0.022); d.updateMatrix(); im.setMatrixAt(i, d.matrix);
    im.setColorAt(i, C(color).offsetHSL(rnd(-0.012, 0.012), 0, rnd(-0.05, 0.06)));
  });
  im.castShadow = im.receiveShadow = true; g.add(im);
  g.add(ball(0.035, gold(), 0, h + 0.02, 0)); g.position.set(x, y, z); return g;
}
export function flag(x, y, z, color, s = 1) {
  const g = group(cyl(0.012, 0.012, 0.42, gold(), 0, 0.2, 0));
  const sh = new THREE.Shape(); sh.moveTo(0, 0); sh.quadraticCurveTo(0.12, 0.06, 0.3, -0.07); sh.quadraticCurveTo(0.12, -0.1, 0, -0.17);
  const f = mesh(new THREE.ExtrudeGeometry(sh, { depth: 0.012, bevelSize: 0.004, bevelThickness: 0.004 }), mat(color, { side: 2 }), 0, 0.39, 0); g.add(f);
  return at(g, x, y, z, s);
}
export function windowArch(w, h, x, y, z, frame, light = '#ffd36b') {
  const s = (a, b) => { const q = new THREE.Shape(); q.moveTo(-a, 0); q.lineTo(-a, b - a); q.absarc(0, b - a, a, Math.PI, 0, true); q.lineTo(a, 0); q.closePath(); return q; };
  const g = group(mesh(new THREE.ExtrudeGeometry(s(w / 2 + 0.03, h + 0.03), { depth: 0.03, bevelSize: 0.008, bevelThickness: 0.008, bevelSegments: 2 }), mat(frame), 0, -0.02, 0),
    mesh(new THREE.ExtrudeGeometry(s(w / 2, h), { depth: 0.04, bevelEnabled: false }), glow(light, 0.75), 0, 0, 0.006));
  g.add(box(0.012, h, 0.012, mat(frame), 0, h / 2, 0.055, 0.004), box(w, 0.012, 0.012, mat(frame), 0, h * 0.5, 0.055, 0.004));
  g.position.set(x, y, z); return g;
}

const noise = (x, y, z) => Math.sin(x * 3.1 + y * 1.7) * Math.sin(y * 2.9 + z * 2.3) * Math.sin(z * 3.3 + x * 1.9);
// copa: volume + centenas de folhas orientadas para fora
export function foliage(blobs, color, leaf = 0.075, density = 95) {
  const g = new THREE.Group(), base = C(color), L = [];
  const core = mat(base.clone().multiplyScalar(0.42), { roughness: 0.95, clearcoat: 0 });
  let lo = 1e9, hi = -1e9; blobs.forEach(b => { lo = Math.min(lo, b[1] - b[3]); hi = Math.max(hi, b[1] + b[3]); });
  for (const [x, y, z, r] of blobs) {
    g.add(ball(r * 0.93, core, x, y, z));
    const n = Math.round(density * r * r * 12);
    for (let i = 0; i < n; i++) {
      const u = rnd(-1, 1), a = rnd(0, 6.283), q = Math.sqrt(1 - u * u), v = new THREE.Vector3(q * Math.cos(a), u, q * Math.sin(a));
      if (v.z < -0.45) continue;
      L.push([x + v.x * r, y + v.y * r, z + v.z * r, v]);
    }
  }
  const geo = new THREE.SphereGeometry(1, 7, 5), im = new THREE.InstancedMesh(geo, mat('#fff', { roughness: 0.6, clearcoat: 0.15 }), L.length), d = new THREE.Object3D();
  L.forEach(([x, y, z, v], i) => {
    d.position.set(x, y, z); d.lookAt(x + v.x + rnd(-0.5, 0.5), y + v.y + rnd(-0.2, 0.7), z + v.z + rnd(-0.4, 0.4));
    const s = leaf * rnd(0.7, 1.25); d.scale.set(s * 0.62, s, s * 0.28); d.updateMatrix(); im.setMatrixAt(i, d.matrix);
    im.setColorAt(i, base.clone().offsetHSL(rnd(-0.025, 0.025), rnd(-0.04, 0.04), -0.10 + 0.17 * (y - lo) / (hi - lo) + rnd(-0.03, 0.05)));
  });
  im.castShadow = im.receiveShadow = true; g.add(im); return g;
}
export function tree(color, s = 1, trunk = '#7a4f33') {
  const t = lathe([[0.17, 0], [0.1, 0.12], [0.075, 0.45], [0.09, 0.85], [0.02, 0.95]], mat(trunk, { roughness: 0.9, clearcoat: 0 }));
  const f = foliage([[0, 1.18, 0, 0.42], [-0.34, 0.98, 0.06, 0.3], [0.35, 1.0, 0.04, 0.31], [0.1, 1.5, -0.02, 0.27], [-0.12, 0.95, 0.24, 0.26]], color);
  const g = group(t, f); g.scale.setScalar(s); return g;
}
export const bush = (color, s = 1) => { const g = foliage([[0, 0.14, 0, 0.22], [-0.2, 0.09, 0.04, 0.16], [0.21, 0.1, 0.03, 0.17]], color, 0.055, 130); g.scale.setScalar(s); return g; };

export function rock(r, color, x, y, z) {
  const geo = new THREE.IcosahedronGeometry(r, 12), p = geo.attributes.position, k = rnd(0, 50);
  for (let i = 0; i < p.count; i++) {
    const v = new THREE.Vector3().fromBufferAttribute(p, i), n = v.clone().normalize();
    const q = 1 + 0.16 * noise(n.x * 1.1 + k, n.y * 1.3, n.z) + 0.05 * noise(n.x * 3 + k, n.y * 3, n.z * 3);
    p.setXYZ(i, v.x * q * 1.15, v.y * q * 0.8, v.z * q);
  }
  geo.computeVertexNormals(); return mesh(geo, mat(color, { roughness: 0.8, clearcoat: 0.05 }), x, y, z);
}
export function cloud(s = 1, tint = '#ffffff') {
  const g = new THREE.Group(), m = mat(tint, { roughness: 1, clearcoat: 0, emissive: tint, emissiveIntensity: 0.22 });
  [[0, 0, 0, .34], [-.38, -.08, .02, .25], [.4, -.07, .02, .27], [.16, .17, -.05, .27], [-.17, .14, -.04, .23], [.68, -.15, 0, .16], [-.64, -.15, 0, .15]].forEach(b => { const o = ball(b[3], m, b[0], b[1], b[2]); o.castShadow = false; g.add(o); });
  g.scale.set(s, s * 0.9, s); return g;
}

// terreno periodico em x: h(x,z) com cor por altura, capim e flores
export function terrain({ z0, z1, h, low, high, grass = 0, blade = 0.07, flowers = [], nflowers = 0, nx = 300, nz = 60, skirt = -3 }) {
  const g = new THREE.Group(), geo = new THREE.PlaneGeometry(W + 4, 1, nx, nz + 1), p = geo.attributes.position, col = [];
  for (let j = 0; j <= nz + 1; j++) for (let i = 0; i <= nx; i++) {
    const k = j * (nx + 1) + i, x = -2 + (W + 4) * i / nx, t = Math.min(j, nz) / nz, z = z0 + (z1 - z0) * t;
    const y = j > nz ? skirt : h(x, z); p.setXYZ(k, x, y, z);
    const c = C(low).lerp(C(high), Math.min(1, Math.max(0, 0.5 + 0.5 * noise(Math.sin(x / W * 6.283) * 2, z * 1.4, Math.cos(x / W * 6.283) * 2) + (h(x, z) - h(x, z1)) * 0.12)));
    col.push(c.r, c.g, c.b);
  }
  geo.setAttribute('color', new THREE.Float32BufferAttribute(col, 3)); geo.computeVertexNormals();
  g.add(mesh(geo, mat('#fff', { vertexColors: true, roughness: 0.95, clearcoat: 0, side: 2 })));
  if (grass) {
    const b = new THREE.ConeGeometry(0.3, 1, 4); b.translate(0, 0.5, 0);
    const im = new THREE.InstancedMesh(b, mat('#fff', { roughness: 0.8, clearcoat: 0 }), grass * 3), d = new THREE.Object3D(); let n = 0;
    for (let i = 0; i < grass; i++) {
      const x = rnd(0, W), z = rnd(z0, z1), s = blade * rnd(0.6, 1.4), c = C(low).lerp(C(high), rnd(0.2, 1.15)).offsetHSL(rnd(-0.02, 0.02), 0, rnd(-0.02, 0.05)), r = [rnd(-.45, .45), rnd(0, 6), rnd(-.45, .45)];
      for (const dx of [-W, 0, W]) { if (x + dx < -1 || x + dx > W + 1) continue; d.position.set(x + dx, h(x, z) - 0.01, z); d.rotation.set(...r); d.scale.set(s * 0.42, s, s * 0.42); d.updateMatrix(); im.setMatrixAt(n, d.matrix); im.setColorAt(n++, c); }
    }
    im.count = n; im.receiveShadow = true; g.add(im);
  }
  if (nflowers) {
    const im = new THREE.InstancedMesh(new THREE.SphereGeometry(1, 12, 8), mat('#fff', { roughness: 0.5 }), nflowers * 18), d = new THREE.Object3D(); let n = 0;
    for (let i = 0; i < nflowers; i++) {
      const x = rnd(0, W), z = rnd(z0 + (z1 - z0) * 0.3, z1), s = rnd(0.02, 0.034), c = C(pick(flowers)), y = h(x, z) + blade * 0.9;
      for (const dx of [-W, 0, W]) { if (x + dx < -1 || x + dx > W + 1) continue;
        for (let k = 0; k < 6; k++) { const a = k / 5 * 6.283, c2 = k == 5; d.position.set(x + dx + (c2 ? 0 : Math.cos(a) * s * 1.1), y + (c2 ? 0 : Math.sin(a) * s * 1.1), z + (c2 ? s * .6 : 0)); d.rotation.set(0, 0, 0); d.scale.setScalar(s * (c2 ? .7 : .8)); d.updateMatrix(); im.setMatrixAt(n, d.matrix); im.setColorAt(n++, c2 ? C('#ffd84a') : c); } }
    }
    im.count = n; g.add(im);
  }
  return g;
}
// coloca o objeto e as copias que atravessam a emenda da faixa
export function wrap(scene, make, x, y, z, s = 1, ry = 0, m = 1.9) { for (const dx of [-W, 0, W]) { if (x + dx < -m || x + dx > W + m) continue; const o = make(); at(o, x + dx, y, z, s, ry); scene.add(o); } }

// carinha dos obstaculos (mesmo jeito dos olhos do jogo, em 3D)
export function face(g, y, z, gap = 0.12, r = 0.075, smileR = 0.07) {
  for (const s of [-1, 1]) { g.add(ball(r, mat('#ffffff', { clearcoat: 1, roughness: .2 }), s * gap, y, z, 1, 1.12, .55), ball(r * .56, mat('#1b1626', { clearcoat: 1, roughness: .1 }), s * gap - r * .12, y, z + r * .42, 1, 1.1, .5), ball(r * .2, glow('#ffffff', 1), s * gap + r * .1, y + r * .3, z + r * .72)); }
  const m = torus(smileR, 0.014, mat('#4a1c24'), 0, y - r * 1.1, z + 0.03, Math.PI); m.rotation.z = Math.PI; g.add(m);
}

export function stage(w, h, { sun = '#fff0d2', sunI = 2.7, sky = '#cfe0ff', groundC = '#8a7aa8', hemi = 0.75, rim = '#ffb4e6', rimI = 0.7, tilt = 0.2, baseline = 100, exposure = 0.95 } = {}) {
  const r = new THREE.WebGLRenderer({ antialias: true, alpha: true, preserveDrawingBuffer: true });
  r.setPixelRatio(2); r.setSize(w, h); r.setClearColor(0, 0); r.shadowMap.enabled = true; r.shadowMap.type = THREE.PCFSoftShadowMap;
  r.toneMapping = THREE.NeutralToneMapping; r.toneMappingExposure = exposure; document.body.appendChild(r.domElement);
  const s = new THREE.Scene(); s.environment = new THREE.PMREMGenerator(r).fromScene(new RoomEnvironment(), 0.04).texture;
  s.add(new THREE.HemisphereLight(sky, groundC, hemi));
  const d = new THREE.DirectionalLight(sun, sunI), cx = w / 200; d.position.set(cx - 5, 9, 8); d.target.position.set(cx, 0.8, 0); d.castShadow = true;
  Object.assign(d.shadow.camera, { left: -9, right: 9, top: 7, bottom: -7, near: 1, far: 30 }); d.shadow.mapSize.set(4096, 4096); d.shadow.bias = -0.0006; d.shadow.normalBias = 0.02; d.shadow.radius = 5;
  s.add(d, d.target); const k = new THREE.DirectionalLight(rim, rimI); k.position.set(cx + 6, 4, -6); k.target.position.set(cx, 0, 0); s.add(k, k.target);
  const c = new THREE.OrthographicCamera(-w / 200, w / 200, (h - baseline) / 100, -baseline / 100, 0.1, 60);
  c.position.set(cx, Math.sin(tilt) * 25, Math.cos(tilt) * 25); c.rotation.x = -tilt;
  return { scene: s, render() { r.render(s, c); document.title = 'pronto'; } };
}

// ---------------------------------------------------------------- formas organicas e detalhes
// corpo que afina: tubo liso com raio variavel (cobra, rabo, braco, dragao)
export function taper(pts, radii, m, seg = 60, sides = 18) {
  const cv = new THREE.CatmullRomCurve3(pts.map(p => new THREE.Vector3(...p))), geo = new THREE.TubeGeometry(cv, seg, 1, sides), p = geo.attributes.position, v = new THREE.Vector3();
  const R = t => { const f = t * (radii.length - 1), i = Math.min(radii.length - 2, Math.floor(f)), k = f - i, q = k * k * (3 - 2 * k); return radii[i] * (1 - q) + radii[i + 1] * q; };
  for (let i = 0; i <= seg; i++) { const c = cv.getPointAt(i / seg), r = R(i / seg); for (let j = 0; j <= sides; j++) { const k = i * (sides + 1) + j; v.fromBufferAttribute(p, k).sub(c).multiplyScalar(r).add(c); p.setXYZ(k, v.x, v.y, v.z); } }
  geo.computeVertexNormals(); const g = group(mesh(geo, m)), a = cv.getPointAt(0), b = cv.getPointAt(1);
  g.add(ball(radii[0], m, a.x, a.y, a.z), ball(radii[radii.length - 1], m, b.x, b.y, b.z)); g.curve = cv; g.radius = R; return g;
}
// manchas coladas num elipsoide (onca, joaninha, sapo)
export function spots(g, c, r, n, m, size, ring) {
  for (let i = 0; i < n; i++) {
    const u = 1 - 2 * (i + .5) / n, a = i * 2.39996 + rnd(-.2, .2), q = Math.sqrt(1 - u * u), v = new THREE.Vector3(q * Math.cos(a), u * .92, q * Math.sin(a)); if (v.z < -.1) continue;
    const nrm = new THREE.Vector3(v.x / r[0], v.y / r[1], v.z / r[2]).normalize(), s = size * rnd(.8, 1.2);
    const o = ring ? mesh(new THREE.TorusGeometry(s, s * .42, 8, 14, rnd(4.2, 5.6)), m) : ball(s, m, 0, 0, 0, 1, 1, .3);
    o.position.set(c[0] + v.x * r[0], c[1] + v.y * r[1], c[2] + v.z * r[2]); o.lookAt(o.position.clone().add(nrm)); o.rotateZ(rnd(0, 6)); if (ring) o.scale.z = .5; g.add(o);
  }
}
export function sign(text, w, h, bg, fg, frame = '#6b4128') {
  const c = document.createElement('canvas'); c.width = 1024; c.height = Math.round(1024 * h / w); const x = c.getContext('2d');
  x.fillStyle = bg; x.fillRect(0, 0, c.width, c.height); x.fillStyle = fg; x.textAlign = 'center'; x.textBaseline = 'middle';
  let f = c.height * .74; do { x.font = `900 ${f}px "Arial Rounded MT Bold","PingFang SC","Trebuchet MS",sans-serif`; f *= .94; } while (x.measureText(text).width > c.width * .88); x.fillText(text, c.width / 2, c.height * .53);
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 8;
  return group(box(w + .06, h + .06, .05, mat(frame), 0, 0, 0, .02), mesh(new THREE.PlaneGeometry(w, h), mat('#fff', { map: t }), 0, 0, .028));
}
export function awning(w, d, a, b, n = 8) {
  const g = new THREE.Group(); for (let i = 0; i < n; i++) { const m = mat(i % 2 ? a : b, { side: 2 }), x = -w / 2 + w * (i + .5) / n; const s = box(w / n, .02, d, m, x, 0, d / 2, .005); g.add(s); const e = cyl(w / n / 2, w / n / 2, .02, m, x, -.0, d); e.scale.z = .9; e.rotation.x = Math.PI / 2; g.add(e); }
  g.rotation.x = .5; return g;
}
export function tiles(w, len, color, rows, inv = 1) {   // agua de telhado plana com telhas arredondadas, deitada em XY
  const cols = Math.round(w / .085), n = rows * cols, im = new THREE.InstancedMesh(new THREE.SphereGeometry(1, 10, 6), mat('#fff', { roughness: .55 }), n), d = new THREE.Object3D(), g = new THREE.Group(); let k = 0;
  g.add(box(w, len, .05, mat(C(color).multiplyScalar(.7)), 0, len / 2, 0, .01));
  for (let j = 0; j < rows; j++) for (let i = 0; i < cols; i++) { d.position.set(-w / 2 + (i + .5 + (j % 2) * .5) * w / cols * .985, len - (j + .5) * len / rows, .03); d.rotation.set(-.22, 0, 0); d.scale.set(w / cols * .56, len / rows * .85, .03); d.updateMatrix(); im.setMatrixAt(k, d.matrix); im.setColorAt(k++, C(color).offsetHSL(rnd(-.012, .012), rnd(-.05, .05), rnd(-.06, .06))); }
  im.castShadow = im.receiveShadow = true; g.add(im); return g;
}
// pessoa de brinquedo. o.extra(g) acrescenta roupa ou acessorio
export function person(o = {}) {
  const g = new THREE.Group(), sk = mat(o.skin || '#e8b08a'), sh = mat(o.shirt || '#4a7fd6'), pa = mat(o.pants || '#36406b'), h = mat(o.hair || '#2a1a14', { roughness: .5 });
  for (const s of [-1, 1]) g.add(taper([[s * .07, .3, 0], [s * .08, .16, 0], [s * .08, .05, 0]], [.055, .045, .04], o.bare ? sk : pa, 12), ball(.05, mat(o.shoe || '#5a3622'), s * .085, .03, .03, 1, .6, 1.5));
  g.add(lathe([[0, .27], [.12, .28], [.14, .36], [.12, .5], [.1, .58], [.05, .62], [0, .62]], o.bare ? sk : sh));
  const A = o.arms || [[-.24, .4], [.24, .4]];
  A.forEach(([x, y], i) => { const s = i ? 1 : -1; g.add(taper([[s * .1, .56, 0], [(s * .1 + x) / 2 + s * .03, (.56 + y) / 2 - .02, .04], [x, y, .07]], [.045, .038, .034], o.bare ? sk : sh, 14), ball(.042, sk, x, y, .08)); });
  g.add(cyl(.04, .045, .08, sk, 0, .64, 0), ball(.17, sk, 0, .8, 0, 1, 1.02, .95), ball(.178, h, 0, .835, -.035, 1.02, 1, .95));
  if (o.long) g.add(taper([[0, .86, -.08], [0, .68, -.12], [0, .5, -.1]], [.16, .15, .08], h, 14), ball(.07, h, -.14, .74, 0, .7, 1.8, 1), ball(.07, h, .14, .74, 0, .7, 1.8, 1));
  for (const s of [-1, 1]) g.add(ball(.026, mat('#1b1626', { clearcoat: 1, roughness: .1 }), s * .06, .8, .152, 1, 1.25, .5), ball(.022, mat('#f08a86'), s * .1, .745, .135, 1.1, .7, .4));
  const m = torus(.035, .008, mat('#7a2c2c'), 0, .748, .155, Math.PI); m.rotation.z = Math.PI; g.add(m, ball(.02, sk, 0, .775, .168));
  if (o.extra) o.extra(g); return g;
}
export function flowerBox(w, cols = ['#ff3b4e', '#ff6fa8', '#ffffff', '#e0263a']) {
  const g = group(box(w, .06, .07, mat('#7a4a2c'), 0, 0, 0, .015)), gr = mat('#3f9446');
  for (let i = 0; i < w * 90; i++) { const x = rnd(-w / 2, w / 2); g.add(ball(rnd(.016, .026), i % 3 ? mat(pick(cols)) : gr, x, rnd(.02, .085), rnd(.0, .055))); } return g;
}
