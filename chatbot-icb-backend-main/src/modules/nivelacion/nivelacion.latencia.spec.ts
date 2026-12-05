/**
 * Nivelación contra PostgreSQL real + Firestore en memoria, con un retardo fijo por consulta
 * para contar "rondas" (consultas en serie). Se omite si no está PG_TEST_URL.
 *   PG_TEST_URL=postgresql://... npx jest src/modules/nivelacion/nivelacion.latencia
 */
import { readFileSync } from 'fs';
import { join } from 'path';
import { ConflictException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PostgresService } from '../../database/postgres.service';
import { FirestoreService } from '../../database/firestore.service';
import { MemoryDriver } from '../../database/firestore/memory-driver';
import { AccesoService } from './acceso.service';
import { NivelacionService, REGLAS } from './nivelacion.service';

const URL = process.env.PG_TEST_URL;
const suite = URL ? describe : describe.skip;
const RETARDO = 40;
const pausa = (ms: number) => new Promise((r) => setTimeout(r, ms));

suite('Nivelación en pocas rondas (PostgreSQL real + Firestore en memoria)', () => {
  jest.setTimeout(60_000);
  let pg: PostgresService;
  let n = 0;

  beforeAll(async () => {
    pg = new PostgresService(new ConfigService({ DATABASE_URL: URL }));
    const crudo = (sql: string) => (pg as any).pool.query(sql);
    await crudo(`DROP SCHEMA IF EXISTS niv_banco CASCADE; DROP SCHEMA IF EXISTS niv_progreso CASCADE;
                 DROP TABLE IF EXISTS public.whitelist_alumnos, public.usuario CASCADE;
                 CREATE TABLE public.usuario (id_user varchar PRIMARY KEY, nombre varchar, seccion varchar, correo varchar NOT NULL UNIQUE);
                 CREATE TABLE public.whitelist_alumnos (email text NOT NULL UNIQUE, nombre_completo text NOT NULL,
                   codigo_asignatura text, id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
                   activo boolean DEFAULT true, created_at timestamptz DEFAULT now());`);
    const sql = readFileSync(join(__dirname, '../../../../deploy/sql/nivelacion.sql'), 'utf-8').replace(/^\\set.*$/m, '');
    await crudo(sql);
    await crudo(`INSERT INTO whitelist_alumnos (email, nombre_completo, codigo_asignatura) VALUES ('alumno.lat@mail.udp.cl', 'Alumno', 'CBM1101')`);
  });
  afterAll(() => pg.onModuleDestroy());

  /** Servicio nuevo, con un alumno nuevo y retardo opcional en cada consulta. */
  function nuevo() {
    const u = { uid: `u-lat-${++n}-${Date.now()}`, email: 'alumno.lat@mail.udp.cl' };
    const mem = new MemoryDriver();
    const fs = new FirestoreService(new ConfigService({}));
    fs.usarDriver(mem);
    const pgx = Object.create(pg) as PostgresService;
    const ctl = { activo: false };
    const lento = <T>(p: Promise<T>) => (ctl.activo ? pausa(RETARDO).then(() => p) : p);
    pgx.query = ((sql: string, params?: unknown[]) => lento(pg.query(sql, params))) as any;
    pgx.queryOne = (async (sql: string, params?: unknown[]) => (await pgx.query(sql, params))[0] ?? null) as any;
    for (const m of ['get', 'set', 'create', 'patch', 'delete', 'list', 'listGroup', 'getMany'] as const) {
      const orig = (mem as any)[m].bind(mem);
      (mem as any)[m] = (...a: unknown[]) => lento(orig(...a));
    }
    const ai = { post: jest.fn().mockResolvedValue({}) };
    const svc = new NivelacionService(pgx, fs, ai as any, new AccesoService(pgx));
    const rondas = async <T>(fn: () => Promise<T>) => {
      ctl.activo = true;
      const t0 = Date.now();
      const r = await fn();
      const t = Date.now() - t0;
      ctl.activo = false;
      return { r, rondas: Math.round(t / RETARDO) };
    };
    return { u, svc, rondas };
  }
  const correcta = async (id: number) => (await pg.queryOne<{ correcta: string }>('SELECT correcta FROM niv_banco.pregunta WHERE id = $1', [id]))!.correcta;
  const nodo1 = async () => (await pg.queryOne<{ id: number }>('SELECT id FROM niv_banco.nodo WHERE mundo_id = 1 AND orden = 1'))!.id;
  const intentos = async (sesion: string) =>
    (await pg.queryOne<{ n: number }>('SELECT count(*)::int AS n FROM niv_progreso.intento WHERE sesion_id = $1', [sesion]))!.n;

  it('mapa y mundo: mismo contenido', async () => {
    const { u, svc } = nuevo();
    const e = await svc.estado(u);
    expect(e.mundos).toHaveLength(5);
    expect(e.mundos[0].desbloqueado).toBe(true);
    expect(e.mundos[1].desbloqueado).toBe(false);
    expect(e.estudiante.chatbot_habilitado).toBe(true);
    const m = await svc.mundo(u, 1);
    expect(m.nodos[0]).toMatchObject({ orden: 1, estado: 'actual' });
    expect(m.nodos[1].estado).toBe('bloqueado');
  });

  it('fase completa: aprueba, avanza el nodo y guarda un intento por respuesta', async () => {
    const { u, svc } = nuevo();
    const nodoId = await nodo1();
    let v: any = await svc.preguntasFase(u, nodoId);
    expect(v.progreso.total).toBe(REGLAS.PREGUNTAS_POR_FASE);
    let r: any;
    while (v?.pregunta ?? v?.id) {
      const p = v.pregunta ?? v;
      r = await svc.responderFase(u, nodoId, { sesion_id: v.sesion_id ?? sesion, pregunta_id: p.id, respuesta: await correcta(p.id) });
      var sesion = v.sesion_id ?? sesion;
      v = r.terminada ? null : { sesion_id: sesion, pregunta: r.siguiente };
    }
    expect(r).toMatchObject({ terminada: true, aprobado: true, fases: 1, xp_ganado: REGLAS.XP_FASE });
    expect(await intentos(sesion)).toBe(REGLAS.PREGUNTAS_POR_FASE);
  });

  it('doble clic en una pregunta: una 409 y un solo intento', async () => {
    const { u, svc } = nuevo();
    const nodoId = await nodo1();
    const v: any = await svc.preguntasFase(u, nodoId);
    const dto = { sesion_id: v.sesion_id, pregunta_id: v.pregunta.id, respuesta: await correcta(v.pregunta.id) };
    const res = await Promise.allSettled([svc.responderFase(u, nodoId, dto), svc.responderFase(u, nodoId, dto)]);
    expect(res.filter((x) => x.status === 'rejected').map((x: any) => x.reason)).toEqual([expect.any(ConflictException)]);
    expect(await intentos(v.sesion_id)).toBe(1);
  });

  it('doble clic en la última pregunta: avanza el nodo y suma XP una sola vez', async () => {
    const { u, svc } = nuevo();
    const nodoId = await nodo1();
    let v: any = await svc.preguntasFase(u, nodoId);
    const sesion = v.sesion_id;
    let p = v.pregunta;
    for (let i = 0; i < REGLAS.PREGUNTAS_POR_FASE - 1; i++) {
      const r: any = await svc.responderFase(u, nodoId, { sesion_id: sesion, pregunta_id: p.id, respuesta: await correcta(p.id) });
      p = r.siguiente;
    }
    const dto = { sesion_id: sesion, pregunta_id: p.id, respuesta: await correcta(p.id) };
    await Promise.allSettled([svc.responderFase(u, nodoId, dto), svc.responderFase(u, nodoId, dto)]);
    const fases = await pg.queryOne<{ fases: number }>('SELECT fases FROM niv_progreso.progreso_nodo WHERE uid = $1 AND nodo_id = $2', [u.uid, nodoId]);
    const est = await pg.queryOne<{ xp: number }>('SELECT xp FROM niv_progreso.estudiante WHERE uid = $1', [u.uid]);
    expect(fases!.fases).toBe(1);
    expect(est!.xp).toBe(REGLAS.XP_FASE);
  });

  it('pocas rondas: mapa ≤ 2, mundo ≤ 2, abrir fase ≤ 4, responder ≤ 5', async () => {
    const { u, svc, rondas } = nuevo();
    const nodoId = await nodo1();
    await svc.estado(u); // calentamiento (cachés de acceso y modo dev)
    const e = await rondas(() => svc.estado(u));
    const m = await rondas(() => svc.mundo(u, 1));
    const f = await rondas(() => svc.preguntasFase(u, nodoId));
    const v: any = f.r;
    const resp = await correcta(v.pregunta.id);
    const r = await rondas(() => svc.responderFase(u, nodoId, { sesion_id: v.sesion_id, pregunta_id: v.pregunta.id, respuesta: resp }));
    console.log(`rondas → mapa ${e.rondas}, mundo ${m.rondas}, fase ${f.rondas}, responder ${r.rondas}`);
    expect(e.rondas).toBeLessThanOrEqual(2);
    expect(m.rondas).toBeLessThanOrEqual(2);
    expect(f.rondas).toBeLessThanOrEqual(4);
    expect(r.rondas).toBeLessThanOrEqual(5);
  });
});
