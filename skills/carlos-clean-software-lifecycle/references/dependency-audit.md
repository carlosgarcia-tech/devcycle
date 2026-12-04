# Auditoría de dependencias

Cada paquete de terceros es código ajeno con los mismos permisos que el tuyo. Una dependencia vulnerable o maliciosa compromete todo el proyecto, así que se revisa antes de entrar y de forma periódica.

## Contenido
1. Antes de agregar un paquete
2. Auditoría de vulnerabilidades conocidas
3. Comandos por ecosistema
4. Cómo actuar según los hallazgos
5. Escaneo de secretos
6. Análisis estático (SAST)
7. Cómo reportar

---

## 1. Antes de agregar un paquete

Pregúntate primero si realmente se necesita: la mejor dependencia es la que no se agrega. Si se necesita, verifica:

- **Nombre exacto**: cuidado con *typosquatting* (`reqeusts`, `lodahs`) y paquetes que imitan a otros populares.
- **Mantenimiento**: última publicación reciente, issues atendidos, más de un mantenedor si es posible, no archivado/deprecado.
- **Adopción**: descargas y uso razonables para su categoría (no es garantía, pero un paquete desconocido merece más escrutinio).
- **Licencia** compatible con el proyecto.
- **Tamaño y árbol transitivo**: cuántas dependencias arrastra; preferir paquetes pequeños y con pocas dependencias.
- **Scripts de instalación** (`preinstall`/`postinstall`, `setup.py` con código): son un vector clásico de malware; revisar qué ejecutan.
- **Versión**: no usar versiones recién publicadas sin motivo (conviene dejar pasar unos días para que la comunidad detecte publicaciones comprometidas); fijar versión exacta o rango estrecho.
- ¿Existe una alternativa de la biblioteca estándar o ya presente en el proyecto? Úsala.

Si algo resulta sospechoso, no instales y consulta al usuario.

## 2. Auditoría de vulnerabilidades conocidas

Ejecutar:
- Al **iniciar** el trabajo en un proyecto existente (línea base).
- **Antes de commitear** cualquier cambio que agregue o actualice dependencias.
- Periódicamente y en CI (recomendarlo al usuario si no existe).

Reglas:
- Usar siempre **lockfile** (`package-lock.json`, `pnpm-lock.yaml`, `yarn.lock`, `poetry.lock`, `Pipfile.lock`, `Cargo.lock`, `go.sum`, `composer.lock`...) y commitearlo; instalaciones reproducibles (`npm ci`, `pip install --require-hashes` cuando aplique).
- Auditar también las dependencias **transitivas**, no solo las directas.
- Separar dependencias de desarrollo de las de producción; las de producción pesan más.

## 3. Comandos por ecosistema

Usa el auditor propio del ecosistema. Si no está instalado o no hay red, dilo y entrega el comando al usuario.

| Ecosistema | Auditoría | Notas |
|---|---|---|
| Node (npm) | `npm audit --omit=dev` y `npm audit` | `npm outdated` para ver versiones atrasadas |
| Node (pnpm / yarn) | `pnpm audit` / `yarn npm audit` | |
| Python | `pip-audit` (o `pip-audit -r requirements.txt`) | Alternativa: `safety` |
| Java (Maven/Gradle) | `mvn org.owasp:dependency-check-maven:check` / plugin de OWASP Dependency-Check | |
| Go | `govulncheck ./...` | Analiza si el código llama a la función vulnerable |
| Rust | `cargo audit` (y `cargo deny check`) | |
| PHP | `composer audit` | |
| Ruby | `bundle audit` | |
| .NET | `dotnet list package --vulnerable --include-transitive` | |
| Contenedores | `trivy image <imagen>` / `grype <imagen>` | |
| Cualquiera | `osv-scanner -r .` | Usa la base de datos OSV, multi-ecosistema |

## 4. Cómo actuar según los hallazgos

| Severidad | Acción |
|---|---|
| **Crítica / Alta** | Bloquea el commit. Actualiza a la versión corregida, reemplaza el paquete o aplica mitigación documentada. Si no es posible, informa al usuario y espera su decisión. |
| **Media** | Corrige en el mismo cambio si es sencillo; si no, repórtala con plan. |
| **Baja / informativa** | Repórtala; corrige cuando sea barato. |

Pasos al encontrar una vulnerabilidad:
1. **Verifica que aplica**: ¿la función vulnerable se usa realmente? ¿Es dependencia solo de desarrollo? Esto prioriza, pero no justifica ignorarla sin decirlo.
2. **Actualiza** a la versión parcheada más pequeña posible (parche/menor antes que mayor). Si el salto es mayor y hay cambios incompatibles, planifícalo como unidad de trabajo aparte.
3. Si no hay parche: busca una alternativa, aísla el uso, o aplica la mitigación que indique el aviso.
4. Tras actualizar, **vuelve a correr tests y la auditoría** para confirmar que se resolvió y que no hay regresiones.
5. Commit separado: `fix(deps): upgrade <paquete> to <versión> (CVE-XXXX-XXXXX)` o `chore(deps): ...`.

**No** uses `npm audit fix --force` ni actualizaciones masivas a ciegas: pueden introducir cambios incompatibles. Revisa lo que cambia.

También reporta como riesgo: paquetes **abandonados o deprecados**, **versiones muy atrasadas**, y licencias problemáticas.

## 5. Escaneo de secretos

Antes de cada commit revisa que el diff no contenga claves, tokens, contraseñas, certificados o cadenas de conexión.

- Herramientas: `gitleaks detect` / `gitleaks protect --staged`, `trufflehog`, o `detect-secrets`.
- Patrones sospechosos: `AKIA...` (AWS), `-----BEGIN PRIVATE KEY-----`, `ghp_...`, `sk-...`, `password =`, `secret`, `api_key`, URLs con credenciales (`://user:pass@`).
- `.env` y archivos de credenciales deben estar en `.gitignore`; ofrece un `.env.example` con valores de ejemplo falsos.
- Si ya se commiteó un secreto: **rótalo/revócalo de inmediato** y avisa al usuario; reescribir el historial no basta porque la clave pudo copiarse. Solo reescribe historial si el usuario lo pide.
- Recomienda un hook `pre-commit` con el escáner de secretos si el proyecto no lo tiene.

## 6. Análisis estático (SAST)

Si el proyecto tiene o admite una herramienta, ejecútala y corrige los hallazgos de seguridad:

| Lenguaje | Herramientas habituales |
|---|---|
| JavaScript / TypeScript | `eslint-plugin-security`, Semgrep, CodeQL |
| Python | `bandit`, Semgrep |
| Java | SpotBugs + Find Security Bugs, Semgrep |
| Go | `gosec` |
| Rust | `cargo clippy`, `cargo audit` |
| PHP | `phpstan`, Psalm, Semgrep |
| Multi | Semgrep (`semgrep --config auto`), CodeQL |

Un falso positivo se puede suprimir **solo** con comentario que explique por qué lo es, y avisando al usuario.

## 7. Cómo reportar

Al terminar, incluye una sección breve con:

```
Seguridad
- Dependencias: <comando ejecutado> → <resultado>
- Hallazgos: <paquete@versión> – <severidad> – <CVE/aviso> – <acción tomada / pendiente>
- Secretos: <herramienta> → <resultado>
- SAST: <herramienta> → <resultado o "no disponible">
- Riesgos pendientes: <lista con severidad y propuesta>
```

Si no se pudo ejecutar alguna herramienta, dilo explícitamente con el motivo y el comando que el usuario debe correr.
