# Demo en GCP + Supabase + Firestore + Netlify — Plan de implementación

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** La versión nueva de Axiomante (chatbot + nivelación + panel docente) funciona desde internet en el sitio de Netlify, usando Supabase y Firestore como bases y la máquina de GCP solo para el backend y los agentes.

**Architecture:** En la rama `demo-gcp`, MongoDB se reemplaza por Firestore mediante un adaptador con la misma forma de uso que el cliente de MongoDB (`col(nombre).findOne/find/insertOne/updateOne/...` en el backend y `db[nombre].find_one/...` en los agentes). Así los servicios casi no cambian. El adaptador habla con Firestore a través de un "driver" pequeño: el real usa `firebase-admin` y el de pruebas es un Firestore en memoria. PostgreSQL apunta al pooler de Supabase cambiando solo `DATABASE_URL`. En GCP corren dos contenedores (backend público en el 3000, agentes internos). Netlify reenvía `/api/*` al backend.

**Tech Stack:** NestJS 10 + `firebase-admin` (Node 22, Jest), FastAPI + `firebase-admin` (Python 3.12, pytest), PostgreSQL de Supabase (pooler), Docker Compose, Netlify `_redirects`.

**Spec:** `docs/superpowers/specs/2026-12-01-demo-gcp-supabase-firestore-design.md`

## Global Constraints

- Rama: `demo-gcp`. No se toca `migracion-vm`. Claude no hace `git push`: lo hace Rodrigo.
- Nada de bases de datos en el disco de GCP (10 GB). En GCP corren solo backend y agentes.
- Colecciones existentes con la misma forma que la versión antigua: `Chat_nr`, `Hilo_chat`, `Contexto_chat`, `Perfil_usuario` (id de documento = `_id` de hoy).
- `nivel_usuario` se guarda en `Perfil_usuario/{uid}/nivel_usuario/{idTema}`; al leer, `uid` = id del padre y `tema` = campo `tema` o, si falta, el id del documento.
- Colecciones nuevas: `niv_fase_sesion`, `niv_generadas`, `niv_retro`, `niv_tutor`, `niv_tutor_uso`, `niv_dev` (mismos campos que hoy).
- Credenciales de Firebase: archivo JSON de la cuenta de servicio del proyecto `chat-icb`, ruta en `FIREBASE_CREDENTIALS_PATH` (backend y agentes). Nunca en el repo ni en la imagen.
- Agentes sin puerto público; solo el backend les habla, con `X-Internal-Secret`.
- `_redirects`: `/api/*` → `http://34.51.53.197:3000/:splat`; se quita `/agents/*`.
- Login: el del backend con Google. `GOOGLE_CALLBACK_URL=https://<sitio>.netlify.app/api/auth/google/callback`, `FRONTEND_URL=https://<sitio>.netlify.app`, `NODE_ENV=production`.
- Supabase: `DATABASE_URL` del pooler en modo sesión (IPv4). Backend (node-pg) con `?sslmode=no-verify`; agentes (psycopg) con `?sslmode=require`.
- Supabase se respalda antes de correr `deploy/sql/nivelacion.sql`. No se corre `migrar_mundos_cuaderno.sql`.
- La versión antigua en GCP se detiene, no se borra, hasta terminar las pruebas. No hace falta respaldarla en git.
- No se suben secretos (`.env`, JSON de cuenta de servicio).

## Review Focus

1. **Datos antiguos de Firestore con otra forma** (fechas como `Timestamp`, campos faltantes, `created_at` ausente): las listas igual se cargan y ordenan; los `Timestamp` salen como `Date`/`datetime`, y los valores faltantes se ordenan al final. → pruebas en Task 1 y Task 3.
2. **Doble clic al responder una fase** (`updateOne` con `{_id, version}`): el segundo intento devuelve `matchedCount: 0` y el backend responde 409, sin registrar dos veces. → prueba en Task 1.
3. **Valores que Firestore rechaza** (`undefined` en un objeto, arreglos dentro de arreglos): los `undefined` se omiten; un arreglo dentro de otro falla con un error claro en las pruebas, no en la demo. → pruebas en Task 1 y Task 3 (el driver en memoria valida igual que Firestore).
4. **Temas con `/` en el nombre** (no se puede usar `/` en un id de Firestore): el id del documento cambia `/` por `_` y el campo `tema` conserva el nombre real. → pruebas en Task 1 y Task 3.
5. **SSL hacia Supabase desde Node**: el backend arranca y consulta con el pooler (`sslmode=no-verify`), sin el error "self-signed certificate in certificate chain". → verificación en Task 5.

---

## Estructura de archivos

**Backend (`chatbot-icb-backend-main/`)**
- Crear `src/database/firestore/filtros.ts`: lógica pura (coincidencia de filtros, orden, aplicar `$set/$inc/$push`, conversión de fechas, limpieza de `undefined`).
- Crear `src/database/firestore/driver.ts`: interfaz `FsDriver` + `AdminDriver` (firebase-admin).
- Crear `src/database/firestore/memory-driver.ts`: `MemoryDriver` para pruebas (valida como Firestore).
- Crear `src/database/firestore/coleccion.ts`: `FsCollection<T>` y `FsCursor<T>` (la forma "tipo Mongo").
- Crear `src/database/firestore.service.ts`: `FirestoreService` (`col`, `newId`), módulo global.
- Pruebas: `src/database/firestore/*.spec.ts`.
- Modificar: `database.module.ts`, `auth/auth.service.ts`, `modules/chats/chats.service.ts`, `modules/profile/profile.service.ts`, `modules/nivelacion/nivelacion.service.ts`, `modules/nivelacion/tutor.service.ts`, `package.json`.
- Borrar: `src/database/mongo.service.ts`.

**Agentes (`chatbot-icb-agents-service-main/`)**
- Crear `app/core/fsdb.py`: misma idea en Python (`db[nombre]`, `new_id`, driver real y en memoria).
- Pruebas: `tests/test_fsdb.py`.
- Modificar: `app/core/config.py`, `app/routers/ai/service.py`, `app/routers/ai/agents/analyst.py`, `requirements.txt`.
- Borrar: `app/core/mongo.py`.

**Despliegue**
- Crear `deploy/docker-compose.demo.yml`, `deploy/.env.demo.example`, `deploy/DEMO.md` (guía paso a paso para GCP, Supabase, Google y Netlify), `deploy/demo/verificar_firestore.js`.

**Cambios respecto del diseño (por decisión de quien construye):**
- Sin archivo de índices compuestos: el adaptador filtra en Firestore solo por igualdad y ordena/filtra fechas en memoria (los volúmenes por usuario son chicos). Así no hay que crear índices antes de la demo.
- Sin política TTL para `niv_generadas`: el código ya borra las de más de 2 horas cada vez que crea una nueva.
- Pruebas con un Firestore en memoria en vez del emulador: el emulador no se puede descargar desde las máquinas de trabajo. La conexión real se verifica en GCP con `verificar_firestore.js` antes de cambiar de puerto.
- Modificar `chatbot-icb-frontend-main/src/_redirects`.

---

### Task 1: Adaptador Firestore del backend (con pruebas)

**Files:**
- Create: `chatbot-icb-backend-main/src/database/firestore/filtros.ts`, `driver.ts`, `memory-driver.ts`, `coleccion.ts`
- Create: `chatbot-icb-backend-main/src/database/firestore.service.ts`
- Test: `chatbot-icb-backend-main/src/database/firestore/coleccion.spec.ts`, `filtros.spec.ts`
- Modify: `chatbot-icb-backend-main/package.json` (agregar `firebase-admin@^13`; quitar `mongodb` en Task 2)

**Interfaces:**
- Produces:
  - `interface FsDriver { get(path: string): Promise<Doc|null>; set(path: string, data: Doc): Promise<void>; delete(path: string): Promise<void>; list(colPath: string, eq: Record<string, unknown>): Promise<{path: string; data: Doc}[]>; listGroup(name: string): Promise<{path: string; data: Doc}[]>; getMany(paths: string[]): Promise<(Doc|null)[]>; tx<R>(fn: (t: FsDriver) => Promise<R>): Promise<R> }` (`type Doc = Record<string, unknown>`)
  - `class AdminDriver implements FsDriver` (constructor recibe `admin.firestore.Firestore`; `list` aplica en el servidor solo los filtros de igualdad, así no se necesitan índices compuestos)
  - `class MemoryDriver implements FsDriver` (lanza `Error('Firestore: arreglo dentro de arreglo')` igual que Firestore)
  - `class FsCollection<T>`: `findOne(f): Promise<(T & {_id: string})|null>`, `find(f, opts?): FsCursor<T>`, `insertOne(doc): Promise<{insertedId: string}>`, `updateOne(f, upd, opts?: {upsert?: boolean}): Promise<{matchedCount: number}>`, `deleteOne(f)`, `deleteMany(f)`, `countDocuments(f, opts?)`, `findOneAndDelete(f)`
  - `class FsCursor<T>`: `sort(spec: Record<string, 1|-1>)`, `limit(n)`, `toArray()`, `next()`
  - `@Injectable() class FirestoreService { col<T = Doc>(name: string): FsCollection<T>; newId(): string }` (crea `AdminDriver` con `FIREBASE_CREDENTIALS_PATH`; acepta un `FsDriver` inyectado para pruebas)
  - Filtros soportados: igualdad, `$lt`, `$gt`, `$in` (también sobre `_id`). Actualizaciones: `$set`, `$inc`, `$push` (con o sin `$each`). `updateOne`, `findOneAndDelete` y los upsert van dentro de `tx`.
  - `nivel_usuario`: `col('nivel_usuario')` escribe en `Perfil_usuario/{uid}/nivel_usuario/{tema con "/"→"_"}` y lee con `listGroup` (o con `list` del padre si el filtro trae `uid`), devolviendo `uid` y `tema` en cada documento.

- [ ] **Step 1: Escribir las pruebas que fallan** en `coleccion.spec.ts` y `filtros.spec.ts`, usando `MemoryDriver`:
  - `insertOne` + `findOne({_id})` devuelve el documento con `_id`.
  - `find({uid:'u1'}).sort({created_at:-1}).toArray()` ordena de más nuevo a más viejo; un documento sin `created_at` queda al final.
  - `find({updated_at:{$gt:fecha}})` y `deleteMany({created_at:{$lt:fecha}})` filtran por fecha.
  - `find({_id:{$in:['a','c']}})` devuelve solo `a` y `c`.
  - `updateOne({_id:'s1', version:1}, {$set:{x:1}, $inc:{version:1}})` → `matchedCount 1`; repetir la misma llamada → `matchedCount 0` (Review Focus 2).
  - `updateOne({_id:'k'}, {$inc:{n:1}}, {upsert:true})` dos veces → `n === 2`.
  - `$push: {mensajes: {$each: [m1, m2]}}` agrega al final.
  - `findOneAndDelete({_id, uid})` devuelve el documento y luego `findOne` da `null`; con otro `uid` devuelve `null` y no borra.
  - `countDocuments({_id:'x', uid:'u'}, {limit:1})` → 0 o 1.
  - `insertOne({a: undefined, b: 1})` guarda solo `b`; `insertOne({m: [[1]]})` lanza el error del driver (Review Focus 3).
  - Un `Timestamp` guardado se lee como `Date` (Review Focus 1).
  - `col('nivel_usuario').updateOne({uid:'u1', tema:'Límites/continuidad'}, {$set:{nivel:'alto'}}, {upsert:true})` crea `Perfil_usuario/u1/nivel_usuario/Límites_continuidad` con `tema: 'Límites/continuidad'`; `find({uid:'u1'})` y `find({})` lo devuelven con `uid:'u1'` (Review Focus 4).
  - Un documento antiguo sembrado en `Perfil_usuario/u2/nivel_usuario/Derivadas` sin campos `uid` ni `tema` se lee con `uid:'u2', tema:'Derivadas'`.

- [ ] **Step 2: Correr las pruebas y ver que fallan**
  Run: `cd chatbot-icb-backend-main && npx jest src/database/firestore`
  Expected: FAIL (no existen los módulos).

- [ ] **Step 3: Implementar** `filtros.ts`, `memory-driver.ts`, `coleccion.ts`, `driver.ts` y `firestore.service.ts` con las firmas de arriba. `AdminDriver` convierte `Timestamp` a `Date` al leer, usa `ignoreUndefinedProperties: true` y genera los ids con `ObjectId`-like hex de 24 caracteres (`crypto.randomBytes(12).toString('hex')`).

- [ ] **Step 4: Correr las pruebas**
  Run: `npx jest src/database/firestore`
  Expected: PASS, todas.

- [ ] **Step 5: Commit**
  `git add chatbot-icb-backend-main/src/database/firestore* chatbot-icb-backend-main/package.json chatbot-icb-backend-main/package-lock.json`
  `git commit -m "Backend: adaptador Firestore con forma de Mongo (demo)"`

### Task 2: Backend usa Firestore en vez de MongoDB

**Files:**
- Modify: `src/database/database.module.ts` (provee `PostgresService` y `FirestoreService`)
- Modify: `src/auth/auth.service.ts:25,75`, `src/modules/chats/chats.service.ts`, `src/modules/profile/profile.service.ts`, `src/modules/nivelacion/nivelacion.service.ts`, `src/modules/nivelacion/tutor.service.ts`
- Delete: `src/database/mongo.service.ts`; quitar `mongodb` de `package.json`

**Interfaces:**
- Consumes: `FirestoreService.col<T>(name)`, `FirestoreService.newId()` (Task 1).
- Produces: el mismo comportamiento HTTP de hoy.

- [ ] **Step 1: Cambiar la inyección** en los 5 servicios: `private readonly mongo: MongoService` → `private readonly fs: FirestoreService`, y `this.mongo.` → `this.fs.`. Las llamadas a colecciones quedan iguales.
- [ ] **Step 2: Quitar lo que Firestore no necesita:** el bloque de `createIndex` (estaba en `mongo.service.ts`) y los `as any` de `_id` que ya no hagan falta. En `profile.service.ts`, `find({_id:{$in:uids}}, {projection})` sigue igual (la proyección se ignora).
- [ ] **Step 3: Compilar y correr pruebas**
  Run: `npm run build && npx jest`
  Expected: build sin errores; pruebas en PASS.
- [ ] **Step 4: Verificar que no queda MongoDB**
  Run: `grep -rnE "mongodb|MongoService|MONGO_" src package.json`
  Expected: sin resultados.
- [ ] **Step 5: Commit**
  `git commit -am "Backend: chats, perfil, login y nivelación sobre Firestore (demo)"` (incluye el borrado de `mongo.service.ts`).

### Task 3: Agentes usan Firestore (con pruebas)

**Files:**
- Create: `chatbot-icb-agents-service-main/app/core/fsdb.py`
- Test: `chatbot-icb-agents-service-main/tests/test_fsdb.py`
- Modify: `app/core/config.py` (quitar `MONGO_URL`, `MONGO_DB`; agregar `FIREBASE_CREDENTIALS_PATH: str = ""`), `app/routers/ai/service.py:23`, `app/routers/ai/agents/analyst.py:8-9,24-33`, `requirements.txt` (`pymongo` → `firebase-admin>=6.5`; `pytest` solo para pruebas)
- Delete: `app/core/mongo.py`

**Interfaces:**
- Produces (`app/core/fsdb.py`):
  - `db` con `db["Nombre"]` → `FsCollection` con `find_one(filtro, proyeccion=None) -> dict|None`, `find(filtro) -> list[dict]`, `insert_one(doc) -> None`, `update_one(filtro, upd, upsert=False) -> int` (documentos encontrados), `delete_one(filtro)`, `delete_many(filtro)`.
  - `new_id() -> str` (hex de 24 caracteres).
  - `class MemoryDriver` y `def usar_driver(driver) -> None` para pruebas; por defecto el driver real con `FIREBASE_CREDENTIALS_PATH`, inicializado al primer uso (no al importar).
  - Mismas reglas que Task 1: igualdad, `$set`, `$inc`, `$push`; `nivel_usuario` en `Perfil_usuario/{uid}/nivel_usuario/{tema con "/"→"_"}`.

- [ ] **Step 1: Escribir las pruebas que fallan** en `tests/test_fsdb.py` con `MemoryDriver`:
  - `insert_one` + `find_one({"_id": ...})` devuelve el documento.
  - `update_one({"_id":"c1"}, {"$set":{"a":1}, "$inc":{"total_hilos":1}}, upsert=True)` dos veces → `total_hilos == 2`.
  - `update_one` sin upsert sobre un id que no existe devuelve `0` y no crea nada.
  - `find({"uid":"u1"})` sobre `nivel_usuario` devuelve los temas del usuario con `uid` y `tema`; un documento antiguo sin esos campos los recupera del camino.
  - Un tema con `/` se guarda con `_` en el id y conserva `tema`.
  - Un `datetime` guardado se lee como `datetime`.
- [ ] **Step 2: Correr y ver que fallan**
  Run: `cd chatbot-icb-agents-service-main && python -m pytest tests/test_fsdb.py -q`
  Expected: FAIL (no existe `app.core.fsdb`).
- [ ] **Step 3: Implementar `fsdb.py`** y cambiar `from app.core.mongo import db[, new_id]` por `from app.core.fsdb import db[, new_id]` en `service.py` y `analyst.py`. En `analyst.py`, `_upsert_nivel` queda en una sola llamada `update_one(..., upsert=True)` y se borra el manejo de `DuplicateKeyError`.
- [ ] **Step 4: Correr pruebas y revisar que no queda MongoDB**
  Run: `python -m pytest tests -q && grep -rnE "pymongo|core.mongo|MONGO_" app requirements.txt`
  Expected: PASS; el `grep` sin resultados.
- [ ] **Step 5: Commit**
  `git commit -am "Agentes: Firestore en vez de MongoDB (demo)"` (incluye `fsdb.py`, las pruebas y el borrado de `mongo.py`).

### Task 4: Configuración de despliegue y guía de la demo

**Files:**
- Create: `deploy/docker-compose.demo.yml`, `deploy/.env.demo.example`, `deploy/DEMO.md`, `deploy/demo/verificar_firestore.js`
- Modify: `chatbot-icb-frontend-main/src/_redirects`, `.gitignore` (agregar `deploy/.env.demo` y `deploy/demo/*.json`)

**Interfaces:**
- `docker-compose.demo.yml`: servicios `backend` (build `../chatbot-icb-backend-main`, `ports: "${BACKEND_PORT:-3000}:3000"`, `PYTHON_BASE_URL: http://agents:8000`) y `agents` (build `../chatbot-icb-agents-service-main`, sin `ports`). Ambos montan `./demo:/demo:ro` (ahí viven `firebase.json` y `verificar_firestore.js`) y usan `FIREBASE_CREDENTIALS_PATH=/demo/firebase.json`. Variables desde `.env.demo`: `DATABASE_URL_BACKEND`, `DATABASE_URL_AGENTS`, `NETLIFY_URL`, `JWT_SECRET`, `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `INTERNAL_SECRET`, `OPENAI_API_KEY`, `OPENAI_MODEL`, `ALLOWED_DOMAIN`. `GOOGLE_CALLBACK_URL=${NETLIFY_URL}/api/auth/google/callback`, `FRONTEND_URL` y `CORS_ORIGINS` = `${NETLIFY_URL}`.
- `verificar_firestore.js`: con `firebase-admin`, escribe, lee y borra `niv_dev/__prueba_demo__`, y cuenta los documentos de `collectionGroup('nivel_usuario')`. Imprime `OK Firestore (N temas)` o el error.

- [ ] **Step 1: Escribir los archivos.** `.env.demo.example` solo con nombres de variables y un ejemplo del formato de `DATABASE_URL` del pooler (sin claves). `_redirects` queda con 2 líneas: `/api/*` → `http://34.51.53.197:3000/:splat 200` y `/* /index.html 200`.
- [ ] **Step 2: Escribir `deploy/DEMO.md`** con estos bloques, en orden y con los comandos exactos:
  1. **Supabase:** respaldo (`pg_dump` del pooler, o backup del panel); correr `deploy/sql/nivelacion.sql` en el SQL Editor; agregar al equipo y a los profes a `whitelist_alumnos` (profes con rol `staff`); revisar en *API settings* que `niv_banco`/`niv_progreso` no estén en "Exposed schemas".
  2. **Google OAuth:** agregar `https://<sitio>.netlify.app/api/auth/google/callback` en "URIs de redireccionamiento autorizados" y `https://<sitio>.netlify.app` en "Orígenes autorizados".
  3. **GCP (SSH):** `df -h /`, `docker ps -a`, `pm2 list` para ver cómo corre la versión antigua; `git clone`/`git fetch` y `git checkout demo-gcp`; copiar `firebase.json` y `.env.demo` con `scp`; levantar en un puerto de prueba (`BACKEND_PORT=3100 docker compose -f docker-compose.demo.yml --env-file .env.demo up -d --build`), correr `docker compose -f docker-compose.demo.yml exec -e NODE_PATH=/app/node_modules backend node /demo/verificar_firestore.js` y `curl -sI localhost:3100/auth/google | head -3`; detener la versión antigua (sin borrarla); levantar en el 3000; `docker image prune -f` y `docker builder prune -f` para liberar disco. Si `df -h` muestra menos de 3 GB libres antes del build: correr sin Docker con `pm2` (`npm ci && npm run build && pm2 start dist/main.js --name axi-backend`; `pip install -r requirements.txt && pm2 start "uvicorn app.main:app --host 127.0.0.1 --port 8000" --name axi-agents`).
  4. **Netlify:** si el sitio está conectado a GitHub, cambiar la rama de producción a `demo-gcp`; si no, `npm ci && npx ng build` y arrastrar `dist/.../browser` en *Deploys*.
  5. **Recorrido de prueba** (lista de la Task 5) y **vuelta atrás** (levantar la versión antigua, restaurar el `_redirects` anterior; el respaldo de Supabase).
- [ ] **Step 3: Verificar la configuración**
  Run: `cd deploy && cp .env.demo.example .env.demo && docker compose -f docker-compose.demo.yml --env-file .env.demo config >/dev/null && echo ok; rm .env.demo`
  Expected: `ok` (si no hay Docker en esa máquina, validar el YAML con `python -c "import yaml;yaml.safe_load(open('docker-compose.demo.yml'))"`).
- [ ] **Step 4: Construir el frontend**
  Run: `cd chatbot-icb-frontend-main && npx ng build`
  Expected: build sin errores y `dist/**/_redirects` con las 2 líneas nuevas.
- [ ] **Step 5: Commit**
  `git add deploy chatbot-icb-frontend-main/src/_redirects .gitignore && git commit -m "Deploy: demo en GCP con Supabase, Firestore y Netlify"`

### Task 5: Despliegue y prueba real (lo corre Rodrigo, guiado por `deploy/DEMO.md`)

**Files:** ninguno en el repo (configuración en Supabase, Google, GCP y Netlify).

- [ ] **Step 1:** Rodrigo hace `git push -u origin demo-gcp`.
- [ ] **Step 2:** Supabase: respaldo, `nivelacion.sql` y la whitelist (bloque 1 de `DEMO.md`).
  Verificar: `select count(*) from niv_banco.nodo;` → `26`.
- [ ] **Step 3:** Google OAuth (bloque 2).
- [ ] **Step 4:** GCP en el puerto de prueba (bloque 3).
  Verificar: `verificar_firestore.js` imprime `OK Firestore (...)`; `curl -sI localhost:3100/auth/google` responde `302` con un `Location` hacia Google que incluye `redirect_uri=https%3A%2F%2F<sitio>.netlify.app%2Fapi%2Fauth%2Fgoogle%2Fcallback`; los logs del backend no muestran errores de SSL con Supabase (Review Focus 5).
- [ ] **Step 5:** Cambiar al puerto 3000 y desplegar Netlify (bloques 3 y 4).
- [ ] **Step 6: Recorrido completo** desde un celular fuera de la red de la U, en `https://<sitio>.netlify.app`:
  login con Google → historial de chats antiguo visible → chat con respuesta y ejercicios de refuerzo → perfil y ranking → nivelación: fase de un nodo completa (cola, reintentos, cierre) → tutor (alternativas, "No entiendo", "Dame una pista", cierre) → test del mundo → con una cuenta `staff`: panel docente y descarga del Excel.
  Expected: todo funciona sin errores en la consola del navegador ni en `docker compose logs`.
- [ ] **Step 7:** Si algo falla sin arreglo rápido: vuelta atrás según `DEMO.md`. Si todo funciona, anotar el estado en el proyecto ("Estado del proyecto").
