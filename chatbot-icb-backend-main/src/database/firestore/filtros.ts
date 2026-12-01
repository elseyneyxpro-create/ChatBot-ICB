/**
 * Lógica pura del adaptador Firestore con forma de MongoDB (demo en GCP).
 * Aquí no hay I/O: filtros, orden, operadores de actualización y conversión de valores.
 */
export type Doc = Record<string, any>;

const esObjetoPlano = (v: unknown): v is Doc =>
  typeof v === 'object' && v !== null && !Array.isArray(v) && !(v instanceof Date) && Object.getPrototypeOf(v) === Object.prototype;

const esOperador = (v: unknown): v is Doc =>
  esObjetoPlano(v) && Object.keys(v).length > 0 && Object.keys(v).every((k) => k.startsWith('$'));

/** Convierte lo que devuelve Firestore a valores JS normales (Timestamp → Date). */
export function desdeStore(v: any): any {
  if (v === null || v === undefined) return v;
  if (typeof v === 'object' && typeof v.toDate === 'function') return v.toDate();
  if (Array.isArray(v)) return v.map(desdeStore);
  if (esObjetoPlano(v)) return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, desdeStore(x)]));
  return v;
}

/** Quita los undefined (Firestore los rechaza). */
export function limpiar<T>(v: T): T {
  if (Array.isArray(v)) return v.map((x) => limpiar(x)) as T;
  if (esObjetoPlano(v)) {
    return Object.fromEntries(Object.entries(v).filter(([, x]) => x !== undefined).map(([k, x]) => [k, limpiar(x)])) as T;
  }
  return v;
}

const valorComparable = (v: unknown) => (v instanceof Date ? v.getTime() : v);

const igual = (a: unknown, b: unknown) => valorComparable(a) === valorComparable(b);

function comparar(a: unknown, b: unknown): number {
  const x = valorComparable(a) as any;
  const y = valorComparable(b) as any;
  if (typeof x === 'string' && typeof y === 'string') return x.localeCompare(y);
  return x < y ? -1 : x > y ? 1 : 0;
}

const leer = (doc: Doc, campo: string) => campo.split('.').reduce<any>((o, k) => (o == null ? undefined : o[k]), doc);

/** ¿El documento cumple el filtro? Soporta igualdad, $lt, $gt, $in (y campos con punto). */
export function coincide(doc: Doc, filtro: Doc): boolean {
  return Object.entries(filtro).every(([campo, cond]) => {
    const v = leer(doc, campo);
    if (!esOperador(cond)) return igual(v, cond);
    return Object.entries(cond).every(([op, x]) => {
      switch (op) {
        case '$lt': return v !== undefined && v !== null && comparar(v, x) < 0;
        case '$gt': return v !== undefined && v !== null && comparar(v, x) > 0;
        case '$in': return (x as unknown[]).some((y) => igual(v, y));
        default: throw new Error(`Filtro no soportado en Firestore: ${op}`);
      }
    });
  });
}

/** Igualdades simples que se pueden mandar a Firestore como where('==') (sin _id). */
export function igualdades(filtro: Doc): Doc {
  return Object.fromEntries(
    Object.entries(filtro).filter(([k, v]) => k !== '_id' && !k.includes('.') && !esOperador(v) && v !== null && v !== undefined),
  );
}

/** Ordena como Mongo; los documentos sin el campo quedan al final. */
export function ordenar<T extends Doc>(docs: T[], spec: Record<string, 1 | -1>): T[] {
  const campos = Object.entries(spec);
  return [...docs].sort((a, b) => {
    for (const [campo, dir] of campos) {
      const va = leer(a, campo);
      const vb = leer(b, campo);
      const fa = va === undefined || va === null;
      const fb = vb === undefined || vb === null;
      if (fa || fb) { if (fa !== fb) return fa ? 1 : -1; continue; }
      const c = comparar(va, vb);
      if (c !== 0) return c * dir;
    }
    return 0;
  });
}

function escribir(doc: Doc, campo: string, valor: unknown) {
  const partes = campo.split('.');
  let o = doc;
  for (const p of partes.slice(0, -1)) {
    if (!esObjetoPlano(o[p])) o[p] = {};
    o = o[p];
  }
  o[partes[partes.length - 1]] = valor;
}

/** Aplica $set, $inc y $push (con o sin $each) sobre una copia del documento. */
export function aplicarUpdate(doc: Doc, upd: Doc): Doc {
  const r = structuredClone(doc);
  for (const [op, campos] of Object.entries(upd)) {
    for (const [campo, valor] of Object.entries(campos as Doc)) {
      switch (op) {
        case '$set': escribir(r, campo, valor); break;
        case '$inc': escribir(r, campo, (Number(leer(r, campo)) || 0) + Number(valor)); break;
        case '$push': {
          const actual = leer(r, campo);
          const nuevos = esObjetoPlano(valor) && '$each' in valor ? (valor.$each as unknown[]) : [valor];
          escribir(r, campo, [...(Array.isArray(actual) ? actual : []), ...nuevos]);
          break;
        }
        default: throw new Error(`Operador no soportado en Firestore: ${op}`);
      }
    }
  }
  return r;
}

/** Id de documento para un tema (Firestore no admite "/" en los ids). */
export const idTema = (tema: string) => String(tema).replace(/\//g, '_');
