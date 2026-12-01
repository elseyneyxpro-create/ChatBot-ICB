import { ConfigService } from '@nestjs/config';
import { FirestoreService } from '../../database/firestore.service';
import { MemoryDriver } from '../../database/firestore/memory-driver';
import { ChatsService } from './chats.service';

describe('ChatsService sobre Firestore', () => {
  let chats: ChatsService;
  beforeEach(() => {
    const fs = new FirestoreService(new ConfigService({}));
    fs.usarDriver(new MemoryDriver());
    chats = new ChatsService(fs);
  });

  it('crea un chat, agrega hilos enlazados y los devuelve en orden', async () => {
    const c = await chats.create('u1', 'Derivadas');
    const h1 = await chats.appendHilo(c.id, 'u1', { input: 'hola', output: 'r1' });
    await new Promise((r) => setTimeout(r, 2));
    const h2 = await chats.appendHilo(c.id, 'u1', { input: 'otra', output: 'r2' });
    expect([h1.count, h2.count]).toEqual([1, 2]);
    const chat = await chats.get(c.id, 'u1');
    expect(chat).toMatchObject({ id_head: h1.hiloId, id_tail: h2.hiloId, total_hilos: 2 });
    const hist = await chats.loadHistory(c.id, 'u1');
    expect(hist.map((h: any) => h.output)).toEqual(['r1', 'r2']);
    expect(hist[0]).toMatchObject({ id: h1.hiloId, id_next: h2.hiloId });
  });

  it('no deja ver ni borrar chats de otro usuario, y borrar limpia sus hilos', async () => {
    const c = await chats.create('u1', 'x');
    await chats.appendHilo(c.id, 'u1', { input: 'a', output: 'b' });
    await expect(chats.get(c.id, 'u2')).rejects.toThrow('no te pertenece');
    await chats.remove(c.id, 'u1');
    expect(await chats.list('u1')).toEqual([]);
  });
});
