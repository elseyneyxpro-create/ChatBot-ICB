/**
 * Respaldo de Firestore (las colecciones que la demo toca) a JSON por la salida estándar.
 * Uso, con los contenedores arriba y ANTES de entrar a la demo (desde deploy/):
 *   docker compose -f docker-compose.demo.yml --env-file .env.demo exec -T -e NODE_PATH=/app/node_modules \
 *     backend node /demo/respaldar_firestore.js > ~/firestore_antes_demo.json
 * Cada línea: {"path": "...", "data": {...}}. Las fechas quedan como {"__ts": "ISO"}.
 */
const fs = require('fs');
const { cert, initializeApp } = require('firebase-admin/app');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');

const COLECCIONES = ['Chat_nr', 'Hilo_chat', 'Contexto_chat', 'Perfil_usuario'];
const conFechas = (v) =>
  v instanceof Timestamp ? { __ts: v.toDate().toISOString() }
    : Array.isArray(v) ? v.map(conFechas)
      : v && typeof v === 'object' && v.constructor === Object
        ? Object.fromEntries(Object.entries(v).map(([k, x]) => [k, conFechas(x)])) : v;

(async () => {
  try {
    const ruta = process.env.FIREBASE_CREDENTIALS_PATH || '/demo/firebase.json';
    initializeApp({ credential: cert(JSON.parse(fs.readFileSync(ruta, 'utf-8'))) });
    const db = getFirestore();
    const consultas = [...COLECCIONES.map((c) => db.collection(c)), db.collectionGroup('nivel_usuario')];
    let n = 0;
    for (const q of consultas) {
      for (const d of (await q.get()).docs) {
        process.stdout.write(JSON.stringify({ path: d.ref.path, data: conFechas(d.data()) }) + '\n');
        n++;
      }
    }
    console.error(`OK respaldo: ${n} documentos`);
  } catch (e) {
    console.error(`ERROR respaldo: ${e.message}`);
    process.exit(1);
  }
})();
