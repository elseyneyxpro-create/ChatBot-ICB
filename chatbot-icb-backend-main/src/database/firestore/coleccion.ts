import { aplicarUpdate, coincide, desdeStore, Doc, idTema, igualdades, limpiar, ordenar } from './filtros';
import type { Fila, FsDriver } from './driver';

export type ConId<T> = T & { _id: string };

const NIVEL = 'nivel_usuario';
const ultimo = (path: string) => path.slice(path.lastIndexOf('/') + 1);

/** Resultado de find(): se encadena igual que el cursor de MongoDB. */
export class FsCursor<T> {
  private orden?: Record<string, 1 | -1>;
  private tope?: number;

  constructor(private readonly cargar: () => Promise<ConId<T>[]>) {}

  sort(spec: Record<string, 1 | -1>) { this.orden = spec; return this; }
  limit(n: number) { this.tope = n; return this; }

  async toArray(): Promise<ConId<T>[]> {
    let docs = await this.cargar();
    if (this.orden) docs = ordenar(docs, this.orden);
    return this.tope ? docs.slice(0, this.tope) : docs;
  }

  async next(): Promise<ConId<T> | null> {
    return (await this.toArray())[0] ?? null;
  }
}

/**
 * Colección de Firestore con los métodos de MongoDB que usa el backend.
 * `nivel_usuario` vive como subcolección: Perfil_usuario/{uid}/nivel_usuario/{tema}.
 */
export class FsCollection<T = Doc> {
  constructor(private readonly d: FsDriver, private readonly nombre: string, private readonly nuevoId: () => string) {}

  private get esNivel() { return this.nombre === NIVEL; }

  private camino(doc: Doc): string {
    if (this.esNivel) return `Perfil_usuario/${doc.uid}/${NIVEL}/${idTema(doc.tema)}`;
    return `${this.nombre}/${doc._id}`;
  }

  private aDoc(f: Fila): ConId<T> {
    const data = desdeStore(f.data);
    if (this.esNivel) {
      const s = f.path.split('/');
      return { ...data, uid: data.uid ?? s[1], tema: data.tema ?? s[3], _id: s[3] };
    }
    return { ...data, _id: ultimo(f.path) };
  }

  private async filas(filtro: Doc, d: FsDriver): Promise<Fila[]> {
    if (this.esNivel) {
      return typeof filtro.uid === 'string'
        ? d.list(`Perfil_usuario/${filtro.uid}/${NIVEL}`, {})
        : d.listGroup(NIVEL);
    }
    const id = filtro._id;
    if (typeof id === 'string') {
      const data = await d.get(`${this.nombre}/${id}`);
      return data ? [{ path: `${this.nombre}/${id}`, data }] : [];
    }
    if (id && Array.isArray(id.$in)) {
      const paths = (id.$in as string[]).map((x) => `${this.nombre}/${x}`);
      const datos = await d.getMany(paths);
      return paths.flatMap((path, i) => (datos[i] ? [{ path, data: datos[i]! }] : []));
    }
    // Un _id presente pero vacío (undefined/null) no coincide con nada: no recorrer la colección entera.
    if ('_id' in filtro) return [];
    return d.list(this.nombre, igualdades(filtro));
  }

  private async buscar(filtro: Doc, d: FsDriver = this.d): Promise<{ path: string; doc: ConId<T> }[]> {
    return (await this.filas(filtro, d))
      .map((f) => ({ path: f.path, doc: this.aDoc(f) }))
      .filter((x) => coincide(x.doc, filtro));
  }

  private datosAGuardar(doc: Doc): Doc {
    const { _id, ...resto } = doc;
    return limpiar(resto);
  }

  async findOne(filtro: Doc): Promise<ConId<T> | null> {
    return (await this.buscar(filtro))[0]?.doc ?? null;
  }

  find(filtro: Doc = {}, _opciones?: unknown): FsCursor<T> {
    return new FsCursor<T>(async () => (await this.buscar(filtro)).map((x) => x.doc));
  }

  async insertOne(doc: Doc): Promise<{ insertedId: string }> {
    const completo = { ...doc, _id: doc._id ?? this.nuevoId() };
    await this.d.create(this.camino(completo), this.datosAGuardar(completo));
    return { insertedId: completo._id };
  }

  async updateOne(filtro: Doc, upd: Doc, opciones: { upsert?: boolean } = {}): Promise<{ matchedCount: number; upsertedCount: number }> {
    // Ruta directa (un viaje, sin transacción): solo por _id, solo $set/$inc y sin upsert.
    const ops = Object.keys(upd);
    if (!this.esNivel && !opciones.upsert && typeof filtro._id === 'string' && Object.keys(filtro).length === 1
        && ops.length > 0 && ops.every((o) => o === '$set' || o === '$inc')) {
      const ok = await this.d.patch(`${this.nombre}/${filtro._id}`, limpiar(upd.$set ?? {}), upd.$inc ?? {});
      return { matchedCount: ok ? 1 : 0, upsertedCount: 0 };
    }
    return this.d.tx(async (t) => {
      const [hallado] = await this.buscar(filtro, t);
      if (hallado) {
        await t.set(hallado.path, this.datosAGuardar(aplicarUpdate(hallado.doc, upd)));
        return { matchedCount: 1, upsertedCount: 0 };
      }
      if (!opciones.upsert) return { matchedCount: 0, upsertedCount: 0 };
      const base: Doc = { ...igualdades(filtro), _id: typeof filtro._id === 'string' ? filtro._id : this.nuevoId() };
      const nuevo = aplicarUpdate(base, upd);
      await t.set(this.camino(nuevo), this.datosAGuardar(nuevo));
      return { matchedCount: 0, upsertedCount: 1 };
    });
  }

  async deleteOne(filtro: Doc): Promise<{ deletedCount: number }> {
    const [hallado] = await this.buscar(filtro);
    if (!hallado) return { deletedCount: 0 };
    await this.d.delete(hallado.path);
    return { deletedCount: 1 };
  }

  async deleteMany(filtro: Doc): Promise<{ deletedCount: number }> {
    const hallados = await this.buscar(filtro);
    await Promise.all(hallados.map((x) => this.d.delete(x.path)));
    return { deletedCount: hallados.length };
  }

  async countDocuments(filtro: Doc = {}, opciones: { limit?: number } = {}): Promise<number> {
    const n = (await this.buscar(filtro)).length;
    return opciones.limit ? Math.min(n, opciones.limit) : n;
  }

  async findOneAndDelete(filtro: Doc): Promise<ConId<T> | null> {
    return this.d.tx(async (t) => {
      const [hallado] = await this.buscar(filtro, t);
      if (!hallado) return null;
      await t.delete(hallado.path);
      return hallado.doc;
    });
  }
}
