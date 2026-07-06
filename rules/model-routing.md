# Regla Compartida: Ruteo de Modelos por Tarea

> Fuente única de verdad. Optimiza costo y tokens asignando a cada tarea el modelo
> más barato que la resuelve bien. Usa SIEMPRE alias (`haiku`, `sonnet`, `opus`,
> `inherit`) — nunca IDs con fecha, que quedan obsoletos.

## Los Tres Perfiles

| Perfil | Modelo | Effort | Cuándo |
|---|---|---|---|
| **Razonador** | `inherit` (el de la sesión) | `high` | Requisitos, arquitectura, decisiones de diseño, seguridad — donde equivocarse es caro |
| **Analista** | `sonnet` | `medium` | Planes de testing, análisis UI/UX, validación QA, investigación comparativa — trabajo sólido que no exige el modelo frontier |
| **Mecánico** | `haiku` | `low` | Resumir archivos, extraer listas, clasificar, formatear reportes — tareas sin razonamiento profundo |

Referencia de costo por millón de tokens (input/output): haiku ≈ $1/$5,
sonnet ≈ $3/$15, opus ≈ $5/$25. Rutear un analista de opus a sonnet ahorra ~40%;
una tarea mecánica en haiku cuesta 5x menos que en opus.

## Cómo se Aplica

1. **Estático (frontmatter del agente):** cada agente del plugin declara su perfil
   con `model:` y `effort:`. Los razonadores usan `inherit` deliberadamente: si el
   usuario paga una sesión con un modelo potente, las decisiones de arquitectura
   deben aprovecharlo.
2. **Dinámico (orquestador, por invocación):** al delegar una tarea claramente
   mecánica a cualquier subagente, el agente principal puede pasar `model: haiku`
   en esa invocación concreta — el parámetro por invocación tiene prioridad sobre
   el frontmatter. Ejemplos: "resume estos 20 archivos", "lista los endpoints
   existentes", "extrae los criterios del discovery".
3. **Override del usuario:** editar el frontmatter del agente (copiándolo a
   `.claude/agents/`), o la variable `CLAUDE_CODE_SUBAGENT_MODEL` para forzar un
   modelo global de subagentes.

## Reglas

- NUNCA hardcodear un model ID con fecha en frontmatter ni en skills.
- NUNCA degradar a haiku tareas de arquitectura, seguridad o requisitos para
  ahorrar — el costo de un plan equivocado supera cualquier ahorro de tokens.
- Ante la duda entre dos niveles, usa el superior: el ruteo optimiza el caso
  claro, no fuerza el ambiguo.
- Si un subagente en `sonnet` produce planes consistentemente insuficientes para
  un proyecto complejo, súbelo a `inherit` en ese proyecto (override local) y
  repórtalo como feedback del framework.
