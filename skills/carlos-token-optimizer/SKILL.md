---
name: carlos-token-optimizer
description: Reduce el consumo de tokens sin perder calidad. Aplica hábitos de lectura selectiva, salida de comandos filtrada sin ocultar fallos, delegación acotada, sesiones cortas con handoff, modelo/esfuerzo según dificultad y respuestas concisas, protegidos por un piso de calidad que nunca se recorta (tests, seguridad, errores completos, documentación). Usar SIEMPRE en tareas de código largas o agénticas, repos grandes, sesiones extensas, y cuando el usuario mencione tokens, costo, límites de uso, contexto lleno o pida ahorrar/optimizar consumo. Complementa a carlos-clean-software-lifecycle y carlos-code-quality-gate.
---

# Carlos Token Optimizer

Gastar menos tokens **eliminando desperdicio, no verificación**. Un token es desperdicio si quitarlo no cambia la corrección del resultado ni la capacidad del usuario de comprobarlo. Si lo cambia, se queda.

Regla de oro: **un ahorro que obliga a repetir trabajo, o que esconde un fallo, sale más caro que el token que ahorró.**

## Piso de calidad: lo que NUNCA se recorta

Estas prácticas no se negocian por ahorrar tokens (son las de `carlos-code-quality-gate` y `carlos-clean-software-lifecycle`):

1. **Leer antes de editar.** Nunca modificar un archivo ni afirmar cómo funciona sin haber leído la parte relevante. Adivinar es más caro que leer.
2. **Tests por funcionalidad y suite completa antes del commit.** El ciclo iterativo puede ser enfocado; la compuerta final es completa.
3. **Revisión de seguridad y dependencias** en cada cambio.
4. **Errores completos cuando hacen falta para diagnosticar.** Se resume el ruido, no la causa.
5. **Documentación, commits atómicos, PR y versionado** tal como exige el ciclo de vida.
6. **Honestidad en el reporte:** resultados reales, incertidumbre y riesgos. Nada de "todo pasa" sin ejecutarlo.
7. **Preguntar ante ambigüedad costosa.** Una pregunta corta cuesta menos que construir lo equivocado.

Test para cualquier recorte: *¿esto cambia la corrección o lo que el usuario puede verificar?* Sí → no se recorta. No → se recorta.

## Las seis palancas

### 1. Leer lo justo (entrada)
- **Buscar antes de leer:** localizar con búsqueda (`rg -l`, `rg -n`, `Grep`, `Glob`) y leer solo el rango necesario (`offset`/`limit`), no el archivo entero si es grande.
- **Dimensionar antes de volcar:** `wc -l`, `ls -la`, `git diff --stat`, `head` para decidir qué vale la pena leer.
- **No releer** lo que ya está en contexto, salvo que haya cambiado. Tomar notas propias breves en vez de volver a abrir.
- **Un mapa en vez de recorrer el repo:** si existe `README`/`docs/repo_map.md`/estructura conocida, usarlos; si no existe y el repo es grande, proponer crear un mapa corto (entradas, módulos clave, dónde están los tests).
- **Paralelizar lecturas independientes** en un mismo turno: menos turnos = menos contexto reenviado.

### 2. Filtrar la salida de comandos sin ocultar fallos (entrada)
La salida de un comando se queda en contexto durante toda la sesión. Resúmela, pero **conservando siempre el log completo en disco** para poder profundizar.

- Usa `scripts/run_quiet.sh <log> <comando…>`: guarda el log completo, muestra código de salida, conteo de líneas y, si falla, los errores y la cola; si pasa, solo el resumen.
- Si el resumen es ambiguo, **lee el rango relevante del log**, no vuelvas a ejecutar a ciegas.
- Prohibido filtrar de forma que oculte fallos: `| tail -n 20` sin ver el código de salida, `2>/dev/null`, o `grep` que excluya líneas de error.
- Catálogo de comandos silenciosos por ecosistema y trampas comunes en `references/lectura-y-salida.md`.

### 3. Iterar enfocado, verificar completo (verificación)
- Durante el desarrollo, corre **el test o archivo afectado** (`pytest tests/test_x.py -q`, `vitest run src/x.test.ts`), no la suite entera en cada cambio.
- **Una sola pasada completa** de tests, linter y tipos antes de commitear, como pide la compuerta de calidad. Eso ahorra decenas de corridas completas sin perder rigor.
- Al corregir fallos, arregla **todos los que compartan causa** antes de volver a correr.

### 4. Delegar con límites (aislamiento de contexto)
- Usa subagentes para trabajo **ruidoso y acotado** (explorar muchos archivos, investigar en la web, revisar un diff grande): solo vuelve su conclusión al hilo principal.
- Dale **alcance y formato de retorno cerrados**: "inspecciona solo `src/auth`, devuelve máx. 15 viñetas con archivo:línea".
- **No delegar lo pequeño:** un subagente relee archivos y paga sus propios turnos; para un cambio de pocas líneas sale más caro.
- Lo que el subagente reporta se **verifica por muestreo** cuando decide algo importante (no se acepta a ciegas).

### 5. Higiene de sesión y modelo (entre turnos)
Detalle y plantilla de handoff en `references/sesion-y-modelo.md`. Resumen:
- **Sesiones cortas por tarea.** Cada turno reenvía el historial: un chat enorme cuesta más que varios cortos. Al cerrar una unidad de trabajo, recomienda al usuario iniciar sesión nueva (o limpiar el contexto) con un **archivo de handoff** (objetivo, archivos tocados, decisiones, siguiente paso).
- **Compactar con instrucciones** (qué conservar) cuando se termina una etapa; **rebobinar** en vez de compactar para descartar turnos recientes erróneos, si la herramienta lo permite.
- **Modelo y esfuerzo según dificultad, fijados al inicio:** no cambiarlos a mitad de sesión (suele invalidar la caché). Modelo/esfuerzo bajos para trabajo rutinario y acotado; completos para arquitectura, seguridad, migraciones, depuración difícil o requisitos ambiguos.
- **Higiene de configuración:** instrucciones persistentes cortas y solo lo que aplica casi siempre; lo específico en skills (se cargan bajo demanda); desactivar conectores/MCP sin uso.

### 6. Respuestas concisas (salida)
Los tokens de salida cuestan más que los de entrada, así que se cuidan, sin tocar el contenido que el usuario necesita.
- **Sin preámbulos ni cierres de relleno**, sin repetir la pregunta, sin recapitular pasos que el usuario vio.
- **Editar con diffs** (`Edit`) en lugar de reescribir archivos enteros; no pegar en el chat código que ya está en un archivo.
- **No volcar logs ni listados largos** en la respuesta: resumir y apuntar a la ruta/archivo.
- **Formato proporcional:** prosa corta para respuestas simples; tabla o lista solo cuando se va a comparar o escanear.
- **Esto no se acorta:** resultados reales de verificación, riesgos, vulnerabilidades pendientes, la pregunta de merge, la descripción de la PR y la documentación del código (siguen el ciclo de vida de Carlos).
- Evitar estilos telegráficos que dañen la claridad: comprimir ruido, no comprensión.

## Procedimiento por tarea

1. **Clasificar** la tarea: ¿pequeña y acotada, o grande/ambigua? Decide modelo/esfuerzo y si hace falta subagente.
2. **Localizar** con búsqueda y leer solo lo necesario (palanca 1).
3. **Implementar** con iteración enfocada (palanca 3) y comandos filtrados con log completo (palanca 2).
4. **Compuerta final completa** (tests, lint, tipos, seguridad, duplicación) antes del commit.
5. **Cerrar** con reporte conciso pero completo en lo esencial (palanca 6) y, si la sesión ya es larga, recomendar handoff + sesión nueva.

## Cuándo NO optimizar

- Depuración difícil o fallo intermitente: más contexto y salida completa es lo barato aquí.
- Código de seguridad, pagos, migraciones de datos o cambios irreversibles: máxima lectura y verificación.
- Requisitos ambiguos: preguntar y leer más, no recortar.
- Primera exploración de un repo desconocido: el mapa inicial se paga una vez y ahorra después.

## Medir, no suponer

- No prometas porcentajes de ahorro: las cifras que circulan (60-90 %, 94 %…) son de casos concretos y anecdóticas. Mide en la sesión real: `/context` y `/cost` (o el panel de uso) antes y después, y la tasa de aciertos de caché si está disponible.
- Si un ahorro provoca repetir pasos, correcciones o fallos que antes no había, **revierte esa práctica**: no estaba ahorrando.
- Los comandos de la herramienta (`/clear`, `/compact`, `/rewind`, `/effort`, variables de entorno) dependen de la versión y de dónde se ejecute la sesión; si no están disponibles, aplica el principio con lo que haya y dilo al usuario en vez de inventar comandos.
