# Changelog

Todos los cambios notables en el Context Optimization Framework serán documentados en este archivo.

El formato está basado en [Keep a Changelog](https://keepachangelog.com/es/1.0.0/),
y este proyecto adhiere a [Semantic Versioning](https://semver.org/lang/es/).

---

## [2.0.0] - 2026-07-03

Release de fundación de la v2, alineada con el estado del arte 2026 (ver
`docs/framework-v2-analisis-y-diseno.md` para el análisis completo).

### Added
- **Skills** (`skills/`): `/discover`, `/worktree`, `/work`, `/ideation` migrados de
  commands a Agent Skills (SKILL.md) — la superficie moderna del ecosistema
- **Reglas compartidas** (`rules/`): `idioma.md`, `error-handling.md`,
  `planner-contract.md` — fuente única de verdad; elimina ~590 líneas duplicadas
  en los 11 agentes
- **Hooks deterministas distribuidos** (`hooks/hooks.json`) con perfiles
  `CFF_PROFILE=minimal|standard|strict`:
  - `Stop`: gate de calidad — ejecuta el `test_command` del manifest e impide
    terminar con tests rojos (exit 2)
  - `PostToolUse` (Write|Edit): auto-format/lint del archivo tocado (ruff, prettier,
    gofmt, rustfmt — detección automática)
  - `SubagentStop`: registro en la sesión activa (reemplaza el TTS específico de Linux)
- **Scripts deterministas** (`scripts/`): `cff-install.sh` (instalación idempotente),
  `cff-feature.sh` (worktree + branch + sesión + manifest + puntero ACTIVE — nombres
  consistentes generados por script, no por el LLM)
- **Manifest estructurado por feature** (`.claude/sessions/manifest_{feature}.json`):
  fase, intentos, branch, worktree, test_command — estado consultable por hooks
- **`bin/cff-init`**: bootstrap portable de inteligencia de código (CodeGraph,
  GitNexus, Repomix MCP) con degradación con gracia y verificación de frescura
- **CI** (`.github/workflows/validate.yml` + `scripts/validate_plugin.py`):
  validación estructural de manifiestos, frontmatter, hooks, scripts y placeholders

### Added (post-fundación)
- **Ruteo de modelos por costo** (`rules/model-routing.md` + frontmatter): tres
  perfiles — razonadores (`model: inherit`, `effort: high`), analistas
  (`model: sonnet`, `effort: medium`: shadcn-ui-architect, ui-ux-analyzer,
  test-engineers, qa-criteria-validator, research-analyst) y tareas mecánicas
  (`model: haiku` pasado por invocación desde el orquestador). Solo alias de
  modelo, nunca IDs con fecha. Guía de delegación añadida al template
- **Skill `/autopilot`**: modo loop autónomo sobre la Fase 2 — implementa todas las
  tareas pendientes del plan verificando con el gate de tests en cada ciclo; requiere
  `test_command` en el manifest; `disable-model-invocation: true` (solo el usuario
  puede activarlo). Integra el patrón "Claude loops" del estado del arte usando los
  guardrails existentes en lugar de archivos LOOP_INSTRUCTIONS artesanales
- **Circuit breaker determinista en `stop-gate.sh`**: el hook administra el contador
  `attempts` del manifest (diseño v2 §5.5) — incrementa en cada fallo, al 3º ordena
  escalar al usuario con diagnóstico, del 4º en adelante abre el circuito (corrige el
  bloqueo potencialmente infinito del gate original) y resetea a 0 con tests verdes

### Changed
- Agentes **agnósticos de stack**: detectan el gestor de paquetes del proyecto
  (elimina "poetry NO pip" hardcodeado en agentes frontend)
- `pydantic-ai-architect`: `model: opus` → `model: inherit`
- **Perfiles razonador/analista en los 11 agentes**: `effort: high` para requisitos
  y arquitectura (requirements-engineer, backend/frontend-developer,
  pydantic-ai-architect, product-strategist) y `effort: medium` para análisis,
  testing, QA e investigación — ruteo por dificultad sin hardcodear modelos
- **Memoria persistente de proyecto** (`memory: project`) en `backend-developer`,
  `frontend-developer` y `qa-criteria-validator`: acumulan convenciones, decisiones
  y baselines de QA entre sesiones en `.claude/agent-memory/`
- CLAUDE.md raíz reescrito como guía del repositorio del plugin (v2); el workflow
  para proyectos de usuarios vive en `templates/CLAUDE.template.md`
- README actualizado al flujo v2 (skills, hooks, manifest, roadmap v2.1–v2.4);
  retirada la tabla de métricas sin instrumentar y el nombre unificado a
  «Context Flow Framework»
- `templates/CLAUDE.template.md`: reescrito slim (517 → ~70 líneas), referencia a
  reglas del plugin en lugar de duplicarlas
- `/work` acepta argumento de feature y usa el puntero `ACTIVE` (elimina la
  ambigüedad del glob con múltiples features)
- Versiones alineadas: plugin.json = marketplace.json = README = 2.0.0
- Descripción del plugin sin claims no medidos

### Fixed
- **Bug worktree/auto-install**: el CLAUDE.md instalado y no commiteado no existía
  dentro del worktree; `cff-feature.sh` ahora lo copia explícitamente
- Placeholders de plantilla sin sustituir (usuario de GitHub y email de ejemplo) en README, CHANGELOG y marketplace.json
- `.gitignore`: excluidos artefactos de índices (`.codegraph/`, `.gitnexus/`,
  `repomix-output.*`)
- Colores de agentes no soportados por la paleta oficial: `lime` → `green`
  (frontend-test-engineer) y `teal` → `cyan` (research-analyst-agent)

### Removed
- `commands/` (migrados a `skills/` — los commands son legacy en el ecosistema actual)
- Templates huérfanos en `templates/claude-code-framework/` (nunca referenciados;
  su contenido vive ahora en `rules/`)
- Hooks frágiles de `settings.json` (TTS pico2wave/paplay específico de Linux) —
  reemplazados por los hooks distribuibles del plugin

### Nota sobre 1.5.0
La versión 1.5.0 (soporte multiidioma) se publicó sin entrada en este CHANGELOG;
sus cambios están descritos en el CLAUDE.md de esa versión.

---

## [1.4.0] - 2025-12-22

### Added
- Auto-instalación de CLAUDE.md en nuevos proyectos
- Template del framework en `templates/CLAUDE.template.md`
- Detección automática de framework en comandos `/discover` y `/worktree`
- Copia automática de CLAUDE.md si no existe en el proyecto actual

### Changed
- Comandos `/discover` y `/worktree` ahora instalan automáticamente el framework
- Mejora de portabilidad del plugin entre proyectos
- Uso de variable `${CLAUDE_PLUGIN_ROOT}` para acceso a templates

### Benefits
- **DX mejorado**: No necesitas copiar manualmente CLAUDE.md a cada proyecto nuevo
- **Cero configuración**: El framework se auto-instala al primer uso
- **Consistencia**: Todos los proyectos usan la misma versión del framework
- **Mantenibilidad**: Actualizar el framework actualiza automáticamente nuevos proyectos

---

## [1.3.0] - 2025-12-14

### Added
- Metodología de planificación UI detallada en `shadcn-ui-architect`
- Verificaciones de calidad en componentes UI
- Protocolo de error handling en `shadcn-ui-architect`
- Metodología de análisis UX completa en `ui-ux-analyzer`
- Análisis heurístico sistemático en `ui-ux-analyzer`
- Protocolo de error handling en `ui-ux-analyzer`
- Flujo de trabajo estructurado en `product-strategist-agent`
- Formato de salida estandarizado en `product-strategist-agent`
- Protocolo de error handling en `product-strategist-agent`
- Metodología de investigación comparativa en `research-analyst-agent`
- Matriz de decisión para análisis técnico en `research-analyst-agent`
- Protocolo de error handling en `research-analyst-agent`

### Changed
- Ampliación de metodología y estructura en agentes UI/UX
- Mejora de calidad de subagentes de diseño
- Estandarización de formato y protocolos en agentes de investigación
- Recategorización de subagentes con separación clara de responsabilidades por fase
- Nueva categoría "Diseño UI/UX (Fase 1-2)" separada de "Validación y QA (Fase 3)"
- `qa-criteria-validator` ahora correctamente categorizado en "Validación y QA (Fase 3)"
- Estandarización de formato de salida en todos los subagentes

---

## [1.2.0] - 2025-12-11

### Added
- **Estrategia de Manejo de Fallos** con regla de 3 intentos (CRÍTICO)
- Protección contra loops infinitos en todas las fases
- Escalación formal al usuario con diagnóstico detallado
- Tracking de intentos en `error_log_{feature}.md`
- Timeouts sugeridos por fase y operación
- Templates de error logging y escalación
- Documentación completa de retry strategies

### Changed
- Sistema de error handling ahora sigue protocolo estructurado
- Subagentes ahora fallan gracefully después de 3 intentos
- Mejora en transparencia de errores para el usuario

---

## [1.1.0] - 2025-12-10

### Added
- **Fase 0: Descubrimiento de Requisitos** (nueva fase)
- Nuevo subagente: `requirements-engineer`
- Nuevo comando slash: `/discover`
- Template de discovery session
- Metodologías estructuradas: 5W1H, JTBD, User Stories
- Documento de salida: `discovery_{feature}.md`

### Changed
- Workflow completo actualizado con fase de descubrimiento
- Sistema ahora detecta requisitos vagos y activa Fase 0
- Mejora en clarificación de requisitos antes de planificación técnica

---

## [1.0.0] - 2025-12-01

### Added
- Sistema de 11 subagentes especializados
- 4 comandos slash: `/ideation`, `/worktree`, `/work`, `/discover`
- 4 fases estructuradas: Descubrimiento, Planificación, Implementación, Validación
- Context Engineering con persistencia en Markdown
- Soporte para Git Worktrees
- Subagentes de desarrollo core:
  - `backend-developer`
  - `frontend-developer`
  - `pydantic-ai-architect`
  - `backend-test-engineer`
  - `frontend-test-engineer`
- Subagentes de diseño UI/UX:
  - `shadcn-ui-architect`
  - `ui-ux-analyzer`
- Subagentes de validación:
  - `qa-criteria-validator`
- Subagentes de investigación:
  - `product-strategist-agent`
  - `research-analyst-agent`
- Documentación completa:
  - `framework-claude-code.md`
  - `optimizacion-contexto-explicado.md`
  - `diagrama-framework-explicado.md`
  - `git-worktrees-guide.md`
  - `error-handling-strategy.md`
  - `context-engineering-deep-dive.md`
  - `referencias.md`
- Estructura de archivos `.claude/`:
  - `sessions/` - Contextos de sesión
  - `doc/` - Planes de implementación
  - `research/` - Resultados de investigación
- Soporte para MCPs: context7, playwright-server, memory, n8n-mcp
- Optimización de tokens: 80-90% de reducción comprobada

### Changed
- Separación clara entre planificación (subagentes) y ejecución (agente principal)

---

## Leyenda de Tipos de Cambios

- **Added**: Nuevas features o funcionalidades
- **Changed**: Cambios en funcionalidades existentes
- **Deprecated**: Features que serán removidas en versiones futuras
- **Removed**: Features removidas
- **Fixed**: Corrección de bugs
- **Security**: Correcciones de vulnerabilidades de seguridad

---

## Proceso de Versionado

Este proyecto utiliza [Semantic Versioning](https://semver.org/lang/es/):

- **MAJOR** version (X.0.0): Cambios incompatibles en la API
- **MINOR** version (0.X.0): Nuevas funcionalidades compatibles con versiones anteriores
- **PATCH** version (0.0.X): Correcciones de bugs compatibles con versiones anteriores

---

## Enlaces

- [Documentación Completa](./docs/framework-claude-code.md)
- [Repositorio](https://github.com/ljham/context-flow-framework)
- [Issues](https://github.com/ljham/context-flow-framework/issues)
- [Pull Requests](https://github.com/ljham/context-flow-framework/pulls)
