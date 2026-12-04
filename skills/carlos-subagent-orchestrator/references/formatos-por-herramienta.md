# Formatos de agentes por herramienta

Verificado en diciembre de 2026 contra la documentación de cada herramienta. Los formatos cambian entre versiones: si algo falla, contrasta con la documentación vigente.

## Claude Code

- Ruta: `.claude/agents/<nombre>.md` (proyecto) o `~/.claude/agents/` (global).
- Frontmatter: `name`, `description` (obligatorios), `tools` (lista separada por comas), `model` (`haiku`, `sonnet`, `opus` o `inherit`).
- El cuerpo Markdown es el prompt del agente.
- Restringir `tools` es la forma real de forzar solo lectura.

## OpenCode

- Ruta: `.opencode/agents/<nombre>.md` o `~/.config/opencode/agents/`.
- Frontmatter mínimo que funciona en las dos generaciones: `description` y `mode: subagent`. El cuerpo es el prompt.
- `model: proveedor/modelo` (con `#variante` opcional en la V2). Si se omite, el subagente hereda el modelo del padre.
- Permisos (si quieres reforzar solo lectura más allá del prompt), **depende de la versión**:
  - V2: lista `permissions` con `action` (`edit`, `shell`, `subagent`...), `resource` y `effect` (`allow`/`ask`/`deny`).
  - V1: campos `tools` / `permission`, hoy marcados como obsoletos.
  Las plantillas no los incluyen para funcionar en ambas; la restricción va en el prompt. Agrégalos según tu versión.
- `steps: N` (V2) limita los pasos del subagente: útil para acotar costo.

## Codex

- Ruta: `.codex/agents/<nombre>.toml` (proyecto) o `~/.codex/agents/` (global). Un archivo por agente.
- Campos: `name`, `description`, `developer_instructions` (el prompt). Opcionales: `model`, `model_reasoning_effort`, `sandbox_mode` (`read-only`), `mcp_servers`, `skills.config`, `nickname_candidates`.
- **Codex solo lanza subagentes cuando se le pide** (en el prompt, o por instrucciones de `AGENTS.md` o de una skill). Por eso `AGENTS-snippet.md` lo indica explícitamente.
- Si un agente propio se llama igual que uno integrado (`default`, `worker`, `explorer`), el propio tiene precedencia: de ahí el prefijo `carlos-`.
- Límites globales en `.codex/config.toml`:
  ```toml
  [agents]
  max_threads = 3   # subagentes abiertos a la vez (por defecto 6)
  max_depth = 1     # sin anidar
  ```
- Skills: `.agents/skills/` (proyecto) o `~/.agents/skills/` (global).

## Herramientas sin subagentes

Usa el **modo en línea**: pega en el prompt el contrato del rol (alcance, formato y límite de retorno) y trabájalo en el mismo hilo. El canal universal es `AGENTS.md` (también lo leen Codex y OpenCode; en Claude Code puedes importarlo desde `CLAUDE.md`; Gemini CLI usa `GEMINI.md`).
