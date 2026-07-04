---
name: work
description: Fase 2 — Implementar una feature siguiendo los planes consolidados por los subagentes. Solo el agente principal implementa código.
argument-hint: [nombre-feature (opcional; default = feature activa)]
---

# Fase 2: Implementación

**Feature objetivo:** $ARGUMENTS

1. **Resolver la feature activa:**
   - Si se pasó un nombre como argumento, usar ese
   - Si no, leer `.claude/sessions/ACTIVE` (lo escribe `/worktree`)
   - Si no existe ACTIVE ni argumento y hay múltiples `context_session_*.md`,
     PREGUNTAR al usuario cuál — nunca adivinar

2. **Cargar contexto completo:**
   - Leer `.claude/sessions/context_session_{feature}.md`
   - Leer `.claude/sessions/manifest_{feature}.json` (fase, test_command, intentos)
   - Leer todos los planes de `.claude/doc/{feature}/`

3. **Implementar el plan paso a paso:**
   - Seguir el plan consolidado de todos los subagentes
   - Solo tú implementas código — los subagentes solo planifican
   - Marcar progreso con checkboxes en el archivo de sesión
   - Documentar desviaciones del plan y desafíos encontrados

4. **Verificación continua:**
   - El hook `Stop` del plugin ejecuta `test_command` del manifest automáticamente:
     no podrás terminar con tests rojos
   - Ante fallos, aplica la regla de 3 intentos (`${CLAUDE_PLUGIN_ROOT}/rules/error-handling.md`):
     documenta cada intento en la sesión; al tercero, escala con diagnóstico

5. **Al completar:**
   - Ejecutar linters y suite completa de tests
   - Actualizar el archivo de sesión y el manifest (`phase` → `"validacion"`)
   - Delegar a `qa-criteria-validator` contra los criterios de aceptación del discovery
   - Implementar el feedback del reporte QA e iterar hasta que los criterios pasen
   - Preparar git commit
