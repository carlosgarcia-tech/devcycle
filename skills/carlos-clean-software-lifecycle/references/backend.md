# Reglas de Backend

Aplican a servidores, APIs, servicios, workers, CLIs y cualquier lógica que corra fuera del navegador. Complementan los principios generales de `SKILL.md`.

## Contenido
1. Arquitectura
2. Seguridad
3. Pruebas
4. Checklist final

---

## 1. Arquitectura

- **Capas con dependencias hacia adentro**: `transporte (HTTP/CLI/cola)` → `aplicación (casos de uso)` → `dominio (reglas de negocio)`; la infraestructura (DB, correo, APIs externas) implementa interfaces definidas por el dominio (inversión de dependencias).
- Los controladores/handlers solo traducen entrada ↔ salida: validan, llaman a un caso de uso y formatean la respuesta. **Cero lógica de negocio** en ellos.
- Acceso a datos detrás de repositorios/gateways, para poder sustituirlos en tests.
- Configuración centralizada y tipada, leída del entorno y validada al arrancar (falla rápido si falta algo).
- DTOs/esquemas de entrada y salida explícitos: nunca devolver el modelo de base de datos tal cual.
- Operaciones con efectos secundarios repetibles deben ser **idempotentes** (claves de idempotencia en pagos, webhooks, reintentos).
- Migraciones de base de datos versionadas y reversibles; nada de cambios manuales de esquema.
- Logging estructurado con niveles; correlación por request-id.

## 2. Seguridad

### Validación y entrada
- Validar con un esquema (Zod, Pydantic, Joi, Bean Validation, etc.) en el borde: tipos, longitudes, rangos, formatos, enumeraciones. Rechazar campos desconocidos.
- Limitar tamaño de cuerpo, número de elementos en listas y profundidad de JSON.
- Normalizar antes de validar (Unicode, mayúsculas/minúsculas en emails, rutas).

### Inyección
- SQL/NoSQL: **solo consultas parametrizadas o ORM con parámetros**. Prohibido concatenar o interpolar entrada en consultas. Cuidado con operadores inyectables en NoSQL (`$where`, `$ne` desde JSON del cliente).
- Comandos del SO: evitar el shell; usar APIs que reciban argumentos como lista (`subprocess.run([...], shell=False)`, `execFile`). Nunca `shell=True`/`exec` con entrada externa.
- Plantillas: no renderizar plantillas construidas con entrada del usuario (SSTI).
- Prohibido `eval`, `exec`, `Function`, `pickle.loads`, `yaml.load` inseguro, deserialización nativa de datos no confiables.

### Autenticación y sesiones
- Contraseñas con **Argon2id, bcrypt o scrypt**; jamás MD5/SHA-1/SHA-256 simple, jamás en claro.
- Límite de intentos y bloqueo progresivo en login, registro y recuperación de contraseña; respuestas que no revelen si un usuario existe.
- Tokens de sesión aleatorios criptográficamente (CSPRNG), con expiración, rotación tras login y revocación en logout.
- JWT: algoritmo fijado explícitamente (rechazar `none`), verificar `exp`, `aud`, `iss`; secretos fuertes o claves asimétricas; vida corta + refresh rotatorio. No guardar datos sensibles en el payload (está codificado, no cifrado).
- MFA disponible para cuentas privilegiadas cuando el proyecto lo requiera.
- Cookies de sesión: `HttpOnly`, `Secure`, `SameSite=Lax/Strict`.

### Autorización
- Comprobar permisos **en el servidor, en cada operación**, sobre el recurso concreto (evita IDOR: `GET /orders/123` debe verificar que el pedido 123 pertenece al usuario).
- Denegar por defecto; permisos explícitos por rol/atributo.
- Nunca confiar en `userId`, `role` o `isAdmin` enviados por el cliente.
- Protegerse contra *mass assignment*: lista blanca de campos actualizables.

### Datos sensibles
- Cifrado en tránsito (TLS) y, para datos sensibles, en reposo. Claves en un gestor de secretos o KMS, con rotación.
- No registrar contraseñas, tokens, números de tarjeta ni datos personales en logs. Enmascarar.
- Devolver solo los campos necesarios (sin `passwordHash`, tokens internos, etc.).
- Minimizar la retención de datos personales; respetar requisitos legales aplicables (p. ej. RGPD) cuando corresponda.

### Red, E/S y recursos
- **SSRF**: al hacer peticiones a URLs aportadas por el usuario, validar esquema y host contra lista permitida; bloquear rangos internos (127.0.0.0/8, 10/8, 169.254.169.254, etc.) y redirecciones.
- **Subida de archivos**: validar tipo real (no solo extensión ni `Content-Type`), tamaño máximo, renombrar con nombre generado, guardar fuera del directorio servido, escanear si procede.
- **Path traversal**: resolver la ruta y comprobar que queda dentro del directorio base permitido.
- Timeouts y reintentos acotados en toda llamada externa; límites de memoria/CPU para procesos costosos.
- **Rate limiting** y protección contra abuso (por IP, por usuario, por endpoint sensible).

### Configuración y despliegue
- Modo debug desactivado en producción; sin trazas de pila hacia el cliente.
- CORS con lista explícita de orígenes (nunca `*` con credenciales).
- Cabeceras de seguridad: `Strict-Transport-Security`, `X-Content-Type-Options: nosniff`, `Content-Security-Policy` cuando se sirva HTML, `Referrer-Policy`.
- CSRF: tokens o `SameSite` + verificación de origen si se usan cookies de sesión.
- Contenedores: usuario no root, imagen mínima, sin secretos en capas de la imagen.
- Principio de mínimo privilegio en el usuario de la base de datos y en roles de nube.

## 3. Pruebas

- **Unitarias** para el dominio (sin red ni DB, con dobles de los puertos).
- **Integración** para repositorios y endpoints con una DB de prueba real o contenedor efímero.
- **Contrato**: validar que las respuestas cumplen el esquema documentado (OpenAPI u otro).
- **Seguridad**: casos negativos obligatorios en lo que toques: usuario sin permiso → 403, usuario ajeno → 403/404, entrada maliciosa/malformada → 400, token expirado/alterado → 401, exceso de peticiones → 429.
- Cada bug corregido lleva su test de regresión.

## 4. Checklist final de backend

- [ ] Los handlers no contienen lógica de negocio.
- [ ] Toda entrada se valida con esquema; no hay concatenación en consultas ni comandos.
- [ ] Autorización comprobada por recurso en el servidor.
- [ ] Sin secretos en código, logs ni respuestas; configuración validada al inicio.
- [ ] Errores genéricos hacia fuera, detalle solo en logs.
- [ ] Rate limiting y límites de tamaño en endpoints expuestos.
- [ ] Tests de seguridad y de regresión agregados.
- [ ] Auditoría de dependencias ejecutada (`dependency-audit.md`).
