# Context Flow Framework — Configuración del Proyecto

> Instalado por el plugin `context-flow-framework` v2. Este archivo define el workflow
> del proyecto; las reglas detalladas viven en el plugin (fuente única de verdad) y
> los gates de calidad son hooks deterministas — no dependen de que recuerdes prosa.

## Workflow por Fases

### Pre-Fase 0 (opcional): Ideación
- Para ideas de producto nuevas: `/context-flow-framework:ideation "descripción"`
- Salida: `.claude/research/{nombre}.md`

### Fase 0: Descubrimiento de Requisitos
- Cuando la solicitud sea vaga, ambigua o sin criterios medibles:
  `/context-flow-framework:discover "solicitud"`
- El subagente `requirements-engineer` usa 5W1H, JTBD y User Stories
- Salida: `.claude/sessions/discovery_{feature}.md` — VALIDAR con el usuario antes de continuar
- Saltar solo si los requisitos ya son claros y medibles

### Fase 1: Planificación
- `/context-flow-framework:worktree {nombre-feature}` crea la infraestructura completa
  (worktree, branch, sesión de contexto, manifest) de forma determinista
- Delegar la planificación a subagentes especializados EN PARALELO cuando no se superpongan
- Los subagentes SOLO planifican (guardan planes en `.claude/doc/{feature}/`); NUNCA implementan
- Consolidar el plan en `.claude/sessions/context_session_{feature}.md`
- Al validar el plan: actualizar `manifest_{feature}.json` con `phase: "implementacion"`
  y `test_command` (comando de tests del proyecto — activa el gate de calidad)

### Fase 2: Implementación
- `/context-flow-framework:work [feature]` — solo el agente principal implementa código
- `/context-flow-framework:autopilot [feature]` — variante autónoma: itera todas las
  tareas del plan sin pausas, con circuit breaker de 3 intentos (requiere `test_command`
  en el manifest; actívala solo si el usuario la pide)
- SIEMPRE leer la sesión de contexto y los planes ANTES de trabajar
- SIEMPRE actualizar la sesión de contexto DESPUÉS de cada hito
- El hook `Stop` del plugin ejecuta los tests automáticamente: no se puede terminar
  con tests rojos

### Fase 3: Validación
- Delegar a `qa-criteria-validator` contra los criterios de aceptación del discovery
- Implementar el feedback del reporte QA e iterar hasta que los criterios pasen
- git commit cuando esté completo

## Reglas Compartidas (fuente única en el plugin)

- **Idioma:** documentación en el idioma del proyecto (español por defecto), código en
  inglés. Detalle: `rules/idioma.md` del plugin.
- **Manejo de fallos:** regla de los 3 intentos con escalación diagnóstica. NUNCA
  reintentos infinitos. Detalle: `rules/error-handling.md` del plugin.
- **Subagentes:** planifican e investigan; solo el agente principal implementa.
  Detalle: `rules/planner-contract.md` del plugin.
- **Ruteo de modelos:** los razonadores (requisitos/arquitectura) heredan el modelo
  de la sesión; los analistas (testing/QA/UI/investigación) corren en `sonnet`. Al
  delegar una tarea claramente mecánica (resumir, extraer, clasificar), pasa
  `model: haiku` en esa invocación. Detalle: `rules/model-routing.md` del plugin.

## Convenciones del Proyecto

<!-- Completa esta sección con las convenciones específicas de TU proyecto: -->
<!-- stack, gestor de paquetes, comandos de test/lint, estructura de directorios -->

- **Stack:** (detectar del codebase o declarar aquí)
- **Comando de tests:** (ej: `poetry run pytest`, `npm test`)
- **Comando de lint:** (ej: `ruff check .`, `npm run lint`)

## Estado del Framework en este Proyecto

- Sesiones de contexto: `.claude/sessions/context_session_{feature}.md`
- Manifiestos de features: `.claude/sessions/manifest_{feature}.json`
- Feature activa: `.claude/sessions/ACTIVE`
- Planes de subagentes: `.claude/doc/{feature}/`
- Worktrees: `.trees/feature-{nombre}` (limpiar después de mergear)
- Inteligencia de código (opcional, recomendado): ejecutar `cff-init` para indexar
  el proyecto con CodeGraph/GitNexus y registrar los MCPs
