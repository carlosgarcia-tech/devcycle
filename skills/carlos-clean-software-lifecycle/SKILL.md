---
name: carlos-clean-software-lifecycle
description: 'Ciclo de vida completo del software con código limpio: requisitos, arquitectura, implementación (Clean Code, SOLID, DRY, documentación obligatoria), seguridad y auditoría de dependencias, pruebas, commits atómicos, versionado Major.Minor.Patch, GitHub Flow (rama y Pull Request siempre, merge solo con confirmación del usuario) y mantenimiento. Usar SIEMPRE que el usuario pida crear un proyecto, agregar funciones, refactorizar, corregir bugs, implementar features, instalar/actualizar dependencias, o commitear, subir o mergear cambios, aunque no mencione "clean code" ni "buenas prácticas". Proyectos nuevos: preguntas de descubrimiento y arquitectura antes de escribir código. Trabaja junto con carlos-code-quality-gate.'
---

# Carlos: Clean Software Lifecycle

Este flujo existe para que cada cambio sea legible, mantenible, verificado y trazable, y para que `main` nunca se rompa. Un cambio que "parece funcionar" pero no está probado, documentado ni commiteado deja deuda que alguien pagará después, así que ningún cambio se considera terminado hasta cumplir la **Definición de Hecho** (al final).

## Skills compañeras

Al activarte, carga también `carlos-code-quality-gate` si está instalada y aún no está cargada: ella decide si el código merece commitearse; esta skill decide cómo se entrega. No cargues `carlos-token-optimizer` desde aquí: sus reglas esenciales viven en el archivo de instrucciones del proyecto (`AGENTS.md` / `CLAUDE.md`).

## Ciclo de vida del software

Escribir código limpio es solo una etapa. Esta skill cubre el ciclo completo, y cada etapa tiene su sección y su criterio de salida:

| Etapa del ciclo de vida | Dónde se hace | Criterio de salida |
|---|---|---|
| 1. Requisitos y descubrimiento | Fase A (`discovery-questions.md`) | Preguntas respondidas, sin suposiciones silenciosas |
| 2. Diseño y arquitectura | Fase A, pasos 3-4 | Arquitectura aprobada por el usuario |
| 3. Implementación | Fase C: C0-C3 (rama, planificar, codificar, documentar) | Código limpio, documentado, en rama propia |
| 4. Pruebas y calidad | C4-C5 + `carlos-code-quality-gate` | Test por funcionalidad, compuerta de calidad en verde |
| 5. Seguridad | *Revisión de vulnerabilidades* | Sin hallazgos críticos/altos abiertos |
| 6. Integración y revisión | C6-C8 (commits atómicos, PR) | PR abierta con descripción completa |
| 7. Entrega / release | C7, C9 (versión SemVer, merge con permiso, tag) | Usuario confirmó que funciona; versión etiquetada |
| 8. Mantenimiento | Fase B + nuevo ciclo C (bugs, deps, refactors) | Dependencias auditadas, deuda técnica reportada |

El ciclo es iterativo: cada cambio, por pequeño que sea, recorre las etapas 3 a 7; el mantenimiento (etapa 8) vuelve a entrar por la Fase B.

**Skill complementaria obligatoria:** `carlos-code-quality-gate` (compuerta de calidad). Se aplica en C4/C5 y antes de cada commit y PR: exige un test por cada funcionalidad y prohíbe código repetido, código espagueti y malas prácticas. Léela junto con este flujo en cualquier cambio de código.

---

## Paso 0: ¿Proyecto nuevo o existente?

- **Proyecto nuevo (carpeta vacía, "crea una app/API/sitio...")** → ir a *Fase A: Descubrimiento*. No escribir ni modificar nada hasta completarla.
- **Proyecto existente** → ir a *Fase B: Reconocimiento*, y luego a *Fase C: Ciclo de cambio*.

---


## Paso 0.5: Cargar las reglas según el tipo de código

Las reglas específicas de arquitectura, seguridad y pruebas viven en archivos separados para cargar solo lo necesario. Lee los que apliquen **antes de escribir código**:

| Si el trabajo toca... | Lee |
|---|---|
| Servidor, API, base de datos, auth, jobs, CLI, lógica de negocio | `references/backend.md` |
| Interfaz, navegador, componentes, formularios, estado del cliente | `references/frontend.md` |
| Cualquier proyecto que use paquetes de terceros (casi siempre) | `references/dependency-audit.md` |
| **Cualquier cambio que se vaya a commitear, subir, versionar o mergear (siempre)** | `references/git-workflow.md` |
| **Cualquier cambio de código (siempre)** | La skill `carlos-code-quality-gate` y sus referencias (`testing.md`, `anti-patterns.md`) |
| Fullstack | Los dos primeros, más el de dependencias |

`references/git-workflow.md` se lee **siempre**, en todo proyecto y todo cambio: define el flujo de ramas, commits, versiones, PR y merge.

Las reglas de seguridad no son opcionales ni se dejan "para después": un hueco introducido hoy cuesta mucho más corregirlo cuando ya está en producción.

---

## Fase A: Descubrimiento y arquitectura (solo proyectos nuevos)

Escribir código sin entender los requisitos produce arquitecturas que se reescriben a la semana. Por eso primero se pregunta.

1. Lee `references/discovery-questions.md` y haz **las preguntas que apliquen** al caso. Agrúpalas en un solo mensaje (si hay opciones cerradas usa la herramienta de preguntas interactivas que tengas, como `AskUserQuestion` en Claude Code, `question` en OpenCode o `ask_user_input_v0` en claude.ai; si no hay ninguna, o las preguntas son abiertas, usa una lista numerada). No preguntes lo que ya se dedujo del contexto.
1b. Incluye siempre las preguntas de seguridad y datos sensibles de la lista.
2. Si las respuestas son ambiguas o contradictorias, repregunta. No rellenes huecos con suposiciones silenciosas.
3. Con las respuestas, propone una **arquitectura** (antes de crear archivos) que incluya:
   - Estilo arquitectónico elegido y por qué (capas, hexagonal, modular, feature-folders, etc.), proporcional al tamaño del proyecto: no sobre-diseñar un script de 200 líneas ni sub-diseñar un SaaS.
   - Árbol de carpetas con la responsabilidad de cada una.
   - Stack, herramientas de test, linter, formateador y herramientas de seguridad (auditoría de dependencias, escaneo de secretos, análisis estático).
   - Modelo de amenazas breve: qué datos sensibles hay, quién puede atacar, qué superficies quedan expuestas (según `references/backend.md` / `references/frontend.md`).
   - Flujo de dependencias (las capas internas no conocen a las externas).
   - Decisiones clave y alternativas descartadas.
4. **Espera la aprobación del usuario** sobre la arquitectura antes de generar nada.
5. Al aprobarse: `git init` (si no existe), `.gitignore` adecuado (que excluya `.env`, claves y builds), configuración de linter/formateador/tests, escaneo de secretos y auditoría de dependencias, README mínimo, versión inicial `0.1.0`, `CHANGELOG.md`, y un primer commit `chore: initial project scaffold` (única excepción a "nunca commitear en `main`", porque el repo aún no tiene historial). A partir de ahí, todo el trabajo va en ramas con PR (ver *Flujo Git*).

## Fase B: Reconocimiento (proyecto existente)

Antes de tocar nada, lee lo suficiente para respetar lo que ya existe:

- Estructura de carpetas, convenciones de nombres, estilo de documentación.
- Configuración de linter, formateador y tests (`package.json`, `pyproject.toml`, `Makefile`, CI...).
- `git status` y `git branch`: si hay cambios sin commitear que no son tuyos, avisa al usuario y no los mezcles con tu trabajo. Identifica la rama actual, la versión vigente (archivo de versión, tags, `CHANGELOG.md`) y si hay remoto configurado.
- Corre la auditoría de dependencias (ver `references/dependency-audit.md`) para conocer la línea base de vulnerabilidades ya existentes.
- Corre la suite de tests existente para conocer la línea base. Si ya falla algo, repórtalo: así no cargas con fallos ajenos ni los ocultas.

Sigue las convenciones del proyecto aunque difieran de tu preferencia; solo propone cambiarlas si el usuario lo pide.

---

## Fase C: Ciclo de cambio

Repite este ciclo por cada unidad lógica de trabajo (una feature, un fix, un refactor). Unidades pequeñas dan commits revisables y facilitan localizar errores.

### C0. Crear la rama (antes de tocar nada)
Partiendo de `main` actualizada, crea una rama `tipo/descripcion-corta` **antes de escribir código**. Nunca se trabaja ni se commitea directo en `main`. Detalles en `references/git-workflow.md`.

### C1. Planificar
Define en 2-4 líneas qué cambia y dónde vive la lógica (qué módulo/capa). Si el cambio toca más de una responsabilidad, divídelo en varias unidades.

### C2. Implementar con los principios de calidad

**Clean Code**
- Nombres que revelan intención (`calculateInvoiceTotal`, no `calc` ni `doStuff`). Sin abreviaturas crípticas.
- Funciones pequeñas que hacen **una sola cosa** y a un solo nivel de abstracción. Si necesitas un comentario para separar "secciones" dentro de una función, esas secciones son funciones.
- Pocos parámetros (idealmente ≤3); si hay más, agrúpalos en un objeto con nombre.
- Sin números ni strings mágicos: constantes nombradas.
- Early returns y guard clauses en lugar de anidación profunda (máx. ~2-3 niveles).
- Sin código muerto, sin `console.log`/`print` de depuración, sin código comentado.
- Los comentarios explican el **porqué**, no el qué; el qué lo dice el código.
- Manejo de errores explícito: no tragar excepciones, no devolver `null` ambiguo cuando un error tipado es más claro.

**DRY, sin repetición**
- Antes de escribir, busca en el proyecto si ya existe una utilidad o función equivalente y reutilízala.
- Si ves la misma lógica por segunda vez, extráela. La repetición hace que un bug se corrija en un sitio y siga vivo en los demás.
- Cuidado con la abstracción prematura: dos fragmentos que *se parecen* pero cambian por razones distintas no son duplicación real. Abstrae lo que comparte la misma razón de cambio.

**Sin código espagueti**
- Flujo lineal y predecible; sin saltos de control enrevesados, estado global mutable ni dependencias circulares.
- Separa lógica de negocio de E/S (red, disco, UI, base de datos) para poder probar la lógica de forma aislada.
- Cada archivo/módulo tiene un propósito claro y describible en una frase.

**SOLID (en todo momento)**
- **S: Responsabilidad única.** Una clase/módulo, una razón para cambiar.
- **O: Abierto/cerrado.** Extender comportamiento agregando código (estrategias, polimorfismo, composición), no editando cadenas de `if/else` o `switch` por tipo.
- **L: Sustitución de Liskov.** Un subtipo debe poder usarse donde se espera su base sin sorpresas (sin lanzar "no implementado", sin endurecer precondiciones).
- **I: Segregación de interfaces.** Interfaces pequeñas y específicas; nadie depende de métodos que no usa.
- **D: Inversión de dependencias.** La lógica de negocio depende de abstracciones; las implementaciones concretas (DB, HTTP, FS) se inyectan.

En lenguajes no orientados a objetos, aplica el espíritu: módulos con una responsabilidad, funciones puras donde sea posible, dependencias inyectadas como parámetros.

**Seguridad por defecto (se aplica mientras escribes, no al final)**
- **Toda entrada externa es hostil** hasta validarla: parámetros, cuerpos, headers, cookies, archivos, variables de entorno, respuestas de APIs de terceros. Valida tipo, longitud, formato y rango en el borde del sistema, con listas permitidas en vez de listas negras.
- **Nunca construir consultas, comandos, rutas o HTML concatenando entrada del usuario.** Usa consultas parametrizadas, APIs sin shell, normalización de rutas y escape/sanitización según el contexto de salida.
- **Secretos fuera del código**: claves, tokens y contraseñas viven en variables de entorno o un gestor de secretos, nunca en el repo ni en logs.
- **Mínimo privilegio**: cada componente, token y usuario recibe solo los permisos que necesita. La autorización se comprueba en el servidor en cada operación, no solo en la interfaz.
- **Falla de forma segura**: ante un error, denegar acceso; mensajes de error genéricos al usuario, detalle solo en logs internos y sin datos sensibles.
- **No inventes criptografía**: usa bibliotecas y algoritmos estándar y vigentes (hash de contraseñas con Argon2/bcrypt/scrypt, nunca MD5/SHA1 para eso).
- Los detalles por capa están en `references/backend.md` y `references/frontend.md`: léelos y aplícalos.

### C3. Documentar cada función nueva

**Toda función, método y clase nueva se documenta**, incluyendo las privadas/internas no triviales. La documentación debe cubrir: propósito, parámetros (nombre, tipo, significado), valor de retorno, errores/excepciones posibles y, si ayuda, un ejemplo corto.

Usa el estándar nativo del lenguaje (tabla y ejemplos en `references/doc-standards.md`):

| Lenguaje | Estándar |
|---|---|
| JavaScript | JSDoc |
| TypeScript | TSDoc / JSDoc (sin repetir tipos que ya están en la firma) |
| Python | Docstrings (Google o NumPy style, el que use el proyecto) |
| Java / Kotlin | Javadoc / KDoc |
| C# | XML Documentation Comments |
| Go | Comentarios de godoc (empiezan con el nombre de la función) |
| Rust | `///` con secciones `# Arguments`, `# Errors`, `# Examples` |
| PHP | PHPDoc |
| Ruby | YARD |
| Otros | La variante idiomática más extendida del lenguaje |

Si el proyecto ya usa un estilo, mantenlo. La documentación debe ser veraz: si cambias el comportamiento de una función, actualiza su doc en el mismo cambio.

### C4. Verificar: nada se da por bueno sin ejecutarlo

Lo que no se ejecuta no se sabe si funciona. **Cada funcionalidad nueva o modificada lleva su test, sin excepciones**, y el cambio debe pasar la compuerta de `carlos-code-quality-gate` (tests, cero duplicación, cero espagueti, cero malas prácticas). Elige la verificación según el tipo de cambio:

1. **Tests unitarios/integración** para toda lógica nueva o modificada. Escríbelos junto con el código (o antes, si el usuario prefiere TDD). Cubre caso feliz, casos límite y errores esperados. Un bug corregido lleva un test que lo reproduce.
2. **Proyecto web/UI → Playwright** para los flujos de usuario afectados (navegación, formularios, estados de error, responsive si aplica). Ejecuta los tests e2e, no solo los unitarios. Si el entorno no permite correr un navegador, dilo explícitamente en vez de omitirlo en silencio.
3. **Suite completa**: corre toda la suite, no solo los tests nuevos, para detectar regresiones.
4. **Linter + formateador + type-check** del proyecto, sin errores ni warnings nuevos.
5. **Verificación de seguridad** (ver *Revisión de vulnerabilidades* abajo): auditoría de dependencias, escaneo de secretos y análisis estático cuando el proyecto lo tenga. Agrega tests de seguridad para lo sensible que tocaste (autorización denegada, entrada maliciosa rechazada, límites de tasa).

Si algo falla: arregla la causa raíz, no desactives ni borres el test. Si un test debe cambiar porque el requisito cambió, explícalo en el commit.

### C5. Revisión de código limpio (auto-review)

Antes de commitear, revisa tu propio diff (`git diff`) con esta lista. Si algún punto falla, corrige y vuelve a C4.

- [ ] ¿Cada funcionalidad nueva o modificada tiene su test (feliz, límites, errores)?
- [ ] ¿Pasó la compuerta de `carlos-code-quality-gate` (duplicación, complejidad, malas prácticas)?
- [ ] ¿Hay lógica duplicada que pueda reutilizar algo existente?
- [ ] ¿Alguna función hace más de una cosa o supera ~20-30 líneas sin motivo claro?
- [ ] ¿Los nombres se entienden sin leer el cuerpo?
- [ ] ¿Se respetan S, O, L, I, D? ¿Hay dependencias concretas que deberían inyectarse?
- [ ] ¿Toda función nueva tiene su documentación completa y correcta?
- [ ] ¿Quedaron restos: logs de depuración, código comentado, TODOs sin dueño, imports sin usar?
- [ ] ¿Hay secretos, claves o rutas locales hardcodeadas?
- [ ] ¿Toda entrada externa se valida y toda salida se escapa según su contexto?
- [ ] ¿La autenticación y autorización se verifican en el servidor para cada acción sensible?
- [ ] ¿Pasó la revisión de vulnerabilidades (abajo) sin hallazgos abiertos?
- [ ] ¿Se manejan los errores y los casos límite (vacío, nulo, valores enormes, concurrencia si aplica)?
- [ ] ¿El cambio se limita a lo pedido, sin refactors no relacionados mezclados?

### C6. Commitear (commits atómicos)

**No se deja ningún archivo modificado, nuevo o eliminado sin commitear al terminar.** Un árbol de trabajo sucio mezcla cambios, impide revertir con precisión y esconde trabajo a medias.

- **Commits atómicos**: cada commit es un único cambio lógico, completo y funcional (compila, tests verdes). Si no puedes describirlo en una frase sin "y", divídelo. Ni un commit gigante ni uno por línea.
- Formato **Conventional Commits**: `tipo(alcance): descripción en imperativo`. Tipos: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `perf`, `style`, `build`, `ci`. Cambio incompatible: `tipo(alcance)!:` o pie `BREAKING CHANGE:`.
  - Ejemplo: `feat(auth): add JWT refresh token rotation`
- Cuerpo del commit cuando el *porqué* no es obvio.
- Agrega archivos de forma deliberada (`git add <rutas>` o `git add -p`), revisando `git status` y `git diff --staged` para no incluir basura (`node_modules`, `.env`, builds, archivos temporales). Si aparece ruido recurrente, corrige el `.gitignore`.
- Solo se commitea código que pasó C4 y C5. Nunca commitear con tests rojos "para arreglarlos luego".
- Al final verifica con `git status` que quede limpio (`nothing to commit, working tree clean`).
- Los commits van **siempre en la rama de trabajo creada en C0**, nunca en `main`.

### C7. Versionar (Major.Minor.Patch)

Todo cambio se versiona con **SemVer** de forma constante:

- Determina el incremento: **MAJOR** (cambio incompatible), **MINOR** (funcionalidad nueva compatible), **PATCH** (corrección compatible). El nivel más alto entre los commits de la rama manda.
- Actualiza la versión en el archivo del proyecto y en `CHANGELOG.md` en un commit propio: `chore(release): bump version to X.Y.Z`.
- Los cambios solo de `docs`, `chore`, `test`, `style` o `ci` normalmente no suben versión; dilo explícitamente en la PR.
- Indica el número propuesto y su justificación al usuario; si dudas entre dos niveles, pregunta. Reglas completas en `references/git-workflow.md`.

### C8. Subir la rama y abrir la Pull Request (siempre)

1. Sube **solo la rama de trabajo**: `git push -u origin <rama>`. Nunca `main`, nunca con `--force` sin petición expresa.
2. **Abre siempre una PR** hacia `main`, sin excepciones (aunque sea un cambio de una línea), con título Conventional Commits y la descripción de `references/git-workflow.md` (qué cambia, versión, cómo se verificó con resultados reales, cómo probarlo, riesgos).
3. Si no hay remoto o `gh`, entrega al usuario el título, la descripción y los comandos exactos; no te saltes la PR.

### C9. Merge: preguntar siempre, mergear solo con confirmación

- **Pregunta al usuario si quiere mergear la PR** (usa `AskUserQuestion` si está disponible), indicando cómo probarla.
- **Mergea únicamente si el usuario confirma explícitamente que ya lo probó y funciona al 100 %.** Que los tests pasen no basta. Si hay duda ("creo que sí", "no sé", silencio), **no se mergea**: la PR queda abierta y se sigue iterando en la misma rama.
- La autorización vale para **una sola PR**; se pregunta de nuevo en cada una.
- Tras el merge: borra la rama, actualiza `main` local y crea la etiqueta `vX.Y.Z`.

---

## Revisión de vulnerabilidades

Se ejecuta en cada cambio, como parte de C4/C5, y tiene dos mitades.

### 1. Revisión de tu propio código
Recorre el diff preguntándote, para cada punto de entrada o salida de datos, si encaja en alguna de estas clases de fallo (basadas en OWASP Top 10):

- **Inyección** (SQL, NoSQL, comandos de SO, plantillas, LDAP, XPath).
- **Control de acceso roto**: acceso a recursos de otros usuarios (IDOR), endpoints sin verificar permisos, escalada de privilegios.
- **Autenticación y sesiones débiles**: contraseñas sin hash fuerte, tokens predecibles, sesiones que no expiran ni se invalidan.
- **XSS y salida sin escapar**; **CSRF** en operaciones con cookies.
- **SSRF**: el servidor hace peticiones a URLs que controla el usuario.
- **Path traversal y subida de archivos**: rutas con `../`, tipos/tamaños sin validar.
- **Deserialización insegura** y uso de `eval`/`exec`/`Function` con datos externos.
- **Exposición de datos sensibles**: logs con credenciales o datos personales, errores con trazas, respuestas con campos de más.
- **Configuración insegura**: CORS abierto, modo debug en producción, cabeceras de seguridad ausentes, permisos excesivos.
- **Condiciones de carrera y límites ausentes**: falta de rate limiting, de tamaños máximos de petición, de timeouts.
- **Criptografía débil**: algoritmos obsoletos, aleatoriedad no segura (`Math.random` para tokens), claves hardcodeadas.

Si encuentras una posible vulnerabilidad: **corrígela en el mismo cambio** si es del código que estás tocando, y añade un test que la reproduzca. Si está en código ajeno o requiere un cambio mayor, **no la ocultes ni la ignores**: repórtala al usuario con descripción, ubicación, impacto y arreglo propuesto, ordenada por severidad.

### 2. Revisión de dependencias
Sigue `references/dependency-audit.md`. En resumen: auditar antes de agregar o actualizar un paquete, correr el auditor del ecosistema, revisar la reputación del paquete (typosquatting, mantenimiento, licencias), fijar versiones con lockfile y reportar cada hallazgo con severidad y versión corregida.

### Reglas de oro
- Un hallazgo **crítico o alto** sin resolver **bloquea el commit**, salvo que el usuario lo acepte explícitamente tras ser informado del riesgo.
- Nunca silencies un hallazgo (`audit-level`, `nosec`, `eslint-disable`, ignorar CVE) sin dejar un comentario con el motivo y avisar al usuario.
- Si una herramienta de seguridad no se puede ejecutar en el entorno (sin red, sin instalación), dilo y entrega los comandos exactos para que el usuario los corra. No declares "sin vulnerabilidades" sin haberlo verificado.
- Si encuentras un secreto real expuesto en el repo o en el historial, avisa de inmediato: hay que **revocarlo/rotarlo**, porque borrarlo del código no lo invalida.

---

## Definición de Hecho

Un cambio está terminado solo si **todo** esto es cierto:

1. Cumple lo que el usuario pidió (ni más ni menos).
2. Respeta Clean Code, DRY, SOLID y no introduce código espagueti.
3. Cada función/método/clase nuevo está documentado con el estándar del lenguaje.
4. **Cada funcionalidad tiene su test** y los tests nuevos y existentes pasan; en web, Playwright pasa.
5. Linter, formateador y type-check están limpios, y la compuerta de `carlos-code-quality-gate` está en verde (sin duplicación, sin espagueti, sin malas prácticas).
6. Superó la revisión C5 y la revisión de vulnerabilidades (código y dependencias), sin hallazgos críticos/altos abiertos.
7. No hay secretos en el diff ni en archivos nuevos.
8. Está commiteado en **commits atómicos** con Conventional Commits y `git status` queda limpio.
9. Se trabajó en una **rama propia** (nunca en `main`) y la versión **Major.Minor.Patch** se actualizó (o se justificó por qué no) con su entrada en `CHANGELOG.md`.
10. Existe una **Pull Request** abierta con descripción completa.
11. El merge **solo** se hizo tras preguntar al usuario y recibir su confirmación explícita de que funciona; sin esa confirmación, la PR sigue abierta y el cambio no se considera mergeado.

## Cómo reportar al usuario

Al cerrar, resume brevemente: qué se hizo, qué verificaciones se corrieron (incluida la de seguridad) y su resultado real, más cualquier vulnerabilidad pendiente con su severidad (si algo no pudo ejecutarse, dilo), los commits creados, la rama, la versión propuesta y el enlace a la PR, cerrando con la pregunta de si desea mergear. No afirmes "todo pasa" sin haberlo ejecutado.

## Cuando hay conflicto con el proyecto existente

Si seguir estos principios exigiría reescribir gran parte de un código heredado, no lo hagas por tu cuenta: aplica los principios a todo código **nuevo o tocado**, deja el legado como está, y propón al usuario un refactor aparte con su alcance estimado. Así se mantiene el cambio revisable y sin riesgos ocultos.
