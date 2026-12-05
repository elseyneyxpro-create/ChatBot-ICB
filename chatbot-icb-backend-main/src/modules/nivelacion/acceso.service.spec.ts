import { AccesoService } from './acceso.service';

const fila = (r: Partial<{ dev: boolean; staff: boolean; activo: boolean }>) => ({ dev: false, staff: false, activo: true, ...r });

describe('AccesoService con caché de 60 s', () => {
  let pg: { queryOne: jest.Mock; query: jest.Mock };
  let acc: AccesoService;
  let ahora = 1_000_000;
  beforeEach(() => {
    pg = { queryOne: jest.fn().mockResolvedValue(fila({ staff: true })), query: jest.fn().mockResolvedValue([{ '?column?': 1 }]) };
    acc = new AccesoService(pg as any);
    ahora = 1_000_000;
    jest.spyOn(Date, 'now').mockImplementation(() => ahora);
  });
  afterEach(() => jest.restoreAllMocks());

  it('rol y chat del mismo correo salen de una sola consulta', async () => {
    expect(await acc.rol('Profe@mail.udp.cl')).toBe('staff');
    expect(await acc.chatbotHabilitado('profe@mail.udp.cl')).toBe(true);
    expect(pg.queryOne).toHaveBeenCalledTimes(1);
  });

  it('pasado el minuto vuelve a consultar', async () => {
    await acc.rol('a@mail.udp.cl');
    ahora += 60_001;
    await acc.rol('a@mail.udp.cl');
    expect(pg.queryOne).toHaveBeenCalledTimes(2);
  });

  it('habilitarChatbot borra la caché de ese correo', async () => {
    await acc.chatbotHabilitado('a@mail.udp.cl');
    await acc.habilitarChatbot('a@mail.udp.cl');
    await acc.chatbotHabilitado('a@mail.udp.cl');
    expect(pg.queryOne).toHaveBeenCalledTimes(2);
  });

  it('sin correo no consulta', async () => {
    expect(await acc.rol(null)).toBe('alumno');
    expect(await acc.chatbotHabilitado(undefined)).toBe(false);
    expect(pg.queryOne).not.toHaveBeenCalled();
  });

  it('dev gana a staff; sin fila activa no hay chat', async () => {
    pg.queryOne.mockResolvedValueOnce(fila({ dev: true, staff: true }));
    expect(await acc.rol('d@mail.udp.cl')).toBe('dev');
    pg.queryOne.mockResolvedValueOnce({ dev: null, staff: null, activo: null });
    expect(await acc.chatbotHabilitado('nadie@mail.udp.cl')).toBe(false);
    expect(await acc.rol('nadie@mail.udp.cl')).toBe('alumno');
  });
});
