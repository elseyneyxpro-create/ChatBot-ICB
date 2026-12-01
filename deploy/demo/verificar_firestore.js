/**
 * Comprueba que el backend llega a Firestore con la cuenta de servicio.
 * Uso, con los contenedores arriba (desde deploy/):
 *   docker compose -f docker-compose.demo.yml --env-file .env.demo exec -e NODE_PATH=/app/node_modules backend node /demo/verificar_firestore.js
 * Escribe, lee y borra niv_dev/__prueba_demo__ y cuenta los temas de nivel_usuario.
 */
const fs = require('fs');
const { cert, initializeApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');

(async () => {
  try {
    const ruta = process.env.FIREBASE_CREDENTIALS_PATH || '/demo/firebase.json';
    initializeApp({ credential: cert(JSON.parse(fs.readFileSync(ruta, 'utf-8'))) });
    const db = getFirestore();
    const ref = db.doc('niv_dev/__prueba_demo__');
    await ref.set({ at: new Date() });
    if (!(await ref.get()).exists) throw new Error('no se pudo leer lo que se escribió');
    await ref.delete();
    const temas = await db.collectionGroup('nivel_usuario').count().get();
    console.log(`OK Firestore (${temas.data().count} temas)`);
  } catch (e) {
    console.error(`ERROR Firestore: ${e.message}`);
    process.exit(1);
  }
})();
