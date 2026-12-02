import { ExecutionContext, ForbiddenException } from '@nestjs/common';
import { AccesoService, Rol } from './acceso.service';
import { NivelacionEquipoGuard } from './roles.guard';

const ctx = { switchToHttp: () => ({ getRequest: () => ({ user: { email: 'x@mail.udp.cl' } }) }) } as unknown as ExecutionContext;
const guardia = (rol: Rol) => new NivelacionEquipoGuard({ rol: async () => rol } as unknown as AccesoService);

describe('NivelacionEquipoGuard (demo: nivelación solo para staff y crack)', () => {
  it('bloquea a los alumnos con NIVELACION_CERRADA', async () => {
    const err = await guardia('alumno').canActivate(ctx).catch((e) => e);
    expect(err).toBeInstanceOf(ForbiddenException);
    expect(err.getResponse()).toEqual({ code: 'NIVELACION_CERRADA', message: 'La nivelación no está disponible por ahora.' });
  });

  it('deja pasar a staff y a dev (crack)', async () => {
    expect(await guardia('staff').canActivate(ctx)).toBe(true);
    expect(await guardia('dev').canActivate(ctx)).toBe(true);
  });
});
