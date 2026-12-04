#!/usr/bin/env bash
# Ejecuta un comando guardando la salida COMPLETA en un log y mostrando solo un
# resumen. No oculta fallos: si el comando falla, imprime las líneas de error y
# la cola del log. El log completo queda en disco para profundizar.
#
# Uso:   run_quiet.sh <archivo_log> <comando> [args...]
# Ejemplo: run_quiet.sh /tmp/test.log npm test
# Salida: exit=<código> lines=<n> warnings=<n> log=<ruta> + resumen
# Código de salida: el mismo del comando ejecutado.

if [ "$#" -lt 2 ]; then
  echo "Uso: $0 <archivo_log> <comando> [args...]" >&2
  exit 64
fi

LOG_FILE="$1"
shift

ERROR_PATTERN='(error|fail|exception|traceback|panic|assert|fatal|✗|✖)'
WARNING_PATTERN='warn'
MAX_ERROR_LINES=40
TAIL_ON_FAILURE=25
TAIL_ON_SUCCESS=8

"$@" >"$LOG_FILE" 2>&1
command_exit_code=$?

line_count=$(wc -l <"$LOG_FILE")
warning_count=$(grep -ciE "$WARNING_PATTERN" "$LOG_FILE")
echo "exit=${command_exit_code} lines=${line_count} warnings=${warning_count} log=${LOG_FILE}"

if [ "$command_exit_code" -ne 0 ]; then
  echo "--- líneas con errores (máx ${MAX_ERROR_LINES}) ---"
  grep -nEi "$ERROR_PATTERN" "$LOG_FILE" | head -n "$MAX_ERROR_LINES"
  echo "--- cola del log (${TAIL_ON_FAILURE} líneas) ---"
  tail -n "$TAIL_ON_FAILURE" "$LOG_FILE"
else
  tail -n "$TAIL_ON_SUCCESS" "$LOG_FILE"
fi

exit "$command_exit_code"
