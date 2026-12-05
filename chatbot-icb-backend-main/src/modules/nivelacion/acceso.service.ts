import { Injectable } from '@nestjs/common';
import { PostgresService } from '../../database/postgres.service';

/**
 * Valores de whitelist_alumnos.codigo_asignatura que identifican al equipo.
 * Los alumnos llevan ahí su sección (ej. CBM1101_VC03). Se comparan sin mayúsculas/minúsculas.
 * Demo pública (rama demo-gcp):
 *   - alumno → solo el chatbot (la nivelación está cerrada)
 *   - staff  → profesores: panel docente, chat y nivelación
 *   - crack  → equipo de desarrollo: todo, más el selector de vista para demos
 */
export const CODIGOS_PROFESOR = ['staff'];
export const CODIGOS_DEV = ['crack'];
export const CODIGOS_STAFF = [...CODIGOS_PROFESOR, ...CODIGOS_DEV];

/** Cuánto se guarda en memoria el rol y el acceso de cada correo. */
export const ACCESO_TTL_MS = 60_000;

/** dev = equipo de desarrollo · staff = profesor · alumno */
export type Rol = 'dev' | 'staff' | 'alumno';

/**
 * Demo pública: cualquiera que esté activo en la whitelist usa el chatbot
 * (ya no se mira whitelist_alumnos.chatbot_habilitado).
 */
@Injectable()
export class AccesoService {
  constructor(private readonly pg: PostgresService) {}

  private readonly cache = new Map<string, { rol: Rol; chat: boolean; exp: number }>();

  /**
   * Rol y acceso al chat en una sola consulta, guardados ACCESO_TTL_MS por correo
   * (desde GCP cada consulta a Supabase cuesta ~170 ms y esto corre en casi todas las peticiones).
   * Un cambio en la whitelist tarda hasta ese tiempo en notarse.
   */
  private async info(correo: string | undefined | null): Promise<{ rol: Rol; chat: boolean }> {
    if (!correo) return { rol: 'alumno', chat: false };
    const clave = correo.toLowerCase();
    const enCache = this.cache.get(clave);
    if (enCache && enCache.exp > Date.now()) return enCache;
    const row = await this.pg.queryOne<{ dev: boolean | null; staff: boolean | null; activo: boolean | null }>(
      `SELECT bool_or(lower(trim(coalesce(codigo_asignatura, ''))) = ANY($2)) AS dev,
              bool_or(lower(trim(coalesce(codigo_asignatura, ''))) = ANY($3)) AS staff,
              bool_or(true) AS activo
         FROM whitelist_alumnos
        WHERE lower(email) = $1 AND activo = true`,
      [clave, CODIGOS_DEV, CODIGOS_PROFESOR],
    );
    const valor = {
      rol: (row?.dev ? 'dev' : row?.staff ? 'staff' : 'alumno') as Rol,
      chat: row?.activo === true,
      exp: Date.now() + ACCESO_TTL_MS,
    };
    this.cache.set(clave, valor);
    return valor;
  }

  /** Chat habilitado = existe una fila activa en la whitelist con ese correo. */
  async chatbotHabilitado(correo: string | undefined | null): Promise<boolean> {
    return (await this.info(correo)).chat;
  }

  /** Rol según las filas activas de la whitelist con ese correo (dev gana a staff). */
  async rol(correo: string | undefined | null): Promise<Rol> {
    return (await this.info(correo)).rol;
  }

  /** Se llama cuando el alumno completa todos los mundos de la nivelación. */
  async habilitarChatbot(correo: string): Promise<boolean> {
    this.cache.delete(correo.toLowerCase());
    const rows = await this.pg.query(
      `UPDATE whitelist_alumnos SET chatbot_habilitado = true
        WHERE lower(email) = $1 AND chatbot_habilitado = false
        RETURNING 1`,
      [correo.toLowerCase()],
    );
    this.cache.delete(correo.toLowerCase()); // también después, por si otra petición la volvió a llenar
    return rows.length > 0;
  }
}
