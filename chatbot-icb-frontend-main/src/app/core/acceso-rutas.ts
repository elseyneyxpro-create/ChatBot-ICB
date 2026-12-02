/**
 * A dónde va quien no tiene el chatbot (demo):
 *  - staff/crack → a la nivelación
 *  - alumno inactivo o fuera de la whitelist → al login con aviso (destino final, sin rebotar con /nivelacion)
 */
export const rutaSinChatbot = (puedeNivelacion: boolean): string =>
  puedeNivelacion ? '/nivelacion' : '/login?error=not_authorized';
