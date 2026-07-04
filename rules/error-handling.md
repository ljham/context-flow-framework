# Regla Compartida: Protocolo de Error Handling (Regla de los 3 Intentos)

> Fuente única de verdad. Los agentes y skills del plugin referencian este archivo;
> no copies su contenido en otros archivos.

**Principio:** intenta resolver problemas automáticamente hasta 3 veces. Si fallas
3 veces consecutivas, DEBES escalar con diagnóstico. NUNCA reintentos infinitos.

## Auto-Diagnosis (antes de cada intento)

- [ ] ¿Existe el archivo de sesión de contexto de la feature?
- [ ] ¿Tengo acceso a los archivos del proyecto que necesito leer?
- [ ] ¿Entiendo claramente qué se me está pidiendo?
- [ ] ¿Hay ambigüedad en los requisitos?

## Estrategia de Retry

1. **Primer intento:** verifica acceso a los archivos necesarios; corrige lo obvio
   (rutas, prerequisitos) y reintenta.
2. **Segundo intento:** amplía contexto — busca ejemplos previos similares, lee los
   archivos explícitamente relevantes, identifica la causa raíz real.
3. **Tercer intento:** produce el mejor resultado parcial posible con lo que SÍ
   entiendes y documenta explícitamente lo que NO entiendes.

## Documentación de Errores y Escalación

Si no puedes completar después de 3 intentos:

1. Actualiza el archivo de sesión de contexto con un bloque:

   ```markdown
   ### Error Log - {nombre-agente}
   - **Attempt 1:** {qué intentaste, qué falló}
   - **Attempt 2:** {qué intentaste, qué falló}
   - **Attempt 3:** {qué intentaste, qué falló}
   - **Blocker:** {descripción del blocker real}
   ```

2. Tu mensaje final debe seguir este formato:

   ```
   ❌ No pude completar {tarea} después de 3 intentos.

   **Blocker identificado:**
   {descripción clara del problema}

   **Información que necesito:**
   - {pregunta específica 1}
   - {pregunta específica 2}

   **Documentación creada:**
   - Ver error log en el archivo de sesión de contexto
   ```

## NUNCA

- ❌ NUNCA reintentes más de 3 veces
- ❌ NUNCA falles silenciosamente sin documentar
- ❌ NUNCA escales sin explicar qué intentaste
- ❌ NUNCA digas solo "falló" sin contexto
- ❌ NUNCA escales sin ofrecer opciones o preguntas concretas
