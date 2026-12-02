# Demo: nivelación solo para staff y crack — Plan de implementación

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** En `demo-gcp`, los alumnos solo usan el chatbot; la nivelación y su tutor quedan para `staff` y `crack`.

**Architecture:** El backend decide por rol (guardia de NestJS sobre los controladores de nivelación y tutor; acceso al chat = estar activo en la whitelist). El frontend oculta la nivelación y redirige según el rol real.

**Tech Stack:** NestJS 10 + Jest; Angular 18 (signals).

**Spec:** `docs/superpowers/specs/2026-12-01-demo-acceso-nivelacion-design.md`

## Global Constraints
- Solo rama `demo-gcp`.
- Mensaje 403 exacto: `{ code: 'NIVELACION_CERRADA', message: 'La nivelación no está disponible por ahora.' }`.
- Roles: `dev` (crack) y `staff` pueden; `alumno` no. Se usa el rol real, no la "vista" del dev.

## Review Focus
1. Un alumno con `chatbot_habilitado = false` (filas nuevas de la whitelist) igual entra al chatbot. → cubierto por el cambio de SQL de Task 1 (revisión manual del SQL).
2. Un alumno inactivo (`activo = false`) o que no está en la whitelist no entra al chatbot. → mismo SQL (`activo = true`).
3. Un alumno que escribe `/nivelacion` o llama `/api/v1/nivelacion/...` directo: redirección a `/app` y 403. → Task 1 (guardia) y Task 2 (guard de ruta).
4. Un crack en "ver como alumno" sigue viendo la nivelación. → Task 2 usa el rol real.
5. El staff, que antes era enviado a `/profesor` desde `/nivelacion`, ahora entra. → prueba de la guardia (Task 1) y Task 2.

---

### Task 1: Backend — acceso por rol

**Files:**
- Modify: `chatbot-icb-backend-main/src/modules/nivelacion/acceso.service.ts` (`chatbotHabilitado`)
- Modify: `chatbot-icb-backend-main/src/modules/nivelacion/roles.guard.ts` (`SoloAlumnosGuard` → `NivelacionEquipoGuard`)
- Modify: `nivelacion.controller.ts`, `tutor.controller.ts` (usar `NivelacionEquipoGuard`), `nivelacion.module.ts` si declara la guardia
- Test: `chatbot-icb-backend-main/src/modules/nivelacion/roles.guard.spec.ts`

**Interfaces:**
- Produces: `class NivelacionEquipoGuard implements CanActivate` (constructor `(acceso: AccesoService)`); `AccesoService.chatbotHabilitado(correo): Promise<boolean>` = existe fila con `lower(email) = correo` y `activo = true`.

- [ ] **Step 1: Prueba que falla** `roles.guard.spec.ts`: con un `AccesoService` falso cuyo `rol()` devuelve `'alumno'`, `canActivate` lanza `ForbiddenException` con `getResponse()` igual a `{ code: 'NIVELACION_CERRADA', message: 'La nivelación no está disponible por ahora.' }`; con `'staff'` y con `'dev'` devuelve `true`.
- [ ] **Step 2:** `npx jest src/modules/nivelacion/roles.guard` → FAIL (no existe `NivelacionEquipoGuard`).
- [ ] **Step 3:** Implementar la guardia, cambiar los controladores y el SQL de `chatbotHabilitado` (`SELECT EXISTS (SELECT 1 FROM whitelist_alumnos WHERE lower(email) = $1 AND activo = true) AS habilitado`). Actualizar los comentarios de roles en `acceso.service.ts`.
- [ ] **Step 4:** `npx jest && npm run build` → todo PASS, build sin errores; `grep -rn SoloAlumnosGuard src` sin resultados.
- [ ] **Step 5: Commit** `Demo: nivelación solo para staff y crack (backend)`.

### Task 2: Frontend — ocultar y redirigir

**Files:**
- Modify: `chatbot-icb-frontend-main/src/app/core/auth.service.ts` (agregar `puedeNivelacion`)
- Modify: `core/auth.guard.ts` (`nivelacionGuard`), `features/inicio/selector-modulo.component.ts` (tarjeta), `features/shell/shell.component.html` y `.ts` (enlace del menú), `features/auth/login/auth-callback.component.ts` (destino tras el login)

**Interfaces:**
- Produces: `AuthService.puedeNivelacion: Signal<boolean>` = `(currentUser()?.rol ?? 'alumno') !== 'alumno'`.

- [ ] **Step 1:** `nivelacionGuard`: sin sesión → `/login`; `puedeNivelacion()` → `true`; si no → `/app`.
- [ ] **Step 2:** Selector: tarjeta "Nivelación" con `*ngIf="puedeNivelacion()"` (el staff ve Nivelación y Panel docente). Menú lateral: `devSelector && puedeNivelacion()`.
- [ ] **Step 3:** Login: `/inicio` solo si `selectorModulos && puedeNivelacion() && primeraVezHoy()`; si no, `/profesor` para profesor y `/app` para el resto (como hoy).
- [ ] **Step 4:** `npx ng build --configuration development` → build OK; `grep -n "puedeNivelacion" -r src/app` muestra auth.service, auth.guard, selector, shell y auth-callback.
- [ ] **Step 5: Commit** `Demo: nivelación solo para staff y crack (frontend)`.
