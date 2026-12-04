#!/usr/bin/env bash
# devcycle — instala las skills y los subagentes para la herramienta elegida.
# Autor: Carlos García (https://github.com/carlosgarcia-tech)
#
# Uso local:   ./install.sh <claude|opencode|codex|all> [project|global]
# Uso remoto:  curl -fsSL https://raw.githubusercontent.com/carlosgarcia-tech/devcycle/main/install.sh | bash -s -- <herramienta> [ámbito]
# Sin argumentos y en una terminal, se abre un menú interactivo.
#
#   project (por defecto): instala en el directorio actual (ejecútalo dentro de tu proyecto)
#   global: instala en tu carpeta personal, para todos tus proyectos
#
# Variables opcionales:
#   DEVCYCLE_BRANCH=<rama>   rama a descargar en modo remoto (por defecto: main)
#   NO_COLOR=1               desactiva los colores
set -euo pipefail

REPO="carlosgarcia-tech/devcycle"
BRANCH="${DEVCYCLE_BRANCH:-main}"

# ── Colores (solo si hay terminal y no se pidió NO_COLOR) ─────────────────────
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  B=$'\033[1m'; D=$'\033[2m'; R=$'\033[0m'
  RED=$'\033[31m'; GRN=$'\033[32m'; YEL=$'\033[33m'; CYN=$'\033[36m'; MAG=$'\033[35m'
else
  B=""; D=""; R=""; RED=""; GRN=""; YEL=""; CYN=""; MAG=""
fi

ok()    { printf "  %s✔%s %s\n" "$GRN" "$R" "$*"; }
info()  { printf "  %s•%s %s\n" "$CYN" "$R" "$*"; }
warn()  { printf "  %s!%s %s\n" "$YEL" "$R" "$*"; }
fail()  { printf "\n  %s✘ %s%s\n\n" "$RED" "$*" "$R" >&2; exit 1; }
title() { printf "\n%s%s▸ %s%s\n" "$B" "$MAG" "$*" "$R"; }

banner() {
  printf "\n%s" "$CYN"
  cat <<'EOF'
     _                       _
  __| | _____   _____ _   _ | | ___
 / _` |/ _ \ \ / / __| | | || |/ _ \
| (_| |  __/\ V / (__| |_| || |  __/
 \__,_|\___| \_/ \___|\__, ||_|\___|
                      |___/
EOF
  printf "%s" "$R"
  printf "  %sSkills y subagentes para tu flujo de desarrollo%s\n" "$D" "$R"
  printf "  %s%s%s\n" "$D" "github.com/$REPO" "$R"
}

usage() {
  banner
  cat <<EOF

${B}Uso${R}
  ./install.sh <claude|opencode|codex|all> [project|global]

${B}Remoto${R}
  curl -fsSL https://raw.githubusercontent.com/$REPO/$BRANCH/install.sh | bash -s -- <herramienta> [ámbito]

${B}Ámbitos${R}
  project   instala en el directorio actual ${D}(por defecto)${R}
  global    instala en tu carpeta personal, para todos tus proyectos

Sin argumentos y desde una terminal, se abre un menú interactivo.
EOF
}

# ── Entrada interactiva (lee de /dev/tty para funcionar con curl | bash) ──────
can_ask() { [[ -r /dev/tty && -w /dev/tty ]]; }

ask_choice() { # pregunta opción1 opción2 ... → imprime la elegida
  local q="$1"; shift
  local opts=("$@") i ans
  {
    printf "\n%s%s%s\n" "$B" "$q" "$R"
    for i in "${!opts[@]}"; do printf "  %s%d)%s %s\n" "$CYN" $((i+1)) "$R" "${opts[$i]}"; done
    printf "  %sElige [1-%d]:%s " "$D" "${#opts[@]}" "$R"
  } > /dev/tty
  read -r ans < /dev/tty
  [[ "$ans" =~ ^[0-9]+$ ]] && (( ans >= 1 && ans <= ${#opts[@]} )) || fail "Opción inválida: ${ans:-vacía}"
  echo "${opts[$((ans-1))]}"
}

# ── Argumentos ────────────────────────────────────────────────────────────────
case "${1:-}" in -h|--help|help) usage; exit 0 ;; esac

tool="${1:-}"; scope="${2:-project}"

if [[ -z "$tool" ]]; then
  can_ask || { usage; exit 1; }
  banner
  tool="$(ask_choice "¿Para qué herramienta?" claude opencode codex all)"
  scope="$(ask_choice "¿Dónde instalar?" "project (este directorio)" "global (todos tus proyectos)")"
  scope="${scope%% *}"
else
  banner
fi

[[ "$tool"  =~ ^(claude|opencode|codex|all)$ ]] || fail "Herramienta inválida: $tool (claude|opencode|codex|all)"
[[ "$scope" =~ ^(project|global)$ ]]            || fail "Ámbito inválido: $scope (project|global)"

# ── Localizar los archivos fuente (local o descarga temporal) ─────────────────
src="${BASH_SOURCE[0]:-}"
root=""
if [[ -n "$src" && -f "$src" && -d "$(dirname "$src")/skills" ]]; then
  root="$(cd "$(dirname "$src")" && pwd)"
else
  title "Descargando devcycle"
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  if command -v git >/dev/null 2>&1; then
    git clone --depth 1 --quiet --branch "$BRANCH" "https://github.com/$REPO.git" "$tmp/repo" \
      || fail "No se pudo clonar $REPO (rama $BRANCH)"
  elif command -v curl >/dev/null 2>&1 && command -v tar >/dev/null 2>&1; then
    mkdir -p "$tmp/repo"
    curl -fsSL "https://codeload.github.com/$REPO/tar.gz/refs/heads/$BRANCH" \
      | tar -xz -C "$tmp/repo" --strip-components=1 \
      || fail "No se pudo descargar $REPO (rama $BRANCH)"
  else
    fail "Necesito git, o bien curl y tar, para descargar el repositorio"
  fi
  root="$tmp/repo"
  ok "Repositorio descargado ($BRANCH)"
fi

[[ -d "$root/skills" && -d "$root/templates/subagents" ]] || fail "Estructura inesperada en $root"

# ── Instalación ───────────────────────────────────────────────────────────────
n_skills=0; n_agents=0

pretty() { # muestra la ruta con ~ en lugar de $HOME
  local p="$1"; [[ "$p" == "$HOME"* ]] && p="~${p#"$HOME"}"; printf "%s" "$p"
}

copy_skills() { # destino
  local dest="$1" s
  mkdir -p "$dest"
  cp -r "$root"/skills/* "$dest"/
  chmod +x "$dest"/carlos-token-optimizer/scripts/run_quiet.sh 2>/dev/null || true
  for s in "$root"/skills/*/; do
    ok "skill     ${B}$(basename "$s")${R}"
    n_skills=$((n_skills + 1))
  done
  info "${D}→ $(pretty "$dest")${R}"
}

copy_agents() { # carpeta-origen destino
  local dest="$2" f
  mkdir -p "$dest"
  cp "$root"/templates/subagents/"$1"/* "$dest"/
  for f in "$root"/templates/subagents/"$1"/*; do
    ok "subagente ${B}$(basename "$f")${R}"
    n_agents=$((n_agents + 1))
  done
  info "${D}→ $(pretty "$dest")${R}"
}

install_one() {
  case "$1:$scope" in
    claude:project)   copy_skills ".claude/skills";                 copy_agents claude   ".claude/agents" ;;
    claude:global)    copy_skills "$HOME/.claude/skills";           copy_agents claude   "$HOME/.claude/agents" ;;
    opencode:project) copy_skills ".claude/skills";                 copy_agents opencode ".opencode/agents" ;;
    opencode:global)  copy_skills "$HOME/.config/opencode/skills";  copy_agents opencode "$HOME/.config/opencode/agents" ;;
    codex:project)    copy_skills ".agents/skills";                 copy_agents codex    ".codex/agents" ;;
    codex:global)     copy_skills "$HOME/.agents/skills";           copy_agents codex    "$HOME/.codex/agents" ;;
  esac
}

if [[ "$tool" == all ]]; then
  for t in claude opencode codex; do title "Instalando para $t ($scope)"; install_one "$t"; done
else
  title "Instalando para $tool ($scope)"; install_one "$tool"
fi

# ── Resumen ───────────────────────────────────────────────────────────────────
printf "\n%s%s✔ Listo%s  %s%d skills · %d subagentes%s\n" "$B" "$GRN" "$R" "$D" "$n_skills" "$n_agents" "$R"

title "Siguientes pasos"
info "Una vez por proyecto: pega ${B}templates/AGENTS-snippet.md${R} en ${B}AGENTS.md${R} (o ${B}CLAUDE.md${R})."
info "  ${D}https://github.com/$REPO/blob/$BRANCH/templates/AGENTS-snippet.md${R}"
if [[ "$tool" == codex || "$tool" == all ]]; then
  warn "En Codex, reinicia la herramienta para que detecte skills y agentes nuevos."
fi
echo
