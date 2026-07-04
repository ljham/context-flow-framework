---
name: discover
description: Fase 0 — Descubrir y refinar requisitos antes de la planificación técnica. Usa el subagente requirements-engineer con técnicas estructuradas (5W1H, JTBD, User Stories) para transformar solicitudes vagas en requisitos claros y medibles.
argument-hint: [idea o solicitud inicial]
---

<initial_request>
$ARGUMENTS
</initial_request>

# Fase 0: Descubrimiento de Requisitos

Ejecutar los siguientes pasos para transformar la idea en requisitos claros:

0. **Auto-instalación del framework (determinista, idempotente):**
   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/scripts/cff-install.sh"
   ```
   El script no hace nada si `.claude/CLAUDE.md` ya existe.

1. **Delegar al subagente `requirements-engineer`:**
   - Pasar la solicitud inicial del usuario
   - El subagente usará técnicas estructuradas:
     - 5W1H (Why, What, Who, When, Where, How)
     - Jobs-to-be-Done framework
     - User Stories con criterios de aceptación
     - Scope clarification (in/out)
     - Success metrics
   - Debe marcar incertidumbres con `[NEEDS CLARIFICATION: pregunta]` en lugar de asumir

2. **El subagente creará:**
   - Archivo de descubrimiento: `.claude/sessions/discovery_{nombre_feature}.md`
   - Problem statement claro
   - User stories completas
   - Criterios de aceptación medibles
   - Definición de scope (in/out)

3. **Validación con usuario:**
   - Revisar el documento de descubrimiento
   - Resolver todos los `[NEEDS CLARIFICATION]` con el usuario
   - Confirmar que refleja correctamente la necesidad

4. **Checkpoint de transición.** Una vez validado:
   - ✅ Problema claramente articulado
   - ✅ Criterios de aceptación medibles
   - ✅ Scope bien definido
   - ✅ Usuario confirma que está completo

   **Entonces continuar con:** `/context-flow-framework:worktree {nombre-feature}` (Fase 1: Planificación)

## Cuándo Usar

- La solicitud es vaga o ambigua ("necesito algo para usuarios")
- Solo hay solución sin problema ("quiero un dashboard")
- Los criterios no son medibles ("debe ser rápido")
- El scope es ambiguo

## Cuándo Saltar

- Los requisitos ya están completamente claros
- Ya existen user stories con criterios medibles
- La feature es muy simple y obvia
