# devcycle

Cuatro skills para agentes de código, escritas en español y basadas en el formato abierto `SKILL.md`, así que funcionan en **Claude Code, OpenCode, Codex** y cualquier herramienta compatible. Para las que no soportan skills, el canal universal es `AGENTS.md` (ver abajo).

Creado y mantenido por **Carlos García** ([@carlosgarcia-tech](https://github.com/carlosgarcia-tech)).

| Skill | Para qué sirve |
| --- | --- |
| [`carlos-clean-software-lifecycle`](skills/carlos-clean-software-lifecycle) | Ciclo de vida completo: requisitos, arquitectura, código limpio, seguridad, pruebas, commits atómicos, versionado y GitHub Flow (rama + PR siempre; merge solo con tu confirmación). |
| [`carlos-code-quality-gate`](skills/carlos-code-quality-gate) | Compuerta de calidad: un test por funcionalidad, sin código repetido ni espagueti, y bloquea el commit si no se cumple. |
| [`carlos-token-optimizer`](skills/carlos-token-optimizer) | Reduce el consumo de tokens sin recortar verificación (lectura selectiva, salida filtrada, sesiones cortas con handoff). Incluye `scripts/run_quiet.sh`. |
| [`carlos-subagent-orchestrator`](skills/carlos-subagent-orchestrator) | Cuándo y cómo delegar a subagentes sin gastar de más: roles acotados, contrato de delegación y reglas de paralelismo. Funciona también en herramientas sin subagentes (modo en línea). |

Se complementan: el *lifecycle* define **cómo** se entrega, el *quality gate* decide si el código **merece** commitearse, el *token optimizer* abarata el proceso y el *orchestrator* decide **cuándo conviene delegar**.

## Instalación rápida

Desde la raíz de este repo, dentro de tu proyecto (o con `global` para todos tus proyectos):

```bash
git clone https://github.com/carlosgarcia-tech/devcycle.git
cd tu-proyecto
../devcycle/install.sh <claude|opencode|codex|all> [project|global]
```

El instalador copia las skills y los subagentes a las rutas correctas de cada herramienta:

| Herramienta | Skills (proyecto / global) | Subagentes (proyecto / global) |
| --- | --- | --- |
| Claude Code | `.claude/skills/` · `~/.claude/skills/` | `.claude/agents/` · `~/.claude/agents/` |
| OpenCode | `.claude/skills/` · `~/.config/opencode/skills/` | `.opencode/agents/` · `~/.config/opencode/agents/` |
| Codex | `.agents/skills/` · `~/.agents/skills/` | `.codex/agents/` · `~/.codex/agents/` |

Instalación manual: cada skill es una carpeta con un `SKILL.md`; cópiala a la ruta de la tabla. OpenCode también lee `.claude/skills/`.

**Una vez por proyecto**, pega `templates/AGENTS-snippet.md` en `AGENTS.md` (o en `CLAUDE.md` para Claude Code). Es lo que mantiene el ahorro de tokens y las reglas de delegación **siempre activos** sin cargar las skills completas, y lo que le indica a Codex que delegue (Codex solo lanza subagentes si se le pide).

## Subagentes incluidos (`templates/subagents/`)

Una versión por herramienta, mismo contenido: `claude/*.md`, `opencode/*.md`, `codex/*.toml`.

| Agente | Cuándo | Retorno |
| --- | --- | --- |
| `carlos-explorer` | Repo desconocido o búsquedas que leen muchos archivos | ≤40 líneas con `archivo:línea` |
| `carlos-architect` | Proyecto nuevo (tras el descubrimiento) o feature que cruza módulos | ≤1 página: 2-3 opciones + recomendación |
| `carlos-risk-reviewer` | Una vez antes de la PR si toca auth, pagos, migraciones, dependencias o diff grande | ≤15 viñetas con gravedad |

- Todos son de **solo lectura** y llevan el prefijo `carlos-` para no sustituir a los agentes integrados (`explorer`, `worker`, `plan`...) de Codex y OpenCode.
- **No fijan modelo**: heredan el del hilo principal, porque los ID de modelo dependen del proveedor y cambian. Para ahorrar, descomenta la línea `model` en `carlos-explorer` con un modelo ligero.
- Campos y particularidades de cada herramienta: [`formatos-por-herramienta.md`](skills/carlos-subagent-orchestrator/references/formatos-por-herramienta.md).

## Otras plantillas

| Plantilla | Destino | Para qué |
| --- | --- | --- |
| `AGENTS-snippet.md` | `AGENTS.md` / `CLAUDE.md` | Ahorro de tokens y delegación **siempre activos** con pocas líneas. |
| `github-workflows/quality.yml` | `.github/workflows/` | Tests, `npm audit` y escáner de secretos en cada PR. Cero tokens: la mejor revisión «constante» por costo. |

Por qué no hay un revisor corriendo todo el tiempo: cada subagente paga su propio contexto, así que revisar en bucle multiplica el gasto y rinde menos que un hook o CI determinista.

## Skills compañeras

`carlos-clean-software-lifecycle` carga también `carlos-code-quality-gate`; el gate carga el lifecycle solo al commitear o abrir PR. `carlos-token-optimizer` y `carlos-subagent-orchestrator` no se encadenan: sus reglas esenciales viven en el snippet de `AGENTS.md`.

## Verificar

1. Abre tu herramienta y pregunta: «¿qué skills tienes disponibles?». Deben aparecer las cuatro.
2. Pide: «usa carlos-explorer para mapear este repo». Debe lanzar el subagente y devolver ≤40 líneas (en Codex, el nombre explícito es necesario).
3. Pide una tarea de código real. Debe crear una rama, exigir un test y no mergear sin tu confirmación.
4. Prueba el script: `bash skills/carlos-token-optimizer/scripts/run_quiet.sh /tmp/t.log npm test`.

## Notas

- Si `run_quiet.sh` pierde el permiso de ejecución al clonar: `chmod +x skills/carlos-token-optimizer/scripts/run_quiet.sh` (el instalador ya lo hace).
- Algunos comandos (`/clear`, `/compact`, `/effort`) y herramientas (`AskUserQuestion`) son de Claude Code; las skills indican qué hacer si no existen en tu entorno.
- Los formatos de agentes de OpenCode y Codex evolucionan rápido; si algo no carga, contrasta con su documentación vigente.

## Autor

**Carlos García** — [@carlosgarcia-tech](https://github.com/carlosgarcia-tech)

## Licencia

[MIT](LICENSE) © Carlos García
