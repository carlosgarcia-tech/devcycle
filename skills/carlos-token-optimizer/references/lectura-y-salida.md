# Lectura selectiva y salida de comandos

Principio: **mostrar poco, conservar todo.** El contexto recibe el resumen; el disco guarda el log completo para profundizar.

## Orden de preferencia para obtener información

1. **Lo que ya está en contexto** (no releer).
2. **Búsqueda dirigida**: `rg -n "patrón" ruta/`, `rg -l` para solo nombres de archivo, `Glob` para localizar por nombre.
3. **Lectura de un rango**: `Read` con `offset`/`limit`, o `sed -n '120,180p' archivo`.
4. **Lectura completa**: solo si el archivo es pequeño (< ~300 líneas) o realmente hace falta entero.

Antes de leer algo desconocido, dimensiónalo: `wc -l archivo`, `ls -la dir`, `git diff --stat`.

## Dimensionar antes de volcar

| Quiero saber | Barato | Caro (evitar como primer paso) |
|---|---|---|
| Qué cambió | `git status -sb`, `git diff --stat` | `git diff` completo |
| Historial reciente | `git log --oneline -n 10` | `git log` completo |
| Dónde se usa algo | `rg -n "nombre" src/` | abrir cada archivo |
| Estructura | `ls`, `tree -L 2 -I node_modules` | listados recursivos completos |
| Campo de un JSON grande | `jq '.clave.sub' archivo.json` | `cat archivo.json` |
| Cabecera de un CSV | `head -n 5 datos.csv` | `cat datos.csv` |
| Dependencias | `npm ls --depth=0` | `npm ls` completo |

Cuando el diff completo sea necesario (revisión C5), léelo **por archivo** (`git diff -- ruta`) en vez de todo junto si es grande.

## Comandos silenciosos por ecosistema

Prefiere las opciones nativas de modo reducido, y envuélvelas con `scripts/run_quiet.sh` cuando la salida pueda ser larga.

| Ecosistema | Tests enfocados | Notas |
|---|---|---|
| Python | `pytest ruta/test_x.py -q --tb=short` | `-q` y `--tb=short` reducen ruido sin quitar el fallo. Evita `-x` en la corrida final: oculta fallos posteriores |
| JS / TS | `npx vitest run ruta/x.test.ts` / `npx jest ruta/x.test.ts` | Reporter por defecto es suficiente; filtra por archivo |
| Go | `go test ./pkg/...` | `-run NombreTest` para uno solo |
| Rust | `cargo test nombre -q` | `-q` reduce el ruido de compilación |
| Java | `mvn -q -Dtest=Clase test` / `gradle test --console=plain` | Maven `-q` solo muestra errores |
| Lint / tipos | `ruff check --output-format=concise` / `eslint --quiet` / `tsc --noEmit` | `eslint --quiet` oculta *warnings*: úsalo solo si los warnings no importan en esa pasada |
| Instalaciones | `npm ci --silent`, `pip install -q` | Revisa el código de salida siempre |

## Cómo filtrar bien (y las trampas)

**Patrón seguro** (lo que hace `run_quiet.sh`):
```bash
cmd > "$LOG" 2>&1; code=$?
echo "exit=$code lines=$(wc -l < "$LOG")"
[ $code -ne 0 ] && { grep -nEi '(error|fail|exception|traceback|panic|assert)' "$LOG" | head -n 40; tail -n 25 "$LOG"; }
```

**Trampas que ocultan fallos (prohibidas):**
- `cmd | tail -n 20` **sin comprobar el código de salida**: el error puede estar más arriba y el pipe devuelve el código de `tail`, no el de `cmd`. Si usas pipe, activa `set -o pipefail`.
- `2>/dev/null` sobre comandos cuyo error importa.
- `grep -v` que descarte líneas que podrían ser errores.
- `head` sobre logs donde el fallo está al final.
- Reducir el log y **no** guardarlo: si el resumen resulta insuficiente, habría que reejecutar.

**Si el resumen es ambiguo:** lee el rango del log (`sed -n '80,140p' "$LOG"`), no reejecutes el comando completo.

## Salidas grandes

- Redirige a archivo y lee por rangos: `cmd > "$LOG"`; luego `rg -n "texto" "$LOG"`.
- Si una herramienta devuelve un archivo con vista previa, trabaja con el archivo, no pidas el contenido completo en la conversación.
- Para búsquedas web o de documentación muy extensas, delega a un subagente con formato de retorno cerrado (ver `sesion-y-modelo.md`).

## Qué NO filtrar

- El mensaje de error completo y la traza **de la primera falla** cuando se está depurando.
- La salida de la auditoría de dependencias y del escáner de secretos: se reportan con severidad y versión corregida.
- El resultado de la compuerta final de calidad: se reporta con números reales.
