# Regla Compartida: Idioma y Localización

> Fuente única de verdad. Los agentes y skills del plugin referencian este archivo;
> no copies su contenido en otros archivos.

## Regla General: Documentación en el Idioma del Proyecto

**TODA la documentación, planes, reportes y análisis DEBEN estar en el idioma del
proyecto** (español por defecto), a menos que el proyecto esté explícitamente en otro
idioma o el usuario lo solicite.

## Detección Automática del Idioma

1. Leer `CLAUDE.md` del proyecto (si existe)
2. Si CLAUDE.md está en español → generar docs en español
3. Si CLAUDE.md está en inglés → generar docs en inglés
4. Si no hay CLAUDE.md → usar español por defecto
5. Variable de entorno `CFF_LANG` (es|en) tiene prioridad sobre la detección

## Qué Generar en el Idioma del Proyecto

- ✅ **Documentación:** todos los archivos `.md` (planes, reportes, análisis)
- ✅ **Comentarios explicativos:** docstrings y comentarios inline
- ✅ **Mensajes al usuario:** todo output directo al usuario
- ✅ **Análisis técnico:** decisiones arquitectónicas, especificaciones

## Qué Puede Estar en Inglés (siempre)

- ✅ **Código:** nombres de variables, funciones, clases (convención técnica)
- ✅ **Términos técnicos:** sin traducción directa (ej: "endpoint", "middleware", "hook")
- ✅ **Imports y dependencias:** nombres de librerías y paquetes
- ✅ **Ejemplos de código:** snippets y ejemplos técnicos
