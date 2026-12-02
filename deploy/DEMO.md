# Demo pública: GCP + Supabase + Firestore + Netlify

Guía para montar la versión nueva (chatbot + nivelación + panel docente) en la infraestructura
antigua, sin dominio ni certificado. Rama: `demo-gcp`. Diseño: `docs/superpowers/specs/2026-12-01-demo-gcp-supabase-firestore-design.md`.

```
Navegador ──HTTPS──▶ Netlify (frontend) ──/api/*──▶ GCP 34.51.53.197:3000 (backend) ──▶ agentes (red interna)
                                                         │                                │
                                                         ├──▶ Supabase (PostgreSQL) ◀──────┤
                                                         └──▶ Firestore (chat-icb)  ◀──────┘
```

Sigue los pasos en orden. Cada uno dice cómo comprobar que quedó bien.

---

## 0. Antes de empezar

- [ ] Sube la rama desde tu PC: `git push -u origin demo-gcp`
- [ ] Ten a mano:
  - El JSON de la cuenta de servicio de Firebase (proyecto `chat-icb`). En tu PC está en
    `deploy/migracion/firebase-credentials.json`. Si no, descárgalo en Firebase Console → Configuración
    del proyecto → Cuentas de servicio → Generar nueva clave privada.
  - La contraseña de la base de Supabase.
  - El `.env` del backend de tu PC (JWT_SECRET, GOOGLE_CLIENT_ID, GOOGLE_CLIENT_SECRET) y la OPENAI_API_KEY vigente.
  - La dirección del sitio de Netlify (por ejemplo `https://axiomante.netlify.app`).

## 1. Supabase

1. **Cadena de conexión.** Project Settings → Database → Connection string → **Session pooler**.
   Copia la URL (`postgresql://postgres.REF:CLAVE@aws-0-REGION.pooler.supabase.com:5432/postgres`).
   No uses la "Direct connection": es solo IPv6 y la máquina de GCP no llega.

2. **Respaldo** (antes de tocar nada). Desde tu PC o desde GCP, con `pg_dump` 15 o superior:
   ```bash
   pg_dump "postgresql://postgres.REF:CLAVE@aws-0-REGION.pooler.supabase.com:5432/postgres?sslmode=require" \
     -n public -Fc -f supabase_antes_demo.dump
   ```
   Comprueba que el archivo pesa más de 0 bytes. Guárdalo fuera del repo.

3. **Tablas de la nivelación.** SQL Editor → New query → pega el contenido completo de
   `deploy/sql/nivelacion.sql` → Run. Es idempotente: se puede correr de nuevo sin romper nada.
   No corras `migrar_mundos_cuaderno.sql`.
   Comprueba:
   ```sql
   select count(*) from niv_banco.mundo;   -- 5
   select count(*) from niv_banco.nodo;    -- 26
   select column_name from information_schema.columns
    where table_name = 'whitelist_alumnos' and column_name in ('chatbot_habilitado','carrera','nivel_inicial');  -- 3 filas
   ```

4. **Quiénes entran a la demo.** Agrega al equipo (`crack`) y a los profes (`staff`) a la whitelist.
   Si la tabla pide otra columna obligatoria, cópiala de una fila existente.
   ```sql
   insert into whitelist_alumnos (email, codigo_asignatura, activo, chatbot_habilitado)
   values ('PROFESOR@mail.udp.cl', 'staff', true, true),
          ('INTEGRANTE_EQUIPO@mail.udp.cl', 'crack', true, true);
   ```
   Si el correo ya existe, actualízalo:
   `update whitelist_alumnos set codigo_asignatura = 'staff', chatbot_habilitado = true where lower(email) = 'PROFESOR@mail.udp.cl';`

5. **Que los esquemas nuevos no queden públicos.** Project Settings → API → *Exposed schemas*:
   deben estar solo `public` (y `graphql_public`). Si aparecen `niv_banco` o `niv_progreso`, quítalos.

## 2. Google OAuth

Google Cloud Console → APIs y servicios → Credenciales → cliente `140804255027-…`:
- **Orígenes de JavaScript autorizados:** agrega `https://NOMBRE-DEL-SITIO.netlify.app`
- **URI de redireccionamiento autorizados:** agrega `https://NOMBRE-DEL-SITIO.netlify.app/api/auth/google/callback`

Guarda. El cambio puede tardar unos minutos.

## 3. Máquina de GCP (SSH)

1. **Mira qué hay hoy y cuánto disco queda.**
   ```bash
   df -h /
   docker ps -a 2>/dev/null; pm2 list 2>/dev/null; sudo ss -ltnp | grep -E ':3000|:8009'
   ```
   Anota cómo corre la versión antigua (contenedores o pm2, y en qué carpeta). Eso es lo que vas a detener en el paso 5.

2. **Trae el código.**
   ```bash
   git clone https://github.com/elseyneyxpro-create/ChatBot-ICB.git ~/axiomante-demo   # o git fetch si ya existe
   cd ~/axiomante-demo && git checkout demo-gcp && git pull
   ```

3. **Credenciales y variables** (desde tu PC, con `scp` o `gcloud compute scp`):
   ```bash
   scp deploy/migracion/firebase-credentials.json USUARIO@34.51.53.197:~/axiomante-demo/deploy/demo/firebase.json
   ```
   En GCP: `cp deploy/.env.demo.example deploy/.env.demo` y complétalo con `nano deploy/.env.demo`.

4. **Prueba en el puerto 3100, con la versión antigua todavía funcionando.**
   - Si `df -h /` muestra **3 GB libres o más**, usa Docker:
     ```bash
     cd ~/axiomante-demo/deploy
     BACKEND_PORT=3100 docker compose -f docker-compose.demo.yml --env-file .env.demo up -d --build
     docker compose -f docker-compose.demo.yml --env-file .env.demo exec -e NODE_PATH=/app/node_modules backend node /demo/verificar_firestore.js
     curl -sI localhost:3100/auth/google | head -5
     docker compose -f docker-compose.demo.yml logs --tail=50 backend agents
     ```
   - Si hay **menos de 3 GB**, sin Docker con pm2 (Node 20+ y Python 3.11+). Desde la raíz del repo:
     ```bash
     cd chatbot-icb-backend-main && npm ci --no-audit --no-fund && npm run build && npm prune --omit=dev && npm cache clean --force && cd ..
     cd chatbot-icb-agents-service-main && python3 -m venv .venv && .venv/bin/pip install --no-cache-dir -r requirements.txt && cd ..
     BACKEND_PORT=3100 pm2 start deploy/demo/ecosystem.config.js
     FIREBASE_CREDENTIALS_PATH=deploy/demo/firebase.json NODE_PATH=chatbot-icb-backend-main/node_modules node deploy/demo/verificar_firestore.js
     curl -sI localhost:3100/auth/google | head -5
     pm2 logs axi-backend --lines 50 --nostream; pm2 logs axi-agents --lines 50 --nostream
     ```
     `deploy/demo/ecosystem.config.js` toma las variables de `deploy/.env.demo` (avisa si falta alguna) y deja
     los agentes solo en `127.0.0.1:8010`.

   **Respaldo de Firestore** (ahora, antes de que nadie entre a la demo: la versión nueva escribe en las
   mismas colecciones que la antigua y reescribe cada documento completo al actualizarlo):
   ```bash
   docker compose -f docker-compose.demo.yml --env-file .env.demo exec -T -e NODE_PATH=/app/node_modules \
     backend node /demo/respaldar_firestore.js > ~/firestore_antes_demo.json
   ```
   Con pm2, desde la raíz del repo:
   `FIREBASE_CREDENTIALS_PATH=deploy/demo/firebase.json NODE_PATH=chatbot-icb-backend-main/node_modules node deploy/demo/respaldar_firestore.js > ~/firestore_antes_demo.json`
   Debe terminar con `OK respaldo: N documentos` y el archivo debe pesar más de 0 bytes. Bájalo a tu PC con `scp`.
   (Si el proyecto de Firebase tiene facturación activa, también sirve `gcloud firestore export gs://BUCKET/antes-demo`.)

   **Debe pasar:**
   - `verificar_firestore.js` imprime `OK Firestore (N temas)`.
   - `curl -sI localhost:3100/auth/google` responde `302` y el `Location` trae
     `redirect_uri=https%3A%2F%2FNOMBRE-DEL-SITIO.netlify.app%2Fapi%2Fauth%2Fgoogle%2Fcallback`.
   - Los logs no muestran `self-signed certificate`, `ECONNREFUSED`, ni `password authentication failed`.
     Si aparece `self-signed certificate`, revisa que `DATABASE_URL_BACKEND` termine en `?sslmode=no-verify`.

5. **Reemplazar la versión antigua.** Detén la antigua (sin borrarla) y levanta la nueva en el 3000:
   ```bash
   # versión antigua en Docker:   docker stop <contenedores de la versión antigua>
   # versión antigua en pm2:      pm2 stop <procesos de la versión antigua>
   cd ~/axiomante-demo/deploy
   docker compose -f docker-compose.demo.yml --env-file .env.demo down        # baja la prueba del 3100 (sin -v)
   docker compose -f docker-compose.demo.yml --env-file .env.demo up -d
   curl -sI localhost:3000/auth/google | head -1                               # 302
   docker image prune -f && docker builder prune -f                            # libera disco
   ```
   Con pm2: `pm2 stop icb-backend icb-agents` (la antigua), `pm2 delete axi-backend axi-agents` y
   `pm2 start deploy/demo/ecosystem.config.js` (sin `BACKEND_PORT`, queda en el 3000); luego `pm2 save`.
   Vuelta atrás: `pm2 stop axi-backend axi-agents && pm2 start icb-backend icb-agents && pm2 save`.

## 4. Netlify

El archivo `chatbot-icb-frontend-main/src/_redirects` ya apunta `/api/*` a `http://34.51.53.197:3000`.
- **Si el sitio está conectado a GitHub:** Site configuration → Build & deploy → Branches → Production branch = `demo-gcp`.
  Build: base `chatbot-icb-frontend-main`, comando `npm ci && npx ng build`, publicar `chatbot-icb-frontend-main/dist/icb-chatbot/browser`.
  Luego Deploys → Trigger deploy.
- **Si se sube a mano:** en tu PC, `cd chatbot-icb-frontend-main && npm ci && npx ng build`, y arrastra la carpeta
  `dist/icb-chatbot/browser` a Deploys.

Comprueba: `https://NOMBRE-DEL-SITIO.netlify.app/api/auth/google` debe llevarte a la pantalla de Google.

## 5. Recorrido de prueba

Desde un celular **fuera de la red de la U**, en `https://NOMBRE-DEL-SITIO.netlify.app`:

- [ ] Login con Google (cuenta de la whitelist).
- [ ] Se ve el historial de chats que ya tenía esa cuenta.
- [ ] Chat nuevo: llega la respuesta y los ejercicios de refuerzo; responder uno.
- [ ] Perfil y ranking cargan.
- [ ] Nivelación: completar una fase de un nodo (cola de preguntas, reintentos, cierre).
- [ ] Tutor: responder con alternativas, "No entiendo", "Dame una pista", y que se cierre al llegar a la respuesta.
- [ ] Test del mundo.
- [ ] Con una cuenta `staff`: panel docente y descarga del Excel.

Si algo falla: `docker compose -f docker-compose.demo.yml logs --tail=100 backend agents` y la consola del navegador.

## 6. Vuelta atrás

1. GCP: `docker compose -f docker-compose.demo.yml --env-file .env.demo down` (sin `-v`) y vuelve a levantar
   la versión antigua (`docker start …` o `pm2 start …`).
2. Netlify: Deploys → elige el deploy anterior → **Publish deploy**.
3. Supabase: lo agregado no afecta a la versión antigua. Si hiciera falta volver atrás del todo,
   `pg_restore` del respaldo del paso 1.2.
4. Firestore: la versión nueva agregó colecciones `niv_*` y, en las existentes (`Chat_nr`, `Hilo_chat`,
   `Contexto_chat`, `Perfil_usuario` y sus `nivel_usuario`), reescribe cada documento completo al actualizarlo,
   con los mismos campos. Si algo se ve mal en la versión antigua, el respaldo `firestore_antes_demo.json`
   del paso 3.4 tiene cada documento con su camino.
