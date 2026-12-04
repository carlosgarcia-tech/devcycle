# Preguntas de descubrimiento (proyectos nuevos)

Haz solo las que apliquen y no ya respondidas. Agrúpalas en un único mensaje. Marca con (*) las que casi siempre son imprescindibles.

## Propósito y alcance
- (*) ¿Qué problema resuelve el proyecto y quién lo usará?
- (*) ¿Cuáles son las 3-5 funcionalidades imprescindibles del primer release (MVP)?
- ¿Qué queda explícitamente fuera del alcance por ahora?
- ¿Hay un proyecto similar o referencia que te guste?

## Tipo y stack
- (*) ¿Qué tipo de proyecto es? (web app, API, CLI, librería, móvil, script, bot, escritorio...)
- (*) ¿Lenguaje/framework preferido u obligatorio? Si no hay preferencia, ¿priorizas velocidad de desarrollo, rendimiento o ecosistema?
- ¿Versión mínima del runtime/SO objetivo?
- ¿Hay dependencias o servicios que deban usarse (o evitarse)?

## Datos y persistencia
- ¿Qué datos se almacenan, y qué volumen aproximado?
- ¿Base de datos preferida? ¿Ya existe una?
- ¿Datos sensibles (personales, pagos, salud)? Esto condiciona la arquitectura y la seguridad.

## Integraciones y usuarios
- ¿Autenticación/autorización? ¿Roles?
- ¿APIs externas o servicios de terceros?
- ¿Multi-idioma, multi-tenant, accesibilidad específica?

## Calidad y entrega
- (*) ¿Qué framework de tests prefieres? (si no, propondré uno estándar del stack)
- (*) Si es web: ¿navegadores/dispositivos a soportar? (se usará Playwright para e2e)
- ¿Dónde se desplegará? ¿Docker, cloud específico, servidor propio?
- ¿Necesitas CI/CD (GitHub Actions, GitLab CI...)?
- ¿Hay convenciones de equipo (estilo de código, ramas, commits)?

## Restricciones
- ¿Plazo, presupuesto o límites de infraestructura?
- ¿Requisitos de rendimiento, escala o disponibilidad?
- ¿Alguien más mantendrá el código? (afecta el nivel de documentación y la sencillez)

## Seguridad y datos sensibles
- (*) ¿El sistema maneja datos sensibles (personales, financieros, salud, credenciales)? ¿Qué normativa aplica (RGPD, PCI-DSS, HIPAA...)?
- (*) ¿Habrá usuarios con distintos permisos (roles)? ¿Qué acciones debe poder hacer cada uno?
- ¿Es un servicio expuesto a internet o interno? ¿Habrá registro público?
- ¿Se requiere MFA, SSO o login social?
- ¿Dónde se guardarán los secretos en producción (variables de entorno, gestor de secretos de la nube)?
- ¿Hay requisitos de auditoría o trazabilidad (quién hizo qué y cuándo)?
