# Demo: menos latencia en la nivelación — Plan de implementación

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Bajar las rondas de consultas por petición (y evitar reconexiones) en el backend de `demo-gcp`, sin cambiar reglas ni respuestas de la API.

**Architecture:** Cachés en memoria de 60 s (acceso, modo dev, ranking), consultas independientes con `Promise.all`, preguntas leídas una vez por petición, y dos operaciones nuevas del driver de Firestore (`create`, `patch`) para evitar transacciones innecesarias.

**Tech Stack:** NestJS 10, `pg`, `firebase-admin`, Jest. Pruebas de integración contra PostgreSQL real con `PG_TEST_URL` (se omiten sin esa variable).

**Spec:** `docs/superpowers/specs/2026-12-04-demo-latencia-design.md`

## Global Constraints
- Solo `chatbot-icb-backend-main` en la rama `demo-gcp`. Agentes y frontend no se tocan.
- TTL de cachés: `60_000` ms. Heartbeat del pool: `240_000` ms. Pool: `keepAlive: true`, `idleTimeoutMillis: 0`, `max: 10`.
- Respuestas HTTP con la misma forma que hoy; mismos 403/404/409 con los mismos mensajes.
- Doble clic al responder: 409 `'Esa pregunta ya fue respondida. Recarga la fase para seguir.'` y un solo intento guardado.

## Review Focus
1. Un alumno desactivado en la whitelist sigue entrando hasta 60 s (aceptado en el diseño); `habilitarChatbot` debe verse al instante. → Task 3.
2. Doble clic al responder la última pregunta: no debe sumar XP ni fases dos veces. → Task 4 (prueba de doble clic sobre la última).
3. Si Supabase corta una conexión inactiva, el backend no debe caerse (el pool la descarta y abre otra). → Task 1 (`pool.on('error')` se mantiene).
4. Un `updateOne` directo sobre un documento que no existe devuelve `matchedCount: 0` sin crearlo. → Task 2.
5. La limpieza de fases viejas en segundo plano no debe tumbar la petición si falla. → Task 4 (`.catch` con log).

---

### Task 1: Pool de Supabase siempre abierto
**Files:** Modify `src/database/postgres.service.ts` · Test `src/database/postgres.service.spec.ts`
**Interfaces:** Produces `PostgresService` (misma API) con `onModuleDestroy()` que detiene el heartbeat.
- [ ] Prueba: `new PostgresService(new ConfigService({ DATABASE_URL: 'postgresql://u:p@127.0.0.1:1/x' }))` → `(svc as any).pool.options` tiene `keepAlive: true`, `idleTimeoutMillis: 0`, `max: 10`; `(svc as any).latido` existe y `onModuleDestroy()` lo limpia (`clearInterval`) sin lanzar.
- [ ] `npx jest src/database/postgres.service` → FAIL.
- [ ] Implementar: opciones del Pool y `latido = setInterval(() => this.pool.query('select 1').catch(() => {}), 240_000).unref()`.
- [ ] → PASS. Commit `Latencia: pool de Supabase siempre abierto`.

### Task 2: Firestore sin transacciones innecesarias
**Files:** Modify `src/database/firestore/{driver.ts,memory-driver.ts,coleccion.ts}` · Test `src/database/firestore/coleccion.spec.ts`
**Interfaces:** `FsDriver.create(path: string, data: Doc): Promise<void>` (lanza `Error('E11000 duplicate key: <path>')` si existe) · `FsDriver.patch(path: string, set: Doc, inc: Doc): Promise<boolean>` (false si no existe; `inc` con `FieldValue.increment` en Admin).
- [ ] Pruebas: `insertOne` no llama `d.tx` (spy) y un duplicado sigue fallando con `'duplicate'`; `updateOne({_id:'a'}, {$set:{x:1}, $inc:{n:2}})` no llama `d.tx`, aplica ambos y devuelve `matchedCount 1`; sobre `_id` inexistente devuelve `matchedCount 0` y `findOne` sigue `null`; `updateOne` con `version` en el filtro o con `$push` o con `upsert` sigue usando `d.tx`; `nivel_usuario` sigue usando `d.tx`.
- [ ] `npx jest src/database/firestore` → FAIL.
- [ ] Implementar en los dos drivers y en `FsCollection` (ruta rápida: no `nivel_usuario`, filtro solo `{_id: string}`, ops ⊆ `{$set,$inc}`, sin upsert). Admin: `ref.create` (código 6 → duplicado), `ref.update` (código 5 → false).
- [ ] `npx jest` → PASS. Commit `Latencia: Firestore crea y actualiza sin transacción cuando no hace falta`.

### Task 3: Caché de acceso
**Files:** Modify `src/modules/nivelacion/acceso.service.ts` · Test `src/modules/nivelacion/acceso.service.spec.ts`
**Interfaces:** Misma API pública (`rol`, `chatbotHabilitado`, `habilitarChatbot`); nuevo `const ACCESO_TTL_MS = 60_000`.
- [ ] Pruebas (pg falso con `queryOne`/`query` jest.fn): `rol()` + `chatbotHabilitado()` del mismo correo → 1 consulta; con mayúsculas distintas → misma entrada; tras 60 001 ms (`jest.spyOn(Date,'now')`) → 2 consultas; `habilitarChatbot()` invalida → la siguiente consulta vuelve a la base; correo vacío → `'alumno'`/`false` sin consultar; mapeo: fila `{dev:false, staff:true, activo:true}` → `'staff'` y `true`.
- [ ] → FAIL. Implementar una consulta `SELECT bool_or(<dev>) AS dev, bool_or(<staff>) AS staff, bool_or(true) AS activo FROM whitelist_alumnos WHERE lower(email) = $1 AND activo = true` y `Map<correo, {rol, chat, exp}>`.
- [ ] `npx jest` → PASS. Commit `Latencia: rol y acceso al chat en caché de 60 s`.

### Task 4: Nivelación en menos rondas
**Files:** Modify `src/modules/nivelacion/nivelacion.service.ts` · Test `src/modules/nivelacion/nivelacion.latencia.spec.ts`
**Interfaces:** Consume `FsCollection` (Task 2) y `AccesoService` (Task 3). Misma API pública.
- [ ] Prueba de integración (`describe.skip` si falta `PG_TEST_URL`): crea `public.usuario` y `public.whitelist_alumnos` con la forma de Supabase, corre `deploy/sql/nivelacion.sql` (sin la línea `\set`), inserta un alumno. Servicio real con `PostgresService` + `FirestoreService.usarDriver(MemoryDriver)` + `AccesoService` real + `AiService` falso. Envuelve `pg.query` y los métodos del driver con un retardo de 40 ms y mide rondas = tiempo/40, tras una llamada de calentamiento a `estado`.
  - Comportamiento: `estado` trae 5 mundos con el 1 desbloqueado; `mundo(1)` trae el nodo de orden 1 `actual`; `preguntasFase` trae pregunta y `progreso.total` 4; responder bien las 4 → `terminada`, `aprobado`, `fases` 1, y `niv_progreso.intento` tiene 4 filas de la sesión; responder dos veces en paralelo la misma pregunta → una 409 y sigue habiendo 1 intento por respuesta; doble respuesta paralela a la última → `progreso_nodo.fases` 1 y XP sumado una vez.
  - Rondas (máximo): `estado` 2, `mundo` 2, `preguntasFase` nueva 4, `responderFase` (no última, primer intento) 5.
- [ ] Correr con PostgreSQL de prueba → las de rondas FAIL, las de comportamiento PASS.
- [ ] Implementar: caché del modo dev (`Map<uid,{v,exp}>`, 60 s, `cambiarDevDesbloqueo` la escribe); `estado` con todo en un `Promise.all`; `private mundosDelAlumno(uid)` (consulta de mundos + dev) usado por `mundo`; `nodoInfo` = nodo y nodos de su mundo en una consulta + `mundosDelAlumno` en paralelo; `preguntasFase` con `Promise.all([nodoInfo, previa, nivel])`, `deleteMany` sin `await` (`.catch` → `logger.warn`), y `vistaFase(s, nodo, banco?: Map)`; `responderFase` con `Promise.all([nodoInfo, findOne])`, `preguntasPorId` de toda la sesión una vez, mismo orden de hoy (reserva con `version` en transacción → `INSERT intento` → `updateOne({_id}, {$set: {preguntas}})`, que por Task 2 va directo sin transacción); `cerrarFase(u, s, nodo, banco)` con `progreso_nodo` y XP en paralelo.
- [ ] → todo PASS; `npx jest && npm run build` en verde. Commit `Latencia: nivelación en menos rondas`.

### Task 5: Perfil y ranking
**Files:** Modify `src/modules/profile/profile.service.ts` · Test `src/modules/profile/profile.service.spec.ts`
**Interfaces:** Misma API; `PERFIL_TTL_MS = 60_000`.
- [ ] Pruebas con `MemoryDriver`: `leaderboard(50,'aciertos')` dos veces → `listGroup` se llama una vez; con otro `tema` → otra entrada; tras 60 001 ms → se vuelve a leer; `top5Temas` igual; `getStats` con retardo de 40 ms por operación tarda < 70 ms (lecturas en paralelo) y devuelve lo mismo que antes.
- [ ] → FAIL. Implementar `Promise.all` en `getStats` y `Map<clave,{v,exp}>` en `leaderboard`/`top5Temas`.
- [ ] `npx jest && npm run build` → PASS. Commit `Latencia: perfil en paralelo y ranking en caché`.
