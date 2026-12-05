import { FieldValue } from 'firebase-admin/firestore';
import type { Firestore, Query, Transaction } from 'firebase-admin/firestore';
import type { Doc } from './filtros';

export interface Fila { path: string; data: Doc }

/** Lo mínimo que el adaptador necesita de Firestore (permite un driver en memoria para pruebas). */
export interface FsDriver {
  get(path: string): Promise<Doc | null>;
  set(path: string, data: Doc): Promise<void>;
  /** Crea el documento; si ya existe lanza `E11000 duplicate key`. Un solo viaje, sin transacción. */
  create(path: string, data: Doc): Promise<void>;
  /** Actualiza campos (`set`) y suma (`inc`) en un documento existente; false si no existe. */
  patch(path: string, set: Doc, inc: Doc): Promise<boolean>;
  delete(path: string): Promise<void>;
  /** Documentos de una colección; `eq` son igualdades que se aplican en Firestore. */
  list(colPath: string, eq: Doc): Promise<Fila[]>;
  /** Documentos de todas las subcolecciones con ese nombre. */
  listGroup(name: string): Promise<Fila[]>;
  getMany(paths: string[]): Promise<(Doc | null)[]>;
  tx<R>(fn: (t: FsDriver) => Promise<R>): Promise<R>;
}

/** Driver real sobre firebase-admin. Con `t` trabaja dentro de una transacción. */
export class AdminDriver implements FsDriver {
  constructor(private readonly db: Firestore, private readonly t?: Transaction) {}

  async get(path: string) {
    const ref = this.db.doc(path);
    const s = this.t ? await this.t.get(ref) : await ref.get();
    return s.exists ? (s.data() as Doc) : null;
  }

  async set(path: string, data: Doc) {
    const ref = this.db.doc(path);
    if (this.t) this.t.set(ref, data);
    else await ref.set(data);
  }

  async create(path: string, data: Doc) {
    const ref = this.db.doc(path);
    if (this.t) { this.t.create(ref, data); return; }
    try {
      await ref.create(data);
    } catch (e: any) {
      if (e?.code === 6) throw new Error(`E11000 duplicate key: ${path}`); // ALREADY_EXISTS
      throw e;
    }
  }

  async patch(path: string, set: Doc, inc: Doc) {
    const cambios: Doc = { ...set };
    for (const [k, v] of Object.entries(inc)) cambios[k] = FieldValue.increment(Number(v));
    try {
      await this.db.doc(path).update(cambios);
      return true;
    } catch (e: any) {
      if (e?.code === 5) return false; // NOT_FOUND
      throw e;
    }
  }

  async delete(path: string) {
    const ref = this.db.doc(path);
    if (this.t) this.t.delete(ref);
    else await ref.delete();
  }

  private async consultar(q: Query): Promise<Fila[]> {
    const s = this.t ? await this.t.get(q) : await q.get();
    return s.docs.map((d) => ({ path: d.ref.path, data: d.data() as Doc }));
  }

  list(colPath: string, eq: Doc) {
    let q: Query = this.db.collection(colPath);
    for (const [k, v] of Object.entries(eq)) q = q.where(k, '==', v);
    return this.consultar(q);
  }

  listGroup(name: string) {
    return this.consultar(this.db.collectionGroup(name));
  }

  async getMany(paths: string[]) {
    if (!paths.length) return [];
    const refs = paths.map((p) => this.db.doc(p));
    const snaps = this.t ? await this.t.getAll(...refs) : await this.db.getAll(...refs);
    return snaps.map((s) => (s.exists ? (s.data() as Doc) : null));
  }

  tx<R>(fn: (t: FsDriver) => Promise<R>): Promise<R> {
    if (this.t) return fn(this);
    return this.db.runTransaction((t) => fn(new AdminDriver(this.db, t)));
  }
}
