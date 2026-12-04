# Sesión, subagentes y modelo

Los comandos concretos (`/clear`, `/compact`, `/rewind`, `/effort`, `/context`, variables de entorno) los puede ejecutar el usuario según su herramienta y versión. Claude **recomienda** el momento y la razón; si un comando no existe en ese entorno, se aplica el principio de otra forma y se dice.

## Por qué importa

- Cada turno **reenvía todo el historial**. Una sesión larga cuesta más que varias cortas.
- La **caché de prompt** abarata lo ya enviado, pero es por modelo y por nivel de esfuerzo, y caduca (minutos u hora según plan/clave). Cambiar de modelo o esfuerzo a mitad de sesión, o retomar una sesión vieja, puede obligar a reprocesar todo a precio completo.
- Los tokens de **pensamiento y de salida** cuestan más que los de entrada.

## Cuándo recomendar cortar o limpiar la sesión

Recomienda al usuario cerrar y empezar sesión nueva cuando:
- Se terminó una unidad lógica (feature, fix, PR mergeado) y la siguiente tarea es distinta.
- La conversación es muy larga y lleva intentos fallidos o exploración que ya no aporta.
- Las respuestas empiezan a perder detalle o a repetir errores ya corregidos (señal de contexto saturado).

**Antes de cortar, deja un handoff** para no perder lo que importa.

### Plantilla de handoff (`HANDOFF.md`, fuera del repo o en `.gitignore`)

```markdown
# Handoff — <tarea>
## Objetivo
<una o dos líneas>
## Estado
- Rama: <rama> | Versión propuesta: <X.Y.Z> | PR: <enlace o "sin abrir">
- Hecho: <lista corta>
- Pendiente: <lista corta>
## Archivos clave
- <ruta>: <qué hace / qué se cambió>
## Decisiones y por qué
- <decisión> — <motivo> (alternativa descartada: <cuál>)
## Cómo verificar
- <comando de tests enfocado> | compuerta final: <comandos>
## Siguiente paso exacto
<la primera acción al retomar>
## Riesgos / dudas abiertas
<lo que el usuario debe decidir o confirmar>
```

El handoff **no** sustituye al historial de git ni a la PR: es el puente para la siguiente sesión. No incluir secretos.

## Compactar y rebobinar

- **Compactar con instrucciones** al terminar una etapa: indica qué conservar (decisiones, rutas, errores ya resueltos y su causa, comandos de verificación). Resume de forma que el *recall* sea primero; lo prescindible se quita después.
- Compactar tiene costo (reescribe la conversación) y puede perder detalles finos: no lo uses en medio de una depuración delicada.
- **Rebobinar** (si existe) para descartar los últimos turnos erróneos conserva lo anterior en caché; suele ser más barato que compactar.

## Subagentes: cuándo sí y cuándo no

| Sí delegar | No delegar |
|---|---|
| Explorar muchos archivos para responder una pregunta | Un cambio de pocas líneas en un archivo conocido |
| Investigación web con muchas fuentes | Tarea que necesita el contexto fino de la conversación |
| Revisar un diff grande o una auditoría larga | Trabajo secuencial donde cada paso depende del anterior |
| Tareas paralelas independientes | Decisiones de arquitectura o seguridad que debe razonar el hilo principal |

**Brief de un buen subagente** (corto pero completo):
```
Objetivo: <qué pregunta debe responder>
Alcance: <rutas/fuentes permitidas; qué NO tocar>
Ya descartado: <lo que ya se sabe>
Formato de retorno: <máx. N viñetas, con archivo:línea / URL; sin pegar código largo>
```
Verifica por muestreo lo que el subagente reporte cuando fundamente una decisión importante.

## Modelo y esfuerzo

Asigna al **inicio** de la sesión según la dificultad real, no la urgencia:

| Tarea | Modelo / esfuerzo |
|---|---|
| Renombrar, formatear, editar documentación, clasificar logs, tests simples | Pequeño o medio, esfuerzo bajo |
| Features y fixes de alcance normal | Medio, esfuerzo estándar |
| Arquitectura, seguridad, migraciones, depuración difícil, revisión crítica, requisitos ambiguos | El más capaz, esfuerzo alto |

Reglas:
- **No cambiar a mitad de sesión** (rompe la caché); si la dificultad cambia mucho, es buen momento para handoff y sesión nueva.
- Los modelos pequeños solo para trabajo de **baja ambigüedad y bajo riesgo**: ahorrar en un cambio que luego hay que rehacer no es ahorrar.
- Reducir el esfuerzo/pensamiento es válido en lo rutinario, pero **no** en lo que toque el piso de calidad (seguridad, migraciones, cambios irreversibles).

## Higiene de configuración

- Instrucciones persistentes (archivo de proyecto tipo `CLAUDE.md` (Claude Code) o `AGENTS.md` (OpenCode y otros)): solo lo que aplica en casi todas las sesiones (comandos de test/build, reglas centrales). Lo específico de un flujo va en **skills**, que cargan solo su descripción hasta que se necesitan.
- Descripciones de skills **cortas y precisas**: se cargan siempre.
- Desactivar conectores/MCP que el proyecto no usa; cada herramienta expuesta cuesta contexto.
- Mencionar un archivo **una vez** (cada mención lo vuelve a adjuntar).
- Revisar el contexto inicial de una sesión nueva (`/context` o equivalente) para detectar cargas innecesarias.

## Medición

Anota antes y después, en la misma clase de tarea: tokens totales o costo de la sesión, número de turnos, y si hubo reintentos. Mejora real = menos tokens **con el mismo o mejor resultado verificado** (tests y compuerta en verde, sin retrabajo).
