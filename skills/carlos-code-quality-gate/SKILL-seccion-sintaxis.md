## Revisión de sintaxis (obligatoria antes de commit)

Antes de cada commit y de abrir un PR, ejecuta:

```bash
bash scripts/check_syntax.sh .
```

El script detecta el lenguaje y corre el verificador correcto:

| Lenguaje | Qué corre |
|---|---|
| Rust | `cargo check --workspace --all-targets`, `cargo fmt --check`, `cargo clippy -D warnings` |
| JS/TS | `tsc --noEmit`, `eslint` |
| Python | `py_compile`, `ruff check` |
| Shell | `bash -n`, `shellcheck` |

### Reglas

1. **Si el script falla, el commit queda bloqueado.** No se commitea con errores de sintaxis, de compilación ni warnings de clippy.
2. **Corrige siempre el PRIMER error.** En Rust un solo error (un import faltante, una dependencia sin declarar, una firma que no coincide con el trait) hace que el editor subraye bloques enteros. Los demás se resuelven solos.
3. **Rust: nunca uses `cargo check` a secas como validación.** No compila `#[cfg(test)]`, así que los errores dentro de `mod tests` no aparecen. Usa siempre `--all-targets`, como hace el script.
4. **No silencies un error para que pase.** Prohibido `#[allow(...)]`, `// eslint-disable` o `# noqa` sin un comentario que explique por qué y sin que el usuario lo apruebe.
5. **Si falta una herramienta**, el script lo avisa. Dilo al usuario en vez de omitir la revisión.
6. **Cuando se corrige un error de sintaxis recurrente**, agrega una prueba o una regla de lint que lo prevenga.

### Salida

Reporta al usuario solo el resultado: qué pasos fallaron y el primer error. No pegues la salida completa.
