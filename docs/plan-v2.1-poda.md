# Plan v2.1: poda (propuesta, 2026-12-29)

Objetivo: conservar lo determinista y lo propio; dejar a Claude Code lo que ya hace de fábrica.
Reemplaza el orden del roadmap de `framework-v2-analisis-y-diseno.md` si se aprueba.

## Punto de partida (medido con `claude plugin details`)
- Costo fijo: ~4.656 tokens por sesión, sobre todo por las descripciones de 11 agentes.
- No encontré usos de sus skills ni agentes en las transcripciones locales conservadas.
  No prueba que nunca se usó: el historial se depura y el plugin no estaba cargando.

## Qué pasa con cada pieza
| Pieza | Decisión | Motivo |
|---|---|---|
| Hook `Stop` + manifest | Conservar | Ejecuta los tests de verdad |
| Reglas compartidas | Conservar; quitar precios de `model-routing.md` | Caducan |
| `discover` + `requirements-engineer` | Conservar | Aporte propio |
| `qa-criteria-validator` | Conservar | Valida contra criterios de aceptación; `/code-review` y `/verify` no lo cubren por sí solos |
| `cff-init`, hook de lint | Conservar | Funcionan independientes del modelo |
| backend, frontend, pydantic-ai | Fusionar en un `architect`; especialidad en skills | Menos costo fijo |
| 2 test-engineers | Fusionar en uno | Se solapan |
| ui-ux-analyzer, shadcn, product-strategist, research-analyst | Retirar | Genéricos |
| `ideation` | Retirar; usar `/deep-research` | Nativo |
| `autopilot` | Reducir: `/goal` para continuar, hook para verificar | `/goal` no ejecuta comandos |
| `worktree` + `cff-feature.sh` | Evaluar contra `claude --worktree` | Posible duplicado |
| `work` | Conservar, más corto | |
| Hook `SubagentStop` (log) | Retirar si nadie lee el log | |

Resultado esperado: de 11 agentes a 4. Meta de costo fijo: menos de 1.500 tokens (a medir).

## Orden
1. Línea base: una feature real con la v2.0.1 ya reparada (tiempo, tokens, resultado).
2. Poda de agentes e `ideation`.
3. Simplificar `autopilot` y `worktree`; recalibrar `model`/`effort`.
4. Planificación en paralelo como workflow del plugin (`workflows/`), solo si la línea base lo justifica.
5. Repetir la misma feature, comparar, actualizar docs, merge a `main` y push.

## Fuera de la v2.1
`/code-reviewer` y `qa-executor` propios: revisar primero qué cubren `/code-review` y `/verify`.
