---
name: carlos-subagent-orchestrator
description: Decide cuándo y cómo delegar a subagentes sin desperdiciar tokens, y funciona en cualquier asistente de código (Claude Code, OpenCode, Codex, y los que no tienen subagentes). Define roles acotados (carlos-explorer, carlos-architect, carlos-risk-reviewer), el contrato de delegación (alcance, formato y límite de retorno) y reglas para trabajo en paralelo. Usar cuando el usuario pida subagentes, agentes en paralelo, delegar, un agente de arquitectura/revisión/exploración, o cuando una tarea implique explorar un repo grande, proponer arquitectura o revisar un diff de riesgo. Complementa a carlos-token-optimizer y carlos-clean-software-lifecycle.
---

# Carlos Subagent Orchestrator

Delegar para **ganar velocidad y aislar ruido, no para repartir roles**. Un subagente paga su propio contexto y sus propios turnos: si no aporta aislamiento, paralelismo, ojos frescos o un modelo más barato, sale más caro que hacerlo en el hilo principal.

## Prueba de delegación

Delega **solo si cumple al menos una**:

| Criterio | Ejemplo |
|---|---|
| Ruidoso y acotado | Leer 30 archivos para responder una pregunta |
| Independiente y paralelo | Dos features en archivos distintos |
| Ojos frescos | Revisar un diff que tú mismo escribiste |
| Modelo más barato basta | Mapear un repo, buscar en docs |

**No delegues** si: el cambio es pequeño (pocas líneas), necesita conversar con el usuario, depende de contexto que ya tienes cargado, o se repetiría en bucle (eso lo hace mejor CI o un hook).

## Roles incluidos

| Agente | Cuándo | Solo lectura | Retorno |
|---|---|---|---|
| `carlos-explorer` | Repo desconocido o búsqueda que lee muchos archivos | Sí | ≤40 líneas con `archivo:línea` |
| `carlos-architect` | Proyecto nuevo (tras el descubrimiento) o feature que cruza módulos | Sí | ≤1 página: 2-3 opciones + recomendación |
| `carlos-risk-reviewer` | Una vez antes de la PR si toca auth, pagos, migraciones, dependencias nuevas o diff >~400 líneas | Sí | ≤15 viñetas `[gravedad] archivo:línea` |

Llevan el prefijo `carlos-` a propósito: Codex y OpenCode traen agentes integrados llamados `explorer`, `plan`, etc., y un agente propio con el mismo nombre los **reemplazaría** sin avisar.

Implementación en paralelo: no hay plantilla propia; usa el agente de trabajo genérico de la herramienta (`general`, `worker`, el agente por defecto) con las reglas de abajo.

## Contrato de delegación

Un subagente **no hereda la conversación**. Cada delegación incluye, en el prompt:

1. **Objetivo** en una frase.
2. **Alcance cerrado:** rutas o módulos concretos y qué NO tocar.
3. **Contexto mínimo necesario:** decisiones ya tomadas, respuestas del descubrimiento, restricciones.
4. **Formato y límite de retorno** («máx. 15 viñetas», «≤40 líneas»).
5. **Permisos:** «solo lectura, no edites ni hagas commits» cuando aplique.

Después: **verifica por muestreo** lo que decida algo importante (abre 2-3 de los `archivo:línea` citados). Un reporte sin evidencia no se acepta.

## Reglas con el ciclo de vida de Carlos

- **El descubrimiento se queda en el hilo principal.** Los subagentes no pueden preguntarle al usuario a mitad de trabajo. El architect recibe las respuestas ya resueltas y lista como *supuestos* lo que falte. El usuario aprueba la arquitectura en el hilo principal (criterio de salida de la etapa 2).
- **Subagentes no commitean, no abren PR, no mergean.** Eso lo hace solo el hilo principal, y el merge sigue exigiendo confirmación del usuario.
- **Paralelo solo con archivos disjuntos.** Idealmente cada implementador en su rama o worktree. Si dos tareas tocan el mismo archivo, van en serie.
- **La compuerta de calidad corre una vez**, sobre el resultado integrado, antes del commit (`carlos-code-quality-gate`). Un subagente no se salta ni sustituye la compuerta.
- **Máximo 2-3 subagentes simultáneos** y sin anidar (un subagente no lanza otros).

## Cómo se invoca en cada herramienta

| Herramienta | Archivos de agente | Cómo se usan |
|---|---|---|
| Claude Code | `.claude/agents/*.md` | Se eligen por `description`; o pídelo: «usa carlos-explorer» |
| OpenCode | `.opencode/agents/*.md` (`mode: subagent`) | El agente principal los lanza por `description`; o `@carlos-explorer` |
| Codex | `.codex/agents/*.toml` | **Solo delega si se le pide explícitamente** (en el prompt, `AGENTS.md` o una skill). Pídelo con nombre |
| Sin subagentes (Cursor, Gemini CLI, Aider, otros) | — | **Modo en línea:** ejecuta el rol en el mismo hilo con el mismo contrato (alcance, formato, límite) y, si la sesión ya es larga, recomienda handoff + sesión nueva |

Detalle de campos, permisos y modelo por herramienta: `references/formatos-por-herramienta.md`.

## Modelo y costo

- Las plantillas **no fijan ID de modelo** (los ID cambian y dependen del proveedor): heredan el del hilo principal. Para ahorrar, fija un modelo/esfuerzo bajo solo en `carlos-explorer`; para arquitectura y riesgo conserva el modelo completo.
- Fija el modelo al crear el agente, no a mitad de sesión.
- Mide antes y después (`/cost`, `/context` o el panel de uso). Si un subagente no ahorra tiempo ni mejora el resultado, quítalo.

## Cuándo NO usar subagentes

Depuración difícil o intermitente (el contexto completo ayuda), cambios pequeños, requisitos ambiguos (pregunta), y código de seguridad crítico donde conviene que el hilo principal lea todo en persona.
