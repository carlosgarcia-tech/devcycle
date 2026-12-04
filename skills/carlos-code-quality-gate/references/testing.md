# Reglas de testing

Un test existe para detectar que algo se rompió. Un test mal hecho da falsa confianza, que es peor que no tenerlo.

## Qué probar por cada funcionalidad

| Tipo de caso | Ejemplo (`calculateInvoiceTotal`) |
|---|---|
| Feliz | Items válidos → total correcto |
| Límite | Lista vacía, un solo ítem, cantidades 0 / máximas, decimales de redondeo |
| Error esperado | Precio negativo → error tipado; moneda desconocida → rechazo |
| Regresión | El bug reportado (descuento aplicado dos veces) queda cubierto |
| Seguridad (si aplica) | Entrada maliciosa rechazada, acceso a recurso ajeno denegado |

## Pirámide de pruebas

1. **Unitarios (la mayoría)**: lógica pura, rápidos, sin red ni disco ni BD.
2. **Integración (algunos)**: módulos reales colaborando; BD de prueba o contenedor, endpoints reales.
3. **E2E (pocos, flujos críticos)**: en web, **Playwright** para login, formularios, errores, responsive si aplica.

## Cómo escribir un buen test

- **Estructura AAA**: Arrange (preparar), Act (ejecutar una sola acción), Assert (verificar).
- **Un comportamiento por test**; el nombre lo describe: `returns_zero_total_when_cart_is_empty`, `should reject expired token`. Nada de `test1`.
- **Independientes y deterministas**: no dependen del orden, de la hora actual, del azar ni de internet. Congela el reloj, siembra el azar, aísla el estado.
- **Rápidos**: prohibidos los `sleep` fijos; espera condiciones (en Playwright, auto-waiting y `expect`).
- **Mockea solo los bordes** (red, disco, reloj, servicios externos). No mockees la lógica que estás probando.
- **Aserciones reales y específicas**: verifica el valor, no solo "no lanzó error". Un test sin aserciones no cuenta.
- **Sin duplicación en tests**: usa fixtures, factorías de datos y tests parametrizados (`pytest.mark.parametrize`, `it.each`) en vez de copiar y pegar.
- **Sin lógica en el test** (ifs, bucles complejos): si el test necesita lógica, probablemente prueba demasiado.
- **Prueba comportamiento, no implementación**: el test no debe romperse por refactorizar sin cambiar el resultado.

## Bug → test primero

1. Escribe un test que reproduzca el bug y **confirma que falla**.
2. Corrige la causa raíz.
3. Confirma que el test pasa y que el resto de la suite sigue verde.

## Cobertura

- La cobertura es una **señal**, no una meta: apunta a que el código **nuevo o modificado** quede cubierto (referencia: ≥ 80 % de líneas y todas las ramas de decisión relevantes).
- Prohibido inflarla con tests sin aserciones. Cobertura alta con aserciones débiles no vale.
- No bajes el umbral del proyecto para que pase el cambio.

## Si el código es difícil de probar

Es una señal de diseño: demasiadas responsabilidades, dependencias concretas no inyectadas, estado global o lógica mezclada con E/S. Refactoriza (inyección de dependencias, separar lógica pura de E/S) en vez de renunciar al test.

## Prohibido

- Funcionalidad sin test.
- `skip`, `xit`, `@Ignore`, `xfail`, tests comentados o borrados para que pase la compuerta.
- Tests que dependen de otro test, de datos de producción o de la red real.
- Snapshots enormes aprobados a ciegas.
- Asserts triviales (`expect(true).toBe(true)`).
