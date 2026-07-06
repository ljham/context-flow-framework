# Context Flow Framework

![Version](https://img.shields.io/badge/version-2.0.0-blue)
![License](https://img.shields.io/badge/license-MIT-green)
![Claude Code](https://img.shields.io/badge/claude--code-%3E%3D2.0-purple)

> Plugin de desarrollo asistido por IA para Claude Code: subagentes planificadores
> especializados, skills de workflow, gates de calidad deterministas vía hooks, y
> desarrollo paralelo con Git Worktrees. Alineado con el estado del arte 2026
> (ver [análisis y diseño v2](./docs/framework-v2-analisis-y-diseno.md)).

---

## ✨ Features Principales

- 🤖 **11 Subagentes Especializados** — planificadores e investigadores con perfiles
  de razonamiento (`effort`) y memoria persistente de proyecto; NUNCA implementan
- ⚡ **5 Skills de Workflow** — `/discover`, `/worktree`, `/work`, `/autopilot`,
  `/ideation` (Agent Skills, la superficie moderna del ecosistema)
- 🛡️ **Hooks Deterministas** — el gate `Stop` ejecuta los tests del manifest e impide
  terminar con tests rojos; lint automático al editar; perfiles `CFF_PROFILE`
- 🔁 **Modo Autopilot con Circuit Breaker** — iteración autónoma de la Fase 2:
  implementa todas las tareas del plan verificando en cada ciclo; al 3er fallo
  consecutivo el hook ordena escalar al usuario con diagnóstico (nunca loops infinitos)
- 📋 **Estado Estructurado** — manifest JSON por feature (fase, intentos, test_command)
  como fuente de verdad, no globs de Markdown
- 📝 **Context Engineering** — planes persistidos en Markdown; los subagentes trabajan
  en paralelo sin superponerse y solo el agente principal escribe código
- 🔀 **Git Worktrees** — infraestructura de feature creada por script determinista
  (worktree + branch + sesión + manifest con nombres consistentes)
- 🧭 **Regla de 3 Intentos** — manejo de fallos con escalación diagnóstica, nunca
  loops infinitos
- 🧠 **Bootstrap de Inteligencia de Código** — `cff-init` indexa el proyecto
  (CodeGraph/GitNexus/Repomix) con degradación con gracia
- 📚 **Reglas Compartidas** — idioma, error handling, contrato de planificador y
  ruteo de modelos en una sola fuente (`rules/`), referenciadas por todos los agentes
- 💸 **Ruteo de Modelos por Costo** — cada tarea corre en el modelo más barato que
  la resuelve bien: razonadores heredan el modelo de la sesión, analistas corren en
  Sonnet (~40% menos costo) y las tareas mecánicas se delegan a Haiku (5x menos)

## 🧭 Filosofía

1. **Subagentes planifican, un solo ejecutor implementa** — el patrón
   orquestador/trabajadores recomendado por Anthropic y validado por el mercado.
2. **Determinista donde se pueda, LLM donde haga falta** — lo mecánico va a scripts
   y hooks; lo semántico a agentes.
3. **Una regla, una fuente** — cero duplicación de reglas entre agentes.
4. **Agnóstico de stack** — los agentes detectan el gestor de paquetes y las
   convenciones del proyecto; nada hardcodeado.
5. **Sin claims sin medir** — las métricas de ahorro se instrumentan antes de
   publicarse.

---

## 🚀 Instalación

```bash
# Opción 1: como marketplace + plugin (recomendado)
# Dentro de una sesión de Claude Code:
/plugin marketplace add ljham/context-flow-framework
/plugin install context-flow-framework@context-flow-framework

# Opción 2: para desarrollo/prueba local
claude --plugin-dir /ruta/a/context-flow-framework
```

**Requisitos:**
- Claude Code >= 2.0
- Git
- Opcionales (el framework degrada con gracia si faltan): MCP context7,
  CodeGraph/GitNexus para inteligencia de código

El framework se auto-instala en el proyecto al primer uso de `/discover` o
`/worktree` (crea `.claude/CLAUDE.md` desde el template si no existe).

---

## 📖 Quick Start

### Workflow Completo: De Idea a Implementación Validada

```bash
# 1. [OPCIONAL] Investigación de mercado (ideas de producto nuevas)
/context-flow-framework:ideation "agregador de noticias con IA"
# → Análisis en .claude/research/

# 2. [RECOMENDADO] Descubrir requisitos (si la solicitud es vaga)
/context-flow-framework:discover "necesito un dashboard para métricas"
# → requirements-engineer pregunta con 5W1H/JTBD/User Stories
# → Genera .claude/sessions/discovery_{feature}.md
# → Validar el documento con el usuario antes de continuar

# 3. Crear infraestructura de la feature (determinista)
/context-flow-framework:worktree nombre-feature
# → Script crea: worktree + branch + sesión de contexto + manifest + puntero ACTIVE
# → Los subagentes planifican EN PARALELO y guardan planes en .claude/doc/{feature}/

# 4. Implementar
/context-flow-framework:work
# → Solo el agente principal implementa, siguiendo los planes consolidados
# → El hook Stop ejecuta el test_command del manifest: no se puede terminar
#   con tests rojos

# 4-bis. [OPCIONAL] Implementación autónoma de todo el plan
/context-flow-framework:autopilot
# → Itera implementar → verificar → marcar progreso sin pausas entre tareas
# → Circuit breaker determinista: al 3er fallo consecutivo escala al usuario
#   con diagnóstico (requiere test_command definido en el manifest)

# 5. Validar
# → qa-criteria-validator valida contra los criterios de aceptación del discovery
# → Se itera el feedback hasta que los criterios pasen → git commit
```

---

## 🧠 Subagentes Disponibles

Ruteo de modelos por perfil (solo alias, nunca IDs hardcodeados — ver
`rules/model-routing.md`): los **razonadores** usan `model: inherit` + `effort: high`
(las decisiones de arquitectura aprovechan el modelo de tu sesión); los **analistas**
usan `model: sonnet` + `effort: medium` (mismo trabajo, ~40% menos costo); las tareas
**mecánicas** se delegan con `model: haiku` por invocación. Tres agentes acumulan
conocimiento del proyecto entre sesiones con `memory: project`.

### Descubrimiento y Requisitos (Fase 0)
| Agente | Perfil | Propósito | Output |
|--------|--------|-----------|--------|
| **requirements-engineer** | razonador | Clarificar requisitos vagos con 5W1H, JTBD, User Stories | `discovery_{feature}.md` |

### Desarrollo Core (Fase 1-2)
| Agente | Perfil | Propósito | Output |
|--------|--------|-----------|--------|
| **backend-developer** 🧠 | razonador + memoria | Diseño de APIs, servicios, modelos de datos | `backend_plan.md` |
| **frontend-developer** 🧠 | razonador + memoria | Estado, hooks, integración con APIs | `frontend_plan.md` |
| **pydantic-ai-architect** | razonador | Agentes de IA con Pydantic AI | `pydantic_agents_plan.md` |

### Diseño UI/UX (Fase 1-2)
| Agente | Perfil | Propósito | Output |
|--------|--------|-----------|--------|
| **shadcn-ui-architect** | analista | Componentes shadcn/ui, layouts, theming | `ui_plan.md` |
| **ui-ux-analyzer** | analista | Análisis de usabilidad, mejoras UX | `ux_analysis.md` |

### Testing (Fase 2)
| Agente | Perfil | Propósito | Output |
|--------|--------|-----------|--------|
| **backend-test-engineer** | analista | Estrategia de testing backend | `testing_plan.md` |
| **frontend-test-engineer** | analista | Testing frontend (hooks, servicios, E2E) | `frontend_testing_plan.md` |

### Validación y QA (Fase 3)
| Agente | Perfil | Propósito | Output |
|--------|--------|-----------|--------|
| **qa-criteria-validator** 🧠 | analista + memoria | Validar contra criterios de aceptación (con baseline entre sesiones) | `qa_report.md` |

### Investigación y Estrategia (Pre-Fase 0)
| Agente | Perfil | Propósito | Output |
|--------|--------|-----------|--------|
| **product-strategist-agent** | razonador | Estrategia de producto, roadmap, go-to-market | `{nombre}_strategy.md` |
| **research-analyst-agent** | analista | Análisis técnico, comparación de alternativas | `{tema}_research.md` |

---

## 🏗️ Las 4 Fases del Framework

| Fase | Cuándo | Quién | Output |
|------|--------|-------|--------|
| **0 — Descubrimiento** | Solicitud vaga o ambigua | requirements-engineer | `discovery_{feature}.md` |
| **1 — Planificación** | Requisitos validados | Subagentes en paralelo | Planes en `.claude/doc/{feature}/` |
| **2 — Implementación** | Planes aprobados | Agente principal (ÚNICO que escribe código) | Código + tests (gate `Stop` activo) |
| **3 — Validación** | Implementación completa | qa-criteria-validator | `qa_report.md` → fixes → commit |

---

## 🛡️ Hooks y Gates de Calidad

Distribuidos con el plugin (`hooks/hooks.json`), con perfiles vía `CFF_PROFILE`:

| Evento | Gate | Perfil |
|--------|------|--------|
| `Stop` | Ejecuta el `test_command` del manifest; exit 2 si falla → Claude no puede terminar con tests rojos. Circuit breaker: administra el contador `attempts` del manifest; al 3er fallo consecutivo ordena escalar con diagnóstico y del 4º abre el circuito (permite terminar para que la escalación llegue al usuario) | standard+ |
| `PostToolUse` (Write\|Edit) | Auto-format/lint del archivo tocado (ruff, prettier, gofmt, rustfmt — detección automática) | standard+ |
| `SubagentStop` | Registra la actividad del subagente en la sesión activa | minimal+ |

```bash
CFF_PROFILE=minimal   # solo logging
CFF_PROFILE=standard  # gates de tests y lint (default)
CFF_PROFILE=strict    # reservado para gates adicionales
```

---

## 📁 Estructura de Archivos Generados

```
tu-proyecto/
├── .claude/
│   ├── CLAUDE.md                          # instalado desde el template del plugin
│   ├── sessions/
│   │   ├── ACTIVE                         # puntero a la feature activa
│   │   ├── context_session_{feature}.md   # contexto de la feature
│   │   ├── manifest_{feature}.json        # estado: fase, intentos, test_command
│   │   └── discovery_{feature}.md         # requisitos descubiertos
│   ├── doc/{feature}/                     # planes de los subagentes
│   ├── research/                          # investigación de mercado/técnica
│   └── agent-memory/                      # memoria persistente de subagentes
└── .trees/feature-{nombre}/               # git worktrees (limpiar tras merge)
```

---

## 🎓 Documentación

- 📐 [Análisis y Diseño v2](./docs/framework-v2-analisis-y-diseno.md) — comparativa con el estado del arte 2026 y diseño del framework
- 📖 [Framework Completo](./docs/framework-claude-code.md) — guía detallada
- 🎯 [Optimización de Contexto](./docs/optimizacion-contexto-explicado.md) — los 5 beneficios explicados
- 📊 [Diagrama del Framework](./docs/diagrama-framework-explicado.md) — visualización del flujo
- 🔀 [Guía de Git Worktrees](./docs/git-worktrees-guide.md) — desarrollo paralelo
- 🛡️ [Estrategia de Error Handling](./docs/error-handling-strategy.md) — manejo de fallos
- 🧠 [Context Engineering Deep Dive](./docs/context-engineering-deep-dive.md)
- 📚 [Referencias](./docs/referencias.md) — fuentes y créditos

---

## 🗺️ Roadmap

Cada release es utilizable por sí sola (detalle en el [doc de diseño](./docs/framework-v2-analisis-y-diseno.md)):

- [x] **v2.0 — Fundación:** skills, rules compartidas, hooks deterministas, manifest + scripts, CI
- [ ] **v2.1 — Brownfield:** `/onboard` + `.claude/product/`, delta specs, `/fix`, `/refactor`, baselines, capa code-index provider
- [ ] **v2.2 — Ciclo completo:** QA ejecutable (Playwright MCP), `/perf` (k6), `/deploy` + agentes devops/security/database
- [ ] **v2.3 — Generador universal de prompts:** `/prompt` consulta la documentación oficial de cada proveedor (Anthropic, OpenAI, Google…) y emite el prompt óptimo por modelo, con evaluación opcional (promptfoo)
- [ ] **v2.4 — Aprendizaje:** `/learn`, evals de skills, `/doctor`

---

## 🤝 Contribuir

¡Las contribuciones son bienvenidas! Ver [CONTRIBUTING.md](./CONTRIBUTING.md).

Validación local antes de un PR:

```bash
python3 scripts/validate_plugin.py   # mismo check que corre el CI
```

---

## 📄 Licencia

MIT License — ver [LICENSE](./LICENSE).

## 🙏 Inspiración y Referencias

Inspirado originalmente por ["Deep Dive en Claude Code"](https://youtu.be/NJ6sO_0BoTA) y
rediseñado en v2 contra el estado del arte 2026: spec-kit, OpenSpec (delta specs),
BMAD-METHOD, Agent OS, headroom, SkillSpector y ECC. Ver
[referencias completas](./docs/referencias.md).

## 📞 Soporte

- 🐛 **Issues:** [GitHub Issues](https://github.com/ljham/context-flow-framework/issues)
- 💬 **Discusiones:** [GitHub Discussions](https://github.com/ljham/context-flow-framework/discussions)

---

**Versión:** 2.0.0 · **Última actualización:** 2026-07-05 · **Subagentes:** 11 · **Skills:** 5 · **Hooks:** 3 · **Rules:** 4
