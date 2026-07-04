# Context Flow Framework v2 — Análisis Comparativo y Diseño Propuesto

**Fecha:** 2026-07-03
**Estado:** Propuesta de diseño para validación (la implementación vendrá en una fase posterior)
**Insumos:** análisis exhaustivo del repo actual + 4 investigaciones de estado del arte (spec-kit, headroom, SkillSpector, ECC, ecosistema oficial de plugins de Claude Code, y panorama general 2025-2026)

---

## 1. Resumen Ejecutivo

El framework actual (v1.5) tiene una **tesis validada por el mercado** — sub-agentes como planificadores/investigadores con un solo ejecutor, planes persistidos en Markdown, worktrees para paralelismo, regla de 3 intentos — pero está **construido sobre mecanismos que el ecosistema ya superó** (slash commands legacy, reglas como prosa duplicada en 11 agentes, cero hooks distribuibles, cero skills) y **no cubre la mitad del ciclo de vida** que promete: no hay soporte brownfield, ni deployment, ni QA ejecutable, ni seguridad, ni memoria entre sesiones.

La propuesta v2 reposiciona el framework como un **ecosistema de plugin modular** con seis pilares:

1. **Migración a la plataforma moderna**: skills en lugar de commands, hooks como gates deterministas, agentes con memoria persistente y aislamiento por worktree nativo.
2. **Brownfield como ciudadano de primera clase**: onboarding del codebase (`/onboard`), delta specs (especificar el cambio, no el sistema), análisis de impacto pre-edición y baselines para validadores.
3. **Peso proporcional al problema**: tres rutas (quick / standard / full) para que un fix de 5 líneas no pague el costo de un pipeline de 5 fases — la crítica #1 a spec-kit.
4. **Ciclo completo hasta producción**: agentes de deployment/IaC, revisión de seguridad por capas, QA ejecutable (Playwright MCP) y pruebas de rendimiento (k6 MCP).
5. **Generador universal de prompts**: skill que toma intención + plataforma destino, consulta la documentación oficial del proveedor y emite el prompt óptimo con evaluación opcional — un hueco real del mercado (no existe como producto unificado).
6. **Estado estructurado y aprendizaje continuo**: manifiesto de features en lugar de globs de Markdown, memoria de proyecto en agentes, y un loop de aprendizaje que convierte errores en reglas.

---

## 2. Análisis del Framework Actual (v1.5)

### 2.1 Fortalezas (validadas por el estado del arte)

| Fortaleza | Validación externa |
|---|---|
| Sub-agentes planifican, el principal implementa | Guía oficial de Anthropic (delegar investigación, no implementación); Agent OS v3 retiró la orquestación de ejecutores porque "los modelos 2026 implementan bien solos" |
| Planes/sesiones persistidos en Markdown versionado | Patrón universal: spec-kit, Kiro, OpenSpec, BMAD |
| Regla de 3 intentos con escalación diagnóstica | Equivalente a los "circuit breakers" de Ralph y los loops limitados del estado del arte |
| Worktrees para features paralelas | Los worktrees se volvieron "load-bearing" en 2026 (Conductor, Gas Town, Claude Squad, `isolation: worktree` nativo) |
| Fase 0 de descubrimiento de requisitos | Equivale a `/speckit.clarify`, lo más rescatado de spec-kit incluso por sus críticos |

### 2.2 Debilidades críticas

**A. Plataforma desactualizada**
- Los **slash commands son la vía legacy** desde la fusión commands→skills. El framework no aporta ni una skill (SKILL.md), perdiendo: `disable-model-invocation`, `context: fork`, contexto dinámico con `` !`comando` ``, archivos de soporte con progressive disclosure, argumentos con nombre y hooks con scope de componente.
- **Cero hooks distribuibles**: los únicos hooks viven en `settings.json` (no incluido en `plugin.json`), son triviales (`echo`) o frágiles (TTS `pico2wave` específico de Linux). No existe ningún gate de calidad determinista.
- No usa `memory: project` (memoria persistente de subagentes), `isolation: worktree`, ruteo de modelo/effort por tarea, ni monitors.

**B. Duplicación masiva (irónica para un framework de "optimización de contexto")**
- El protocolo de error handling está repetido casi verbatim en ~7 agentes + CLAUDE.md + template + docs.
- La sección "Idioma y Localización" está duplicada palabra por palabra en los 11 agentes.
- La plantilla de discovery existe 3 veces. Cambiar una regla exige editar 8-11 archivos.

**C. Sin soporte brownfield** (el gap señalado por el usuario, confirmado)
- Todo el workflow asume proyecto desde cero. No hay onboarding de codebase, ni flujo de bugs, ni refactors, ni análisis de impacto, ni delta specs.

**D. Brecha rol-vs-herramientas (sobre-promesa)**
- `qa-criteria-validator` promete Playwright y performance testing con solo Read/Grep/Glob → solo puede hacer revisión estática.
- Los test-engineers tienen `Bash` pero se les prohíbe ejecutar tests.
- `ui-ux-analyzer` dice "probar flujos manualmente" sin herramientas de navegador.

**E. Cobertura incompleta del ciclo de vida**
- Faltan: deployment/DevOps/CI-CD, seguridad, performance, base de datos/migraciones, code review, documentación técnica. El framework termina en "QA por lectura".

**F. Estado frágil**
- Divergencia de convenciones: `/worktree` crea `feature-$ARGS` pero los agentes esperan `context_session_{feature}`; `/work` usa glob ambiguo con múltiples features activas.
- La auto-instalación se rompe con worktrees (el `CLAUDE.md` copiado no existe en el worktree si no se commitea).
- Sin estrategia multi-worktree pese a ser el caso de uso promocionado.

**G. Acoplamiento a stack e higiene de release**
- Python/Poetry/Pydantic AI cableado; `frontend-developer` dice "poetry NO pip" (copy-paste roto); `pydantic-ai-architect` con `model: opus` hardcodeado.
- Versiones desalineadas (plugin 1.5.0 / marketplace 1.3.0 / README 1.3.0), placeholders `YOUR_USERNAME` y `example.com` en material publicable, CHANGELOG sin v1.5, templates huérfanos, artefactos de indexado commiteados, sin CI ni `claude plugin validate`.
- Claims de marketing sin sustento ("80-90% menos tokens") — y el patrón doble-paso (plan → re-leer → implementar) puede incluso aumentar tokens si no se mide.

---

## 3. Estado del Arte (julio 2026)

### 3.1 Los repos solicitados

| Repo | ★ aprox. | Qué es | Lección principal |
|---|---|---|---|
| **github/spec-kit** | ~112-118k | Toolkit de Spec-Driven Development de GitHub: constitution → specify → clarify → plan → tasks → analyze → implement → converge | Templates como guardrails anti-alucinación; pero **su crítica #1 es el overhead fijo** ("waterfall en markdown") y su gap #1 es brownfield |
| **headroomlabs-ai/headroom** | ~56k | Capa de compresión de contexto (proxy/library/MCP) — 60-95% menos tokens en datos estructurados | Compresión **reversible** (CCR: resumen + puntero al original), zona caliente/zona viva para no romper prompt caching, modo audit antes de optimize |
| **NVIDIA/SkillSpector** | ~12k | Escáner de seguridad de skills de agentes (26.1% de 42k skills tienen vulnerabilidades) | Pipeline barato-primero (estático → LLM solo para filtrar falsos positivos), **baselines** para adopción incremental, gatekeeping vía MCP con veredicto estructurado |
| **affaan-m/ECC** | ~170-200k | "Everything Claude Code": 67 agentes, 277 skills, hooks en 15 eventos, rules por lenguaje | Continuous learning ("instincts" con confidence score), verification loop como skill, perfiles de hooks (minimal/standard/strict). **Su crítica dominante: over-engineering — adoptar selectivamente** |

### 3.2 Otros actores clave

- **OpenSpec** (~59k★): el SDD ligero que ganó el nicho brownfield con **delta specs** — cada cambio vive en su carpeta `proposal → specs (delta) → design → tasks → archive`. Respuesta directa al problema de "volumen de spec" de spec-kit.
- **BMAD-METHOD v6** (~50k★): equipo ágil simulado (12+ personas); su tarea `*document-project` es la **referencia de Fase 0 brownfield**: genera docs AI-optimizadas (index, architecture, source-tree-analysis, api-contracts) antes de tocar código.
- **Agent OS v3** (~5k★ pero muy influyente): retiró sus fases de implementación/orquestación; se concentra en **estándares extraídos del codebase existente** — señal clara de hacia dónde va el valor.
- **Gas Town + Beads** (Yegge, ~16k★): issue tracker para agentes (JSONL en git + SQLite, IDs hash anti-conflicto) — resuelve el "pantano de Markdown" de los session files libres.
- **Kiro** (AWS, comercial): requirements en notación EARS + steering files (contexto siempre inyectado).
- **Ruflo** ex-claude-flow (~63k★): swarms de 100+ agentes — potente pero complejo de auditar; contraejemplo de sobre-orquestación.

### 3.3 Cambios del ecosistema oficial de Claude Code que condicionan el diseño

1. **Commands → Skills**: los `.claude/commands/*.md` son legacy; las skills (SKILL.md) son la superficie principal, con estándar abierto (agentskills.io), frontmatter rico y progressive disclosure (cuerpo < 500 líneas, soporte bajo demanda).
2. **Hooks: 30+ eventos**. El gate estrella: `Stop` con exit 2 impide que Claude termine si los tests no pasan. `PreToolUse` bloquea/modifica inputs; hooks pueden vivir en el frontmatter de skills/agents.
3. **Subagents**: `memory: project` (memoria persistente en `.claude/agent-memory/`), `isolation: worktree`, background por defecto, resumibles, modelo y effort por agente.
4. **Agent Teams** (experimental): lead + teammates con task list compartida y gates `TaskCompleted` — para research/review, 3-5 teammates.
5. **Marketplaces oficiales**: `claude-plugins-official` + `claude-plugins-community` con pipeline de submission; `claude plugin validate` y `/reload-plugins` para desarrollo.
6. Estructura moderna de plugin: `skills/`, `agents/`, `hooks/hooks.json`, `.mcp.json`, `.lsp.json`, `monitors/`, `bin/`, `settings.json`.

### 3.4 Los 10 patrones ganadores del estado del arte

1. Specs como artefactos versionados, con **requirements ≠ design ≠ tasks separados**.
2. **Delta specs** para brownfield (especificar el cambio, no el sistema).
3. **Fase 0 de codebase mapping** generada por agentes antes de modificar.
4. Grafo/índice de código con **análisis de impacto pre-edición** (blast radius).
5. Sub-agentes planificadores/investigadores, **un solo ejecutor**.
6. Worktrees + merge queue para paralelismo real.
7. **Memoria estructurada en git** (tipo Beads), no Markdown libre.
8. **Estándares como protocolos ejecutables** (hooks/gates), no prosa.
9. **Grounding en documentación oficial viva** (Context7, llms.txt, MCPs registry-first).
10. Validación por capas: **determinista primero, LLM después**, juez fijo, loops con circuit breakers.

---

## 4. Análisis de Brechas (framework v1.5 vs estado del arte)

| Dimensión | v1.5 | Estado del arte | Brecha |
|---|---|---|---|
| Superficie del plugin | 4 commands (legacy) | Skills + hooks + agents + MCP + settings | **Crítica** |
| Brownfield | Inexistente | Delta specs (OpenSpec), document-project (BMAD), baselines (SkillSpector) | **Crítica** |
| Gates de calidad | Prosa en CLAUDE.md | Hooks deterministas (Stop/PreToolUse/PostToolUse) | **Crítica** |
| Peso proporcional | Pipeline único de 4 fases | Rutas cortas + quality gates opt-in | **Alta** |
| QA | Validador de solo-lectura | Planner→generator→healer sobre Playwright MCP; k6 MCP | **Alta** |
| Deploy/infra/seguridad | Inexistente | Terraform MCP, Pulumi Neo, security-review por capas | **Alta** |
| Memoria/aprendizaje | Session files manuales | `memory: project`, instincts (ECC), Beads | **Alta** |
| Estado/sesiones | Globs de Markdown, convenciones frágiles | Manifiestos estructurados, scripts deterministas | **Media** |
| Prompts multi-modelo | Inexistente | Piezas sueltas (improvers, GEPA, promptfoo, Context7) — **sin producto unificado** | **Oportunidad** |
| Duplicación de reglas | 8-11 copias por regla | Rules/skills compartidas, referencia única | **Media** |
| Higiene de release | Versiones desalineadas, sin CI | `claude plugin validate`, CI, marketplace pineado a SHA | **Media** |

---

## 5. Diseño Propuesto: Context Flow Framework v2

### 5.1 Principios de diseño

1. **Peso proporcional al problema.** Ningún flujo debe costar más revisarlo que implementarlo a mano. Tres rutas con triaje automático.
2. **Determinista donde se pueda, LLM donde haga falta.** Lo mecánico (rutas, branches, numeración, gates) va a scripts y hooks; lo semántico va a agentes.
3. **Una regla, una fuente.** Reglas compartidas viven una sola vez (rules/ + skills de soporte); los agentes las referencian, no las copian.
4. **Brownfield-first.** El caso común es modificar software existente; greenfield es el caso particular donde el "mapa del código" está vacío.
5. **Herramientas a la altura del rol.** Si un agente promete validar, tiene con qué ejecutar. Si no puede ejecutar, su nombre y descripción lo dicen.
6. **Adopción selectiva.** Perfiles `minimal | standard | strict` (lección anti-over-engineering de ECC). Todo gate pesado es opt-in.
7. **Grounding en documentación viva.** Nunca recordar una API/plataforma: consultarla (Context7, llms.txt, WebFetch a docs oficiales).
8. **Agnóstico de stack.** Los estándares del proyecto se *extraen* del codebase (Agent OS) o se *declaran* en la constitution del proyecto; nada de Poetry/Pydantic hardcodeado en agentes genéricos.

### 5.2 Arquitectura general

```
context-flow-framework v2 (plugin)
├── .claude-plugin/plugin.json        # manifiesto único, versión única
├── skills/                           # SUPERFICIE PRINCIPAL (ex-commands + nuevas)
│   ├── onboard/SKILL.md              #   mapeo de codebase (brownfield Fase 0)
│   ├── discover/SKILL.md             #   descubrimiento de requisitos (ex /discover)
│   ├── feature/SKILL.md              #   delta spec de feature (brownfield o greenfield)
│   ├── fix/SKILL.md                  #   flujo de bug: reproducir → causa raíz → fix → regresión
│   ├── refactor/SKILL.md             #   refactor seguro con análisis de impacto
│   ├── plan/SKILL.md                 #   planificación (ex fase 1, con sub-agentes paralelos)
│   ├── analyze/SKILL.md              #   consistencia discovery ↔ plan ↔ tasks (pre-implementación)
│   ├── work/SKILL.md                 #   implementación (ex /work, con argumento de feature)
│   ├── qa/SKILL.md                   #   QA ejecutable (criterios + Playwright)
│   ├── perf/SKILL.md                 #   pruebas de rendimiento (k6)
│   ├── deploy/SKILL.md               #   plan y ejecución de deployment (IaC)
│   ├── converge/SKILL.md             #   comparar código real vs specs; detectar drift
│   ├── prompt/SKILL.md               #   GENERADOR UNIVERSAL DE PROMPTS
│   ├── ideation/SKILL.md             #   ex /ideation
│   ├── learn/SKILL.md                #   post-mortem → actualizar reglas/memoria
│   └── doctor/SKILL.md               #   diagnóstico del framework en el proyecto
├── agents/                           # planificadores + validadores ejecutores acotados
├── hooks/hooks.json                  # gates deterministas DISTRIBUIDOS con el plugin
├── rules/                            # reglas compartidas (error handling, idioma, formato de salida)
├── templates/                        # templates versionados y sobrescribibles por proyecto
├── scripts/                          # bash determinista (crear feature, validar prerequisitos, rutas)
├── bin/                              # ejecutables añadidos al PATH (cff-init: bootstrap de índices, ver §5.11)
└── .mcp.json                         # MCPs recomendados: context7, playwright, k6 (opt-in)
```

**Estado por proyecto** (creado por las skills en el proyecto del usuario):

```
proyecto-usuario/
├── .claude/
│   ├── CLAUDE.md                     # instalado/actualizado por el framework
│   ├── product/                      # NUEVO: conocimiento durable del producto
│   │   ├── constitution.md           #   principios y estándares (extraídos u opcionalmente declarados)
│   │   ├── architecture.md           #   mapa del sistema (generado por /onboard, mantenido por /learn)
│   │   ├── source-tree.md            #   índice comentado del árbol de código
│   │   └── decisions.md              #   ADRs ligeros ("dónde están enterrados los cuerpos")
│   ├── changes/                      # NUEVO: un directorio por cambio (estilo OpenSpec)
│   │   └── 0042-nombre-cambio/
│   │       ├── manifest.json         #   estado estructurado: tipo, ruta, fase, intentos, worktree
│   │       ├── discovery.md          #   (solo ruta standard/full)
│   │       ├── spec.md               #   DELTA spec: qué cambia respecto al comportamiento actual
│   │       ├── plan.md               #   diseño técnico consolidado
│   │       ├── tasks.md              #   tareas con checkboxes (fuente de progreso)
│   │       └── qa_report.md
│   └── agent-memory/                 # memoria persistente de sub-agentes (nativo)
```

**Decisiones clave frente a v1.5:**
- `context_session_{feature}.md` (Markdown libre + globs) se reemplaza por `changes/NNNN-nombre/` con `manifest.json` como fuente de verdad del estado (tipo de cambio, ruta elegida, fase actual, contador de intentos, worktree asociado). Los scripts leen/escriben el manifest; los agentes leen los `.md`. Esto elimina la ambigüedad de `/work` y la divergencia de nombres.
- La numeración `NNNN` y la creación de branch/worktree la hace un **script determinista** (patrón spec-kit), no el LLM.
- `.claude/product/` es la respuesta brownfield al `constitution.md` de spec-kit: se **genera desde el código real** con `/onboard`, no desde un template genérico.

### 5.3 Las tres rutas (peso proporcional)

Toda entrada pasa por un triaje (en la skill `feature`/`fix` o explícito con `--route`):

| Ruta | Cuándo | Fases | Artefactos |
|---|---|---|---|
| **quick** | Fix trivial, cambio < ~30 líneas, comportamiento claro | impacto → implementar → verificar (hooks) | Solo entrada en manifest + commit descriptivo |
| **standard** | Feature acotada o bug no trivial | delta spec → plan → implementar → QA | spec.md, plan.md, tasks.md, qa_report.md |
| **full** | Feature grande, producto nuevo, cambio arquitectónico | discovery → delta spec → plan (sub-agentes paralelos) → analyze → implementar → QA → perf → deploy | Todos + discovery.md + reportes |

Regla de honestidad: la ruta quick **siempre** ejecuta el análisis de impacto (barato, vía GitNexus/grep) y los gates de hooks; lo que se salta es la burocracia documental, no la verificación.

### 5.4 Soporte Brownfield (pilar nuevo)

**`/onboard` — Fase 0 para código existente** (inspirado en BMAD `*document-project` + Agent OS):
1. Escaneo por sub-agentes paralelos (source-tree, arquitectura, contratos de API, convenciones, deuda técnica visible).
2. Genera `.claude/product/` (constitution extraída del código real: stack, patrones, estándares observados — no plantilla genérica; este es el gap que spec-kit nunca cerró, issue #1436).
3. Dos modos: `--deep` (proyecto completo) o `--scope <área>` (solo el área relevante al cambio inminente — para codebases grandes).
4. Si existe índice de código (GitNexus/Serena/CodeGraph), lo usa; si no, lo recomienda.

**Delta specs (estilo OpenSpec):** `spec.md` de cada cambio describe *comportamiento actual → comportamiento nuevo → qué NO cambia*. Nunca re-especificar el sistema.

**`/fix` — flujo de bug dedicado:**
1. Reproducir primero (test que falla o pasos verificables) — sin reproducción no hay fix.
2. Análisis de causa raíz con trace/impacto (no solo el síntoma).
3. Fix mínimo + test de regresión.
4. Gate: el test de reproducción debe pasar y la suite no debe romperse (hook `Stop`).

**`/refactor` — refactor seguro:** análisis de blast radius pre-edición obligatorio; baseline de tests antes de tocar; cambios en pasos verificables.

**Baselines (patrón SkillSpector):** todo validador nuevo (QA, seguridad, lint) que se introduzca en un proyecto existente genera primero un baseline de hallazgos preexistentes y a partir de ahí solo reporta regresiones — sin esto, adoptar el framework en un legacy es inviable.

**`/converge` (patrón spec-kit v0.11.2):** compara el código real contra `.claude/product/` y las specs archivadas; detecta drift y propone actualizaciones de documentación.

### 5.5 Hooks: gates deterministas distribuidos

`hooks/hooks.json` del plugin (con perfiles `CFF_PROFILE=minimal|standard|strict`):

| Evento | Gate | Perfil |
|---|---|---|
| `PostToolUse` (Write\|Edit) | Auto-format + lint del archivo tocado (detecta el linter del proyecto) | standard+ |
| `Stop` | Si hay un cambio activo en fase "implementación": correr suite de tests del manifest; exit 2 si falla (Claude no puede "terminar" con tests rojos) | standard+ |
| `PreToolUse` (Bash) | Bloquear comandos destructivos fuera del worktree del cambio activo | strict |
| `SessionStart` | Inyectar resumen del manifest activo + punteros a `.claude/product/` | standard+ |
| `SubagentStop` | Registrar el artefacto producido en el manifest (reemplaza el TTS de Linux) | minimal+ |
| `TaskCompleted` (si Agent Teams) | Verificar criterios de la tarea antes de marcarla completa | strict |

La "regla de los 3 intentos" deja de ser prosa: el contador vive en `manifest.json`, lo incrementa un hook, y al tercer fallo el hook inyecta la instrucción de escalar con el template de diagnóstico.

### 5.6 Catálogo de agentes v2

**Se conservan (adelgazados: las reglas comunes salen a `rules/`):**
`requirements-engineer`, `backend-developer`, `frontend-developer`, `shadcn-ui-architect`, `ui-ux-analyzer`, `backend-test-engineer`, `frontend-test-engineer`, `product-strategist`, `research-analyst`, `pydantic-ai-architect` → se generaliza a **`ai-agent-architect`** (Pydantic AI, LangGraph, Agent SDK, etc.; el conocimiento específico de cada framework va en skills de soporte cargadas bajo demanda).

**Nuevos (cierran el ciclo de vida):**

| Agente | Rol | Tools clave | Notas |
|---|---|---|---|
| `codebase-analyst` | Mapear codebase existente para `/onboard` | Read, Grep, Glob, Bash(ro), GitNexus/MCP índice | `memory: project`; modelo estándar, effort alto |
| `code-reviewer` | Revisión de diffs con umbral de confianza >80% (patrón ECC) | Read, Grep, Glob, Bash(ro) | Solo reporta hallazgos verificados |
| `security-reviewer` | SAST semántico sobre el cambio (patrón anthropics/claude-code-security-review) | Read, Grep, Glob, Bash(ro) | Capa LLM después de linters/Semgrep si existen |
| `devops-architect` | Planificar IaC/CI-CD/deploy (AWS: CDK/Terraform/CloudFormation) | Read, Grep, Glob, WebFetch, Terraform MCP (opt-in) | Registry-first: consulta providers reales, no alucina HCL |
| `database-architect` | Esquemas, migraciones, planes de rollback | Read, Grep, Glob, Bash(ro) | |
| `performance-engineer` | Planificar y ejecutar pruebas de carga | Read, Bash, k6 MCP (opt-in) | Ejecuta de verdad, no "recomienda" |
| `qa-executor` | Ejecutar QA funcional: planner→generator→healer | Read, Bash, Playwright MCP | Reemplaza la sobre-promesa del qa-criteria-validator |
| `docs-writer` | Documentación técnica y de usuario del cambio | Read, Grep, Glob, Write (solo docs/) | |
| `prompt-platform-researcher` | Investigar guías oficiales de prompting de la plataforma destino | WebFetch, WebSearch, Context7 | Soporte de la skill `/prompt` |

**Política transversal:** ningún `model:` hardcodeado — ruteo por dificultad (mecánico → haiku/effort bajo; arquitectura/seguridad → effort alto). QA se separa en dos: `qa-criteria-validator` (estático, barato, siempre) y `qa-executor` (ejecutable, opt-in por MCP disponible) — pipeline barato-primero de SkillSpector.

### 5.7 Generador Universal de Prompts (`/prompt`) — el diferenciador

No existe hoy un producto que tome *intención + modelo destino* y genere el prompt óptimo consultando la documentación oficial del proveedor. Diseño:

```
/prompt "clasificar tickets de soporte por urgencia" --target openai:gpt-5 --format system-prompt
```

**Pipeline:**
1. **Descubrimiento de la plataforma**: `prompt-platform-researcher` obtiene las guías oficiales vigentes (Anthropic docs, OpenAI cookbook/docs, Google AI, Mistral, plataforma custom vía URL que dé el usuario). Cachea por plataforma+versión en `.claude/product/prompt-guides/` con fecha (las guías cambian; el cache expira).
2. **Extracción de convenciones**: XML vs Markdown, uso del system prompt, few-shot, estructura de tools, límites de contexto, parámetros recomendados — cada plataforma tiene convenciones distintas y documentadas.
3. **Generación**: prompt adaptado a la convención del destino, con variables tipadas `{{input}}`, instrucciones de formato de salida y guardas anti-inyección si aplica.
4. **Evaluación opcional** (`--eval`): genera config de **promptfoo** (matriz prompt × modelo, asserts deterministas + LLM-judge) para que el usuario lo pruebe con sus casos.
5. **Salida**: `prompts/{nombre}/prompt.md` + `metadata.json` (plataforma, versión de guía consultada, fecha) + opcional `promptfooconfig.yaml`.

Casos soportados: system prompts, prompts de agentes (tools), prompts para n8n/automatizaciones, meta-prompts. Extensible por plataforma vía archivos de convención en `templates/prompt-conventions/`.

### 5.8 QA, Performance y Deploy (cerrar el ciclo)

**QA funcional (`/qa`):**
1. Capa 1 (siempre): validación estática contra criterios de aceptación del spec + suite de tests del proyecto (ejecutada, no leída).
2. Capa 2 (si Playwright MCP disponible): patrón 3 agentes — *planner* explora la app viva y escribe el plan de test; *generator* lo convierte en tests Playwright reales; *healer* repara los que fallan por locators.
3. Reporte con severidades + baseline (solo regresiones en brownfield).

**Performance (`/perf`):** `performance-engineer` con k6 MCP — genera escenario desde los criterios ("500 usuarios concurrentes, p95 < 300ms"), lo ejecuta contra el entorno que indique el usuario, reporta con umbrales pass/fail. Nunca contra producción sin confirmación explícita.

**Deploy (`/deploy`):**
1. `devops-architect` planifica: IaC (CDK/Terraform), pipeline, estrategia de rollback — consultando el registry real vía MCP.
2. Gate de seguridad: `security-reviewer` sobre el diff de infra (secretos, IAM excesivo, redes abiertas).
3. Ejecución **siempre confirmada por el usuario** (deploy es irreversible-ish): plan → mostrar → aprobar → aplicar → smoke test post-deploy.

### 5.9 Memoria y aprendizaje continuo

- **`memory: project`** en `codebase-analyst`, `code-reviewer` y `qa-executor`: acumulan conocimiento del proyecto entre sesiones sin infraestructura externa.
- **`/learn`** (patrón ECC instincts + patrón /learn brownfield): al cerrar un cambio (o tras una escalación), analiza qué falló/sorprendió y propone: actualización a `.claude/product/decisions.md`, nueva regla en la constitution, o corrección del mapa de arquitectura. Con confidence score; el usuario aprueba.
- **Compresión reversible (patrón headroom CCR):** los resúmenes de sesión/manifest siempre llevan punteros a los artefactos completos; jerarquía "raw > compaction > summarization"; nunca resumir destructivamente.

### 5.10 Capa de inteligencia de código (CodeGraph, GitNexus, Repomix) y bootstrap

El patrón ganador #4 del estado del arte (índice/grafo de código con análisis de impacto
pre-edición) ya está resuelto en el entorno del autor con tres herramientas instaladas
localmente. El framework las integra en dos capas separadas:

**Capa de infraestructura — `bin/cff-init` (evolución del script `ai-init` existente):**
El autor ya mantiene `~/.local/bin/ai-init`, que indexa el proyecto (CodeGraph init/sync,
GitNexus analyze con verificación de frescura contra HEAD), asegura `.gitignore` para los
artefactos de índices y registra los MCPs en Claude Code de forma idempotente. En v2 este
script se distribuye con el plugin como `bin/cff-init` (los plugins modernos añaden `bin/`
al PATH del Bash tool), dejando de depender de la máquina del autor. `/onboard` lo invoca
como paso 0 (script determinista para lo mecánico), y un hook `SessionStart` ligero
comprueba la frescura del índice respecto a HEAD y sugiere `sync` si hay drift.

**Capa de conocimiento — reparto de responsabilidades:**

| Necesidad del framework | Herramienta | Dónde se usa |
|---|---|---|
| "¿Qué rompo si cambio X?" (blast radius) | GitNexus `impact` | Ruta quick, `/fix`, `/refactor` |
| "¿Cómo funciona esta parte del sistema?" | CodeGraph / GitNexus | `/onboard`, planificadores |
| "Verifica que el cambio solo tocó lo esperado" | GitNexus `detect_changes` | Gate pre-commit (hook) |
| "Estudia este repo/librería externa" | Repomix (pack remoto) | Investigación, `/prompt` |
| "Extrae conocimiento del código como skill" | Repomix `generate_skill` | `/onboard`, `/learn` |
| "Dale a un sub-agente solo el módulo relevante" | Repomix (pack local acotado) | Planificación con contexto acotado |

Distinción conceptual: **GitNexus/CodeGraph responden preguntas** (grafo consultable,
barato por query); **Repomix transporta contexto** (empaqueta una vez, se consume entero).
El framework usa el grafo para *decidir qué* mirar y Repomix para *entregar* lo decidido.

**Abstracción "code-index provider":** GitNexus y CodeGraph se solapan (ambos son grafos
de símbolos con búsqueda e impacto). Las skills no se acoplan a ninguno: preguntan "¿hay
índice disponible?" y usan el que exista (GitNexus → CodeGraph → Serena → degradar a
grep), con mensaje claro de qué se pierde en cada nivel. `/doctor` reporta índices
presentes, frescura y MCPs registrados, y recomienda `cff-init` si no hay ninguno.

### 5.11 Higiene del plugin (requisito para ser "producto")

1. **Versión única** leída de `plugin.json`; CHANGELOG generado por release; sin placeholders.
2. **CI del plugin**: `claude plugin validate` + lint de frontmatter de skills/agents + tests de los scripts bash + dry-run de instalación.
3. **Evals de skills** (plugin oficial `skill-creator`): casos de prueba por skill, benchmark con-skill vs sin-skill — sustituye los claims "80-90%" por métricas medibles.
4. Publicación en `claude-plugins-community` (submission con revisión, pineado a SHA).
5. Idioma configurable (`CFF_LANG` o detección desde CLAUDE.md del proyecto) en `rules/language.md` — una sola fuente, no 11 copias.
6. Deprecaciones con período de gracia (lección del churn `--ai` de spec-kit): los 4 commands v1 se mantienen un ciclo como alias de las skills.

---

## 6. Roadmap de Implementación Propuesto

| Release | Contenido | Valor |
|---|---|---|
| **v2.0 — Fundación** | Migración commands→skills; `rules/` compartidas (de-duplicación de los 11 agentes); `hooks/hooks.json` con perfiles; `manifest.json` + scripts deterministas; higiene de release + CI; fix del bug worktree/auto-install | Plataforma moderna y mantenible |
| **v2.1 — Brownfield** | `/onboard` + `.claude/product/`; delta specs; `/fix` y `/refactor`; baselines; capa code-index provider + `bin/cff-init` (evolución de ai-init); rutas quick/standard/full | El gap principal del usuario |
| **v2.2 — Ciclo completo** | `qa-executor` (Playwright), `/perf` (k6), `/deploy` + `devops-architect` + `security-reviewer` + `database-architect`; `/analyze` y `/converge` | De "hasta QA por lectura" a "hasta producción" |
| **v2.3 — Prompt Builder** | `/prompt` + `prompt-platform-researcher` + convenciones por plataforma + integración promptfoo | Diferenciador de mercado |
| **v2.4 — Aprendizaje** | `/learn`, `memory: project`, evals de skills, `/doctor`; evaluación de Agent Teams para research/review | Mejora compuesta con el uso |

Cada release es utilizable por sí sola; ninguna depende de una futura.

## 7. Riesgos y Decisiones Abiertas

1. **Riesgo over-engineering (lección ECC):** la mitigación estructural son los perfiles y las rutas; el criterio de aceptación de cada skill nueva debe incluir "¿cuánto pesa en el triaje quick?".
2. **Dependencia de MCPs opcionales** (Playwright, k6, Terraform, Context7): todo debe degradar con gracia — capa estática siempre disponible, capa ejecutable si el MCP existe, con mensaje claro de qué se pierde.
3. **Agent Teams es experimental:** se propone evaluarlo en v2.4, no construir sobre él.
4. **¿Mantener compatibilidad multi-agente (Cursor, Codex)?** Spec-kit paga alto costo por sus 30 integraciones (3 retiradas en 2 semanas). Recomendación: **Claude Code puro** por ahora; el estándar agentskills.io da portabilidad futura gratis en la capa de skills.
5. **Métricas honestas:** antes de publicar claims, instrumentar (modo audit estilo headroom): tokens por cambio con/sin framework en 5-10 cambios reales.
6. **Nombre e identidad:** unificar "context-flow-framework" en README, plugin.json, CLAUDE.md y marketplace antes de cualquier publicación.

## 8. Referencias

- Spec Kit: https://github.com/github/spec-kit — metodología, `/speckit.converge`, issue #1436 (brownfield bootstrap), discussion #2046
- OpenSpec (delta specs): https://github.com/Fission-AI/OpenSpec
- BMAD-METHOD (`*document-project`): https://github.com/bmad-code-org/bmad-method
- Agent OS v3 (estándares desde el código): https://buildermethods.com/agent-os
- Headroom (CCR, zona caliente/viva): https://github.com/headroomlabs-ai/headroom
- SkillSpector (baselines, pipeline por capas): https://github.com/NVIDIA/SkillSpector
- ECC (instincts, verification loops, perfiles): https://github.com/affaan-m/ECC
- Gas Town + Beads (memoria estructurada): https://github.com/steveyegge/gastown
- Docs oficiales Claude Code: https://code.claude.com/docs/en/plugins · /skills · /hooks · /sub-agents · /agent-teams
- Estándar Agent Skills: https://agentskills.io
- claude-code-security-review: https://github.com/anthropics/claude-code-security-review
- Playwright test agents (planner/generator/healer): https://testquality.com/playwright-test-agents-mcp-architecture-2026/
- k6 2.0 (`k6 x agent`, MCP): https://grafana.com/blog/k6-2-0-release/
- promptfoo: https://github.com/promptfoo/promptfoo · GEPA: https://github.com/gepa-ai/gepa
- Context7: https://github.com/upstash/context7
- Críticas a SDD: Scott Logic (nov-2025), Birgitta Böckeler en martinfowler.com, Marmelab "The Waterfall Strikes Back"
