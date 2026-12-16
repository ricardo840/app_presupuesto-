// Visor 3D de la escena del trabajo (docs/VISUAL.md §3).
// No tiene reglas del negocio: solo dibuja lo que dice el JSON. Las unidades
// del JSON van en mm; aquí se pasan a metros.
import * as THREE from 'three';
import { OrbitControls } from './vendor/three/OrbitControls.js';

const MM = 0.001;

// ---------------------------------------------------------------- mensajes

function enviar(obj) {
  const texto = JSON.stringify(obj);
  if (window.Visor && typeof window.Visor.postMessage === 'function') {
    window.Visor.postMessage(texto);
  } else {
    console.log(texto);
  }
}

function avisarError(e) {
  enviar({ tipo: 'error', mensaje: String((e && e.message) || e) });
}

// ------------------------------------------------------------------ base

const renderer = new THREE.WebGLRenderer({
  antialias: true,
  alpha: true,
  preserveDrawingBuffer: true,
});
renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
renderer.setClearColor(0x000000, 0);
renderer.shadowMap.enabled = true;
// En three 0.187 la sombra suave es PCFShadowMap (PCFSoft ya no existe).
renderer.shadowMap.type = THREE.PCFShadowMap;
document.body.appendChild(renderer.domElement);

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(35, 1, 0.01, 100);
camera.position.set(0, 1, 4);

const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;
controls.enablePan = false;
controls.maxPolarAngle = Math.PI / 2 - 0.05;

// Entorno suave para que los acabados metálicos no se vean negros.
function crearEntorno() {
  const env = new THREE.Scene();
  const cielo = new THREE.Mesh(
    new THREE.SphereGeometry(10, 24, 16),
    new THREE.ShaderMaterial({
      side: THREE.BackSide,
      uniforms: {},
      vertexShader:
        'varying float h; void main(){ h = normalize(position).y; gl_Position = projectionMatrix * modelViewMatrix * vec4(position,1.0); }',
      fragmentShader:
        'varying float h; void main(){ vec3 a = vec3(0.35,0.36,0.38); vec3 b = vec3(0.95,0.96,0.98); gl_FragColor = vec4(mix(a,b,smoothstep(-0.3,0.9,h)),1.0); }',
    }),
  );
  env.add(cielo);
  const luz = new THREE.Mesh(
    new THREE.BoxGeometry(6, 0.2, 6),
    new THREE.MeshBasicMaterial({ color: 0xffffff }),
  );
  luz.position.set(0, 8, 2);
  env.add(luz);
  const pmrem = new THREE.PMREMGenerator(renderer);
  const textura = pmrem.fromScene(env, 0.04).texture;
  pmrem.dispose();
  return textura;
}
try {
  scene.environment = crearEntorno();
  scene.environmentIntensity = 0.6;
} catch (e) {
  // Sin entorno el visor sigue funcionando, solo con menos brillo.
}

scene.add(new THREE.HemisphereLight(0xffffff, 0x8a8a90, 0.7));

const sol = new THREE.DirectionalLight(0xffffff, 2.2);
sol.castShadow = true;
sol.shadow.mapSize.set(2048, 2048);
sol.shadow.bias = -0.0004;
sol.shadow.normalBias = 0.01;
scene.add(sol);
scene.add(sol.target);

// Piso neutro: solo recibe la sombra, así el fondo sigue transparente.
const piso = new THREE.Mesh(
  new THREE.PlaneGeometry(1, 1),
  new THREE.ShadowMaterial({ opacity: 0.28 }),
);
piso.rotation.x = -Math.PI / 2;
piso.receiveShadow = true;
scene.add(piso);

const material = new THREE.MeshStandardMaterial({
  color: 0x1b1b1d,
  roughness: 0.8,
  metalness: 0.2,
});

// ------------------------------------------------------------- escena

let trabajo = null; // Group con todo lo del JSON
let hojas = []; // { grupo, giro }
let caja = { ancho: 1, alto: 1, fondo: 0.1, diag: 1, centro: new THREE.Vector3() };

function liberar(grupo) {
  grupo.traverse((o) => {
    if (o.geometry) o.geometry.dispose();
  });
}

function crearMalla(e) {
  if (e.tipo === 'panel') {
    const g = new THREE.BoxGeometry(e.ancho * MM, e.alto * MM, e.espesor * MM);
    const m = new THREE.Mesh(g, material);
    m.position.set(
      (e.origen[0] + e.ancho / 2) * MM,
      (e.origen[1] + e.alto / 2) * MM,
      e.origen[2] * MM,
    );
    return m;
  }
  const a = new THREE.Vector3(e.p0[0], e.p0[1], e.p0[2]).multiplyScalar(MM);
  const b = new THREE.Vector3(e.p1[0], e.p1[1], e.p1[2]).multiplyScalar(MM);
  const dir = b.clone().sub(a);
  const largo = dir.length();
  const g =
    e.seccion === 'redonda'
      ? new THREE.CylinderGeometry(e.cara * MM / 2, e.cara * MM / 2, largo, 20)
      : new THREE.BoxGeometry(e.cara * MM, largo, e.fondo * MM);
  const m = new THREE.Mesh(g, material);
  m.position.copy(a).add(b).multiplyScalar(0.5);
  if (largo > 0) {
    m.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), dir.normalize());
  }
  return m;
}

function cargarEscena(json) {
  try {
    const esc = typeof json === 'string' ? JSON.parse(json) : json;
    if (trabajo) {
      scene.remove(trabajo);
      liberar(trabajo);
    }
    trabajo = new THREE.Group();
    hojas = [];

    const grupos = new Map();
    for (const h of esc.hojas || []) {
      const g = new THREE.Group();
      g.position.set(h.bisagra_x * MM, 0, 0);
      trabajo.add(g);
      grupos.set(h.indice, g);
      hojas.push({ grupo: g, giro: h.giro });
    }

    for (const e of esc.elementos || []) {
      const malla = crearMalla(e);
      malla.castShadow = true;
      malla.receiveShadow = true;
      const g = e.hoja != null ? grupos.get(e.hoja) : null;
      if (g) {
        malla.position.x -= g.position.x;
        g.add(malla);
      } else {
        trabajo.add(malla);
      }
    }
    scene.add(trabajo);

    if (esc.acabado) fijarAcabado(esc.acabado);

    const ancho = esc.caja.ancho * MM;
    const alto = esc.caja.alto * MM;
    const fondo = Math.max(esc.caja.fondo * MM, 0.02);
    caja = {
      ancho,
      alto,
      fondo,
      diag: Math.sqrt(ancho * ancho + alto * alto + fondo * fondo),
      centro: new THREE.Vector3(ancho / 2, alto / 2, 0),
    };
    ajustarEntorno();
    fijarVista('tres_cuartos');
    enviar({ tipo: 'escena_cargada', elementos: (esc.elementos || []).length });
  } catch (e) {
    avisarError(e);
  }
}

// Piso, luz y límites de la órbita dependen del tamaño de la caja.
function ajustarEntorno() {
  const d = caja.diag;
  piso.scale.set(d * 6, d * 6, 1);
  piso.position.set(caja.centro.x, 0, 0);

  sol.position.set(caja.centro.x + d * 0.8, caja.alto + d * 1.2, d * 1.0);
  sol.target.position.copy(caja.centro);
  const c = sol.shadow.camera;
  const r = d * 1.1;
  c.left = -r;
  c.right = r;
  c.top = r;
  c.bottom = -r;
  c.near = 0.1;
  c.far = d * 6;
  c.updateProjectionMatrix();

  controls.target.copy(caja.centro);
  controls.minDistance = d * 0.4;
  // Más lejos que el encuadre más abierto (pantalla angosta y vertical).
  controls.maxDistance = d * 8;
  camera.near = Math.max(d * 0.01, 0.01);
  camera.far = d * 30;
  camera.updateProjectionMatrix();
}

function fijarAcabado(a) {
  try {
    material.color.set(a.color);
    material.roughness = a.rugosidad;
    material.metalness = a.metalico;
    material.needsUpdate = true;
  } catch (e) {
    avisarError(e);
  }
}

// La distancia más corta a la que, mirando al centro desde [dir], caben las
// ocho esquinas de la caja con una orilla. Toma en cuenta la perspectiva: la
// orilla cercana se ve más grande que la lejana.
function distanciaParaCaber(dir) {
  const tanV = Math.tan(THREE.MathUtils.degToRad(camera.fov / 2)) * 0.88;
  const tanH = tanV * camera.aspect;
  const derecha = new THREE.Vector3(0, 1, 0).cross(dir).normalize();
  const arriba = new THREE.Vector3().crossVectors(dir, derecha);
  const esquina = new THREE.Vector3();
  let dist = 0;
  for (const sx of [-0.5, 0.5]) {
    for (const sy of [-0.5, 0.5]) {
      for (const sz of [-0.5, 0.5]) {
        esquina.set(sx * caja.ancho, sy * caja.alto, sz * caja.fondo);
        const z = esquina.dot(dir);
        dist = Math.max(
          dist,
          z + Math.abs(esquina.dot(derecha)) / tanH,
          z + Math.abs(esquina.dot(arriba)) / tanV,
        );
      }
    }
  }
  return dist;
}

function fijarVista(nombre) {
  const diagonal = nombre === 'tres_cuartos';
  const dir = diagonal
    ? new THREE.Vector3(0.75, 0.4, 1).normalize()
    : new THREE.Vector3(0, 0.05, 1).normalize();
  const dist = distanciaParaCaber(dir);
  camera.position.copy(caja.centro).addScaledVector(dir, dist);
  controls.target.copy(caja.centro);
  controls.update();
}

function abrirHojas(grados) {
  const rad = THREE.MathUtils.degToRad(Math.max(0, Math.min(90, grados)));
  // La bisagra izquierda gira en un sentido y la derecha en el otro; así las
  // dos se alejan de la cámara frontal.
  for (const h of hojas) {
    h.grupo.rotation.y = h.giro === 'derecha' ? -rad : rad;
  }
}

function capturar(opciones) {
  try {
    const o = opciones || {};
    const ancho = Math.max(1, Math.round(o.ancho || 1024));
    const alto = Math.max(1, Math.round(o.alto || 768));
    const tam = renderer.getSize(new THREE.Vector2());
    const pr = renderer.getPixelRatio();
    const aspecto = camera.aspect;
    renderer.setPixelRatio(1);
    renderer.setSize(ancho, alto, false);
    camera.aspect = ancho / alto;
    camera.updateProjectionMatrix();
    renderer.setClearColor(0xf4f4f4, o.transparente ? 0 : 1);
    renderer.render(scene, camera);
    const url = renderer.domElement.toDataURL('image/png');
    renderer.setClearColor(0x000000, 0);
    renderer.setPixelRatio(pr);
    renderer.setSize(tam.x, tam.y, false);
    camera.aspect = aspecto;
    camera.updateProjectionMatrix();
    const png = url.replace(/^data:image\/png;base64,/, '');
    enviar({ tipo: 'captura', png });
    return png;
  } catch (e) {
    avisarError(e);
    return null;
  }
}

// ------------------------------------------------------------- ciclo

function ajustarTamano() {
  const w = Math.max(window.innerWidth, 1);
  const h = Math.max(window.innerHeight, 1);
  renderer.setSize(w, h, false);
  camera.aspect = w / h;
  camera.updateProjectionMatrix();
}
window.addEventListener('resize', ajustarTamano);
ajustarTamano();

renderer.setAnimationLoop(() => {
  controls.update();
  renderer.render(scene, camera);
});

window.visor = { cargarEscena, fijarAcabado, fijarVista, abrirHojas, capturar };

enviar({ tipo: 'listo' });

// Para verlo en el navegador de la PC: ?prueba=reja o ?prueba=porton.
const prueba = new URLSearchParams(window.location.search).get('prueba');
if (prueba === 'reja' || prueba === 'porton') {
  fetch(`./prueba/${prueba}.json`)
    .then((r) => r.json())
    .then(cargarEscena)
    .catch(avisarError);
}
