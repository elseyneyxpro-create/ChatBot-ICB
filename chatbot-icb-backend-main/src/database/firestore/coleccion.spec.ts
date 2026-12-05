import { FsCollection } from './coleccion';
import { MemoryDriver } from './memory-driver';

let n = 0;
const nuevoId = () => `id${++n}`;
const col = <T = any>(d: MemoryDriver, nombre: string) => new FsCollection<T>(d, nombre, nuevoId);

describe('FsCollection (forma de Mongo sobre Firestore)', () => {
  let d: MemoryDriver;
  beforeEach(() => { d = new MemoryDriver(); n = 0; });

  it('insertOne + findOne por _id', async () => {
    const c = col(d, 'Chat_nr');
    await c.insertOne({ _id: 'c1', uid: 'u1', nombre: 'Hola' });
    expect(await c.findOne({ _id: 'c1' })).toEqual({ _id: 'c1', uid: 'u1', nombre: 'Hola' });
    expect(d.datos('Chat_nr/c1')).toEqual({ uid: 'u1', nombre: 'Hola' });
    expect(await c.findOne({ _id: 'nada' })).toBeNull();
  });

  it('insertOne sin _id genera uno', async () => {
    const { insertedId } = await col(d, 'X').insertOne({ a: 1 });
    expect(insertedId).toBe('id1');
  });

  it('find + sort desc + limit + next; sin created_at queda al final', async () => {
    const c = col(d, 'Chat_nr');
    await c.insertOne({ _id: 'a', uid: 'u1', created_at: new Date(1) });
    await c.insertOne({ _id: 'b', uid: 'u1', created_at: new Date(3) });
    await c.insertOne({ _id: 'z', uid: 'u1' });
    await c.insertOne({ _id: 'o', uid: 'u2', created_at: new Date(9) });
    const ids = (await c.find({ uid: 'u1' }).sort({ created_at: -1 }).toArray()).map((x) => x._id);
    expect(ids).toEqual(['b', 'a', 'z']);
    expect((await c.find({ uid: 'u1' }).sort({ created_at: 1 }).limit(1).next())?._id).toBe('a');
    expect(await c.find({ uid: 'nadie' }).limit(1).next()).toBeNull();
  });

  it('filtra por fecha con $gt y borra con deleteMany $lt', async () => {
    const c = col(d, 'niv_generadas');
    await c.insertOne({ _id: 'vieja', created_at: new Date(1000) });
    await c.insertOne({ _id: 'nueva', created_at: new Date(5000) });
    expect((await c.find({ created_at: { $gt: new Date(2000) } }).toArray()).map((x) => x._id)).toEqual(['nueva']);
    await c.deleteMany({ created_at: { $lt: new Date(2000) } });
    expect(await c.findOne({ _id: 'vieja' })).toBeNull();
    expect(await c.findOne({ _id: 'nueva' })).not.toBeNull();
  });

  it('find por _id con $in', async () => {
    const c = col(d, 'Perfil_usuario');
    for (const id of ['a', 'b', 'c']) await c.insertOne({ _id: id, profile: { display_name: id } });
    const r = await c.find({ _id: { $in: ['a', 'c', 'x'] } }, { projection: { profile: 1 } }).toArray();
    expect(r.map((x) => x._id).sort()).toEqual(['a', 'c']);
  });

  it('updateOne con version: el segundo intento no coincide (doble clic)', async () => {
    const c = col(d, 'niv_fase_sesion');
    await c.insertOne({ _id: 's1', version: 1, cola: [1, 2] });
    const upd = { $set: { cola: [2] }, $inc: { version: 1 } };
    expect((await c.updateOne({ _id: 's1', version: 1 }, upd)).matchedCount).toBe(1);
    expect((await c.updateOne({ _id: 's1', version: 1 }, upd)).matchedCount).toBe(0);
    expect(await c.findOne({ _id: 's1' })).toEqual({ _id: 's1', version: 2, cola: [2] });
  });

  it('updateOne con upsert e $inc suma desde cero', async () => {
    const c = col(d, 'niv_tutor_uso');
    await c.updateOne({ _id: 'u1:2026-12-01' }, { $inc: { n: 1 } }, { upsert: true });
    await c.updateOne({ _id: 'u1:2026-12-01' }, { $inc: { n: 1 } }, { upsert: true });
    expect(await c.findOne({ _id: 'u1:2026-12-01' })).toEqual({ _id: 'u1:2026-12-01', n: 2 });
  });

  it('updateOne sin upsert sobre algo que no existe no crea nada', async () => {
    const c = col(d, 'X');
    expect((await c.updateOne({ _id: 'no' }, { $set: { a: 1 } })).matchedCount).toBe(0);
    expect(await c.findOne({ _id: 'no' })).toBeNull();
  });

  it('$push con $each agrega mensajes al final', async () => {
    const c = col(d, 'niv_tutor');
    await c.insertOne({ _id: 't1', mensajes: [{ id: 'm0' }] });
    await c.updateOne({ _id: 't1' }, { $push: { mensajes: { $each: [{ id: 'm1' }, { id: 'm2' }] } }, $set: { updated_at: new Date(1) } });
    expect((await c.findOne({ _id: 't1' }))!.mensajes.map((m: any) => m.id)).toEqual(['m0', 'm1', 'm2']);
  });

  it('findOneAndDelete solo borra si coincide el uid', async () => {
    const c = col(d, 'niv_generadas');
    await c.insertOne({ _id: 'g1', uid: 'u1', x: 1 });
    expect(await c.findOneAndDelete({ _id: 'g1', uid: 'otro' })).toBeNull();
    expect(await c.findOneAndDelete({ _id: 'g1', uid: 'u1' })).toEqual({ _id: 'g1', uid: 'u1', x: 1 });
    expect(await c.findOne({ _id: 'g1' })).toBeNull();
  });

  it('countDocuments y deleteOne', async () => {
    const c = col(d, 'niv_generadas');
    await c.insertOne({ _id: 'g1', uid: 'u1' });
    expect(await c.countDocuments({ _id: 'g1', uid: 'u1' }, { limit: 1 })).toBe(1);
    expect(await c.countDocuments({ _id: 'g1', uid: 'u2' }, { limit: 1 })).toBe(0);
    await c.deleteOne({ _id: 'g1' });
    expect(await c.countDocuments({ _id: 'g1' })).toBe(0);
  });

  it('omite undefined y falla con arreglos dentro de arreglos (como Firestore)', async () => {
    const c = col(d, 'X');
    await c.insertOne({ _id: 'a', b: 1, u: undefined });
    expect(d.datos('X/a')).toEqual({ b: 1 });
    await expect(c.insertOne({ _id: 'm', m: [[1]] })).rejects.toThrow('arreglo dentro de arreglo');
  });

  it('insertOne con un _id que ya existe falla (como la clave duplicada de Mongo)', async () => {
    const c = col(d, 'niv_retro');
    await c.insertOne({ _id: 'k', r: 1 });
    await expect(c.insertOne({ _id: 'k', r: 2 })).rejects.toThrow('duplicate');
    expect((await c.findOne({ _id: 'k' }))!.r).toBe(1);
  });

  describe('nivel_usuario como subcolección de Perfil_usuario', () => {
    it('upsert guarda en Perfil_usuario/{uid}/nivel_usuario/{tema} cambiando "/" por "_"', async () => {
      const c = col(d, 'nivel_usuario');
      await c.updateOne({ uid: 'u1', tema: 'Límites/continuidad' }, { $set: { nivel: 'alto' } }, { upsert: true });
      expect(d.datos('Perfil_usuario/u1/nivel_usuario/Límites_continuidad')).toEqual({ uid: 'u1', tema: 'Límites/continuidad', nivel: 'alto' });
      const porUid = await c.find({ uid: 'u1' }).toArray();
      expect(porUid).toHaveLength(1);
      expect(porUid[0]).toMatchObject({ uid: 'u1', tema: 'Límites/continuidad', nivel: 'alto' });
      expect(await c.find({}).toArray()).toHaveLength(1);
    });

    it('lee documentos antiguos sin uid ni tema desde el camino', async () => {
      d.sembrar('Perfil_usuario/u2/nivel_usuario/Derivadas', { vof_aciertos: 3 });
      const c = col(d, 'nivel_usuario');
      expect(await c.find({ uid: 'u2' }).toArray()).toEqual([expect.objectContaining({ uid: 'u2', tema: 'Derivadas', vof_aciertos: 3 })]);
      expect(await c.find({ tema: 'Derivadas' }).toArray()).toHaveLength(1);
      expect(await c.findOne({ uid: 'u2', tema: 'Derivadas' })).toMatchObject({ vof_aciertos: 3 });
    });

    it('updateOne sobre un tema existente lo modifica en su lugar', async () => {
      d.sembrar('Perfil_usuario/u3/nivel_usuario/Integrales', { vof_aciertos: 1 });
      const c = col(d, 'nivel_usuario');
      await c.updateOne({ uid: 'u3', tema: 'Integrales' }, { $inc: { vof_aciertos: 1 } }, { upsert: true });
      expect(d.datos('Perfil_usuario/u3/nivel_usuario/Integrales')).toMatchObject({ vof_aciertos: 2 });
    });

    it('no confunde el perfil con sus temas', async () => {
      await col(d, 'Perfil_usuario').insertOne({ _id: 'u4', profile: { display_name: 'Ana' } });
      d.sembrar('Perfil_usuario/u4/nivel_usuario/Derivadas', { vof_aciertos: 1 });
      expect(await col(d, 'Perfil_usuario').find({}).toArray()).toEqual([{ _id: 'u4', profile: { display_name: 'Ana' } }]);
    });
  });
});

describe('FsCollection: _id vacío no recorre toda la colección', () => {
  it('findOne/find/updateOne con _id undefined devuelven nada sin leer la colección', async () => {
    const d = new MemoryDriver();
    const c = new FsCollection(d, 'Hilo_chat', () => 'x');
    await c.insertOne({ _id: 'h1', id_chat_nr: 'c1' });
    const list = jest.spyOn(d, 'list');
    expect(await c.findOne({ _id: undefined })).toBeNull();
    expect(await c.find({ _id: undefined, id_chat_nr: 'c1' }).toArray()).toEqual([]);
    expect((await c.updateOne({ _id: undefined }, { $set: { a: 1 } })).matchedCount).toBe(0);
    expect(list).not.toHaveBeenCalled();
  });
});

describe('FsCollection: escrituras sin transacción cuando no hace falta', () => {
  let d: MemoryDriver;
  let c: FsCollection;
  beforeEach(() => { d = new MemoryDriver(); c = new FsCollection(d, 'Chat_nr', () => 'nuevo'); });

  it('insertOne no abre transacción y un duplicado sigue fallando', async () => {
    const tx = jest.spyOn(d, 'tx');
    await c.insertOne({ _id: 'a', x: 1 });
    expect(tx).not.toHaveBeenCalled();
    await expect(c.insertOne({ _id: 'a', x: 2 })).rejects.toThrow('duplicate');
    expect((await c.findOne({ _id: 'a' }))!.x).toBe(1);
  });

  it('updateOne por _id con $set/$inc va directo', async () => {
    await c.insertOne({ _id: 'a', n: 1 });
    const tx = jest.spyOn(d, 'tx');
    const r = await c.updateOne({ _id: 'a' }, { $set: { x: 'y', 'm.k': 2 }, $inc: { n: 2 } });
    expect(tx).not.toHaveBeenCalled();
    expect(r.matchedCount).toBe(1);
    expect(await c.findOne({ _id: 'a' })).toEqual({ _id: 'a', n: 3, x: 'y', m: { k: 2 } });
  });

  it('updateOne directo sobre un _id que no existe no lo crea', async () => {
    const r = await c.updateOne({ _id: 'no' }, { $set: { x: 1 } });
    expect(r.matchedCount).toBe(0);
    expect(await c.findOne({ _id: 'no' })).toBeNull();
  });

  it('con version en el filtro, $push, upsert o nivel_usuario sigue usando transacción', async () => {
    await c.insertOne({ _id: 'a', version: 0, l: [] });
    const tx = jest.spyOn(d, 'tx');
    await c.updateOne({ _id: 'a', version: 0 }, { $inc: { version: 1 } });
    await c.updateOne({ _id: 'a' }, { $push: { l: 1 } });
    await c.updateOne({ _id: 'b' }, { $set: { x: 1 } }, { upsert: true });
    await new FsCollection(d, 'nivel_usuario', () => 'z').updateOne({ uid: 'u', tema: 't' }, { $set: { x: 1 } }, { upsert: true });
    expect(tx).toHaveBeenCalledTimes(4);
  });
});
