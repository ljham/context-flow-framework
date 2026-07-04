---
name: ideation
description: Pre-Fase 0 — Investigación de producto y mercado para una nueva idea o feature, usando product-strategist-agent y research-analyst-agent en paralelo.
argument-hint: [descripción de la idea o feature]
---

<feature_description>
$ARGUMENTS
</feature_description>

# Pre-Fase 0: Investigación e Ideación

1. **Ejecutar EN PARALELO** (no se superponen):
   - Subagente `product-strategist-agent`:
     - Evaluar la idea
     - Identificar segmentos clave de usuarios
     - Definir una propuesta de valor clara
     - Proponer opciones viables
   - Subagente `research-analyst-agent`:
     - Buscar productos similares
     - Comparar funcionalidades y posicionamiento
     - Identificar brechas de mercado
     - Analizar panorama competitivo

2. **Consolidar los hallazgos** en `.claude/research/{nombre_investigacion}.md`

3. **Proporcionar un resumen de:**
   - Oportunidad de mercado
   - Competidores clave
   - Enfoque recomendado
   - Próximos pasos (sugerir `/context-flow-framework:discover` si la idea avanza)
