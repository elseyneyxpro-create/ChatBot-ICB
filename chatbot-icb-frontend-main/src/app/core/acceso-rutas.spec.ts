import { rutaSinChatbot } from './acceso-rutas';

describe('rutaSinChatbot (demo)', () => {
  it('staff/crack sin chat van a la nivelación', () => {
    expect(rutaSinChatbot(true)).toBe('/nivelacion');
  });
  it('un alumno sin chat (inactivo o fuera de la whitelist) termina en el login con aviso, sin rebotar', () => {
    expect(rutaSinChatbot(false)).toBe('/login?error=not_authorized');
  });
});
