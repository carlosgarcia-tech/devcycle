#!/usr/bin/env bash
# check_syntax.sh - Revisión determinista de sintaxis, compilación y lint.
#
# Detecta los lenguajes del proyecto por sus archivos de manifiesto y corre
# el verificador adecuado de cada uno. Sale con código 1 si algo falla.
#
# Uso:
#   check_syntax.sh [directorio]        (por defecto: directorio actual)
#
# Variables de entorno:
#   CHECK_STRICT=1   una herramienta faltante cuenta como fallo (recomendado en CI)
#   CHECK_QUIET=1    solo muestra la salida de los pasos que fallan
#
# Lenguajes: Rust, JavaScript/TypeScript, Python, Shell.

set -u

ROOT="${1:-.}"
cd "$ROOT" || { echo "No existe el directorio: $ROOT" >&2; exit 2; }

FAILED=()
SKIPPED=()
RAN=0

tiene() { command -v "$1" >/dev/null 2>&1; }

# Archivos que cumplen un patrón, sin carpetas generadas ni dependencias.
buscar() {
  find . \
    \( -name .git -o -name node_modules -o -name target -o -name .venv \
       -o -name venv -o -name __pycache__ -o -name dist -o -name build \) -prune \
    -o -type f -name "$1" -print
}

# paso <nombre> <comando...>: ejecuta, guarda la salida y registra el resultado.
paso() {
  local nombre="$1"; shift
  RAN=$((RAN + 1))
  local salida
  if salida="$("$@" 2>&1)"; then
    echo "  ✔ $nombre"
    [ "${CHECK_QUIET:-0}" = "1" ] || [ -z "$salida" ] || echo "$salida" | sed 's/^/      /'
  else
    echo "  ✘ $nombre"
    echo "$salida" | sed 's/^/      /'
    FAILED+=("$nombre")
  fi
}

# requiere <herramienta> <nombre del paso>: false si falta (y lo registra).
requiere() {
  if tiene "$1"; then return 0; fi
  echo "  - $2: falta '$1', se omite"
  SKIPPED+=("$2 (falta $1)")
  return 1
}

revisar_rust() {
  [ -f Cargo.toml ] || return 0
  echo "Rust"
  requiere cargo "rust" || return 0
  # --all-targets compila también #[cfg(test)], ejemplos y benches. Sin esto,
  # los errores dentro de `mod tests` no aparecen con un `cargo check` normal.
  paso "cargo check --workspace --all-targets" cargo check --workspace --all-targets --quiet
  if cargo fmt --version >/dev/null 2>&1; then
    paso "cargo fmt --check" cargo fmt --all -- --check
  else
    SKIPPED+=("rustfmt (no instalado)")
  fi
  if cargo clippy --version >/dev/null 2>&1; then
    paso "cargo clippy -D warnings" cargo clippy --workspace --all-targets --quiet -- -D warnings
  else
    SKIPPED+=("clippy (no instalado)")
  fi
}

revisar_js_ts() {
  [ -f package.json ] || return 0
  echo "JavaScript / TypeScript"
  requiere npx "js/ts" || return 0
  if [ -f tsconfig.json ]; then
    paso "tsc --noEmit" npx --no-install tsc --noEmit
  fi
  if ls .eslintrc* eslint.config.* >/dev/null 2>&1; then
    paso "eslint" npx --no-install eslint .
  fi
}

revisar_python() {
  local archivos
  archivos="$(buscar '*.py')"
  [ -n "$archivos" ] || return 0
  echo "Python"
  if requiere python3 "python"; then
    # shellcheck disable=SC2086
    paso "py_compile (sintaxis)" python3 -m py_compile $(echo "$archivos" | tr '\n' ' ')
  fi
  if tiene ruff; then
    paso "ruff check" ruff check .
  else
    SKIPPED+=("ruff (no instalado)")
  fi
}

revisar_shell() {
  local archivos
  archivos="$(buscar '*.sh')"
  [ -n "$archivos" ] || return 0
  echo "Shell"
  # bash -n solo parsea: detecta errores de sintaxis sin ejecutar nada.
  # shellcheck disable=SC2086
  paso "bash -n (sintaxis)" bash -c 'for f in "$@"; do bash -n "$f" || exit 1; done' _ $(echo "$archivos" | tr '\n' ' ')
  if tiene shellcheck; then
    # shellcheck disable=SC2086
    paso "shellcheck" shellcheck $(echo "$archivos" | tr '\n' ' ')
  else
    SKIPPED+=("shellcheck (no instalado)")
  fi
}

echo "== Revisión de sintaxis en: $(pwd) =="
revisar_rust
revisar_js_ts
revisar_python
revisar_shell

echo
if [ "$RAN" -eq 0 ]; then
  echo "Nada que revisar: no se detectó ningún lenguaje soportado."
fi

if [ "${#SKIPPED[@]}" -gt 0 ]; then
  echo "Omitidos:"
  printf '  - %s\n' "${SKIPPED[@]}"
  if [ "${CHECK_STRICT:-0}" = "1" ]; then
    echo "CHECK_STRICT=1: las herramientas faltantes cuentan como fallo."
    exit 1
  fi
fi

if [ "${#FAILED[@]}" -gt 0 ]; then
  echo "FALLÓ ${#FAILED[@]} de $RAN pasos:"
  printf '  - %s\n' "${FAILED[@]}"
  echo "Corrige el PRIMER error: los demás suelen ser consecuencia de él."
  exit 1
fi

echo "OK: $RAN pasos sin errores."
exit 0
