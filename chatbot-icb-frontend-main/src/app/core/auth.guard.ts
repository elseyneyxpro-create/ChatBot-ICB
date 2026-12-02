import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';
import { AuthService } from './auth.service';
import { rutaSinChatbot } from './acceso-rutas';

export const authGuard: CanActivateFn = async () => {
  const auth = inject(AuthService);
  const router = inject(Router);

  const user = await auth.ensureSession();
  return user ? true : router.parseUrl('/login');
};

/** Chatbot normal: quien no lo tiene habilitado va a la nivelación (staff/crack) o al login con aviso. */
export const chatbotGuard: CanActivateFn = async () => {
  const auth = inject(AuthService);
  const router = inject(Router);

  const user = await auth.ensureSession();
  if (!user) return router.parseUrl('/login');
  return user.chatbotHabilitado || auth.esProfesor() ? true : router.parseUrl(rutaSinChatbot(auth.puedeNivelacion()));
};

/** Nivelación (demo): solo staff y crack. Los alumnos vuelven al chatbot. */
export const nivelacionGuard: CanActivateFn = async () => {
  const auth = inject(AuthService);
  const router = inject(Router);

  const user = await auth.ensureSession();
  if (!user) return router.parseUrl('/login');
  return auth.puedeNivelacion() ? true : router.parseUrl('/app');
};

/** Panel docente: profesores (staff) y dev viendo como profesor. El backend vuelve a validarlo. */
export const staffGuard: CanActivateFn = async () => {
  const auth = inject(AuthService);
  const router = inject(Router);

  const user = await auth.ensureSession();
  if (!user) return router.parseUrl('/login');
  return auth.esProfesor() ? true : router.parseUrl('/app');
};
