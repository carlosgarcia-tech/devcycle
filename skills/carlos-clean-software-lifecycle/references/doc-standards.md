# Estándares de documentación por lenguaje

Documenta: propósito, parámetros, retorno, errores y (opcional) ejemplo. Mantén el estilo que ya use el proyecto.

## JavaScript (JSDoc)
```js
/**
 * Calcula el total de una factura aplicando descuento e impuestos.
 *
 * @param {InvoiceItem[]} items - Líneas de la factura.
 * @param {number} discountRate - Descuento entre 0 y 1.
 * @returns {number} Total final redondeado a 2 decimales.
 * @throws {RangeError} Si `discountRate` está fuera de [0, 1].
 * @example
 * calculateInvoiceTotal([{ price: 100, qty: 2 }], 0.1); // 180
 */
function calculateInvoiceTotal(items, discountRate) { /* ... */ }
```

## TypeScript (TSDoc)
Los tipos ya están en la firma: no los repitas en `@param`.
```ts
/**
 * Busca un usuario por su correo.
 *
 * @param email - Correo normalizado en minúsculas.
 * @returns El usuario, o `undefined` si no existe.
 */
function findUserByEmail(email: string): User | undefined { /* ... */ }
```

## Python (Google style)
```python
def calculate_invoice_total(items: list[InvoiceItem], discount_rate: float) -> float:
    """Calcula el total de una factura aplicando descuento.

    Args:
        items: Líneas de la factura.
        discount_rate: Descuento entre 0 y 1.

    Returns:
        Total final redondeado a 2 decimales.

    Raises:
        ValueError: Si discount_rate está fuera de [0, 1].
    """
```

## Java / Kotlin
```java
/**
 * Calcula el total de una factura.
 *
 * @param items líneas de la factura
 * @param discountRate descuento entre 0 y 1
 * @return total final
 * @throws IllegalArgumentException si discountRate está fuera de rango
 */
```

## C#
```csharp
/// <summary>Calcula el total de una factura.</summary>
/// <param name="items">Líneas de la factura.</param>
/// <param name="discountRate">Descuento entre 0 y 1.</param>
/// <returns>Total final.</returns>
/// <exception cref="ArgumentOutOfRangeException">Si el descuento es inválido.</exception>
```

## Go (godoc)
El comentario empieza con el nombre de la función.
```go
// CalculateInvoiceTotal returns the final total after discount.
// It returns an error if discountRate is outside [0, 1].
func CalculateInvoiceTotal(items []Item, discountRate float64) (float64, error)
```

## Rust
```rust
/// Calcula el total de una factura.
///
/// # Arguments
/// * `items` - Líneas de la factura.
/// * `discount_rate` - Descuento entre 0 y 1.
///
/// # Errors
/// Devuelve `InvoiceError::InvalidDiscount` si está fuera de rango.
```

## PHP (PHPDoc) / Ruby (YARD)
```php
/**
 * @param InvoiceItem[] $items
 * @param float $discountRate
 * @return float
 * @throws InvalidArgumentException
 */
```
```ruby
# @param items [Array<InvoiceItem>] líneas de la factura
# @param discount_rate [Float] descuento entre 0 y 1
# @return [Float] total final
# @raise [ArgumentError] si el descuento es inválido
```
