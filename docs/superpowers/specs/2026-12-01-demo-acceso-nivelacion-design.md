# Demo: nivelación solo para staff y crack (diseño corto)

Fecha: 2026-12-01 · Rama: `demo-gcp` (no se toca `migracion-vm`). Aprobado por Rodrigo.

## Para qué
En la demo pública los alumnos solo deben usar el chatbot. La nivelación (fases, tests y tutor) la prueban
los profesores (`staff`) y el equipo (`crack`).

## Reglas
| Rol (`whitelist_alumnos.codigo_asignatura`) | Chatbot | Nivelación + tutor | Panel docente |
|---|---|---|---|
| alumno (cualquier otro valor) | sí, si está activo en la whitelist | no | no |
| staff | sí | sí (nuevo) | sí |
| crack | sí | sí | sí + selector de vista |

## Enfoques
1. **Por rol en backend y frontend (elegido).** El backend decide con el rol real; el frontend solo oculta y redirige.
2. Por columna `chatbot_habilitado` (dejar a los alumnos en `true` a mano): descartado, no bloquea la nivelación y un alumno nuevo quedaría sin nada.
3. Ocultar solo en el frontend: descartado, la API seguiría abierta.

## Diseño
- Backend: `AccesoService.chatbotHabilitado(correo)` = existe una fila activa en la whitelist (ya no mira `chatbot_habilitado`).
  La guardia de la nivelación deja pasar `staff` y `dev`; a un alumno le responde 403
  `{ code: 'NIVELACION_CERRADA', message: 'La nivelación no está disponible por ahora.' }`.
- Frontend: `AuthService.puedeNivelacion` = rol real distinto de `alumno` (un crack que "ve como alumno" sigue entrando).
  `nivelacionGuard` → si no puede, a `/app`. Tarjeta del selector y enlace del menú lateral solo si puede.
  Tras el login, el alumno va directo a `/app` (no ve el selector).

## Pruebas
Backend: prueba de la guardia (alumno 403, staff y dev pasan) + build + suite. Frontend: build (sus pruebas necesitan un navegador que aquí no hay).
