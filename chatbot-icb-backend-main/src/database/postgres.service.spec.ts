import { ConfigService } from '@nestjs/config';
import { PostgresService } from './postgres.service';

describe('PostgresService: conexiones siempre abiertas', () => {
  it('mantiene las conexiones vivas y con latido, y lo detiene al cerrar', async () => {
    const svc = new PostgresService(new ConfigService({ DATABASE_URL: 'postgresql://u:p@127.0.0.1:1/x' }));
    const pool = (svc as any).pool;
    expect(pool.options).toMatchObject({
      keepAlive: true, keepAliveInitialDelayMillis: 30_000, idleTimeoutMillis: 600_000,
      connectionTimeoutMillis: 10_000, query_timeout: 20_000, max: 10,
    });
    expect((svc as any).latido).toBeDefined();
    const clear = jest.spyOn(global, 'clearInterval');
    await svc.onModuleDestroy();
    expect(clear).toHaveBeenCalledWith((svc as any).latido);
  });
});
