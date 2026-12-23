import * as THREE from "three";
import { OrbitControls } from "three/examples/jsm/controls/OrbitControls.js";
import { RoomEnvironment } from "three/examples/jsm/environments/RoomEnvironment.js";
import { toCreasedNormals } from "three/examples/jsm/utils/BufferGeometryUtils.js";
const D = window.PIEZAS, $ = id => document.getElementById(id);
const box = $("vista"), renderer = new THREE.WebGLRenderer({antialias:true, alpha:true, preserveDrawingBuffer:true});
renderer.setPixelRatio(Math.min(devicePixelRatio, 2)); renderer.shadowMap.enabled = true; renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.toneMapping = THREE.ACESFilmicToneMapping; renderer.toneMappingExposure = 1.0; box.appendChild(renderer.domElement);
renderer.domElement.setAttribute("aria-label", "Modelo 3D de la báscula; arrastra para girar");
const scene = new THREE.Scene(); const pm = new THREE.PMREMGenerator(renderer); scene.environment = pm.fromScene(new RoomEnvironment(), .04).texture; scene.environmentIntensity = .42;
const cam = new THREE.PerspectiveCamera(28, 1, 10, 4000); cam.up.set(0,0,1);
const ctl = new OrbitControls(cam, renderer.domElement); ctl.enableDamping = true; ctl.minDistance = 200; ctl.maxDistance = 1400; ctl.maxPolarAngle = Math.PI*.62;
const sun = new THREE.DirectionalLight(0xfff1de, 2.0); sun.position.set(-180,-200,380); sun.castShadow = true; sun.shadow.mapSize.set(2048,2048); sun.shadow.radius = 6; sun.shadow.bias = -.0006; sun.shadow.normalBias = .6;
Object.assign(sun.shadow.camera, {left:-220,right:220,top:260,bottom:-220,near:50,far:900}); scene.add(sun);
const suelo = new THREE.Mesh(new THREE.PlaneGeometry(3000,3000), new THREE.ShadowMaterial({opacity:.34})); suelo.position.z = -4; suelo.receiveShadow = true; scene.add(suelo);
const grupo = new THREE.Group(); scene.add(grupo); const piezas = {};
const dec = (s, T) => { const b = atob(s), u = new Uint8Array(b.length); for (let i=0;i<b.length;i++) u[i] = b.charCodeAt(i); return new T(u.buffer); };
for (const p of D) {
  const q = dec(p.v, Int16Array), f = new Float32Array(q.length); for (let i=0;i<q.length;i++) f[i] = q[i]/200;
  let g = new THREE.BufferGeometry(); g.setAttribute("position", new THREE.BufferAttribute(f,3)); g.setIndex(new THREE.BufferAttribute(dec(p.i, Uint16Array),1)); g = toCreasedNormals(g, .5);
  const m = new THREE.MeshPhysicalMaterial({color:p.c, roughness:p.r, metalness:p.m||0, clearcoat:p.cc||0, clearcoatRoughness:.1});
  const o = new THREE.Mesh(g, m); o.castShadow = o.receiveShadow = true; o.userData = p; grupo.add(o); piezas[p.id] = o;
}
// pantalla viva bajo el cristal
const tela = document.createElement("canvas"); tela.width = 960; tela.height = 510; const tx = new THREE.CanvasTexture(tela); tx.colorSpace = THREE.SRGBColorSpace; tx.anisotropy = 8;
const lcd = new THREE.Mesh(new THREE.PlaneGeometry(42.72,22.7), new THREE.MeshBasicMaterial({map:tx, toneMapped:false}));
const an = window.CONSOLA; const cg = new THREE.Group(); cg.position.set(0,an.y,an.z); cg.rotation.x = an.a*Math.PI/180; lcd.position.z = .06; cg.add(lcd); grupo.add(cg);
piezas.cristal.material.color.set(0x05070c);
let t0 = performance.now(), seg = window.SEG_FIJO ?? null;
function pinta(now) {
  const s = seg ?? ((now - t0)/1000) % 34, c = tela.getContext("2d"), k = 3; c.setTransform(k,0,0,k,0,0); c.fillStyle = "#000"; c.fillRect(0,0,320,170);
  const T = Math.min(s, 28), w = 36*Math.pow(T/28,1.25), nivel = 170 - 150*(w/36);
  c.fillStyle = "#3a1f10"; c.beginPath(); c.moveTo(0,170); for (let x=0;x<=320;x+=4) c.lineTo(x, nivel + 3*Math.sin(x/26 + s*2.4) + 1.5*Math.sin(x/11 - s*3)); c.lineTo(320,170); c.fill();
  c.fillStyle = "#fff"; c.textAlign = "center"; c.font = "92px ui-monospace, Menlo, 'DejaVu Sans Mono', monospace"; c.fillText("0:" + String(Math.floor(T)).padStart(2,"0"), 160, 104);
  c.font = "bold 36px system-ui, sans-serif"; c.textAlign = "left"; c.fillText(w.toFixed(1).replace(".",","), 14, 152); c.textAlign = "right"; c.fillStyle = "#c9c2b8"; c.font = "bold 22px system-ui, sans-serif"; c.fillText(T>=28 ? "1:2" : "/ 36 g", 306, 150);
  tx.needsUpdate = true;
}
const E = {k:0, meta:0}; const quieto = matchMedia("(prefers-reduced-motion: reduce)").matches;
function coloca() { for (const p of D) piezas[p.id].position.set(...p.e.map(v => v*E.k)); const c = piezas.cristal.position; cg.position.set(c.x, an.y+c.y, an.z+c.z); }
let interior = false, sel = null;
function interiorOn(v) { interior = v; for (const p of D) { const o = piezas[p.id]; const fan = v && ["carcasa","plataforma","tapa","anillos"].includes(p.id); o.visible = !(v && ["tapa","anillos","plataforma"].includes(p.id)); o.material.transparent = fan; o.material.opacity = fan ? .16 : 1; o.material.depthWrite = !fan; o.castShadow = !fan; o.renderOrder = fan ? 2 : 0; o.material.needsUpdate = true; } $("bInt").setAttribute("aria-pressed", v); }
function elige(id) { if (sel) piezas[sel].material.emissive.set(0); sel = id; document.querySelectorAll("#lista button").forEach(b => b.setAttribute("aria-pressed", b.dataset.id===id)); if (!id) { $("ficha").innerHTML = "<b>Toca una pieza</b><p>Aquí verás qué es y cómo se hace.</p>"; return; }
  const p = piezas[id].userData; piezas[id].material.emissive.set(0xb8501a); piezas[id].material.emissiveIntensity = .55; $("ficha").innerHTML = `<b>${p.n}</b><p>${p.d}</p>`; }
const VISTAS = {frente:[-200,-480,320], lado:[-590,-50,60], atras:[310,450,270], arriba:[0,-40,680]};
function vista(v) { cam.position.set(...VISTAS[v]); ctl.target.set(0,0,18); }
const ray = new THREE.Raycaster(); let bajo = null;
renderer.domElement.addEventListener("pointerdown", e => bajo = [e.clientX,e.clientY]);
renderer.domElement.addEventListener("pointerup", e => { if (!bajo || Math.hypot(e.clientX-bajo[0],e.clientY-bajo[1])>6) return; const r = renderer.domElement.getBoundingClientRect();
  ray.setFromCamera(new THREE.Vector2((e.clientX-r.left)/r.width*2-1, 1-(e.clientY-r.top)/r.height*2), cam); const h = ray.intersectObjects(Object.values(piezas).filter(o => o.visible && o.material.opacity===1))[0]; elige(h ? h.object.userData.id : null); });
for (const g of ["Se imprime","Se compra"]) { const d = document.createElement("div"); d.innerHTML = `<h2>${g}</h2>`; for (const p of D.filter(p => (p.id.startsWith("x_"))===(g==="Se compra"))) { const b = document.createElement("button"); b.dataset.id = p.id; b.setAttribute("aria-pressed","false"); b.innerHTML = `<i style="background:${p.c}"></i>${p.n}`; b.onclick = () => { if (["tapa","anillos","plataforma"].includes(p.id) && interior) interiorOn(false); if (p.id.startsWith("x_") && !interior && E.meta<.3) interiorOn(true); elige(sel===p.id?null:p.id); }; d.appendChild(b); } $("lista").appendChild(d); }
$("sep").oninput = e => { E.meta = e.target.value/100; if (quieto) E.k = E.meta; };
$("bInt").onclick = () => interiorOn(!interior); document.querySelectorAll("[data-v]").forEach(b => b.onclick = () => vista(b.dataset.v));
function mide() { const w = box.clientWidth, h = box.clientHeight; renderer.setSize(w,h); cam.aspect = w/h; cam.fov = w<h*1.1 ? 48 : 30; cam.updateProjectionMatrix(); } new ResizeObserver(mide).observe(box);
function cuadro(now) { E.k += (E.meta-E.k)*.14; coloca(); pinta(now); ctl.update(); renderer.render(scene,cam); requestAnimationFrame(cuadro); }
mide(); vista("frente"); elige(null); requestAnimationFrame(cuadro);
window.visor = {E, vista, interiorOn, elige, cam, ctl, piezas, coloca, seg:v => seg = v, proyecta(id) { const b = new THREE.Box3().setFromObject(piezas[id]); const c = b.getCenter(new THREE.Vector3()).project(cam); return [(c.x+1)/2, (1-c.y)/2]; }};
