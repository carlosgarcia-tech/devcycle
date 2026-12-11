#!/usr/bin/env bash
# Pruebas de check_syntax.sh. Uso: bash test_check_syntax.sh
# Cada caso crea un proyecto temporal y verifica el código de salida.

set -u
AQUI="$(cd "$(dirname "$0")" && pwd)"
SCRIPT="$AQUI/check_syntax.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

PASARON=0
FALLARON=0

esperar() { # esperar <nombre> <código esperado> <directorio> [VAR=valor ...]
  local nombre="$1" esperado="$2" dir="$3"; shift 3
  env "$@" bash "$SCRIPT" "$dir" >"$TMP/salida.txt" 2>&1
  local real=$?
  if [ "$real" -eq "$esperado" ]; then
    echo "ok   - $nombre"; PASARON=$((PASARON + 1))
  else
    echo "FAIL - $nombre (esperado $esperado, real $real)"
    sed 's/^/       /' "$TMP/salida.txt"
    FALLARON=$((FALLARON + 1))
  fi
}

# 1. Directorio vacío: nada que revisar, no es error.
mkdir "$TMP/vacio"
esperar "directorio vacío sale 0" 0 "$TMP/vacio"

# 2. Python válido.
mkdir "$TMP/py_ok"; printf 'def f():\n    return 1\n' >"$TMP/py_ok/a.py"
esperar "python válido sale 0" 0 "$TMP/py_ok"

# 3. Python con error de sintaxis.
mkdir "$TMP/py_mal"; printf 'def f(:\n    return 1\n' >"$TMP/py_mal/a.py"
esperar "python con error sale 1" 1 "$TMP/py_mal"

# 4. Shell válido.
mkdir "$TMP/sh_ok"; printf '#!/usr/bin/env bash\necho hola\n' >"$TMP/sh_ok/a.sh"
esperar "shell válido sale 0" 0 "$TMP/sh_ok"

# 5. Shell con error de sintaxis.
mkdir "$TMP/sh_mal"; printf '#!/usr/bin/env bash\nif then\n' >"$TMP/sh_mal/a.sh"
esperar "shell con error sale 1" 1 "$TMP/sh_mal"

# 6. Carpetas ignoradas: un .py roto dentro de node_modules no cuenta.
mkdir -p "$TMP/ignora/node_modules"; printf 'def f(:\n' >"$TMP/ignora/node_modules/x.py"
esperar "ignora node_modules" 0 "$TMP/ignora"

# 7. Directorio inexistente.
esperar "directorio inexistente sale 2" 2 "$TMP/no_existe"

# 8. Modo estricto: herramienta faltante cuenta como fallo.
#    ruff no está instalado en muchos entornos; si lo está, se omite este caso.
if ! command -v ruff >/dev/null 2>&1; then
  esperar "CHECK_STRICT falla si falta ruff" 1 "$TMP/py_ok" CHECK_STRICT=1
fi

# 9. Rust (solo si hay cargo): el error debe estar dentro de #[cfg(test)],
#    que un `cargo check` normal no ve y --all-targets sí.
if command -v cargo >/dev/null 2>&1; then
  mkdir -p "$TMP/rs_mal/src"
  cat >"$TMP/rs_mal/Cargo.toml" <<'EOF'
[package]
name = "demo"
version = "0.1.0"
edition = "2021"
EOF
  cat >"$TMP/rs_mal/src/lib.rs" <<'EOF'
pub fn ok() -> u32 { 1 }

#[cfg(test)]
mod tests {
    #[test]
    fn roto() { let x: u32 = "no es un número"; }
}
EOF
  esperar "rust: error en mod tests se detecta" 1 "$TMP/rs_mal"
else
  echo "skip - rust (cargo no está instalado)"
fi

echo
echo "Resultado: $PASARON ok, $FALLARON fallos"
[ "$FALLARON" -eq 0 ]
