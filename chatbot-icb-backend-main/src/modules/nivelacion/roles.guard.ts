import { CanActivate, ExecutionContext, ForbiddenException, Injectable } from '@nestjs/common';
import { AccesoService } from './acceso.service';

/**
 * Demo pública: la nivelación (y su tutor) solo la usan profesores (staff) y el equipo (dev).
 * Los alumnos tienen solo el chatbot. Va DESPUÉS de AuthGuard('jwt').
 */
@Injectable()
export class NivelacionEquipoGuard implements CanActivate {
  constructor(private readonly acceso: AccesoService) {}

  async canActivate(ctx: ExecutionContext): Promise<boolean> {
    const req = ctx.switchToHttp().getRequest();
    if ((await this.acceso.rol(req.user?.email)) !== 'alumno') return true;
    throw new ForbiddenException({
      code: 'NIVELACION_CERRADA',
      message: 'La nivelación no está disponible por ahora.',
    });
  }
}

/** Herramientas de demo/desarrollo: solo whitelist_alumnos.codigo_asignatura = crack. */
@Injectable()
export class DevGuard implements CanActivate {
  constructor(private readonly acceso: AccesoService) {}

  async canActivate(ctx: ExecutionContext): Promise<boolean> {
    const req = ctx.switchToHttp().getRequest();
    if ((await this.acceso.rol(req.user?.email)) === 'dev') return true;
    throw new ForbiddenException({ code: 'SOLO_DEV', message: 'Solo para el equipo de desarrollo.' });
  }
}
