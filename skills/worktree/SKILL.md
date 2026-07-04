---
name: worktree
description: Fase 1 — Crear la infraestructura de una feature (git worktree aislado, branch, sesión de contexto y manifest) y arrancar la planificación con subagentes.
argument-hint: [nombre-feature]
disable-model-invocation: true
---

<feature_plan>
Nombre de la feature: $ARGUMENTS
</feature_plan>

# Fase 1: Infraestructura de Feature + Planificación

1. **Crear la infraestructura determinista** (worktree, branch, sesión, manifest, puntero ACTIVE — todo lo mecánico lo hace el script, con nombres consistentes):
   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/scripts/cff-feature.sh" "$ARGUMENTS"
   ```
   El script:
   - Sanitiza el nombre e instala el framework si falta
   - Crea `git worktree add ./.trees/feature-{nombre} -b feature/{nombre}`
   - Copia `.claude/CLAUDE.md` dentro del worktree (fix: el worktree parte del estado commiteado)
   - Crea `.claude/sessions/context_session_{nombre}.md` y `manifest_{nombre}.json` DENTRO del worktree
   - Marca la feature como activa (`.claude/sessions/ACTIVE`)

   Si el usuario prefiere trabajar sin worktree (rama en el checkout actual), usar `--no-worktree`.

2. **Cambiar al directorio del worktree** que reportó el script.

3. **Registrar la solicitud** en la sección "Solicitud" del archivo de sesión.

4. **Planificar con subagentes:**
   - Si existe `.claude/sessions/discovery_{nombre}.md`, leerlo primero
   - Determinar qué subagentes planificadores se necesitan según la feature
     (backend-developer, frontend-developer, shadcn-ui-architect, etc.)
   - Ejecutarlos EN PARALELO cuando no se superpongan
   - Cada subagente guarda su plan en `.claude/doc/{nombre}/`

5. **Consolidar:** actualizar el archivo de sesión con el plan consolidado y las
   recomendaciones de subagentes. Actualizar `manifest_{nombre}.json`:
   - `phase` → `"implementacion"` cuando el plan esté validado
   - `test_command` → el comando de tests del proyecto (ej: `"poetry run pytest"`,
     `"npm test"`), detectado del codebase. Esto activa el gate de calidad del hook Stop.

6. Listo para implementar con `/context-flow-framework:work {nombre}`.
