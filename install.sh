#!/usr/bin/env bash
# devcycle — instala las skills y los subagentes para la herramienta elegida.
# Autor: Carlos García (https://github.com/CARLOSGRCIAGRCIA)
# Uso: ./install.sh <claude|opencode|codex|all> [project|global]
#   project (por defecto): instala en el directorio actual (ejecútalo dentro de tu proyecto)
#   global: instala en tu carpeta personal, para todos tus proyectos
set -euo pipefail

tool="${1:-}"; scope="${2:-project}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

[[ "$tool" =~ ^(claude|opencode|codex|all)$ ]] || { sed -n '2,5p' "$0" | sed 's/^# \?//'; exit 1; }
[[ "$scope" =~ ^(project|global)$ ]] || { echo "Ámbito inválido: $scope (project|global)"; exit 1; }

copy_skills() { # destino
  mkdir -p "$1"; cp -r "$root"/skills/* "$1"/
  chmod +x "$1"/carlos-token-optimizer/scripts/run_quiet.sh 2>/dev/null || true
  echo "skills    -> $1"
}
copy_agents() { # origen-ext destino
  mkdir -p "$2"; cp "$root"/templates/subagents/"$1"/* "$2"/
  echo "subagentes-> $2"
}

install_one() {
  case "$1:$scope" in
    claude:project)   copy_skills ".claude/skills";                 copy_agents claude ".claude/agents" ;;
    claude:global)    copy_skills "$HOME/.claude/skills";           copy_agents claude "$HOME/.claude/agents" ;;
    opencode:project) copy_skills ".claude/skills";                 copy_agents opencode ".opencode/agents" ;;
    opencode:global)  copy_skills "$HOME/.config/opencode/skills";  copy_agents opencode "$HOME/.config/opencode/agents" ;;
    codex:project)    copy_skills ".agents/skills";                 copy_agents codex ".codex/agents" ;;
    codex:global)     copy_skills "$HOME/.agents/skills";           copy_agents codex "$HOME/.codex/agents" ;;
  esac
}

if [[ "$tool" == all ]]; then for t in claude opencode codex; do echo "== $t =="; install_one "$t"; done
else install_one "$tool"; fi

echo
echo "Listo. Falta (una vez por proyecto): pegar templates/AGENTS-snippet.md en AGENTS.md (o CLAUDE.md)."
echo "En Codex, reinicia la herramienta para que detecte skills y agentes nuevos."
