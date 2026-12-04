# Catálogo de malas prácticas prohibidas

Recorre este catálogo contra el diff antes de cada commit. Cada hallazgo se corrige en la misma rama. Para cada punto se indica la corrección esperada.

## Duplicación

| Mala práctica | Corrección |
|---|---|
| Copiar y pegar lógica | Extraer función/módulo compartido |
| Misma validación o query en varios sitios | Una sola fuente de verdad (validador/repositorio) |
| Constantes o textos repetidos | Constante nombrada o archivo de configuración/i18n |
| Tests copiados con pequeñas variaciones | Fixtures y tests parametrizados |
| Shotgun surgery (un cambio obliga a tocar 10 archivos) | Centralizar la responsabilidad dispersa |

## Código espagueti y estructura

| Mala práctica | Corrección |
|---|---|
| **Clase/función Dios** (hace de todo) | Dividir por responsabilidad (SRP) |
| Función larga o muy anidada | Funciones pequeñas, early returns, guard clauses |
| Cadenas de `if/else` o `switch` por tipo que crecen | Polimorfismo, estrategia o tabla de despacho (OCP) |
| Dependencias circulares | Invertir dependencias, extraer abstracción común |
| Estado global mutable, singletons que guardan estado | Inyectar dependencias, estado explícito y acotado |
| Lógica de negocio mezclada con E/S o UI | Separar en capas; lógica pura testeable |
| Herencia profunda o para reutilizar código | Composición sobre herencia |
| Feature envy (un método usa más datos de otra clase que de la suya) | Mover el método a quien tiene los datos |
| `goto`/saltos de control, banderas de control enrevesadas | Flujo lineal, funciones con un propósito |
| Objetos "bolsa de datos" sin comportamiento por todas partes | Mover comportamiento junto a sus datos |

## Legibilidad

| Mala práctica | Corrección |
|---|---|
| Nombres crípticos (`x`, `tmp`, `data2`, `doStuff`) | Nombres que revelan intención |
| Números y strings mágicos | Constantes nombradas |
| Más de ~3 parámetros | Objeto de parámetros con nombre |
| Parámetro booleano que cambia el comportamiento (`render(true)`) | Dos funciones o un enum descriptivo |
| Comentarios que explican el *qué* o que contradicen el código | Código autoexplicativo; comentar solo el *porqué* |
| Código comentado | Borrar (para eso está git) |
| Código muerto, imports/variables sin usar | Eliminar |
| TODO/FIXME sin dueño ni ticket | Resolver, o registrar issue y referenciarlo |
| Primitive obsession (todo es `string`/`int`) | Tipos de dominio (`Email`, `Money`) |

## Manejo de errores

| Mala práctica | Corrección |
|---|---|
| `catch {}` vacío / tragar excepciones | Manejar, registrar o propagar con contexto |
| Capturar `Exception`/`Throwable`/`except:` genérico | Capturar tipos específicos |
| Devolver `null`, `-1`, `""` como señal de error | Errores tipados, `Result`/`Option`, excepciones claras |
| Usar excepciones como control de flujo normal | Condiciones explícitas |
| Mensajes de error con trazas o datos sensibles al usuario | Mensaje genérico al usuario, detalle solo en logs internos |

## Calidad y mantenimiento

| Mala práctica | Corrección |
|---|---|
| Desactivar linter/tipos (`eslint-disable`, `# noqa`, `@ts-ignore`, `any`, `// nolint`) | Arreglar la causa; si es inevitable, comentario con el motivo y aviso al usuario |
| `console.log`/`print`/`debugger` olvidados | Eliminar o usar un logger con niveles |
| Mutar parámetros de entrada | Devolver valores nuevos / copias |
| Parámetros por defecto mutables (`def f(x=[])`) | `None` y crear dentro |
| Configuración, URLs, rutas absolutas o credenciales hardcodeadas | Variables de entorno / configuración |
| Optimización prematura | Medir primero; optimizar solo cuellos de botella probados |
| Sobreingeniería: abstracciones "por si acaso" (YAGNI) | Implementar lo necesario hoy |
| Reinventar lo que ya existe en la librería estándar o en el proyecto | Reutilizar |
| Reinventar criptografía | Bibliotecas estándar vigentes |
| `eval`/`exec` con datos externos; concatenar entrada en SQL/comandos/HTML | Consultas parametrizadas, APIs sin shell, escape según contexto |
| Commits con `.env`, claves, `node_modules`, builds | `.gitignore`, escáner de secretos |
| Dependencias sin lockfile o añadidas sin auditar | Lockfile + auditoría (ver `dependency-audit.md` del ciclo de vida) |
| Código sin tests o tests desactivados | Ver `testing.md` |

## Cómo decidir en caso de duda

1. ¿Una persona nueva entendería este código sin explicación en 1 minuto? Si no, refactoriza.
2. ¿Puedo cambiar esta regla de negocio tocando un solo lugar? Si no, hay duplicación o dispersión.
3. ¿Puedo probar esta función sin levantar red, disco ni BD? Si no, falta separar lógica de E/S.
4. ¿Si esto falla, lo sabré? Si no, falta manejo de errores o test.
