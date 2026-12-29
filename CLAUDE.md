# Context Flow Framework — Guía del Repositorio

Este repositorio **ES el plugin** `context-flow-framework` para Claude Code (v2).
No es un proyecto que usa el framework: aquí se desarrolla el framework mismo.
La versión canónica vive en `.claude-plugin/plugin.json` (fuente única de versión).

## Qué es el Framework

Plugin de desarrollo asistido por IA basado en la tesis validada por el estado del arte 2026:

- **Subagentes especializados planifican e investigan; solo el agente principal implementa**
  (patrón orquestador + trabajadores recomendado por Anthropic)
- Planes y sesiones persistidos en Markdown + **manifest JSON estructurado** por feature
  (`.claude/sessions/manifest_{feature}.json` — fuente de verdad del estado)
- **Gates de calidad deterministas** vía hooks (no prosa): el hook `Stop` ejecuta los
  tests del manifest e impide terminar con tests rojos, con **circuit breaker**: el
  contador `attempts` del manifest lo administra el hook; al 3er fallo consecutivo
  ordena escalar al usuario y del 4º en adelante abre el circuito (nunca loop infinito)
- **Worktrees** para desarrollo paralelo (`.trees/feature-{nombre}`, creados por script)
- **Regla de 3 intentos** con escalación diagnóstica (nunca loops infinitos)

Diseño completo, análisis comparativo y roadmap: `docs/framework-v2-analisis-y-diseno.md`.

## Estructura del Plugin

```
├── .claude-plugin/
│   ├── plugin.json              # manifiesto del plugin (versión canónica)
│   └── marketplace.json         # entrada de marketplace
├── skills/                      # superficie principal (ex-commands):
│   ├── discover/                #   Fase 0 — descubrimiento de requisitos
│   ├── worktree/                #   Fase 1 — infraestructura de feature (worktree+sesión+manifest)
│   ├── work/                    #   Fase 2 — implementación por el agente principal
│   ├── autopilot/               #   Fase 2 en modo loop autónomo (solo invocación explícita)
│   └── ideation/                #   Pre-Fase 0 — investigación de mercado
├── agents/                      # 11 subagentes planificadores (NUNCA implementan)
├── rules/                       # reglas compartidas — FUENTE ÚNICA DE VERDAD:
│   ├── idioma.md                #   detección de idioma; español por defecto, código en inglés
│   ├── error-handling.md        #   regla de 3 intentos + formato de escalación
│   ├── planner-contract.md      #   contrato del planificador + agnosticismo de stack
│   └── model-routing.md         #   ruteo de modelos por perfil (razonador/analista/mecánico)
├── hooks/hooks.json             # gates: Stop (tests + circuit breaker de 3 intentos),
│                                # PostToolUse (lint), SubagentStop (log)
├── scripts/                     # bash determinista: cff-install.sh, cff-feature.sh,
│   │                            # hooks/*.sh, validate_plugin.py
├── bin/cff-init                 # bootstrap de inteligencia de código (CodeGraph/GitNexus/Repomix)
├── templates/CLAUDE.template.md # CLAUDE.md que el framework instala en proyectos de usuarios
└── docs/                        # diseño v2, guías del framework, referencias
```

## Convenciones de Desarrollo

- **Una regla, una fuente.** Nunca dupliques reglas en agentes o skills: referencia
  `rules/*.md` del plugin. Cambiar una regla = editar UN archivo (la v1.5 tenía 8-11
  copias por regla; no regresar a eso).
- **Determinista donde se pueda, LLM donde haga falta.** Rutas, branches, numeración
  y gates van a scripts/hooks; lo semántico va a agentes y skills.
- **Agnóstico de stack.** Los agentes detectan el stack del proyecto desde sus
  manifiestos (package.json, pyproject.toml, etc.); nada de gestores de paquetes o
  frameworks hardcodeados en agentes genéricos.
- **Idioma.** Documentación, planes y reportes en español; código, identificadores y
  frontmatter en inglés; términos técnicos sin traducir (endpoint, hook, middleware).
- **Sin claims sin medir.** No publicar métricas de ahorro de tokens/costo sin
  instrumentación real (modo audit primero).
- **Frontmatter de agentes.** Ruteo por perfil (`rules/model-routing.md` es la fuente
  única): razonadores → `model: inherit` + `effort: high`; analistas →
  `model: sonnet` + `effort: medium`; tareas mecánicas → `model: haiku` pasado por
  invocación desde el orquestador. Solo alias (`haiku`/`sonnet`/`opus`/`inherit`),
  nunca IDs con fecha. `memory: project` solo en agentes que acumulan conocimiento
  del proyecto entre sesiones (backend-developer, frontend-developer,
  qa-criteria-validator). Nota: los agentes distribuidos en plugins NO soportan
  `hooks`, `mcpServers` ni `permissionMode` (se ignoran), y `color` solo acepta:
  red, blue, green, yellow, purple, orange, pink, cyan.

## Validación y CI

```bash
python3 scripts/validate_plugin.py   # validación estructural (mismo check que corre el CI)
claude plugin validate .             # validador oficial de Claude Code
```

Probar el plugin end-to-end en un proyecto real:

```bash
cd /ruta/a/proyecto-de-prueba
claude --plugin-dir /ruta/a/context-flow-framework
# dentro de la sesión:
#   /context-flow-framework:discover "..."   → Fase 0
#   /context-flow-framework:worktree nombre  → Fase 1
#   /context-flow-framework:work             → Fase 2 (verifica que el hook Stop corre los tests)
```

Perfiles de hooks: `CFF_PROFILE=minimal|standard|strict` (default: `standard`).

## Estado Actual y Roadmap

- **v2.0 «fundación»** implementada en `feature/v2-fundacion`: migración commands→skills,
  rules compartidas, hooks deterministas con perfiles, manifest + scripts, CI.
  Gate pendiente antes de merge a `main`: validación del plugin en un proyecto real.
- **Roadmap** (cada release utilizable por sí sola — detalle en el doc de diseño):
  - v2.1 Brownfield: `/onboard` + `.claude/product/`, delta specs, `/fix`, `/refactor`,
    baselines, capa code-index provider
  - v2.2 Ciclo completo: qa-executor (Playwright MCP), `/perf` (k6), `/deploy` +
    devops/security/database architects
  - v2.3 Generador universal de prompts (`/prompt`): consulta docs oficiales por
    proveedor (Anthropic, OpenAI, Google, etc.) y emite el prompt óptimo por modelo
  - v2.4 Aprendizaje: `/learn`, evals de skills, `/doctor`

---

**Versión:** ver `.claude-plugin/plugin.json` · **Última actualización:** 2026-07-05

<!-- gitnexus:start -->
## GitNexus — Code Intelligence

This project is indexed by GitNexus as **context-flow-framework** (1127 symbols, 1155 relationships, 1 execution flows).

> Index stale? Run `node .gitnexus/run.cjs analyze --index-only`. No `.gitnexus/run.cjs`? Bootstrap with `npx`, `bunx`, or `pnpm dlx`; e.g. `bunx gitnexus@latest analyze` (#1939).
> On query/context/impact/cypher object results, read staleness.status and branch/lastCommit. Re-analyze only for behind or diverged — current is clone HEAD, not main.

### Always Do

- **MUST run impact before code/config/test edits.** Use `impact({target: "symbolName", direction: "upstream"})` or `node .gitnexus/run.cjs impact "symbolName" --direction upstream --repo .`; report callers/processes/risk. Never substitute grep for graph analysis. Docs-only exempt.
- **MUST analyze changes before commit.** Run `detect_changes({scope: "all"})` or `node .gitnexus/run.cjs detect-changes --scope all --repo .`. `partial: true` or `truncated: true` is not a clean check — a zero means unseen, not unaffected; re-run it. For regression review, fetch target branch "main" from its remote; compute its merge base with the reviewed HEAD and pass that SHA to `detect_changes({scope: "compare", base_ref: "<merge-base SHA>"})` or `node .gitnexus/run.cjs detect-changes --scope compare --base-ref "<merge-base SHA>" --repo .`.
- MUST warn on HIGH/CRITICAL `risk` pre-edit; never use `riskSharedAxes` to waive a HIGH/CRITICAL `risk` warning. Compare File/symbol: MCP File omits axes; Graph-RAG expands File.
- **MUST treat `risk: UNKNOWN` as unresolved, not as low.** An empty caller set is not evidence the symbol is unused — it can also mean the callers are not resolvable by the index (plain-object property access, dynamic dispatch, cross-language calls). `impact` pairs `UNKNOWN` with a `riskNote` saying so. Confirm with a text search before treating the symbol as safe to change or delete; do not proceed on the strength of a zero.
- **MUST use `query({search_query: "concept"})` for concepts/flows, `context({name: "symbolName"})` for a named symbol, or `impact` for blast radius, on read-only callers, dependencies, imports, or execution flow.** Graph first; text search only for empty/`UNKNOWN`/literals.
- For security review, `explain({target: "fileOrSymbol"})` lists taint findings (source→sink flows; needs `analyze --pdg`).

### Never Do

- NEVER edit code/config/tests without MCP/CLI impact.
- NEVER ignore HIGH or CRITICAL risk warnings from impact analysis, and never read `UNKNOWN` as an all-clear — it means the walk could not answer, which is the one verdict that requires confirming by other means.
- NEVER rename symbols with find-and-replace — use `rename` with `dry_run: true`, review semantic spans and coverage, then apply with `dry_run: false` and its `plan_token`.
- NEVER commit before MCP/CLI graph change analysis.

### Resources

| Resource | Use for |
| --- | --- |
| `gitnexus://repo/context-flow-framework/context` | Codebase overview, check index freshness |
| `gitnexus://repo/context-flow-framework/clusters` | All functional areas |
| `gitnexus://repo/context-flow-framework/processes` | All execution flows |
| `gitnexus://repo/context-flow-framework/process/{name}` | Step-by-step execution trace |

### CLI

| Task | Read this skill file |
| --- | --- |
| Understand architecture / "How does X work?" | `.claude/skills/gitnexus-exploring/SKILL.md` |
| Blast radius / "What breaks if I change X?" | `.claude/skills/gitnexus-impact-analysis/SKILL.md` |
| Trace bugs / "Why is X failing?" | `.claude/skills/gitnexus-debugging/SKILL.md` |
| Rename / extract / split / refactor | `.claude/skills/gitnexus-refactoring/SKILL.md` |
| Tools, resources, schema reference | `.claude/skills/gitnexus-guide/SKILL.md` |
| Index, status, clean, wiki CLI commands | `.claude/skills/gitnexus-cli/SKILL.md` |

<!-- gitnexus:end -->
