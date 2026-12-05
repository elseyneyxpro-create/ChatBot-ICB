import { ConfigService } from '@nestjs/config';
import { FirestoreService } from '../../database/firestore.service';
import { MemoryDriver } from '../../database/firestore/memory-driver';
import { ProfileService } from './profile.service';

describe('ProfileService: lecturas en paralelo y ranking en caché', () => {
  let mem: MemoryDriver;
  let svc: ProfileService;
  let ahora = 5_000_000;
  beforeEach(() => {
    mem = new MemoryDriver();
    mem.sembrar('Perfil_usuario/u1', { profile: { display_name: 'Ana' }, weak_points_text: 'x' });
    mem.sembrar('Perfil_usuario/u1/nivel_usuario/Derivadas', { vof_aciertos: 3, vof_errores: 1 });
    mem.sembrar('Perfil_usuario/u2/nivel_usuario/Límites', { concepto_aciertos: 1 });
    const fs = new FirestoreService(new ConfigService({}));
    fs.usarDriver(mem);
    svc = new ProfileService(fs);
    ahora = 5_000_000;
    jest.spyOn(Date, 'now').mockImplementation(() => ahora);
  });
  afterEach(() => jest.restoreAllMocks());

  it('el ranking se lee una vez por minuto y por combinación de parámetros', async () => {
    const grupo = jest.spyOn(mem, 'listGroup');
    const a = await svc.leaderboard(50, 'aciertos');
    expect(await svc.leaderboard(50, 'aciertos')).toEqual(a);
    expect(grupo).toHaveBeenCalledTimes(1);
    await svc.leaderboard(50, 'aciertos', 'Derivadas');
    expect(grupo).toHaveBeenCalledTimes(2);
    ahora += 60_001;
    await svc.leaderboard(50, 'aciertos');
    expect(grupo).toHaveBeenCalledTimes(3);
  });

  it('el caché no crece sin límite con temas inventados', async () => {
    for (let i = 0; i < 250; i++) await svc.leaderboard(50, 'aciertos', `tema-falso-${i}`);
    expect((svc as any).cache.size).toBeLessThanOrEqual(100);
  });

  it('los temas top también quedan un minuto', async () => {
    const grupo = jest.spyOn(mem, 'listGroup');
    expect(await svc.top5Temas()).toEqual(['Derivadas', 'Límites']);
    await svc.top5Temas();
    expect(grupo).toHaveBeenCalledTimes(1);
  });

  it('getStats lee perfil y temas en paralelo y devuelve lo mismo', async () => {
    jest.restoreAllMocks();
    const orig = { get: mem.get.bind(mem), list: mem.list.bind(mem) };
    mem.get = (p: string) => new Promise((r) => setTimeout(r, 40)).then(() => orig.get(p));
    mem.list = (c: string, e: any) => new Promise((r) => setTimeout(r, 40)).then(() => orig.list(c, e));
    const t0 = Date.now();
    const st = await svc.getStats('u1');
    expect(Date.now() - t0).toBeLessThan(70);
    expect(st).toMatchObject({ total_aciertos: 3, total_errores: 1, weak_points_text: 'x' });
    expect(st.temas).toHaveLength(1);
  });
});
