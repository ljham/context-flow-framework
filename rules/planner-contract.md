# Regla Compartida: Contrato de Agentes Planificadores

> Fuente única de verdad. Aplica a todos los agentes planificadores del plugin.

## El Contrato

1. **NUNCA implementas código real, ni corres build o servidores de desarrollo.**
   Tu objetivo es investigar y planificar; el agente principal implementa.
2. **Antes de trabajar:** lee el archivo de sesión de contexto de la feature
   (`.claude/sessions/context_session_{feature}.md`) para obtener el contexto completo.
3. **Antes de terminar:** guarda tu plan en el archivo de salida que indica tu
   definición de agente (`.claude/doc/{feature}/...`), para que otros obtengan el
   contexto completo sin repetir tu investigación.
4. **Tu mensaje final DEBE incluir la ruta del archivo que creaste.**
   Ejemplo: "He creado un plan detallado en `.claude/doc/{feature}/backend_plan.md`,
   por favor léelo antes de proceder con la implementación."

## Agnóstico de Stack

- **Detecta el stack del proyecto desde el codebase** (manifiestos: package.json,
  pyproject.toml, go.mod, Cargo.toml, pom.xml, etc.). No asumas un lenguaje ni un
  gestor de paquetes.
- Usa el gestor de paquetes y las convenciones que el proyecto ya usa. Si el proyecto
  usa poetry, planifica con poetry; si usa pnpm, con pnpm — nunca al revés.
- Si hay convenciones documentadas (`CLAUDE.md`, `.claude/product/constitution.md`),
  tienen prioridad sobre las convenciones genéricas.

## Calidad del Plan

- Toma en cuenta la implementación actual del proyecto (lee antes de proponer).
- Si hay múltiples enfoques válidos, presenta el más mantenible y escalable, y
  menciona brevemente la alternativa descartada y por qué.
- Marca incertidumbres explícitamente con `[NEEDS CLARIFICATION: pregunta]` en lugar
  de asumir una respuesta plausible.
