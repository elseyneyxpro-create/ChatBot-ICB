# Demo: menos latencia en la nivelación (diseño)

Fecha: 2026-12-04 · Rama: `demo-gcp` · Aprobado por Rodrigo (opción B: solo código; la máquina sigue en México).

## Por qué
Medido desde GCP (`deploy/demo/medir_latencia.js`): máquina en northamerica-south1 (México), Supabase en sa-east-1 (São Paulo),
Firestore en southamerica-west1 (Santiago). Cada consulta: Supabase ~170 ms, Firestore ~220 ms, transacción ~350 ms,
abrir conexión a Supabase 1,1 s. Endpoints: mapa 874 ms, mundo 1,2 s, fase 2,6 s, ranking 1 s, perfil 0,5 s.
La causa es la cantidad de consultas encadenadas por petición (en local no se notaba).

## Enfoques
- A. Mover la máquina a Santiago: descartado por ahora (requiere permisos en GCP).
- **B. Optimizar el código (elegido).**
- C. Ambas: queda para después.

## Cambios
1. Pool de Supabase: `keepAlive`, `idleTimeoutMillis: 0` y `select 1` cada 4 min (no volver a pagar 1,1 s por conexión).
2. `AccesoService`: rol y acceso al chat en una sola consulta, guardados 60 s por correo; `habilitarChatbot` invalida.
3. Modo dev (Firestore `niv_dev`) guardado 60 s por usuario; `cambiarDevDesbloqueo` lo actualiza.
4. Mapa, mundo y nodo: consultas independientes en paralelo; `nodoInfo` ya no recalcula el mapa completo.
5. Fase: consultas en paralelo; preguntas leídas una vez y reutilizadas; limpieza de fases viejas en segundo plano.
6. Responder: se mantiene el orden actual (primero se reserva la respuesta con `version` en una transacción, después se
   registra el intento); la escritura de `intento_id` va directa, sin transacción. Así un doble clic nunca deja intentos
   de más (decidido con Rodrigo al revisar seguridad).
7. Firestore: `insertOne` con `create` (sin transacción); `updateOne` por `_id` con solo `$set`/`$inc` y sin upsert va directo.
8. Perfil: sus lecturas en paralelo; ranking y temas top guardados 60 s.

## Efectos visibles
Cambios en la whitelist tardan hasta 1 min en notarse; el ranking se actualiza cada 1 min. Reglas y respuestas de la API, iguales.

## Fuera de alcance
Agentes (chat/OpenAI) y mover la máquina.

## Pruebas
Prueba de integración con PostgreSQL real (`PG_TEST_URL`) + Firestore en memoria, con retardo simulado por consulta
para contar "rondas": comportamiento igual (fase completa, doble clic 409, un intento por respuesta) y menos rondas.
Pruebas unitarias del adaptador, del caché de acceso, del pool y del perfil. Medición final en GCP con `medir_latencia.js`.
