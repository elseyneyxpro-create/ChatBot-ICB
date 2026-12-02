/**
 * pm2 para la demo en la máquina de GCP (sin Docker). Toma las variables de deploy/.env.demo.
 *
 * Desde la raíz del repo:
 *   prueba (la versión antigua sigue en el 3000):  BACKEND_PORT=3100 pm2 start deploy/demo/ecosystem.config.js
 *   definitivo:                                    pm2 start deploy/demo/ecosystem.config.js
 * Los agentes escuchan solo en 127.0.0.1 (no quedan abiertos a internet).
 */
const fs = require('fs');
const path = require('path');

const raiz = path.resolve(__dirname, '..', '..');

function leerEnv(archivo) {
  const env = {};
  for (const linea of fs.readFileSync(archivo, 'utf-8').split(/\r?\n/)) {
    const m = /^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*?)\s*$/.exec(linea);
    if (!m || linea.trim().startsWith('#')) continue;
    env[m[1]] = m[2].replace(/^(['"])(.*)\1$/, '$2');
  }
  return env;
}

const e = leerEnv(path.join(raiz, 'deploy', '.env.demo'));
const faltan = ['NETLIFY_URL', 'DATABASE_URL_BACKEND', 'DATABASE_URL_AGENTS', 'JWT_SECRET',
  'GOOGLE_CLIENT_ID', 'GOOGLE_CLIENT_SECRET', 'INTERNAL_SECRET', 'OPENAI_API_KEY'].filter((k) => !e[k]);
if (faltan.length) throw new Error(`Faltan en deploy/.env.demo: ${faltan.join(', ')}`);

const BACKEND_PORT = process.env.BACKEND_PORT || '3000';
const AGENTS_PORT = process.env.AGENTS_PORT || '8010';
const FIREBASE = path.join(raiz, 'deploy', 'demo', 'firebase.json');
const netlify = e.NETLIFY_URL.replace(/\/+$/, '');

module.exports = {
  apps: [
    {
      name: 'axi-agents',
      cwd: path.join(raiz, 'chatbot-icb-agents-service-main'),
      script: '.venv/bin/python',
      args: `-m uvicorn app.main:app --host 127.0.0.1 --port ${AGENTS_PORT}`,
      interpreter: 'none',
      env: {
        OPENAI_API_KEY: e.OPENAI_API_KEY,
        OPENAI_MODEL: e.OPENAI_MODEL || 'gpt-4.1-mini',
        DATABASE_URL: e.DATABASE_URL_AGENTS,
        FIREBASE_CREDENTIALS_PATH: FIREBASE,
        INTERNAL_SECRET: e.INTERNAL_SECRET,
      },
    },
    {
      name: 'axi-backend',
      cwd: path.join(raiz, 'chatbot-icb-backend-main'),
      script: 'dist/main.js',
      env: {
        NODE_ENV: 'production',
        PORT: BACKEND_PORT,
        DATABASE_URL: e.DATABASE_URL_BACKEND,
        FIREBASE_CREDENTIALS_PATH: FIREBASE,
        JWT_SECRET: e.JWT_SECRET,
        JWT_EXPIRES: e.JWT_EXPIRES || '7d',
        GOOGLE_CLIENT_ID: e.GOOGLE_CLIENT_ID,
        GOOGLE_CLIENT_SECRET: e.GOOGLE_CLIENT_SECRET,
        GOOGLE_CALLBACK_URL: `${netlify}/api/auth/google/callback`,
        FRONTEND_URL: netlify,
        CORS_ORIGINS: netlify,
        ALLOWED_DOMAIN: e.ALLOWED_DOMAIN || 'mail.udp.cl',
        PYTHON_BASE_URL: `http://127.0.0.1:${AGENTS_PORT}`,
        PYTHON_INTERNAL_SECRET: e.INTERNAL_SECRET,
        PYTHON_TIMEOUT_MS: e.PYTHON_TIMEOUT_MS || '90000',
        PYTHON_MAX_RETRIES: '0',
      },
    },
  ],
};
