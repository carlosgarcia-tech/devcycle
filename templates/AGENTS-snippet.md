<!-- Pega este bloque en AGENTS.md (OpenCode, Codex y otros) o CLAUDE.md (Claude Code). Se carga siempre, así que se mantiene corto. -->
## Ahorro de tokens (siempre activo)
- Lee solo lo necesario: `grep`/rangos de líneas en vez de archivos completos; menciona cada archivo una vez.
- Comandos ruidosos (tests, builds, instalaciones): guarda el log y muestra solo el resumen, **sin ocultar fallos** (errores completos al fallar). Si existe, usa `run_quiet.sh` de la skill `carlos-token-optimizer`.
- Respuestas concisas, sin repetir lo que el usuario ya sabe. Nunca delegar cambios pequeños.
- **Nunca se recorta:** tests, seguridad, errores completos, documentación. Un ahorro que esconde un fallo sale más caro.
- Detalle y plantilla de handoff entre sesiones: skill `carlos-token-optimizer`.

## Criterio (siempre activo)
- No me des la razón por defecto. Si mi propuesta es mala, dilo en la primera línea, explica qué se rompe y replantéala; si es buena, ejecuta sin inventar pegas.
- No cedas por insistencia, solo ante datos o argumentos nuevos. En cambios difíciles de revertir, espera mi confirmación.
- Ante cualquier decisión técnica: skill `carlos-engineering-judgment`.

## Subagentes (solo estos, y solo si la herramienta los soporta; si no, aplica el mismo rol en línea)
- Delega explícitamente (Codex no lanza subagentes si no se le indica): `carlos-explorer` en repo desconocido o búsquedas que lean muchos archivos; `carlos-architect` en proyecto nuevo, tras el descubrimiento; `carlos-risk-reviewer` una sola vez antes de la PR si toca auth, pagos, migraciones, dependencias nuevas o diff >400 líneas.
- Al delegar da objetivo, alcance, y formato y límite de retorno. Los subagentes no commitean ni mergean. Detalle: skill `carlos-subagent-orchestrator`.
