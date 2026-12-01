import { aplicarUpdate, coincide, desdeStore, limpiar, ordenar } from './filtros';

describe('filtros (lógica pura del adaptador)', () => {
  it('desdeStore convierte Timestamp (objetos con toDate) a Date, también anidados', () => {
    const fecha = new Date('2026-01-02T03:04:05Z');
    const ts = { toDate: () => fecha };
    const r = desdeStore({ a: ts, b: [{ c: ts }], d: { e: ts } }) as any;
    expect(r.a).toBeInstanceOf(Date);
    expect(r.a.getTime()).toBe(fecha.getTime());
    expect(r.b[0].c).toBeInstanceOf(Date);
    expect(r.d.e).toBeInstanceOf(Date);
  });

  it('limpiar quita los undefined (Firestore los rechaza) y deja null', () => {
    expect(limpiar({ a: undefined, b: 1, c: null, d: { e: undefined, f: 2 } })).toEqual({ b: 1, c: null, d: { f: 2 } });
  });

  it('coincide con igualdad, $lt, $gt, $in y fechas', () => {
    const d = { uid: 'u1', n: 5, at: new Date('2026-01-10') };
    expect(coincide(d, { uid: 'u1' })).toBe(true);
    expect(coincide(d, { uid: 'u2' })).toBe(false);
    expect(coincide(d, { n: { $gt: 4, $lt: 6 } })).toBe(true);
    expect(coincide(d, { at: { $lt: new Date('2026-01-05') } })).toBe(false);
    expect(coincide(d, { at: new Date('2026-01-10') })).toBe(true);
    expect(coincide(d, { uid: { $in: ['x', 'u1'] } })).toBe(true);
    expect(coincide({}, { at: { $gt: new Date(0) } })).toBe(false);
  });

  it('ordenar deja al final los documentos sin el campo', () => {
    const docs = [{ id: 'a' }, { id: 'b', t: new Date(2) }, { id: 'c', t: new Date(3) }];
    expect(ordenar(docs, { t: -1 }).map((d) => d.id)).toEqual(['c', 'b', 'a']);
    expect(ordenar(docs, { t: 1 }).map((d) => d.id)).toEqual(['b', 'c', 'a']);
  });

  it('aplicarUpdate soporta $set, $inc y $push con y sin $each', () => {
    const r = aplicarUpdate({ n: 1, l: [1] }, { $set: { x: 'y' }, $inc: { n: 2, m: 1 }, $push: { l: { $each: [2, 3] } } });
    expect(r).toEqual({ n: 3, m: 1, l: [1, 2, 3], x: 'y' });
    expect(aplicarUpdate({}, { $push: { l: 7 } })).toEqual({ l: [7] });
  });

  it('aplicarUpdate rechaza operadores que no conoce', () => {
    expect(() => aplicarUpdate({}, { $rename: { a: 'b' } })).toThrow('$rename');
  });
});
