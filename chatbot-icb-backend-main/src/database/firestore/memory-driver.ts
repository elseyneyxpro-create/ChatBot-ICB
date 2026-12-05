import { aplicarUpdate, Doc } from './filtros';
import type { Fila, FsDriver } from './driver';

function validar(v: unknown, dentroDeArreglo = false): void {
  if (Array.isArray(v)) {
    if (dentroDeArreglo) throw new Error('Firestore: arreglo dentro de arreglo');
    v.forEach((x) => validar(x, true));
  } else if (v && typeof v === 'object' && !(v instanceof Date)) {
    Object.values(v).forEach((x) => validar(x, false));
  }
}

const segmentos = (p: string) => p.split('/');

/** Firestore en memoria para pruebas: guarda por camino y valida como Firestore. */
export class MemoryDriver implements FsDriver {
  private readonly docs = new Map<string, Doc>();

  async get(path: string) { return this.docs.has(path) ? structuredClone(this.docs.get(path)!) : null; }

  async set(path: string, data: Doc) {
    validar(data);
    this.docs.set(path, structuredClone(data));
  }

  async create(path: string, data: Doc) {
    if (this.docs.has(path)) throw new Error(`E11000 duplicate key: ${path}`);
    await this.set(path, data);
  }

  async patch(path: string, set: Doc, inc: Doc) {
    const actual = this.docs.get(path);
    if (!actual) return false;
    await this.set(path, aplicarUpdate(actual, { $set: set, $inc: inc }));
    return true;
  }

  async delete(path: string) { this.docs.delete(path); }

  async list(colPath: string, eq: Doc): Promise<Fila[]> {
    const n = segmentos(colPath).length + 1;
    return [...this.docs.entries()]
      .filter(([p, d]) => p.startsWith(`${colPath}/`) && segmentos(p).length === n
        && Object.entries(eq).every(([k, v]) => d[k] === v || (d[k] instanceof Date && v instanceof Date && d[k].getTime() === v.getTime())))
      .map(([path, data]) => ({ path, data: structuredClone(data) }));
  }

  async listGroup(name: string): Promise<Fila[]> {
    return [...this.docs.entries()]
      .filter(([p]) => { const s = segmentos(p); return s.length >= 2 && s[s.length - 2] === name; })
      .map(([path, data]) => ({ path, data: structuredClone(data) }));
  }

  async getMany(paths: string[]) { return Promise.all(paths.map((p) => this.get(p))); }

  // Las transacciones de Firestore se aíslan entre sí; aquí se ejecutan de a una (en fila).
  private fila: Promise<unknown> = Promise.resolve();
  tx<R>(fn: (t: FsDriver) => Promise<R>): Promise<R> {
    const r = this.fila.then(() => fn(this));
    this.fila = r.catch(() => undefined);
    return r;
  }

  // ── Solo para pruebas ──
  datos(path: string) { return this.docs.get(path); }
  sembrar(path: string, data: Doc) { this.docs.set(path, structuredClone(data)); }
}
