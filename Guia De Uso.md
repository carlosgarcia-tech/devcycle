# Guía de uso de devcycle

Cuándo usar cada skill y cada subagente, en qué orden y con qué prompts. Funciona igual en Claude Code, OpenCode y Codex; donde cambia algo, se indica.

---

## 1. La idea en 30 segundos

Hay cuatro capas, de la más barata a la más cara. Casi todo el trabajo se resuelve en las dos primeras.

| Capa | Qué es | Cuándo corre | Costo |
|---|---|---|---|
| **1. Siempre activo** | `AGENTS-snippet.md` pegado en `AGENTS.md` / `CLAUDE.md` | En cada tarea, sin que hagas nada | Muy bajo (~17 líneas) |
| **2. Skills** | Las 5 skills `carlos-*` | Se cargan solas por su descripción, o las invocas tú | Medio (se carga el `SKILL.md` al activarse) |
| **3. Subagentes** | `carlos-explorer`, `carlos-architect`, `carlos-risk-reviewer` | Solo en momentos puntuales (sección 4) | Alto: cada uno paga su propio contexto |
| **4. CI** | `quality.yml` en GitHub Actions | En cada PR | Cero tokens |

Regla de oro: **si no hay una razón clara para subir de capa, quédate en la de abajo.**

---

## 2. Preparación (una sola vez)

**Instalar las skills y los subagentes:**

```bash
cd tu-proyecto
../devcycle/install.sh <claude|opencode|codex|all> project   # o "global" para todos tus proyectos
```

**Pegar el snippet** `templates/AGENTS-snippet.md` en el `AGENTS.md` de tu proyecto (en Claude Code, en `CLAUDE.md`). Es lo que mantiene el ahorro de tokens y las reglas de delegación siempre activos. En Codex es además lo que le indica que delegue.

**Opcional pero recomendado:** copiar `templates/github-workflows/quality.yml` a `.github/workflows/`. Es tu revisión constante a costo cero.

**Comprobar** que todo cargó: pregunta «¿qué skills tienes disponibles?». Deben aparecer las cinco. En Codex reinicia la herramienta si no aparecen.

---

## 3. Qué hace cada pieza

### Skills

| Skill | Responde a la pregunta | Se activa cuando... |
|---|---|---|
| `carlos-clean-software-lifecycle` | **¿Cómo se entrega esto?** Rama, código limpio, seguridad, commits, versión, PR, merge | Pides crear, cambiar, corregir, commitear o mergear código (casi siempre) |
| `carlos-code-quality-gate` | **¿Este código merece commitearse?** Un test por funcionalidad, sin duplicación ni espagueti | La carga el lifecycle; actúa antes de cada commit y PR |
| `carlos-engineering-judgment` | **¿Es buena idea?** Veredicto, porqué y propuesta replanteada | Propones o pides una decisión técnica |
| `carlos-token-optimizer` | **¿Cómo gasto menos sin perder calidad?** | Tareas largas, repos grandes, o cuando mencionas tokens/costo |
| `carlos-subagent-orchestrator` | **¿Conviene delegar esto a un subagente?** | Pides subagentes/paralelo, o la tarea implica explorar, diseñar o revisar a fondo |

### Subagentes (todos de solo lectura)

| Agente | Úsalo para | Devuelve | No lo uses para |
|---|---|---|---|
| `carlos-explorer` | Mapear un repo desconocido, o una búsqueda que lee muchos archivos | ≤40 líneas con `archivo:línea` | Algo que resuelve un `grep` |
| `carlos-architect` | Proponer arquitectura de un proyecto nuevo o de una feature que cruza módulos | ≤1 página: 2-3 opciones + recomendación | Cambios acotados; antes de tener las respuestas del descubrimiento |
| `carlos-risk-reviewer` | **Una** revisión antes de la PR si toca auth, pagos, migraciones, dependencias nuevas o diff >400 líneas | ≤15 viñetas con gravedad | Cambios pequeños; revisar en bucle |

---

## 4. El orden recomendado

### Vista general

```
PROYECTO NUEVO                              PROYECTO EXISTENTE
──────────────                              ──────────────────
1. Descubrimiento (preguntas)  ◄── hilo     1. [carlos-explorer] si el repo es grande
   principal, nunca subagente               2. Reconocimiento (Fase B): estructura,
2. [carlos-architect] opcional                 convenciones, línea base de tests/deps
3. TÚ apruebas la arquitectura                          │
4. Scaffold + commit inicial                            │
          │                                             │
          └──────────────────┬──────────────────────────┘
                             ▼
              CICLO DE CAMBIO (por cada feature/fix/refactor)
   C0 rama → C1 plan → C2 código → C3 docs → C4 tests + COMPUERTA DE CALIDAD
        → C5 auto-review → [carlos-risk-reviewer] si aplica
        → C6 commits atómicos → C7 versión → C8 push + PR (+ CI)
        → C9 TÚ pruebas y confirmas → merge
                             ▼
              CIERRE: HANDOFF.md → sesión nueva
```

### Paso a paso

#### A) Proyecto nuevo

| # | Momento | Qué pasa | Quién |
|---|---|---|---|
| 1 | Pides crear el proyecto | `lifecycle` hace las **preguntas de descubrimiento** (requisitos, datos sensibles, stack...) en un solo mensaje | Hilo principal. **Nunca delegar**: un subagente no puede preguntarte a mitad de trabajo |
| 2 | Ya respondiste | *Opcional:* el hilo principal delega a `carlos-architect` con tus respuestas para obtener 2-3 opciones. Si el proyecto es pequeño, el hilo principal propone la arquitectura directamente | `carlos-architect` o hilo principal |
| 3 | Arquitectura propuesta | **Tú apruebas.** Sin aprobación no se crea nada | Tú |
| 4 | Aprobada | Scaffold: `git init`, `.gitignore`, linter, tests, versión `0.1.0`, primer commit | Hilo principal |
| 5 | Después | Todo va por el **ciclo de cambio** (abajo) | Hilo principal |

#### B) Proyecto existente

| # | Momento | Qué pasa | Quién |
|---|---|---|---|
| 1 | Repo grande o desconocido | `carlos-explorer` devuelve un mapa corto. Guárdalo en `docs/repo_map.md` para no repetir la exploración | `carlos-explorer` |
| 2 | Antes de tocar nada | `lifecycle` Fase B: convenciones, `git status`, línea base de tests y de auditoría de dependencias. Si ya falla algo, se reporta, no se oculta | Hilo principal |
| 3 | Después | Ciclo de cambio | Hilo principal |

Si el repo es pequeño y lo conoces, **salta el explorer**: leer lo justo cuesta menos que delegar.

#### C) Ciclo de cambio (cada feature, fix o refactor)

| Paso | Qué pasa | Notas |
|---|---|---|
| **C0** Rama | Se crea `tipo/descripcion-corta` desde `main` actualizada | Nunca se trabaja en `main` |
| **C1** Planificar | 2-4 líneas: qué cambia y dónde vive la lógica | Si toca más de una responsabilidad, se divide |
| **C2** Implementar | Clean Code, DRY, SOLID, seguridad por defecto | Iteración **enfocada**: corre solo el test afectado |
| **C3** Documentar | Doc completa en cada función nueva | |
| **C4** Verificar | Tests, suite completa, linter, tipos, seguridad, Playwright si es web | Aquí actúa el **quality gate**: un test por funcionalidad, cero duplicación, cero espagueti |
| **C5** Auto-review | Checklist sobre tu propio `git diff` | |
| **Revisión de riesgo** | `carlos-risk-reviewer`, **una sola vez**, si el cambio toca auth, pagos, migraciones, dependencias nuevas o >400 líneas | Se pide antes de commitear/abrir la PR |
| **C6** Commits | Atómicos, Conventional Commits, `git status` limpio | |
| **C7** Versión | SemVer + `CHANGELOG.md` | Docs/chore/test normalmente no suben versión |
| **C8** Push y PR | Siempre PR, incluso de una línea. El CI corre solo | |
| **C9** Merge | **Te pregunta.** Solo mergea si confirmas explícitamente que lo probaste y funciona | Un «creo que sí» o el silencio = no se mergea |

#### D) Cierre de la unidad de trabajo

Al mergear una PR, o cuando la sesión ya es larga o empieza a repetir errores: pide un `HANDOFF.md` (plantilla en `carlos-token-optimizer/references/sesion-y-modelo.md`) y **abre una sesión nueva**. Una sesión larga reenvía todo el historial en cada turno; varias cortas cuestan menos.

---

## 5. Qué usar según la situación

| Situación | Qué usar | Subagentes |
|---|---|---|
| Bug pequeño en un archivo que conoces | `lifecycle` + gate (ciclo completo, pero corto) | **Ninguno** |
| Feature mediana en proyecto que conoces | `lifecycle` + gate | Ninguno; `risk-reviewer` solo si toca algo sensible |
| Proyecto nuevo pequeño (script, API simple) | `lifecycle`: descubrimiento + arquitectura en el hilo principal | Ninguno |
| Proyecto nuevo grande o con requisitos complejos | `lifecycle` | `carlos-architect` tras el descubrimiento |
| Repo grande o desconocido | `lifecycle` Fase B + `token-optimizer` | `carlos-explorer` |
| Cambio en auth, pagos, permisos o migraciones | `lifecycle` + gate; modelo más capaz y esfuerzo alto | `carlos-risk-reviewer` **siempre** |
| Dos features independientes (archivos distintos) | `lifecycle` + `orchestrator` | 2 implementadores en paralelo, cada uno en su rama/worktree |
| Depuración difícil o intermitente | `lifecycle`; contexto completo | **Ninguno**: aquí más contexto es lo barato |
| Refactor grande de código heredado | `lifecycle`: aplica los principios solo a código nuevo o tocado y te propone el refactor aparte | `carlos-explorer` para mapear |
| Solo quieres preguntar o entender código | Nada especial | Ninguno |
| Sesión larga, respuestas que pierden detalle | `token-optimizer`: handoff + sesión nueva | — |

---

## 6. Prompts listos para copiar

**Proyecto nuevo**
```
Quiero crear <descripción>. Sigue carlos-clean-software-lifecycle: hazme las
preguntas de descubrimiento antes de proponer nada.
```

**Arquitectura con subagente** (después de responder el descubrimiento)
```
Con estas respuestas, usa el subagente carlos-architect para proponer 2-3
arquitecturas. Recibe mis respuestas como contexto, devuelve máximo una página
y lista como supuestos lo que falte. Presenta la recomendación y espera mi aprobación.
```

**Repo desconocido**
```
Usa el subagente carlos-explorer para mapear este repo: entradas, módulos clave
y dónde están los tests. Máximo 40 líneas. Guarda el resultado en docs/repo_map.md.
```

**Cambio normal**
```
<describe el cambio>. Sigue el lifecycle completo: rama, test por funcionalidad,
quality gate, commits atómicos y PR. Pregúntame antes de mergear.
```

**Revisión de riesgo**
```
Este cambio toca <auth/pagos/migración>. Antes de abrir la PR, usa el subagente
carlos-risk-reviewer sobre el diff contra main. Verifica por muestreo 2-3 de sus
hallazgos antes de actuar sobre ellos.
```

**Paralelo**
```
Estas dos tareas son independientes: <A> (src/a/) y <B> (src/b/). Usa carlos-subagent-orchestrator:
un subagente por tarea, cada uno en su rama, sin tocar archivos del otro, sin commitear.
Tú integras, corres el quality gate una vez y commiteas.
```

**Cerrar sesión**
```
Terminamos esta unidad de trabajo. Genera HANDOFF.md con la plantilla de
carlos-token-optimizer y dime qué conservar antes de abrir sesión nueva.
```

### Cómo invocar una skill o agente por nombre

| Herramienta | Skill | Subagente |
|---|---|---|
| Claude Code | «usa la skill carlos-…» (también se activan solas por descripción) | «usa el subagente carlos-explorer» |
| OpenCode | «usa la skill carlos-…» | «usa carlos-explorer» o `@carlos-explorer` |
| Codex | Menciónala por nombre (`$carlos-…`) o descríbela en el prompt | **Pídelo explícitamente por nombre**: Codex no lanza subagentes por su cuenta |
| Otras (Cursor, Gemini CLI, Aider...) | Pega el `SKILL.md` o usa el `AGENTS.md` | **Modo en línea**: pide al agente que ejecute el rol (alcance, formato y límite de retorno) en el mismo hilo |

---

## 7. Cuidar el presupuesto

**Antes de delegar, aplica la prueba:** ¿es ruidoso y acotado, paralelo, necesita ojos frescos, o basta un modelo más barato? Si no cumple ninguna, hazlo en el hilo principal.

**Lo que siempre conviene:**
- Fijar un modelo ligero solo en `carlos-explorer` (descomenta la línea `model` de su archivo).
- Dejar `carlos-architect` y `carlos-risk-reviewer` con el modelo completo: ahí el razonamiento es lo que pagas.
- Fijar modelo y esfuerzo **al iniciar** la sesión, no a mitad (rompe la caché).
- Correr durante el desarrollo solo el test afectado, y la suite completa **una vez** en el quality gate.
- Usar `run_quiet.sh` para comandos ruidosos: log completo en disco, resumen en pantalla.

**Lo que no conviene:**
- Un subagente por rol (PM, dev, QA...): cada traspaso pierde contexto y multiplica tokens.
- Un revisor corriendo en bucle: para eso está el CI, que cuesta cero tokens.
- Un subagente para correr tests: `run_quiet.sh` ya lo resuelve.
- Más de 2-3 subagentes simultáneos, o subagentes que lanzan otros subagentes.

**Medir:** mira `/cost` y `/context` (o el panel de uso) antes y después. Si un subagente no ahorra tiempo ni mejora el resultado, quítalo.

**Lo que nunca se recorta** para ahorrar: leer antes de editar, un test por funcionalidad, suite completa antes del commit, seguridad y dependencias, errores completos, documentación, y tu confirmación antes del merge.

---

## 8. Reglas que verás respetadas

- Nunca se trabaja ni se commitea en `main` (única excepción: el commit inicial de un repo vacío).
- Siempre hay PR, aunque sea de una línea.
- **El merge solo ocurre con tu confirmación explícita**, y vale para una sola PR.
- Los subagentes no commitean, no abren PR ni mergean: solo el hilo principal.
- Un hallazgo de seguridad crítico o alto abierto bloquea el commit, salvo que tú lo aceptes informado.
- Si algo no se pudo ejecutar (sin red, sin herramienta), se dice y se te dan los comandos: nunca se declara «todo en verde» sin haberlo corrido.

---

## 9. Solución de problemas

| Síntoma | Causa probable | Qué hacer |
|---|---|---|
| Las skills no aparecen | Ruta equivocada o sesión abierta antes de instalar | Verifica la tabla de rutas del README y reinicia la herramienta (en Codex es necesario) |
| Codex no usa subagentes | Solo delega si se le pide | Pídelo por nombre, y confirma que el snippet está en `AGENTS.md` |
| Un subagente devuelve demasiado texto | Brief sin límite de retorno | Repite con «máximo N líneas/viñetas» en el prompt (contrato de delegación) |
| Un subagente reporta algo dudoso | Reporte sin evidencia | Abre 2-3 de los `archivo:línea` citados antes de decidir |
| OpenCode no carga un agente | Frontmatter de otra versión (V1/V2) | Usa solo `description` y `mode: subagent`, y contrasta con su documentación |
| El agente edita aunque es «solo lectura» | En OpenCode la restricción va en el prompt | Agrega `permissions` (V2) o `tools`/`permission` (V1); ver `formatos-por-herramienta.md` |
| El gasto de tokens sube con subagentes | Delegando trabajo pequeño o en bucle | Revisa la prueba de delegación (sección 7) y quita el subagente que no aporte |
| `run_quiet.sh: Permission denied` | Se perdió el permiso al clonar | `chmod +x skills/carlos-token-optimizer/scripts/run_quiet.sh` |

---

## 10. Checklist de una tarea completa

- [ ] Snippet en `AGENTS.md` y skills instaladas
- [ ] (Nuevo) Descubrimiento respondido y arquitectura aprobada por ti
- [ ] (Existente) Mapa del repo y línea base de tests/dependencias
- [ ] Rama creada antes de escribir código
- [ ] Un test por funcionalidad; suite, linter y tipos limpios
- [ ] Quality gate en verde (duplicación, complejidad, malas prácticas)
- [ ] `carlos-risk-reviewer` pasado **si** el cambio es de riesgo
- [ ] Commits atómicos, `git status` limpio, versión y `CHANGELOG.md`
- [ ] PR abierta y CI en verde
- [ ] Tú probaste y confirmaste el merge
- [ ] `HANDOFF.md` y sesión nueva para la siguiente tarea

