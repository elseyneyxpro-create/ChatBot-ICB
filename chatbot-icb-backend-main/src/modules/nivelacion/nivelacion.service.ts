import {
  BadRequestException, ConflictException, ForbiddenException, Injectable, Logger, NotFoundException,
} from '@nestjs/common';
import { PostgresService } from '../../database/postgres.service';
import { FirestoreService } from '../../database/firestore.service';
import { AiService } from '../ai/ai.service';
import { ACCESO_TTL_MS, AccesoService } from './acceso.service';
import { NIVELES, Nivel } from './nivelacion.dto';


/** Reglas del juego (las mismas de la maqueta). */
export const REGLAS = {
  FASES_POR_NODO: 4,
  PREGUNTAS_POR_FASE: 4,
  /** Fases de nodo (cola estilo Duolingo): veces que una pregunta fallada vuelve al final de la cola. */
  REINTENTOS_POR_PREGUNTA: 2,
  PREGUNTAS_POR_TEST: 10,
  PUNTAJE_APROBAR: 70,
  XP_FASE: 10,
  XP_TEST_FASE_1: 250,
  XP_TEST_FASE_2: 500,
  XP_ENTRENAR: 5,
  ANALIZAR_CADA_N_ENTRENAMIENTOS: 5,
  XP_POR_NIVEL: 100,
};

type Usuario = { uid: string; email: string };
type PreguntaBanco = {
  id: number; mundo_id: number | null; nodo_id: number | null; dificultad: string;
  enunciado: string; alternativas: string[]; correcta: string; explicacion: string | null;
};

const siguienteNivel = (n: Nivel): Nivel => NIVELES[Math.min(NIVELES.indexOf(n) + 1, NIVELES.length - 1)];
const shuffle = <T>(a: T[]): T[] => {
  const r = [...a];
  for (let i = r.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [r[i], r[j]] = [r[j], r[i]]; }
  return r;
};
/** Lo que ve el alumno: sin respuesta correcta ni explicación. */
const publica = (p: PreguntaBanco) => ({ id: p.id, enunciado: p.enunciado, alternativas: p.alternativas });

/** Una pregunta dentro de la pasada por la fase de un nodo. */
interface PreguntaEnFase {
  id: number;
  /** Orden en que se muestran las alternativas (se baraja cada vez que vuelve a la cola) */
  alternativas: string[];
  intentos: number;
  /** null mientras no se responde por primera vez. Es lo que cuenta para el puntaje. */
  primer_correcto: boolean | null;
  respuesta_inicial: string | null;
  /** Intento de la primera respuesta (para la retroalimentación y para abrir el tutor) */
  intento_id: string | null;
  estado: 'pendiente' | 'lograda' | 'no_lograda';
}

/** Pasada por la fase de un nodo (Mongo, niv_fase_sesion). Se retoma si el alumno sale a la mitad. */
interface SesionFase {
  _id: string;
  uid: string;
  nodo_id: number;
  mundo_id: number;
  repaso: boolean;
  fase: number;
  preguntas: PreguntaEnFase[];
  /** Ids en el orden en que faltan por responder; la primera es la actual */
  cola: number[];
  terminada: boolean;
  resultado?: Record<string, unknown>;
  /** Evita registrar dos veces la misma respuesta (doble clic, dos pestañas) */
  version: number;
  created_at: Date;
  updated_at: Date;
}

/** Una pasada sin terminar se retoma si se usó hace menos de esto. */
const RETOMAR_FASE_MS = 24 * 3600 * 1000;

/** Baraja las alternativas procurando que no queden en el mismo orden que antes. */
const rebarajar = (a: string[]): string[] => {
  for (let k = 0; k < 5; k++) {
    const r = shuffle(a);
    if (r.some((x, i) => x !== a[i])) return r;
  }
  return a;
};

@Injectable()
export class NivelacionService {
  private readonly logger = new Logger(NivelacionService.name);

  constructor(
    private readonly pg: PostgresService,
    private readonly fs: FirestoreService,
    private readonly ai: AiService,
    private readonly acceso: AccesoService,
  ) {}

  // ── Estudiante ───────────────────────────────────────────────────────────

  /**
   * Crea/lee el estudiante. El nivel NO lo elige el alumno: la primera vez se toma de
   * whitelist_alumnos.nivel_inicial (lo cargan los profesores) y después lo ajusta el agente analista.
   */
  async estudiante(u: Usuario) {
    return this.pg.queryOne<{ uid: string; nivel: Nivel; xp: number; entrenamientos: number }>(
      `INSERT INTO niv_progreso.estudiante (uid, correo, nivel)
       VALUES ($1, $2, COALESCE(
         (SELECT nivel_inicial FROM whitelist_alumnos WHERE lower(email) = $2 ORDER BY activo DESC LIMIT 1),
         'Principiante'))
       ON CONFLICT (uid) DO UPDATE
         SET correo = EXCLUDED.correo,
             nivel  = COALESCE(niv_progreso.estudiante.nivel, EXCLUDED.nivel)
       RETURNING uid, nivel, xp, entrenamientos`,
      [u.uid, u.email?.toLowerCase() ?? null],
    );
  }

  private async nivelRequerido(u: Usuario): Promise<Nivel> {
    return (await this.estudiante(u)).nivel;
  }

  private async sumarXp(uid: string, xp: number) {
    if (xp > 0) await this.pg.query('UPDATE niv_progreso.estudiante SET xp = xp + $2, updated_at = now() WHERE uid = $1', [uid, xp]);
  }

  // ── Mapa ─────────────────────────────────────────────────────────────────

  // ── Modo dev (equipo, para demos) ────────────────────────────────────────
  // Se guarda en Mongo (niv_dev) por cuenta; solo lo puede cambiar el rol dev (DevGuard).
  private get dev() { return this.fs.col('niv_dev'); }

  /** Modo dev guardado ACCESO_TTL_MS por usuario (cada lectura en Firestore cuesta ~220 ms desde GCP). */
  private readonly devCache = new Map<string, { v: boolean; exp: number }>();

  async devDesbloqueo(uid: string): Promise<boolean> {
    const c = this.devCache.get(uid);
    if (c && c.exp > Date.now()) return c.v;
    const v = (await this.dev.findOne({ _id: uid as any }))?.desbloquear === true;
    this.devCache.set(uid, { v, exp: Date.now() + ACCESO_TTL_MS });
    return v;
  }

  async cambiarDevDesbloqueo(uid: string, desbloquear: boolean) {
    await this.dev.updateOne({ _id: uid as any }, { $set: { desbloquear, updated_at: new Date() } }, { upsert: true });
    this.devCache.set(uid, { v: desbloquear, exp: Date.now() + ACCESO_TTL_MS });
    this.logger.log(`Modo dev ${desbloquear ? 'ON' : 'OFF'} para ${uid}`);
    return { desbloquear };
  }

  // ── Mapa ─────────────────────────────────────────────────────────────────

  /** Mundos con su avance y si están desbloqueados (consulta de mundos y modo dev en paralelo). */
  private async mundosDelAlumno(uid: string) {
    const [mundos, dev] = await Promise.all([
      this.pg.query(
        `SELECT m.id, m.orden, m.titulo, m.descripcion, m.icono,
                count(n.id)::int AS total_nodos,
                count(pn.nodo_id) FILTER (WHERE pn.fases >= $2)::int AS nodos_completados,
                COALESCE(max(pt.fase), 0)::int AS fase_test
           FROM niv_banco.mundo m
           LEFT JOIN niv_banco.nodo n ON n.mundo_id = m.id
           LEFT JOIN niv_progreso.progreso_nodo pn ON pn.nodo_id = n.id AND pn.uid = $1
           LEFT JOIN niv_progreso.progreso_test pt ON pt.mundo_id = m.id AND pt.uid = $1
          WHERE m.activo
          GROUP BY m.id ORDER BY m.orden`,
        [uid, REGLAS.FASES_POR_NODO],
      ),
      this.devDesbloqueo(uid),
    ]);
    // Un mundo se desbloquea cuando todos los anteriores están completados (test fase 2)
    let anterioresCompletos = true;
    const lista = mundos.map((m: any) => {
      const completado = m.fase_test >= 2;
      const r = { ...m, completado, desbloqueado: dev || anterioresCompletos };
      anterioresCompletos = anterioresCompletos && completado;
      return r;
    });
    return { lista, dev };
  }

  async estado(u: Usuario) {
    // Todo en paralelo: desde GCP cada consulta es un viaje de ~170-220 ms
    const [e, { lista, dev }, analisis, chatbotHabilitado] = await Promise.all([
      this.estudiante(u), this.mundosDelAlumno(u.uid), this.ultimoAnalisis(u.uid), this.acceso.chatbotHabilitado(u.email),
    ]);
    return {
      estudiante: {
        nivel: e.nivel,
        xp: e.xp,
        nivel_xp: Math.floor(e.xp / REGLAS.XP_POR_NIVEL) + 1,
        xp_en_nivel: e.xp % REGLAS.XP_POR_NIVEL,
        xp_por_nivel: REGLAS.XP_POR_NIVEL,
        chatbot_habilitado: chatbotHabilitado,
        nivelacion_completa: lista.length > 0 && lista.every((m) => m.completado),
        // Modo dev activo: todo desbloqueado (el front muestra un aviso)
        dev_desbloqueo: dev,
      },
      mundos: lista,
      analisis,
    };
  }

  private desbloqueado(lista: any[], mundoId: number) {
    const m = lista.find((x: any) => x.id === mundoId);
    if (!m) throw new NotFoundException('Mundo no encontrado.');
    if (!m.desbloqueado) throw new ForbiddenException('Este mundo todavía está bloqueado.');
    return m;
  }

  /** Arma la vista del mundo: estado de cada nodo y si el test está disponible. */
  private armarMundo(m: any, nodos: any[], dev: boolean) {
    // Nodo actual = el primero no completado; los siguientes quedan bloqueados
    const idxActual = nodos.findIndex((n: any) => n.fases < REGLAS.FASES_POR_NODO);
    // En modo dev todos los nodos sin completar quedan abiertos
    const lista = nodos.map((n: any, i: number) => ({
      ...n,
      estado: n.fases >= REGLAS.FASES_POR_NODO ? 'completado' : dev || i === idxActual ? 'actual' : 'bloqueado',
    }));
    return {
      mundo: { id: m.id, titulo: m.titulo, descripcion: m.descripcion, icono: m.icono, completado: m.completado },
      nodos: lista,
      test: { fase: m.fase_test, desbloqueado: (dev || idxActual === -1) && lista.length > 0 },
      reglas: REGLAS,
    };
  }

  async mundo(u: Usuario, mundoId: number) {
    const [{ lista, dev }, nodos] = await Promise.all([
      this.mundosDelAlumno(u.uid),
      this.pg.query(
        `SELECT n.id, n.orden, n.titulo, n.descripcion, COALESCE(pn.fases, 0)::int AS fases
           FROM niv_banco.nodo n
           LEFT JOIN niv_progreso.progreso_nodo pn ON pn.nodo_id = n.id AND pn.uid = $2
          WHERE n.mundo_id = $1 ORDER BY n.orden`,
        [mundoId, u.uid],
      ),
    ]);
    return this.armarMundo(this.desbloqueado(lista, mundoId), nodos, dev);
  }

  /** Nodo con su estado para el alumno; lanza 403 si no está en `permitir`. Lo usa también el tutor. */
  async nodoInfo(u: Usuario, nodoId: number, permitir: ('actual' | 'completado')[]) {
    // Los nodos del mundo de ese nodo (con guía) y los mundos del alumno, en una sola ronda
    const [{ lista, dev }, filas] = await Promise.all([
      this.mundosDelAlumno(u.uid),
      this.pg.query<{ id: number; orden: number; titulo: string; descripcion: string | null; guia: string | null; mundo_id: number; fases: number }>(
        `SELECT n.id, n.orden, n.titulo, n.descripcion, n.guia, n.mundo_id, COALESCE(pn.fases, 0)::int AS fases
           FROM niv_banco.nodo n
           LEFT JOIN niv_progreso.progreso_nodo pn ON pn.nodo_id = n.id AND pn.uid = $2
          WHERE n.mundo_id = (SELECT mundo_id FROM niv_banco.nodo WHERE id = $1)
          ORDER BY n.orden`,
        [nodoId, u.uid],
      ),
    ]);
    const n = filas.find((x) => x.id === nodoId);
    if (!n) throw new NotFoundException('Nodo no encontrado.');
    const nodosVista = filas.map(({ guia, mundo_id, ...resto }) => resto);
    const { nodos, mundo } = this.armarMundo(this.desbloqueado(lista, n.mundo_id), nodosVista, dev);
    const nodo = nodos.find((x: any) => x.id === nodoId);
    if (!permitir.includes(nodo.estado)) throw new ForbiddenException('Este nodo todavía está bloqueado.');
    return { ...nodo, mundo_id: n.mundo_id, mundo_titulo: mundo.titulo, descripcion: n.descripcion, guia: n.guia };
  }

  // ── Preguntas del banco ──────────────────────────────────────────────────

  /**
   * Preguntas de práctica para un nodo: primero las del nodo, luego las del mundo, luego las generales.
   * dificultad = null → de todos los niveles (para validar un envío, ver responderFase).
   */
  private async poolNodo(mundoId: number, nodoId: number, dificultad: Nivel | null): Promise<PreguntaBanco[]> {
    return this.pg.query<PreguntaBanco>(
      `SELECT id, mundo_id, nodo_id, dificultad, enunciado, alternativas, correcta, explicacion
         FROM niv_banco.pregunta
        WHERE activa AND tipo = 'nodo' AND ($3::text IS NULL OR dificultad = $3)
          AND (nodo_id = $2 OR (nodo_id IS NULL AND (mundo_id = $1 OR mundo_id IS NULL)))
        ORDER BY CASE WHEN nodo_id = $2 THEN 0 WHEN mundo_id = $1 THEN 1 ELSE 2 END, random()`,
      [mundoId, nodoId, dificultad],
    );
  }

  /** Preguntas del test: la fase 1 a tu nivel, la fase 2 un nivel más arriba. Completa con otros niveles si faltan. */
  private async poolTest(mundoId: number, fase: number, nivel: Nivel): Promise<PreguntaBanco[]> {
    const dif = fase === 1 ? nivel : siguienteNivel(nivel);
    return this.pg.query<PreguntaBanco>(
      `SELECT id, mundo_id, nodo_id, dificultad, enunciado, alternativas, correcta, explicacion
         FROM niv_banco.pregunta
        WHERE activa AND tipo = 'test' AND mundo_id = $1 AND (fase_test IS NULL OR fase_test = $2)
        ORDER BY (dificultad = $3) DESC, random()
        LIMIT $4`,
      [mundoId, fase, dif, REGLAS.PREGUNTAS_POR_TEST],
    );
  }

  /** Corrige en el servidor y registra cada respuesta como intento. */
  private async corregir(
    u: Usuario, contexto: 'fase' | 'test', validas: PreguntaBanco[],
    respuestas: { pregunta_id: number; respuesta: string }[], mundoId: number, nodoId: number | null,
  ) {
    const porId = new Map(validas.map((p) => [p.id, p]));
    const vistas = new Set<number>();
    const resultados: any[] = [];
    for (const r of respuestas) {
      const p = porId.get(r.pregunta_id);
      if (!p || vistas.has(r.pregunta_id)) throw new BadRequestException(`Pregunta ${r.pregunta_id} no válida para esta evaluación.`);
      vistas.add(r.pregunta_id);
      const es_correcto = r.respuesta === p.correcta;
      const fila = await this.pg.queryOne<{ id: string }>(
        `INSERT INTO niv_progreso.intento
           (uid, origen, contexto, pregunta_id, mundo_id, nodo_id, dificultad, enunciado, alternativas, respuesta, correcta, es_correcto)
         VALUES ($1, 'banco', $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)
         RETURNING id`,
        [u.uid, contexto, p.id, mundoId, nodoId ?? p.nodo_id, p.dificultad, p.enunciado,
         JSON.stringify(p.alternativas), r.respuesta, p.correcta, es_correcto],
      );
      resultados.push({
        // intento_id: para pedir la retroalimentación de la IA y abrir el tutor sobre esta pregunta
        intento_id: String(fila?.id ?? ''),
        pregunta_id: p.id, enunciado: p.enunciado, respuesta: r.respuesta,
        es_correcto, correcta: p.correcta, explicacion: p.explicacion,
      });
    }
    const correctas = resultados.filter((r) => r.es_correcto).length;
    return { resultados, puntaje: Math.round((correctas / resultados.length) * 100) };
  }

  // ── Fases de nodo (cola estilo Duolingo) ────────────────────────────────
  //
  // El alumno responde de a una y solo sabe si acertó o no (la correcta nunca llega al navegador).
  // Si falla, la pregunta vuelve al FINAL de la cola con las alternativas en otro orden, hasta
  // REINTENTOS_POR_PREGUNTA veces; si la falla otra vez queda "no lograda". El puntaje (y por lo tanto
  // aprobar la fase) se calcula SOLO con el primer intento de cada pregunta: los reintentos son práctica.

  private get fases() { return this.fs.col<SesionFase>('niv_fase_sesion'); }

  private async preguntasPorId(ids: number[]): Promise<Map<number, PreguntaBanco>> {
    const filas = await this.pg.query<PreguntaBanco>(
      `SELECT id, mundo_id, nodo_id, dificultad, enunciado, alternativas, correcta, explicacion
         FROM niv_banco.pregunta WHERE id = ANY($1::int[])`,
      [ids],
    );
    return new Map(filas.map((p) => [p.id, p]));
  }

  /** Lo que ve el alumno de la pasada: la pregunta actual y cuánto le falta. */
  private async vistaFase(
    s: SesionFase, nodo: { id: number; titulo: string; mundo_id: number; mundo_titulo: string }, bancoSesion?: Map<number, PreguntaBanco>,
  ) {
    const actualId = s.cola[0];
    const ps = s.preguntas.find((p) => p.id === actualId);
    const banco = !actualId ? undefined
      : bancoSesion?.get(actualId) ?? (await this.preguntasPorId([actualId])).get(actualId);
    return {
      sesion_id: s._id,
      nodo: { id: nodo.id, titulo: nodo.titulo, mundo_id: nodo.mundo_id, mundo_titulo: nodo.mundo_titulo },
      fase: s.fase,
      repaso: s.repaso,
      pregunta: ps && banco
        ? { id: ps.id, enunciado: banco.enunciado, alternativas: ps.alternativas, reintento: ps.intentos > 0 }
        : null,
      progreso: this.progresoFase(s),
    };
  }

  private progresoFase(s: SesionFase) {
    return {
      total: s.preguntas.length,
      respondidas: s.preguntas.filter((p) => p.estado !== 'pendiente').length,
      en_cola: s.cola.length,
    };
  }

  async preguntasFase(u: Usuario, nodoId: number) {
    // En paralelo: permiso del nodo, pasada sin terminar (solo lectura) y nivel del alumno
    const [nodo, previa, est] = await Promise.all([
      this.nodoInfo(u, nodoId, ['actual', 'completado']),
      // ¿Hay una pasada sin terminar? Se retoma donde quedó (si sus preguntas siguen en el banco).
      this.fases.find({
        uid: u.uid, nodo_id: nodoId, terminada: false, updated_at: { $gt: new Date(Date.now() - RETOMAR_FASE_MS) },
      }).sort({ updated_at: -1 }).limit(1).next() as Promise<SesionFase | null>,
      this.estudiante(u),
    ]);
    const repaso = nodo.estado === 'completado';
    if (previa && previa.repaso === repaso) {
      const vigentes = await this.preguntasPorId(previa.preguntas.map((p) => p.id));
      if (previa.preguntas.every((p) => vigentes.has(p.id))) return this.vistaFase(previa, nodo, vigentes);
    }

    const nivel = est.nivel;
    const pool = await this.poolNodo(nodo.mundo_id, nodoId, nivel);
    if (!pool.length) throw new NotFoundException('Todavía no hay preguntas cargadas para este nodo y nivel.');
    const elegidas = pool.slice(0, REGLAS.PREGUNTAS_POR_FASE);

    // Limpieza de pasadas viejas de este alumno (abandonadas hace más de una semana), en segundo plano
    this.fases.deleteMany({ uid: u.uid, updated_at: { $lt: new Date(Date.now() - 7 * 24 * 3600 * 1000) } })
      .catch((e) => this.logger.warn(`No se pudieron limpiar fases viejas de ${u.uid}: ${e?.message ?? e}`));
    const s: SesionFase = {
      _id: this.fs.newId(), uid: u.uid, nodo_id: nodoId, mundo_id: nodo.mundo_id, repaso,
      fase: Math.min(nodo.fases + 1, REGLAS.FASES_POR_NODO),
      preguntas: elegidas.map((p) => ({
        id: p.id, alternativas: [...p.alternativas], intentos: 0, primer_correcto: null,
        respuesta_inicial: null, intento_id: null, estado: 'pendiente' as const,
      })),
      cola: elegidas.map((p) => p.id),
      terminada: false, version: 0, created_at: new Date(), updated_at: new Date(),
    };
    await this.fases.insertOne(s);
    return this.vistaFase(s, nodo, new Map(elegidas.map((p) => [p.id, p])));
  }

  async responderFase(u: Usuario, nodoId: number, dto: { sesion_id: string; pregunta_id: number; respuesta: string }) {
    // En paralelo: permiso del nodo, la pasada y la pregunta que se responde (solo lecturas)
    const [nodo, s, actual] = await Promise.all([
      this.nodoInfo(u, nodoId, ['actual', 'completado']),
      this.fases.findOne({ _id: dto.sesion_id, uid: u.uid, nodo_id: nodoId }) as Promise<SesionFase | null>,
      this.preguntasPorId([dto.pregunta_id]),
    ]);
    if (!s) throw new NotFoundException('Esta fase ya no está disponible. Vuelve a empezarla desde el mapa.');
    if (s.terminada) return { ...s.resultado, terminada: true };
    if (s.cola[0] !== dto.pregunta_id) {
      throw new ConflictException('Esa pregunta ya fue respondida. Recarga la fase para seguir.');
    }
    const ps = s.preguntas.find((p) => p.id === dto.pregunta_id)!;
    const banco = actual.get(ps.id);
    if (!banco) throw new NotFoundException('Esta pregunta ya no está en el banco. Vuelve a empezar la fase.');
    if (!ps.alternativas.includes(dto.respuesta)) throw new BadRequestException('Alternativa no válida.');

    const es_correcto = dto.respuesta === banco.correcta;
    ps.intentos += 1;
    const n_intento = ps.intentos;
    if (n_intento === 1) { ps.primer_correcto = es_correcto; ps.respuesta_inicial = dto.respuesta; }
    s.cola.shift();
    if (es_correcto) ps.estado = 'lograda';
    else if (n_intento <= REGLAS.REINTENTOS_POR_PREGUNTA) { ps.alternativas = rebarajar(ps.alternativas); s.cola.push(ps.id); }
    else ps.estado = 'no_lograda';
    s.terminada = s.cola.length === 0;

    // Primero se "reserva" la respuesta (version) para que un doble clic no la registre dos veces.
    // Mientras tanto se leen las demás preguntas de la pasada (para la siguiente y el resultado).
    const [r, bancoSesion] = await Promise.all([
      this.fases.updateOne(
        { _id: s._id, version: s.version },
        { $set: { preguntas: s.preguntas, cola: s.cola, terminada: s.terminada, updated_at: new Date() }, $inc: { version: 1 } },
      ),
      this.preguntasPorId(s.preguntas.map((p) => p.id)),
    ]);
    if (!r.matchedCount) throw new ConflictException('Esa pregunta ya fue respondida. Recarga la fase para seguir.');
    s.version += 1;

    const fila = await this.pg.queryOne<{ id: string }>(
      `INSERT INTO niv_progreso.intento
         (uid, origen, contexto, pregunta_id, mundo_id, nodo_id, dificultad, enunciado, alternativas,
          respuesta, correcta, es_correcto, n_intento, sesion_id)
       VALUES ($1, 'banco', 'fase', $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)
       RETURNING id`,
      [u.uid, banco.id, nodo.mundo_id, nodoId, banco.dificultad, banco.enunciado, JSON.stringify(banco.alternativas),
       dto.respuesta, banco.correcta, es_correcto, n_intento, s._id],
    );
    if (n_intento === 1 && fila) {
      ps.intento_id = String(fila.id);
      // (sin tocar version: la respuesta ya quedó reservada arriba)
      await this.fases.updateOne({ _id: s._id }, { $set: { preguntas: s.preguntas } });
    }

    const base = {
      es_correcto,
      // La pregunta vuelve al final de la cola (solo si falló y le quedan reintentos)
      vuelve_al_final: !es_correcto && ps.estado === 'pendiente',
      no_lograda: ps.estado === 'no_lograda',
      progreso: this.progresoFase(s),
    };
    if (!s.terminada) return { ...base, terminada: false, siguiente: (await this.vistaFase(s, nodo, bancoSesion)).pregunta };

    const resultado = await this.cerrarFase(u, s, nodo, bancoSesion);
    await this.fases.updateOne({ _id: s._id }, { $set: { resultado } });
    return { ...base, ...resultado, terminada: true, siguiente: null };
  }

  /** Puntaje con el primer intento, avance del nodo, XP y el detalle para la pantalla de resultado. */
  private async cerrarFase(u: Usuario, s: SesionFase, nodo: { fases: number; estado: string }, banco: Map<number, PreguntaBanco>) {
    const correctas = s.preguntas.filter((p) => p.primer_correcto).length;
    const puntaje = Math.round((correctas / s.preguntas.length) * 100);
    const aprobado = puntaje >= REGLAS.PUNTAJE_APROBAR;
    const repaso = s.repaso;
    let fases = nodo.fases;
    let xp = 0;
    if (aprobado && !repaso) {
      fases = Math.min(nodo.fases + 1, REGLAS.FASES_POR_NODO);
      xp = REGLAS.XP_FASE;
      await Promise.all([
        this.pg.query(
          `INSERT INTO niv_progreso.progreso_nodo (uid, nodo_id, fases) VALUES ($1, $2, $3)
           ON CONFLICT (uid, nodo_id) DO UPDATE SET fases = GREATEST(niv_progreso.progreso_nodo.fases, EXCLUDED.fases), updated_at = now()`,
          [u.uid, s.nodo_id, fases],
        ),
        this.sumarXp(u.uid, xp),
      ]);
    }
    this.pedirAnalisis(u.uid);
    const resultados = s.preguntas.map((p) => {
      const b = banco.get(p.id);
      return {
        intento_id: p.intento_id ?? '',
        pregunta_id: p.id,
        enunciado: b?.enunciado ?? '',
        // Lo que respondió la primera vez (es lo que cuenta para el puntaje)
        respuesta: p.respuesta_inicial ?? '',
        es_correcto: p.primer_correcto === true,
        intentos: p.intentos,
        lograda: p.estado === 'lograda',
        // Al final sí se muestran: para terminar ya tuvo que acertarla (o agotó los reintentos)
        correcta: b?.correcta ?? '',
        explicacion: b?.explicacion ?? null,
      };
    });
    return { puntaje, aprobado, repaso, fases, nodo_completado: fases >= REGLAS.FASES_POR_NODO, xp_ganado: xp, resultados };
  }

  // ── Test del mundo ───────────────────────────────────────────────────────

  private async testInfo(u: Usuario, mundoId: number) {
    const info = await this.mundo(u, mundoId);
    if (!info.test.desbloqueado) throw new ForbiddenException('Completa todos los nodos para desbloquear el test.');
    if (info.test.fase >= 2) throw new BadRequestException('Ya completaste este mundo.');
    return { ...info, faseActual: info.test.fase + 1 };
  }

  async preguntasTest(u: Usuario, mundoId: number) {
    const [nivel, info] = await Promise.all([this.nivelRequerido(u), this.testInfo(u, mundoId)]);
    const pool = await this.poolTest(mundoId, info.faseActual, nivel);
    if (!pool.length) throw new NotFoundException('Todavía no hay preguntas de test para este mundo.');
    return { mundo: info.mundo, fase: info.faseActual, preguntas: pool.map(publica) };
  }

  async responderTest(u: Usuario, mundoId: number, respuestas: { pregunta_id: number; respuesta: string }[]) {
    const [, info] = await Promise.all([this.nivelRequerido(u), this.testInfo(u, mundoId)]);
    // Valida contra todas las preguntas de test del mundo para esta fase (el pool se sortea al pedirlas)
    const validas = await this.pg.query<PreguntaBanco>(
      `SELECT id, mundo_id, nodo_id, dificultad, enunciado, alternativas, correcta, explicacion
         FROM niv_banco.pregunta
        WHERE activa AND tipo = 'test' AND mundo_id = $1 AND (fase_test IS NULL OR fase_test = $2)`,
      [mundoId, info.faseActual],
    );
    const esperadas = Math.min(REGLAS.PREGUNTAS_POR_TEST, validas.length);
    if (respuestas.length !== esperadas) throw new BadRequestException(`Se esperaban ${esperadas} respuestas.`);

    const { resultados, puntaje } = await this.corregir(u, 'test', validas, respuestas, mundoId, null);
    const aprobado = puntaje >= REGLAS.PUNTAJE_APROBAR;
    let fase = info.test.fase;
    let xp = 0;
    if (aprobado) {
      fase = info.faseActual;
      xp = fase === 2 ? REGLAS.XP_TEST_FASE_2 : REGLAS.XP_TEST_FASE_1;
      await this.sumarXp(u.uid, xp);
    }
    await this.pg.query(
      `INSERT INTO niv_progreso.progreso_test (uid, mundo_id, fase, mejor_puntaje) VALUES ($1, $2, $3, $4)
       ON CONFLICT (uid, mundo_id) DO UPDATE
         SET fase = GREATEST(niv_progreso.progreso_test.fase, EXCLUDED.fase),
             mejor_puntaje = GREATEST(niv_progreso.progreso_test.mejor_puntaje, EXCLUDED.mejor_puntaje),
             updated_at = now()`,
      [u.uid, mundoId, fase, puntaje],
    );
    // ¿Completó TODOS los mundos? → se le habilita el chatbot (whitelist_alumnos.chatbot_habilitado = true)
    let chatbot_desbloqueado = false;
    if (aprobado && fase >= 2) {
      const { estudiante } = await this.estado(u);
      if (estudiante.nivelacion_completa) {
        chatbot_desbloqueado = await this.acceso.habilitarChatbot(u.email);
        if (chatbot_desbloqueado) this.logger.log(`Nivelación completa: chatbot habilitado para ${u.email}`);
      }
    }
    this.pedirAnalisis(u.uid);
    return { puntaje, aprobado, fase, mundo_completado: fase >= 2, chatbot_desbloqueado, xp_ganado: xp, resultados };
  }

  // ── Ejercicios generados por IA (los propone el tutor; antes "modo Entrenar") ──

  private get generadas() { return this.fs.col('niv_generadas'); }

  async generarPregunta(u: Usuario, nodoId: number) {
    const [nivel, nodo] = await Promise.all([this.nivelRequerido(u), this.nodoInfo(u, nodoId, ['actual', 'completado'])]);
    const ejemplos = (await this.poolNodo(nodo.mundo_id, nodoId, nivel)).slice(0, 3)
      .map((p) => ({ enunciado: p.enunciado, alternativas: p.alternativas, correcta: p.correcta }));

    const res = await this.ai.post('/niv/generar', {
      mundo: nodo.mundo_titulo, nodo: nodo.titulo, nivel, ejemplos, guia: nodo.guia ?? '',
    });
    if (!res?.ok || !res.pregunta) throw new BadRequestException('No se pudo generar una pregunta. Intenta de nuevo.');
    const p = res.pregunta as { enunciado: string; alternativas: string[]; correcta: string; explicacion?: string };

    // La pregunta generada vive solo temporalmente (TTL) hasta que el alumno responda:
    // NO entra al banco de preguntas de los profesores.
    // Limpieza por si el índice TTL no existe: borra las que tengan más de 2 horas.
    await this.generadas.deleteMany({ created_at: { $lt: new Date(Date.now() - 2 * 3600 * 1000) } });
    const id = this.fs.newId();
    await this.generadas.insertOne({
      _id: id, uid: u.uid, nodo_id: nodoId, mundo_id: nodo.mundo_id, dificultad: nivel,
      enunciado: p.enunciado, alternativas: p.alternativas, correcta: p.correcta,
      explicacion: p.explicacion ?? null, created_at: new Date(),
    });
    return {
      id, enunciado: p.enunciado, alternativas: p.alternativas,
      nodo: { id: nodo.id, titulo: nodo.titulo, mundo_id: nodo.mundo_id, mundo_titulo: nodo.mundo_titulo },
    };
  }

  /** ¿Sigue disponible para responder? (las generadas vencen a las 2 horas, índice TTL en Mongo) */
  async generadaVigente(u: Usuario, id: string): Promise<boolean> {
    return (await this.generadas.countDocuments({ _id: id, uid: u.uid }, { limit: 1 })) > 0;
  }

  async responderGenerada(u: Usuario, id: string, respuesta: string) {
    const g: any = await this.generadas.findOneAndDelete({ _id: id, uid: u.uid });
    if (!g) throw new NotFoundException('La pregunta expiró o ya fue respondida. Genera una nueva.');
    const es_correcto = respuesta === g.correcta;
    await this.estudiante(u);
    await this.pg.query(
      `INSERT INTO niv_progreso.intento
         (uid, origen, contexto, mundo_id, nodo_id, dificultad, enunciado, alternativas, respuesta, correcta, es_correcto)
       VALUES ($1, 'generada', 'entrenar', $2, $3, $4, $5, $6, $7, $8, $9)`,
      [u.uid, g.mundo_id, g.nodo_id, g.dificultad, g.enunciado, JSON.stringify(g.alternativas), respuesta, g.correcta, es_correcto],
    );
    const xp = es_correcto ? REGLAS.XP_ENTRENAR : 0;
    await this.sumarXp(u.uid, xp);
    const { entrenamientos } = await this.pg.queryOne<{ entrenamientos: number }>(
      `UPDATE niv_progreso.estudiante SET entrenamientos = entrenamientos + 1 WHERE uid = $1 RETURNING entrenamientos`,
      [u.uid],
    );
    if (entrenamientos % REGLAS.ANALIZAR_CADA_N_ENTRENAMIENTOS === 0) this.pedirAnalisis(u.uid);
    return { es_correcto, correcta: g.correcta, explicacion: g.explicacion, xp_ganado: xp };
  }

  // ── Agente analista ──────────────────────────────────────────────────────

  async ultimoAnalisis(uid: string) {
    return this.pg.queryOne(
      `SELECT nivel_sugerido, fortalezas, debilidades, recomendacion, resumen, n_intentos, created_at
         FROM niv_progreso.analisis WHERE uid = $1 ORDER BY created_at DESC LIMIT 1`,
      [uid],
    );
  }

  /** Dispara el análisis en el servicio Python sin hacer esperar al alumno. */
  private pedirAnalisis(uid: string) {
    this.ai.post('/niv/analizar', { uid })
      .catch((e) => this.logger.warn(`No se pudo pedir el análisis de ${uid}: ${e?.message ?? e}`));
  }
}
