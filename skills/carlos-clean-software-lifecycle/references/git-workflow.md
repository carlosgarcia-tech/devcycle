# Flujo Git: GitHub Flow, commits atómicos y versionado SemVer

Reglas de control de versiones que aplican a **todo** cambio. Existen para que `main` siempre sea desplegable, cada cambio sea revisable y cada versión sea trazable.

## 1. GitHub Flow (obligatorio)

`main` es la rama estable: siempre funciona y nunca se toca directamente. Todo el trabajo sigue este ciclo:

1. **Partir de `main` actualizada** (`git switch main && git pull`).
2. **Crear una rama ANTES de escribir o subir nada** (`git switch -c <tipo>/<descripcion-corta>`). Nunca se commitea ni se sube directo a `main`, ni siquiera "un cambio pequeño".
3. **Commitear en la rama** con commits atómicos (sección 2).
4. **Subir la rama** (`git push -u origin <rama>`). Solo se sube la rama de trabajo, jamás `main`.
5. **Abrir una Pull Request (PR) siempre**, sin excepciones, aunque el cambio sea de una línea (sección 4).
6. **Esperar la confirmación del usuario** de que funciona (sección 5).
7. **Mergear solo con permiso explícito**, y luego borrar la rama.

### Nombres de rama
Formato `tipo/descripcion-en-kebab-case`, con los mismos tipos que Conventional Commits:

| Rama | Uso |
|---|---|
| `feat/user-login` | Funcionalidad nueva |
| `fix/invoice-rounding` | Corrección de bug |
| `refactor/payment-service` | Reestructura sin cambiar comportamiento |
| `docs/api-readme` | Solo documentación |
| `chore/update-deps` | Mantenimiento, dependencias, configuración |
| `release/1.4.0` | Preparación de una versión (si el proyecto la usa) |

Una rama = una unidad lógica de trabajo. Si durante el trabajo surge otra cosa no relacionada, va en otra rama.

### Excepción única: commit inicial
Un repositorio recién creado (`git init`) no tiene `main` con historial. Solo en ese caso el primer commit `chore: initial project scaffold` va en `main`; a partir de ahí, todo en ramas. Si el repo ya existe, no hay excepción.

## 2. Commits atómicos

Un commit atómico contiene **un único cambio lógico, completo y funcional**: si lo revirtieras solo, deshace exactamente una cosa y el proyecto sigue compilando y pasando tests.

- **Un propósito por commit.** Un fix y un refactor no relacionado son dos commits. Una feature con sus tests y su documentación es uno (el test y el código que prueba van juntos).
- **Cada commit deja el proyecto en estado válido**: compila, los tests pasan, el linter está limpio. Nunca "commit roto, lo arreglo en el siguiente".
- **Ni gigantes ni microscópicos.** No `git add .` con 30 archivos de temas distintos; tampoco un commit por cada línea.
- **Staging deliberado**: `git add <rutas>` o `git add -p` para separar cambios mezclados en el mismo archivo. Revisa `git status` y `git diff --staged` antes de cada commit.
- **Mensaje en Conventional Commits**: `tipo(alcance): descripción en imperativo` (máx. ~72 caracteres en la primera línea). Cuerpo opcional para explicar el *porqué*.
- **Test de atomicidad**: ¿puedo describir el commit en una frase sin usar "y"? Si no, se divide.
- Si descubres que mezclaste cambios, sepáralos **antes** de subir (`git reset` + `git add -p`). Una vez subida la rama no reescribas historial sin que el usuario lo pida.

Ejemplo de una feature bien dividida:
```
feat(auth): add password hashing service
feat(auth): add login endpoint
test(auth): cover invalid credentials and lockout
docs(auth): document login flow in README
```

## 3. Versionado semántico (Major.Minor.Patch)

El proyecto se versiona **siempre** con [SemVer](https://semver.org): `MAJOR.MINOR.PATCH` (ej. `2.4.1`).

| Parte | Se incrementa cuando... | Ejemplo de commit |
|---|---|---|
| **MAJOR** | Hay un cambio incompatible (rompe la API pública, el contrato o el comportamiento existente) | `feat(api)!: remove v1 endpoints` o pie `BREAKING CHANGE:` |
| **MINOR** | Se añade funcionalidad compatible hacia atrás | `feat(...)` |
| **PATCH** | Se corrige un bug compatible hacia atrás, sin funcionalidad nueva | `fix(...)`, `perf(...)` |

Al subir MAJOR se reinician MINOR y PATCH a 0; al subir MINOR se reinicia PATCH a 0. Los commits `docs`, `chore`, `test`, `style` y `ci` normalmente no cambian la versión.

### Cómo aplicarlo en cada cambio
- **Proyecto nuevo**: empieza en `0.1.0` (desarrollo inicial) y pasa a `1.0.0` cuando la API pública se considere estable y el usuario lo confirme.
- **Deduce el incremento** a partir de los commits de la rama: el más alto manda (un `feat` + dos `fix` = MINOR; un cambio incompatible = MAJOR).
- **Actualiza la versión en el archivo del proyecto** (`package.json`, `pyproject.toml`, `Cargo.toml`, `pom.xml`, `VERSION`...) en un commit propio dentro de la PR: `chore(release): bump version to 1.3.0`. Mantén sincronizados todos los sitios donde aparece la versión.
- **Mantén un `CHANGELOG.md`** (formato Keep a Changelog: secciones Added / Changed / Fixed / Removed / Security) con una entrada por versión.
- **Etiqueta la versión** tras el merge a `main`: `git tag -a v1.3.0 -m "v1.3.0"` y `git push origin v1.3.0`. Si hay `gh`, puede crearse un release con `gh release create`.
- **Propón el número de versión al usuario en la PR** y explica por qué (MAJOR/MINOR/PATCH). Si hay duda razonable entre dos niveles, pregunta.
- **Nunca reutilices ni reescribas una versión ya publicada**: una corrección es un PATCH nuevo.
- Si el proyecto ya tiene su esquema de versiones (CalVer, etc.), avisa y pregunta antes de migrar a SemVer.

## 4. Pull Request: siempre

Toda rama termina en una PR, incluso si el usuario trabaja solo. La PR es el registro de por qué se hizo el cambio y el punto de control antes de tocar `main`.

- Se abre con `gh pr create` (o el equivalente de la plataforma) apuntando a `main`. Si `gh` no está disponible o no hay remoto, entrega al usuario el título y la descripción listos y los comandos exactos; no te saltes la PR.
- **Título** en formato Conventional Commits (`feat(auth): add login endpoint`).
- **Descripción** con esta estructura:

```markdown
## Qué cambia
<2-4 líneas: qué y por qué>

## Versión
<versión anterior> → <versión nueva> (MAJOR / MINOR / PATCH, y el motivo)

## Cómo se verificó
- [ ] Tests unitarios/integración: <resultado real>
- [ ] Playwright (si es web): <resultado real o por qué no se pudo>
- [ ] Linter / formateador / type-check: <resultado>
- [ ] Revisión de vulnerabilidades y dependencias: <resultado>

## Cómo probarlo
<pasos concretos para que el usuario lo compruebe por sí mismo>

## Riesgos / pendientes
<cambios incompatibles, migraciones, hallazgos de seguridad abiertos, o "ninguno">
```

- Mantén la PR **pequeña y enfocada**: una unidad lógica. Una PR enorme es difícil de revisar y de revertir.
- Si el repo tiene CI, espera a que pase antes de pedir el merge; un CI rojo no se mergea.

## 5. Merge: solo con confirmación explícita del usuario

Mergear es el paso que afecta a `main`, así que **nunca lo decides tú**.

1. Cuando la PR esté lista, **pregunta al usuario si quiere mergear** (usa `AskUserQuestion` si está disponible). Presenta cómo probarlo y qué se verificó.
2. **Solo mergea si el usuario confirma de forma explícita que ya probó el cambio y funciona al 100 %.** Que tus tests pasen no basta: la confirmación de que funciona es del usuario.
3. Respuestas como "creo que sí", "parece que funciona", "no sé", silencio o cualquier duda → **no se mergea**. Deja la PR abierta, pregunta qué falta y sigue iterando en la misma rama.
4. Un "sí" a una pregunta anterior no autoriza merges futuros: se pregunta **en cada PR**.
5. Tras la confirmación: mergea (preferible *squash and merge* si los commits de la rama son ruido, o *merge commit* / *rebase* si cada commit atómico debe preservarse; respeta la convención del repo y, si no hay, pregunta o usa merge commit para conservar los commits atómicos), borra la rama remota y local, actualiza `main` local (`git switch main && git pull`) y crea la etiqueta de versión (sección 3).
6. Si el usuario rechaza el merge o pide cambios, sigue en la misma rama: nuevos commits atómicos, push y la PR se actualiza sola.

## 6. Qué nunca hacer

- Commitear o hacer push directo a `main`.
- Subir cambios sin haber creado antes una rama.
- Mergear sin PR, o sin confirmación explícita del usuario de que funciona.
- `git push --force` (ni `--force-with-lease`) sobre ramas compartidas ni sobre `main`, salvo petición expresa del usuario.
- Dejar cambios sin commitear al terminar o mezclar en una rama cambios ajenos a su propósito.
- Commitear `.env`, claves, builds o dependencias instaladas.
- Reutilizar una versión/tag ya publicada.

## 7. Secuencia de referencia

```bash
git switch main && git pull
git switch -c feat/user-login          # 1. rama antes de nada
# ... trabajo + verificación (C4/C5) ...
git add src/auth/hash.ts src/auth/hash.test.ts
git commit -m "feat(auth): add password hashing service"   # 2. commits atómicos
git add src/auth/login.ts src/auth/login.test.ts
git commit -m "feat(auth): add login endpoint"
git add package.json CHANGELOG.md
git commit -m "chore(release): bump version to 1.3.0"       # 3. SemVer
git push -u origin feat/user-login     # 4. subir la rama
gh pr create --base main --title "feat(auth): add login endpoint" --body-file pr.md   # 5. PR siempre
# --- el usuario prueba y confirma que funciona ---
# 6. preguntar: "¿Mergeo la PR?"  → solo con "sí, funciona"
gh pr merge --merge --delete-branch
git switch main && git pull
git tag -a v1.3.0 -m "v1.3.0" && git push origin v1.3.0
```
