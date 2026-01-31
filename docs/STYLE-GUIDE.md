# Red-Serial - Guía de Estilo

## 1. Nomenclatura

### 1.1 Formato General

| Estilo | Uso | Ejemplo |
|--------|-----|---------|
| `kebab-case` | ✅ Todo en Red/Rebol | `open-serial`, `read-line` |
| `camelCase` | ❌ No usar | ~~`openSerial`~~ |
| `snake_case` | ❌ No usar | ~~`open_serial`~~ |
| `PascalCase` | ❌ No usar | ~~`OpenSerial`~~ |

### 1.2 Funciones

```red
;-- Verbo primero, descriptivo
open-serial
close-serial
read-line-serial
write-serial

;-- NO:
serial-open      ;-- sustantivo primero
serialRead       ;-- camelCase
```

### 1.3 Funciones Internas (Convención Red `_`)

Usar prefijo `_` para indicar funciones internas, raw o de bajo nivel:

```red
;-- Pública (el usuario la usa)
get-cts: function [port [object!] return: [logic!]][...]

;-- Interna/raw (no llamar directamente)
_serial-get-cts: routine [handle [integer!] return: [logic!]][...]
```

**¿Por qué `_`?**
- Es convención establecida en Red para elementos privados
- Indica "versión raw/interna/privada"
- Se reconoce fácilmente como "no usar directamente"
- Consistente con otras bibliotecas Red

### 1.4 Variables

```red
;-- kebab-case, nombres descriptivos
port-handle
read-timeout
bytes-available
open?            ;-- ? para predicados (devuelven logic!)

;-- Campos privados en objetos: prefijo _
_handle          ;-- campo interno, no usar directamente

;-- NO:
portHandle       ;-- camelCase
```

### 1.5 Constantes

```red
;-- kebab-case (Red no distingue constantes)
parity-none:  0
parity-odd:   1
stopbits-1:   1
flow-rtscts:  2
```

### 1.6 Tipos en Red/System

```red
;-- Estructuras: sufijo !
serial-port!
termios!

;-- Enumeraciones: sufijo !
baudrate!
parity!
serial-error!
```

## 2. Uso de Context

### 2.1 Cuándo usar `context`

```red
;-- ✅ Agrupar datos relacionados (como objeto/namespace)
serial-port-proto: context [
    device: none
    baudrate: 9600
    open?: false
]

;-- ✅ Agrupar funciones helper relacionadas
string-utils: context [
    trim-cr: function [s][...]
    to-crlf: function [s][...]
]

;-- ✅ Crear "módulos" o namespaces
serial-errors: context [
    none: 0
    invalid-port: 1
    permission: 2
]
```

### 2.2 Cuándo NO usar `context`

```red
;-- ❌ Las routines NO pueden estar dentro de context
;-- (limitación de Red, no compila)

;-- ESTO NO FUNCIONA:
internal: context [
    read*: routine [...][...]   ;-- ERROR
]

;-- ESTO SÍ FUNCIONA:
serial-read*: routine [...][...]   ;-- routine en namespace global
```

### 2.3 Patrón para routines internas

Dado que las routines deben estar en el namespace global, usamos prefijo `_`:

```red
;-- Routines internas (namespace global, prefijo _)
_serial-open: routine [handle [integer!] device [string!] return: [integer!]][...]
_serial-read: routine [handle [integer!] size [integer!] return: [string!]][...]
_serial-close: routine [handle [integer!] return: [integer!]][...]

;-- Funciones públicas (llaman a las routines _)
open-serial: function [device [string!]][
    handle: _serial-new
    _serial-open handle device
    ;-- ...
]
```

## 3. Estructura de Archivos

### 3.1 Cabecera Red

```red
Red [
    Title:   "Nombre descriptivo"
    Author:  "Nombre"
    File:    %nombre-archivo.red
    License: "BSD-3-Clause"
    Purpose: {
        Descripción multilínea
        del propósito del archivo.
    }
]
```

### 3.2 Secciones con Separadores

```red
;-- ============================================================================
;-- Nombre de Sección
;-- ============================================================================
```

### 3.3 Orden de Contenido

1. Cabecera Red `[...]`
2. Includes/Imports
3. Constantes
4. Routines internas (`_prefijo`)
5. Estructuras/Prototipos
6. Funciones públicas

## 4. Comentarios

```red
;-- Comentario de una línea (dos guiones, espacio)

;-- Comentario
;-- multilínea con
;-- varios guiones

comment {
    Bloque de comentario largo
    para documentación extensa
    o código deshabilitado temporalmente
}
```

## 5. Indentación

- **4 espacios** (no tabs)
- Alinear bloques de especificación

```red
open-serial: function [
    "Abre un puerto serie"
    device  [file! string!]  "Ruta del dispositivo"
    /config                  "Configurar puerto"
        baud [integer!]      "Baudrate"
        bits [integer!]      "Data bits"
    return: [object! none!]
][
    ;-- cuerpo indentado 4 espacios
    port: make serial-port-proto [
        device: dev
        baudrate: baud
    ]
    port
]
```

## 6. Resumen Rápido

| Elemento | Convención | Ejemplo |
|----------|------------|---------|
| Función pública | `kebab-case` | `open-serial` |
| Función interna/routine | `_nombre` | `_serial-open` |
| Variable | `kebab-case` | `port-handle` |
| Campo privado | `_nombre` | `_handle` |
| Predicado | `nombre?` | `open?` |
| Constante | `kebab-case` | `parity-none` |
| Tipo Red/System | `nombre!` | `serial-port!` |
| Context | Para agrupar datos/funciones (no routines) | `serial-port-proto: context [...]` |

---

*Basado en convenciones de Red y prácticas de la comunidad.*
