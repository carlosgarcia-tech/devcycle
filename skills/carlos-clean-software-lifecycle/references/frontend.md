# Reglas de Frontend

Aplican a interfaces web (y por analogía a apps híbridas/móviles basadas en web). Complementan los principios generales de `SKILL.md`. Recuerda: **todo lo que llega al navegador es visible y manipulable por el usuario**; el frontend mejora la experiencia, nunca es la barrera de seguridad.

## Contenido
1. Arquitectura
2. Seguridad
3. Accesibilidad y calidad de UI
4. Pruebas (Playwright)
5. Checklist final

---

## 1. Arquitectura

- **Componentes pequeños con una responsabilidad**: separa componentes de presentación (reciben props y pintan) de contenedores (obtienen datos, manejan estado).
- La lógica no trivial vive en funciones/hooks/servicios reutilizables y testeables, no dentro del JSX/plantilla.
- Capa de acceso a API única (cliente HTTP centralizado) que gestiona base URL, cabeceras, errores y reintentos; los componentes no hacen `fetch` sueltos.
- Estado: lo mínimo posible y en el lugar más cercano a su uso; estado global solo cuando varias partes lo comparten de verdad. Datos derivados se calculan, no se duplican.
- Estructura por funcionalidad (`features/auth`, `features/cart`) en lugar de por tipo de archivo cuando el proyecto crece.
- Estilos con un sistema coherente (tokens de diseño/variables CSS, módulos, utilidades); sin estilos inline repetidos ni magia de números.
- Tipado estricto (TypeScript) y props documentadas (TSDoc/JSDoc).
- Manejo explícito de los tres estados de cada vista asíncrona: **cargando, error, vacío** (además del éxito).

## 2. Seguridad

### XSS (la amenaza principal)
- **Nunca insertar HTML con datos externos sin sanitizar.** Prohibido `innerHTML`, `outerHTML`, `document.write`, `insertAdjacentHTML`, `dangerouslySetInnerHTML`, `v-html`, `[innerHTML]`, `{@html}` con contenido no confiable. Usa `textContent` o el escapado automático del framework.
- Si es imprescindible renderizar HTML de usuario (editor rico, markdown), pasarlo por un sanitizador mantenido (p. ej. DOMPurify) con lista blanca de etiquetas/atributos.
- Validar URLs antes de usarlas en `href`/`src`: permitir solo `http:`, `https:`, `mailto:` y similares; bloquear `javascript:` y `data:` no esperados. Añadir `rel="noopener noreferrer"` a enlaces con `target="_blank"`.
- Prohibido `eval`, `new Function`, `setTimeout("string")` y cargar scripts dinámicamente desde orígenes no controlados.
- Cuidado con el DOM-XSS: `location.hash`, `location.search`, `document.referrer` y `postMessage` son entradas no confiables.

### Almacenamiento y secretos
- **Nada secreto en el frontend**: claves de API privadas, credenciales, tokens de servicio o lógica de autorización sensible no pueden ir en el bundle ni en variables `VITE_*`/`NEXT_PUBLIC_*`/`REACT_APP_*` (se publican). Si una clave debe llamarse desde el cliente, usa una clave pública con restricciones o pasa por tu backend.
- Tokens de sesión preferiblemente en cookies `HttpOnly; Secure; SameSite`. Evita `localStorage`/`sessionStorage` para tokens de autenticación: cualquier XSS los roba.
- No guardar datos personales sensibles en almacenamiento del navegador sin necesidad.
- Limpiar el estado y el almacenamiento sensible al cerrar sesión.

### Comunicación con el backend
- Solo HTTPS. Sin mezclar contenido http en páginas https.
- Con cookies de sesión: enviar token CSRF o apoyarse en `SameSite`, y usar `credentials` solo hacia orígenes propios.
- Manejar 401/403 redirigiendo o limpiando sesión; **nunca asumir que ocultar un botón protege una acción**: el backend debe rechazarla igualmente.
- No exponer detalles internos en mensajes de error mostrados al usuario.

### Cabeceras y políticas (coordinar con el despliegue)
- **Content-Security-Policy** estricta: sin `unsafe-inline`/`unsafe-eval` si es posible; orígenes de script/estilo/imagen/conexión en lista blanca; usar nonces o hashes cuando haga falta.
- `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `Permissions-Policy`, y `frame-ancestors`/`X-Frame-Options` contra clickjacking.

### Recursos de terceros
- Scripts externos (CDN, analítica, widgets): preferir dependencia vendorizada con lockfile; si se carga desde CDN, usar **Subresource Integrity** (`integrity` + `crossorigin`) con versión fija.
- Cada script de tercero tiene acceso total a la página: añadir solo los imprescindibles.
- Iframes de terceros con `sandbox` y permisos mínimos.

### Formularios y datos del usuario
- La validación en cliente es solo UX; repetirla siempre en el servidor.
- `autocomplete` correcto en campos de credenciales; `type="password"`; sin desactivar el pegado.
- Subida de archivos: restringir tipo y tamaño en cliente como ayuda, y no confiar en ello.
- No incluir datos sensibles en URLs (query string): quedan en historial, logs y `Referer`.

### Build y publicación
- Sin source maps con código sensible en producción si no son necesarios.
- Sin `console.log` de datos sensibles; eliminar logs de depuración en el build.
- Variables de entorno revisadas: ninguna con valor secreto en el bundle (`grep` del build para claves conocidas).

## 3. Accesibilidad y calidad de UI

La accesibilidad es parte de la calidad, y además mejora la testeabilidad.
- HTML semántico (`button`, `nav`, `main`, `label`) antes que `div` con eventos.
- Todo interactivo operable con teclado y con foco visible; orden de tabulación lógico.
- `alt` en imágenes informativas, `label` asociado a cada campo, contraste suficiente (WCAG AA), `aria-*` solo cuando el HTML nativo no basta.
- Diseño responsive; probar en móvil y escritorio.
- Rendimiento: imágenes optimizadas, carga diferida de rutas/componentes pesados, sin re-renderizados innecesarios.

## 4. Pruebas (Playwright)

Todo cambio web que afecte a la interfaz se verifica con Playwright, además de las pruebas unitarias.
- Cubrir los **flujos de usuario** afectados (registro, login, compra, formulario...), no solo componentes aislados.
- Selectores por rol/etiqueta/texto accesible (`getByRole`, `getByLabel`), no por clases CSS frágiles; `data-testid` solo cuando no hay alternativa.
- Probar estados: cargando, error de red, vacío, éxito y validación fallida.
- Probar **seguridad en UI**: que un valor con `<script>`/HTML se muestra como texto y no se ejecuta; que una ruta protegida redirige sin sesión; que el logout limpia la sesión.
- Probar en al menos Chromium y, si el proyecto lo pide, Firefox/WebKit y viewport móvil.
- Pruebas deterministas: sin `waitForTimeout` arbitrarios (usa esperas por condición); aislar datos con mocks de red o un backend de prueba.
- Si el entorno no puede ejecutar navegadores, indícalo y entrega el comando exacto (`npx playwright test`) para que el usuario lo corra. No declares el cambio verificado sin ejecutarlo.

## 5. Checklist final de frontend

- [ ] Ningún `innerHTML`/`dangerouslySetInnerHTML`/`v-html` con datos no sanitizados.
- [ ] Sin secretos ni claves privadas en el código ni en variables públicas del build.
- [ ] Tokens de sesión fuera de `localStorage` (cookies `HttpOnly` cuando sea posible).
- [ ] URLs dinámicas validadas; enlaces externos con `rel="noopener noreferrer"`.
- [ ] Scripts de terceros mínimos y con SRI/versión fija.
- [ ] Estados de carga, error y vacío manejados.
- [ ] Accesibilidad básica (teclado, labels, contraste).
- [ ] Playwright pasa en los flujos afectados, incluidos casos negativos.
- [ ] Auditoría de dependencias ejecutada (`dependency-audit.md`).
