---
name: autopilot
description: Modo de iteración autónoma sobre la Fase 2 — implementa TODAS las tareas pendientes del plan sin pausas entre tareas, verificando con el gate de tests en cada ciclo. Se detiene solo al completar el plan o al activarse el circuit breaker de 3 intentos (escalación al usuario). Solo debe activarse cuando el usuario lo pida explícitamente.
argument-hint: [nombre-feature (opcional; default = feature activa)]
disable-model-invocation: true
---

# Autopilot: Implementación Autónoma con Circuit Breaker

**Feature objetivo:** $ARGUMENTS

Modo loop sobre la Fase 2: iteras implementar → verificar → marcar progreso hasta
terminar el plan, sin pedir confirmación entre tareas. Los guardrails son
deterministas: el hook `Stop` ejecuta los tests en cada ciclo y administra el
contador de intentos del manifest — tú no lo modificas nunca.

## 0. Precondiciones (verificar ANTES de iterar; si falta alguna, DETENTE y repórtalo)

1. Resolver la feature activa (argumento → `.claude/sessions/ACTIVE` → si hay
   ambigüedad, preguntar; nunca adivinar).
2. `manifest_{feature}.json` existe con `phase: "implementacion"` y un
   `test_command` NO nulo. **Sin `test_command` no hay autopilot**: la
   verificación automática es lo que hace seguro el loop. Pide al usuario el
   comando de tests y escríbelo en el manifest antes de empezar.
3. Existe plan consolidado: sesión de contexto con checkboxes de tareas y
   planes en `.claude/doc/{feature}/`. Si no hay plan, indica correr primero
   `/context-flow-framework:worktree` (Fase 1).

## 1. El Loop

Repite hasta que no queden tareas pendientes:

1. **Elegir** la siguiente tarea pendiente (checkbox `- [ ]`) de la sesión de
   contexto, en el orden del plan.
2. **Implementar** esa tarea siguiendo los planes (solo tú implementas; los
   subagentes ya planificaron).
3. **Verificar localmente**: ejecuta el `test_command` del manifest tras cada
   tarea — no acumules varias tareas sin verificar.
4. **Marcar progreso**: checkbox a `- [x]` y una línea en la sección Progreso
   de la sesión (qué se hizo, desviaciones del plan si las hubo).
5. **Continuar** con la siguiente tarea SIN pedir confirmación al usuario.

## 2. Guardrails (no negociables)

- **Regla de 3 intentos** (`${CLAUDE_PLUGIN_ROOT}/rules/error-handling.md`):
  ante un fallo, máximo 3 intentos de corrección documentados. El hook `Stop`
  lleva el contador en `manifest.attempts` de forma determinista: al 3er fallo
  consecutivo te ordenará escalar al usuario con diagnóstico y terminar.
  **NUNCA edites `attempts` a mano** — solo el gate lo resetea (en verde).
- **Alcance cerrado**: implementa lo que está en el plan. Si descubres que el
  plan es inviable o falta una decisión de producto, eso NO se resuelve
  iterando: escala al usuario con el análisis (es un cambio de scope, no un bug).
- **Sin acciones irreversibles**: nada de push, deploy, migraciones destructivas
  ni borrado de datos dentro del loop. Eso queda fuera del autopilot.

## 3. Al Completar Todas las Tareas

1. Ejecutar la suite completa de tests y los linters del proyecto.
2. Actualizar el manifest: `phase` → `"validacion"`.
3. Delegar a `qa-criteria-validator` contra los criterios del discovery e
   implementar su feedback (mismo límite de 3 intentos).
4. Resumen final al usuario: tareas completadas, desviaciones del plan,
   resultado de QA, y preparar el git commit (sin commitear si el usuario no
   lo ha pedido).

## Ejecución Recurrente (opcional)

Para corridas programadas o auto-pautadas (mantenimiento nocturno, retomar un
plan largo), invoca esta skill desde los mecanismos nativos de Claude Code
(`/loop` o routines programadas) en lugar de reimplementar loops con archivos:
los guardrails del manifest y el gate `Stop` aplican igual en cada corrida.
