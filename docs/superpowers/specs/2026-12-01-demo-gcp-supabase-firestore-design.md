# Demo pública de Axiomante en GCP + Supabase + Firestore + Netlify

Fecha: 2026-12-01 · Rama: `demo-gcp` (sale de `migracion-vm`, commit 0e7c481)

## Para qué

Piden una demo de la versión nueva (chatbot + nivelación + panel docente) a la que se pueda entrar
desde cualquier lugar, **hoy**. La VM de la universidad todavía no tiene dominio ni certificado, así
que la demo se monta sobre la infraestructura antigua, que ya está publicada en internet:

| Pieza | Hoy (versión antigua) | Demo (versión nueva) |
|---|---|---|
| Frontend | Netlify | Netlify (mismo sitio) |
| Backend NestJS + agentes FastAPI | Máquina de GCP 34.51.53.197 | La misma máquina, reemplazando la versión antigua |
| PostgreSQL (contenidos, usuarios, whitelist) | Supabase | Supabase (misma base) + tablas de la nivelación |
| Datos de usuario (chats, perfil, nivel por tema) | Firestore | Firestore (mismo proyecto `chat-icb`) + colecciones de la nivelación |
| Login | Supabase Auth / Firebase Auth | Login con Google hecho por el backend (como en `migracion-vm`) |

No hace falta dominio ni certificado: Netlify sirve HTTPS y reenvía `/api/*` a la máquina de GCP por HTTP
(`_redirects`), igual que hoy.

## Objetivos

- La versión nueva funciona desde internet en la URL de Netlify, con login de Google.
- Usa las mismas bases de siempre: Supabase y Firestore. Los alumnos conservan su historial de chats.
- Nada de bases de datos en el disco de GCP (la máquina tiene 10 GB).
- La versión antigua queda guardada para volver atrás si algo falla.

## No objetivos

- No se toca `migracion-vm`: la VM de la universidad sigue con PostgreSQL + MongoDB.
- No se vuelve a Firebase Auth ni a Supabase Auth.
- No se migran datos de prueba locales (progreso de nivelación hecho en el PC). La demo parte de cero en la nivelación; el banco y el mapa los carga `nivelacion.sql`.
- No se mantiene un código que sirva para MongoDB y Firestore a la vez (decidido: opción 1).

## Anti-objetivos (sería un fracaso aunque "funcione")

- Romper Supabase o Firestore de forma que se pierdan datos de alumnos, o que volver a la versión antigua deje de ser posible.
- Dejar el servicio de agentes abierto a internet (hoy solo debe hablar con el backend, con `X-Internal-Secret`).
- Subir secretos al repo (`.env`, JSON de cuenta de servicio, claves).

## Restricciones

- Disco de GCP: 10 GB, compartido con lo que hoy corre ahí.
- Claude no puede entrar a la máquina de GCP ni hacer `git push`: Rodrigo corre esos comandos; Claude los deja escritos.
- Supabase: la conexión directa es solo IPv6; desde GCP se usa el *pooler* de Supabase (modo sesión, IPv4).
- Plazo: hoy.
- Accesos: Rodrigo tiene SSH a la máquina de GCP, acceso a Netlify, al cliente OAuth de Google y a Supabase.
- Usuarios de la demo: el equipo y algunos profesores. Se agregan a mano a `whitelist_alumnos` antes de la demo
  (los profesores con rol `staff` para que vean el panel docente). El login no se abre a cualquier cuenta.

## Enfoques considerados

1. **Supabase + MongoDB Atlas.** Código igual que en el PC, solo cambian variables. Descartado: Rodrigo quiere usar las bases que ya tienen (Supabase y Firestore).
2. **Supabase + Firestore, reemplazando MongoDB por Firestore en la rama `demo-gcp`.** ✅ **Elegido.** Lo más rápido para hoy. Costo: `demo-gcp` y `migracion-vm` quedan separadas; un arreglo de la nivelación hay que copiarlo a mano en la otra rama.
3. **Capa que elige MongoDB o Firestore con una variable.** Un solo código, pero casi el doble de trabajo. Descartado por plazo.

Sobre GCP: **reemplazar** la versión antigua (mismos puertos y mismo sitio de Netlify) en vez de que convivan. Decidido por Rodrigo.

## Diseño

### 1. PostgreSQL → Supabase

- El backend (`database/postgres.service.ts`) y los agentes (`core/postgres.py`) ya usan un PostgreSQL normal: solo cambia la cadena de conexión (`DATABASE_URL` / variables de Postgres) a la del pooler de Supabase.
- Tablas que usa el código y ya existen en Supabase: `usuario`, `whitelist_alumnos`, `tema`, `contenido_tema`, `videos` y la función `match_contenido`.
- Se corre `deploy/sql/nivelacion.sql` en Supabase. Crea los esquemas `niv_banco` y `niv_progreso` con sus tablas y datos del mapa, y en `whitelist_alumnos` agrega `chatbot_habilitado` (los alumnos que ya existen quedan en `true`) y `carrera`. La versión antigua no lee esas columnas.
- Antes de correrlo: respaldo de Supabase (`pg_dump` de `public` o backup del panel).
- `migrar_mundos_cuaderno.sql` no se corre: `nivelacion.sql` ya deja el mapa del cuaderno.
- Hay que revisar que los esquemas nuevos no queden expuestos por la API REST de Supabase (por defecto solo se expone `public`).

### 2. MongoDB → Firestore

Firestore se usa desde el backend con `firebase-admin` y desde los agentes con `firebase-admin` (Python), con la cuenta de servicio del proyecto `chat-icb`.

**Colecciones que ya existían en Firestore** (se vuelve a la forma original para que la versión nueva vea el historial de la antigua):

| Colección | Forma | Usado en |
|---|---|---|
| `Chat_nr` | doc id = id del chat, campo `uid` | backend `chats.service.ts`, agentes `service.py` |
| `Hilo_chat` | doc por mensaje, campo `id_chat_nr` | backend `chats.service.ts` |
| `Contexto_chat` | doc id = id del chat | backend `chats.service.ts`, agentes |
| `Perfil_usuario` | doc id = uid | backend `auth.service.ts`, `profile.service.ts` |
| `Perfil_usuario/{uid}/nivel_usuario/{tema}` | **subcolección** (no la colección plana de Mongo) | backend `profile.service.ts`, agentes `analyst.py` |

Referencia: el código Firestore de antes de la migración está en la rama `main`
(`chatbot-icb-agents-service-main/app/core/firestore_client.py`, `chatbot-icb-backend-main/src/firebase-admin/*`).
Se usa como guía de nombres y formas, no se copia entero: el código actual tiene cambios posteriores.

**Colecciones nuevas de la nivelación** (no existen en Firestore; no chocan con nada):
`niv_fase_sesion`, `niv_generadas`, `niv_retro`, `niv_tutor`, `niv_tutor_uso`, `niv_dev`. Usadas en
`nivelacion.service.ts` y `tutor.service.ts`. Se mantienen los mismos campos que hoy en MongoDB.

**Traducción de operaciones:** `findOne`/`find` → `doc().get()` / `where().orderBy().limit().get()`;
`insertOne` → `doc(id).set()`; `updateOne` con `$set` → `update()`/`set(merge)`; `$inc` → `FieldValue.increment`;
`$push` → `FieldValue.arrayUnion` (o leer-modificar-escribir si hay duplicados válidos); `upsert` → `set(..., {merge: true})`;
lecturas y escrituras que deben ser atómicas (cola de la fase, límites del tutor) → `runTransaction`.
Fechas: guardar como `Timestamp` de Firestore y convertir a `Date`/ISO al responder, para que el frontend reciba lo mismo que hoy.

**Índices:** las consultas con filtro + orden necesitan índices compuestos (por ejemplo `Chat_nr: uid + created_at desc`,
`Hilo_chat: id_chat_nr + created_at`, `niv_fase_sesion: uid + nodo_id + updated_at desc`). Se dejan en
`deploy/firestore/firestore.indexes.json` para crearlos con `firebase deploy --only firestore:indexes`
(o desde el enlace que da el error de Firestore).

**Vencimiento de `niv_generadas`:** en Mongo se borraban a las 2 horas con un índice TTL. En Firestore se guarda
un campo `expira_en` (Timestamp, +2 h) y se crea una política TTL sobre ese campo. Firestore borra dentro de ~24 h,
así que el código también ignora las vencidas al leer.

Se retira MongoDB del código de `demo-gcp`: `database/mongo.service.ts`, `core/mongo.py`, dependencias `mongodb` y `pymongo`, y variables `MONGO_*`.

### 3. Login

Igual que en `migracion-vm`: el backend inicia el OAuth de Google y deja la cookie `accessToken`. Con Netlify como intermediario:
- `GOOGLE_CALLBACK_URL = https://<sitio>.netlify.app/api/auth/google/callback` (agregarla en el cliente OAuth de Google).
- `FRONTEND_URL = https://<sitio>.netlify.app`, `NODE_ENV=production`.
- La cookie queda en el dominio de Netlify (mismo origen que el frontend), así que no hace falta CORS.

### 4. GCP

- Corren solo dos contenedores: backend (puerto 3000, abierto como hoy) y agentes (solo accesible desde el backend, sin puerto público).
  Archivo nuevo: `deploy/docker-compose.demo.yml`, con un `.env` en la máquina (no en el repo).
- Antes de instalar: ver cómo corre hoy la versión antigua (`docker ps`, `pm2 list`), cuánto disco queda (`df -h`) y respaldar su configuración.
  Si no alcanza el disco para Docker, se corre sin Docker (Node + Uvicorn con `pm2`), como la antigua.
- La versión antigua se detiene, no se borra, hasta que la demo esté probada.
- La cuenta de servicio de Firebase se pasa como archivo montado en el contenedor (no en la imagen ni en el repo).

### 5. Netlify

- `src/_redirects`: `/api/*` → `http://34.51.53.197:3000/:splat`; se quita `/agents/*` (los agentes ya no se exponen).
- `environment.ts`: `dev.selectorModulos` según lo que se quiera mostrar en la demo (por defecto `true`, para mostrar chatbot y nivelación).
- Se despliega el sitio actual con la rama `demo-gcp` (si está conectado a GitHub) o subiendo `dist/` a mano.

### 6. Pruebas

Antes de tocar GCP, en el PC: backend + agentes contra el emulador de Firestore (o, si no se puede, contra el proyecto real con una cuenta de prueba) y Supabase.
Recorrido mínimo: login, chat con respuesta, historial de chats, perfil y ranking, una fase completa de un nodo (cola, reintentos, cierre), tutor (alternativas, "No entiendo", "Dame una pista", cierre), test del mundo, panel docente y Excel.
Después del despliegue, el mismo recorrido desde un celular fuera de la red de la universidad.

### 7. Vuelta atrás

- GCP: volver a levantar la versión antigua (queda detenida, no borrada) y restaurar `_redirects` del sitio.
- Supabase: los cambios son aditivos; el respaldo previo permite volver.
- Firestore: la versión nueva solo agrega colecciones `niv_*` y escribe en las existentes con el mismo formato que la antigua.

## Decisiones de Claude (revisar)

- Volver `nivel_usuario` a subcolección (como estaba en Firestore) en vez de colección plana: así se comparte con la versión antigua.
- Agentes sin puerto público y quitar `/agents/*` de `_redirects`.
- Docker Compose solo con backend y agentes; sin Docker si falta disco.
- TTL de `niv_generadas` con campo `expira_en`.
- Pruebas locales con el emulador de Firestore cuando sea posible.

## Queda a criterio de quien construye

- Si centralizar el acceso a Firestore en un servicio (`firestore.service.ts` / `core/firestore.py`) o llamar a `firebase-admin` directo en cada archivo.
- Detalle de cada transacción y la lista final de índices compuestos (salen de las consultas reales).
- Nombre del archivo de variables en GCP y del proceso en `pm2`, si no se usa Docker.
