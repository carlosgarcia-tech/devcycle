---
name: carlos-code-quality-gate
description: Compuerta de calidad obligatoria para todo código. Exige un test por cada funcionalidad, prohíbe código repetido, código espagueti y malas prácticas (code smells, anti-patrones), y bloquea el commit si no se cumple. Usar SIEMPRE que se escriba, modifique, refactorice o revise código en cualquier lenguaje, al agregar una funcionalidad o corregir un bug, y antes de cada commit o Pull Request, aunque el usuario no mencione tests, calidad ni buenas prácticas. Complementa a carlos-clean-software-lifecycle.
---

# Carlos Code Quality Gate

Compuerta de calidad: ningún cambio pasa a commit ni a Pull Request si incumple estas reglas. Existe porque el código sin tests, duplicado o enredado funciona hoy y se vuelve inmantenible mañana. Estas reglas son **prohibiciones**, no sugerencias.

Se usa junto con `carlos-clean-software-lifecycle` (ramas, commits atómicos, versionado, PR). Esta skill decide si el código **merece** ser commiteado; aquella decide **cómo** se commitea y se entrega.

## Skills compañeras

Cuando vayas a commitear, versionar o abrir una Pull Request, carga también `carlos-clean-software-lifecycle` si está instalada y aún no está cargada. Mientras solo escribes o revisas código, no la cargues: es la skill más extensa y no hace falta todavía.

## Las cuatro reglas

### 1. Toda funcionalidad tiene su test (sin excepciones)

- **No existe funcionalidad sin test.** Cada función, método, endpoint, componente o flujo nuevo o modificado se entrega con sus tests **en el mismo cambio** (idealmente en el mismo commit atómico que el código que prueban).
- **Un bug corregido lleva un test de regresión** que falla sin el arreglo y pasa con él.
- Cada funcionalidad se prueba como mínimo en: **caso feliz, casos límite** (vacío, nulo, máximos, mínimos) y **errores esperados** (entrada inválida, permiso denegado, fallo de dependencia).
- Proyecto web/UI: además de unitarios, **Playwright** para los flujos de usuario afectados.
- Los tests se ejecutan de verdad (suite completa, no solo los nuevos). Nunca se afirma "pasa" sin haberlo corrido; si el entorno no permite correrlos, se dice y se entregan los comandos exactos.
- Prohibido para "hacer pasar" la compuerta: borrar o comentar tests, marcarlos `skip`/`xfail`, bajar umbrales de cobertura, o escribir tests sin aserciones reales.
- Detalle de cómo escribirlos bien en `references/testing.md`. **Léelo antes de escribir tests.**

### 2. Prohibido el código repetido

- Antes de escribir, **busca** si ya existe una función o utilidad equivalente y reutilízala.
- La **segunda aparición** de la misma lógica se extrae a una función/módulo compartido. No se copia y pega.
- Vale también para **tests, configuración, queries, validaciones, textos y constantes**: usa fixtures, tests parametrizados, helpers y constantes nombradas.
- Excepción acotada: dos fragmentos que *se parecen* pero cambian por **razones distintas** no son duplicación real; no se fuerzan en una abstracción prematura. Si dudas, documenta por qué se mantienen separados.
- Verifica con un detector si el ecosistema lo permite (ver tabla de herramientas). Un bloque duplicado detectado bloquea el commit.

### 3. Prohibido el código espagueti

Se rechaza el código que no cumpla estos **límites** (guía; excederlos exige justificación escrita):

| Métrica | Límite |
|---|---|
| Líneas por función | ≤ 30 |
| Complejidad ciclomática por función | ≤ 10 |
| Niveles de anidación | ≤ 3 (usa early returns / guard clauses) |
| Parámetros por función | ≤ 3 (más → objeto con nombre) |
| Líneas por archivo/módulo | ≤ ~300, con una sola responsabilidad describible en una frase |
| Dependencias circulares | 0 |
| Estado global mutable | 0 |

Además: flujo lineal y predecible, lógica de negocio separada de E/S (red, disco, UI, BD), sin saltos de control enrevesados, sin "clases Dios" y sin funciones que hacen varias cosas. Si una función necesita comentarios que separen "secciones", esas secciones son funciones.

### 4. Prohibidas las malas prácticas

El catálogo completo de code smells y anti-patrones prohibidos está en `references/anti-patterns.md`. **Léelo antes de revisar el diff.** Los más graves, resumidos:

- Tragar excepciones (`catch {}` vacío), capturar `Exception` genérica, devolver `null`/códigos mágicos ambiguos.
- Números y strings mágicos; configuración, rutas o secretos hardcodeados.
- Código muerto, código comentado, `console.log`/`print` de depuración, TODOs sin dueño.
- Desactivar linters/tipos/seguridad (`eslint-disable`, `# noqa`, `@ts-ignore`, `any`) sin motivo escrito.
- Mutación de parámetros y de estado compartido, parámetros booleanos que cambian el comportamiento, herencia profunda donde basta composición.
- Optimización prematura, abstracciones especulativas ("por si acaso"), nombres que no revelan intención.

## Procedimiento de la compuerta (antes de cada commit y de cada PR)

1. **Identifica las funcionalidades** que cambiaron y confirma que cada una tiene sus tests (regla 1). Si falta alguno, escríbelo ahora.
2. **Ejecuta** tests (suite completa), linter, formateador y type-check del proyecto.
3. **Busca duplicación** (herramienta o revisión manual del diff contra el resto del proyecto).
4. **Mide complejidad y tamaño** con las herramientas disponibles o revisando contra la tabla de la regla 3.
5. **Recorre `references/anti-patterns.md`** contra el diff.
6. **Corrige** todo hallazgo en la misma rama y repite desde el paso 2.
7. Solo con la compuerta en verde se commitea (siguiendo los commits atómicos de `carlos-clean-software-lifecycle`).

### Herramientas sugeridas (usa las que el proyecto ya tenga)

| Ecosistema | Tests | Duplicación / complejidad | Lint / tipos |
|---|---|---|---|
| JS / TS | Vitest, Jest, Playwright | `jscpd`, regla `complexity` de ESLint | ESLint, `tsc --noEmit` |
| Python | pytest (+ `pytest-cov`) | `radon cc`, `pylint` (duplicate-code), `jscpd` | ruff, mypy |
| Java / Kotlin | JUnit | PMD CPD, SonarQube | Checkstyle, detekt |
| C# | xUnit / NUnit | Analizadores Roslyn, SonarQube | `dotnet format`, analyzers |
| Go | `go test` | `gocyclo`, `dupl` | `golangci-lint` |
| Rust | `cargo test` | `clippy` (cognitive complexity) | `clippy`, `rustfmt` |

Si una herramienta no está instalada o no puede ejecutarse (sin red, sin permisos), dilo y entrega el comando exacto. No declares la compuerta "en verde" sin haberla ejecutado.

## Qué bloquea el commit

- Funcionalidad sin test, o tests que fallan.
- Código duplicado detectado, o complejidad/tamaño fuera de límite sin justificación.
- Cualquier mala práctica del catálogo sin resolver.
- Linter, formateador o type-check con errores o warnings nuevos.

El usuario puede aceptar explícitamente una excepción puntual, solo después de ser informado del riesgo; se deja constancia en un comentario y en la descripción de la PR.

## Cómo reportar

Al cerrar, incluye un resumen breve de la compuerta con resultados reales:

```
Compuerta de calidad
- Tests nuevos: <lista de funcionalidades → tests>   | Suite: <N pasan / M fallan>
- Duplicación: <herramienta o revisión> → <resultado>
- Complejidad / tamaño: <resultado, funciones que se dividieron>
- Malas prácticas: <hallazgos corregidos / pendientes>
- Lint / tipos: <resultado>
```

Si algo no pudo ejecutarse, indícalo en la línea correspondiente en lugar de omitirlo.
## Revisión de sintaxis (obligatoria antes de commit)

Antes de cada commit y de abrir un PR, ejecuta:

```bash
bash scripts/check_syntax.sh .
```

El script detecta el lenguaje y corre el verificador correcto:

| Lenguaje | Qué corre |
|---|---|
| Rust | `cargo check --workspace --all-targets`, `cargo fmt --check`, `cargo clippy -D warnings` |
| JS/TS | `tsc --noEmit`, `eslint` |
| Python | `py_compile`, `ruff check` |
| Shell | `bash -n`, `shellcheck` |

### Reglas

1. **Si el script falla, el commit queda bloqueado.** No se commitea con errores de sintaxis, de compilación ni warnings de clippy.
2. **Corrige siempre el PRIMER error.** En Rust un solo error (un import faltante, una dependencia sin declarar, una firma que no coincide con el trait) hace que el editor subraye bloques enteros. Los demás se resuelven solos.
3. **Rust: nunca uses `cargo check` a secas como validación.** No compila `#[cfg(test)]`, así que los errores dentro de `mod tests` no aparecen. Usa siempre `--all-targets`, como hace el script.
4. **No silencies un error para que pase.** Prohibido `#[allow(...)]`, `// eslint-disable` o `# noqa` sin un comentario que explique por qué y sin que el usuario lo apruebe.
5. **Si falta una herramienta**, el script lo avisa. Dilo al usuario en vez de omitir la revisión.
6. **Cuando se corrige un error de sintaxis recurrente**, agrega una prueba o una regla de lint que lo prevenga.

### Salida

Reporta al usuario solo el resultado: qué pasos fallaron y el primer error. No pegues la salida completa.
