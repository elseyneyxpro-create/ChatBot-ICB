import { ConfigService } from '@nestjs/config';
import { FirestoreService } from './firestore.service';
import { MemoryDriver } from './firestore/memory-driver';

describe('FirestoreService', () => {
  it('con un driver inyectado, col() guarda y lee', async () => {
    const fs = new FirestoreService(new ConfigService({}));
    fs.usarDriver(new MemoryDriver());
    await fs.col('Chat_nr').insertOne({ _id: 'c1', uid: 'u1' });
    expect(await fs.col('Chat_nr').findOne({ _id: 'c1' })).toEqual({ _id: 'c1', uid: 'u1' });
  });

  it('newId genera ids hex de 24 caracteres distintos', () => {
    const fs = new FirestoreService(new ConfigService({}));
    const a = fs.newId();
    expect(a).toMatch(/^[0-9a-f]{24}$/);
    expect(fs.newId()).not.toBe(a);
  });

  it('sin FIREBASE_CREDENTIALS_PATH avisa claramente al arrancar', () => {
    const fs = new FirestoreService(new ConfigService({}));
    expect(() => fs.onModuleInit()).toThrow('FIREBASE_CREDENTIALS_PATH');
  });
});
