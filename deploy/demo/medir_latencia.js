/**
 * Mide de dónde sale la latencia de la demo. Se corre EN LA MÁQUINA DE GCP, con la demo arriba.
 *
 *   cd ~/axiomante-demo
 *   NODE_PATH=chatbot-icb-backend-main/node_modules node deploy/demo/medir_latencia.js TU_CORREO@mail.udp.cl
 *
 * Mide: (1) en qué zona está la máquina, (2) cuánto tarda una ida y vuelta a Supabase y a Firestore
 * y dónde están, y (3) cuánto tardan los endpoints reales del backend (sin pasar por Netlify),
 * entrando como el correo indicado (debe estar en la whitelist; usa un JWT firmado aquí mismo).
 * Solo lee, salvo un documento de prueba en niv_dev que crea y borra, y la fase del nodo actual,
 * que el backend crea o retoma igual que cuando el alumno entra.
 */
const fs = require('fs');
const path = require('path');
const http = require('http');
const https = require('https');

const raiz = path.resolve(__dirname, '..', '..');
const env = {};
for (const l of fs.readFileSync(path.join(raiz, 'deploy', '.env.demo'), 'utf-8').split(/\r?\n/)) {
  const m = /^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*?)\s*$/.exec(l);
  if (m && !l.trim().startsWith('#')) env[m[1]] = m[2].replace(/^(['"])(.*)\1$/, '$2');
}
const correo = (process.argv[2] || '').toLowerCase();
const PUERTO = process.env.BACKEND_PORT || '3000';

const ms = (t0) => Number(process.hrtime.bigint() - t0) / 1e6;
const mediana = (xs) => { const s = [...xs].sort((a, b) => a - b); return s[Math.floor(s.length / 2)]; };
const f = (x) => `${x.toFixed(0)} ms`;
async function medir(n, fn) { const t = []; for (let i = 0; i < n; i++) { const t0 = process.hrtime.bigint(); await fn(); t.push(ms(t0)); } return t; }

function pedir(url, opts = {}) {
  return new Promise((res, rej) => {
    const lib = url.startsWith('https') ? https : http;
    const r = lib.request(url, { method: 'GET', timeout: opts.timeout ?? 30000, ...opts }, (resp) => {
      let b = ''; resp.on('data', (c) => (b += c)); resp.on('end', () => res({ status: resp.statusCode, body: b }));
    });
    r.on('timeout', () => r.destroy(new Error('timeout'))); r.on('error', rej); r.end();
  });
}

(async () => {
  console.log('== 1. Máquina de GCP');
  try {
    const z = await pedir('http://metadata.google.internal/computeMetadata/v1/instance/zone', { headers: { 'Metadata-Flavor': 'Google' }, timeout: 2000 });
    console.log('   zona:', z.body.split('/').pop());
  } catch { console.log('   zona: no disponible'); }

  console.log('\n== 2. Supabase (PostgreSQL)');
  const { Pool } = require('pg');
  const host = new URL(env.DATABASE_URL_BACKEND.replace(/^postgres(ql)?:/, 'http:')).hostname;
  console.log('   servidor:', host, '→ región:', (/aws-\d+-([a-z0-9-]+)\.pooler/.exec(host) || [, 'ver el panel de Supabase'])[1]);
  const pool = new Pool({ connectionString: env.DATABASE_URL_BACKEND, max: 1 });
  let t0 = process.hrtime.bigint();
  const c = await pool.connect(); c.release();
  console.log('   abrir una conexión nueva:', f(ms(t0)));
  const pg = await medir(10, () => pool.query('select 1'));
  console.log('   ida y vuelta (select 1, mediana de 10):', f(mediana(pg)));

  console.log('\n== 3. Firestore');
  const { cert, initializeApp } = require('firebase-admin/app');
  const { getFirestore } = require('firebase-admin/firestore');
  const cred = JSON.parse(fs.readFileSync(path.join(raiz, 'deploy', 'demo', 'firebase.json'), 'utf-8'));
  const app = initializeApp({ credential: cert(cred) });
  try {
    const tok = await app.options.credential.getAccessToken();
    const r = await pedir(`https://firestore.googleapis.com/v1/projects/${cred.project_id}/databases/(default)`, { headers: { Authorization: `Bearer ${tok.access_token}` } });
    console.log('   ubicación de la base:', JSON.parse(r.body).locationId || r.body.slice(0, 120));
  } catch (e) { console.log('   ubicación: no se pudo leer (', e.message, ')'); }
  const db = getFirestore(app);
  const ref = db.doc('niv_dev/prueba_latencia_gcp');
  await ref.get(); // primera conexión
  const fsGet = await medir(10, () => ref.get());
  console.log('   leer un documento (mediana de 10):', f(mediana(fsGet)));
  const fsTx = await medir(5, () => db.runTransaction(async (t) => { await t.get(ref); t.set(ref, { at: new Date() }); }));
  console.log('   transacción leer+escribir (mediana de 5):', f(mediana(fsTx)));
  await ref.delete();

  if (!correo) { console.log('\n(Para medir los endpoints, pasa tu correo como argumento.)'); await pool.end(); process.exit(0); }

  console.log(`\n== 4. Endpoints del backend en localhost:${PUERTO} (sin Netlify), como ${correo}`);
  const u = await pool.query('SELECT id_user FROM usuario WHERE lower(correo) = $1 LIMIT 1', [correo]);
  if (!u.rows.length) { console.log('   ese correo no ha iniciado sesión nunca (no está en la tabla usuario)'); await pool.end(); process.exit(1); }
  const jwt = require('jsonwebtoken').sign({ sub: u.rows[0].id_user, email: correo, roles: ['user'] }, env.JWT_SECRET, { expiresIn: '10m' });
  const get = (p) => pedir(`http://127.0.0.1:${PUERTO}${p}`, { headers: { Cookie: `accessToken=${jwt}` } });
  const filas = [];
  async function endpoint(nombre, p, n = 3) {
    let ultimo; const t = await medir(n, async () => { ultimo = await get(p); });
    filas.push([nombre, ultimo.status, mediana(t)]);
    return ultimo;
  }
  await endpoint('sesión (/auth/profile)', '/auth/profile');
  await endpoint('mapa de la nivelación (/estado)', '/v1/nivelacion/estado');
  const m1 = await endpoint('mundo 1 (/mundos/1)', '/v1/nivelacion/mundos/1');
  let nodo;
  try { nodo = (JSON.parse(m1.body).nodos || []).find((x) => x.estado === 'actual' || x.estado === 'completado'); } catch {}
  if (nodo) await endpoint(`fase del nodo ${nodo.id} (/nodos/${nodo.id}/fase)`, `/v1/nivelacion/nodos/${nodo.id}/fase`, 2);
  await endpoint('perfil del chatbot (/profile/stats)', '/v1/profile/stats');
  await endpoint('ranking (/leaderboard)', '/v1/leaderboard');
  await endpoint('lista de chats (/chats)', '/v1/chats');
  for (const [n, s, t] of filas) console.log(`   ${String(s).padEnd(4)} ${f(t).padStart(8)}  ${n}`);

  console.log('\n== Resumen');
  console.log(`   Cada consulta a Supabase cuesta ~${f(mediana(pg))} y cada lectura en Firestore ~${f(mediana(fsGet))}.`);
  console.log('   Si un endpoint tarda mucho más que eso, la diferencia viene de cuántas consultas encadena.');
  await pool.end();
  process.exit(0);
})().catch((e) => { console.error('ERROR:', e.message); process.exit(1); });
