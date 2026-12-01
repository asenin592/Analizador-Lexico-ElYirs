# Reglas léxicas de ELYirs-Py

Especificación formal de las reglas léxicas del lenguaje **ELYirs-Py**  
Extensión de archivo: `.elypy`  
Proyecto: Analizador Léxico para un Lenguaje Personalizado  
Materia: Programación de Sistemas de Base 1 — Grupo K

## Sobre este archivo

La especificación del proyecto permite construir el analizador léxico con una
herramienta generadora (ANTLR, Flex) **o con una implementación manual**, y pide en ese
caso «reglas léxicas equivalentes según la herramienta elegida». El equipo eligió la
implementación manual: un autómata finito determinista escrito a mano en
`src/Scanner.py`. Este archivo es esa especificación equivalente.

No es un archivo generador: nada se compila a partir de él. Describe, regla por regla,
lo que `src/Scanner.py` reconoce. Los patrones están escritos como expresiones regulares
en notación POSIX extendida, más las clases Unicode `\p{L}` y `\p{N}` para los
identificadores (sección 5), y se comprobaron contra la salida real del analizador
(ver la última sección).

## Convenciones

| Marca    | Significado                                                                          |
|----------|--------------------------------------------------------------------------------------|
| `[CORE]` | Pertenece al subconjunto ELYirs-Py: el lexer lo reconoce y el lenguaje lo admite.    |
| `[EXT]`  | El lexer lo reconoce para poder dar un mensaje claro, pero el lenguaje no lo admite. |
| `[ERR]`  | Regla de error: produce un token de error con su línea y columna.                    |

**Coincidencia más larga.** El analizador avanza mientras pueda. Por eso `//=` es un solo
token y no `//` seguido de `=`, y por eso los operadores se prueban de tres caracteres a uno.

**Palabras reservadas frente a identificadores.** `while` y `whilex` recorren el mismo
camino del autómata. Al terminar se consulta la tabla de palabras reservadas: `while` está
en ella, `whilex` no. Así no hay ambigüedad.

## 1. Palabras reservadas

Son 37 en total. El analizador las lee con la regla de `IDENTIFIER` y después las busca en
la tabla `PALABRAS_RESERVADAS` de `src/TokenTypes.py`.

### 1.1 Soportadas por el lenguaje

| Lexema     | Token      | Uso en ELYirs-Py                                 |
|------------|------------|--------------------------------------------------|
| `def`      | `DEF`      | Define una función                               |
| `return`   | `RETURN`   | Devuelve un valor desde una función              |
| `if`       | `IF`       | Inicia una decisión                              |
| `elif`     | `ELIF`     | Rama intermedia de una decisión                  |
| `else`     | `ELSE`     | Rama final de una decisión                       |
| `while`    | `WHILE`    | Repite mientras se cumpla una condición          |
| `for`      | `FOR`      | Repite sobre range(...)                          |
| `in`       | `IN`       | Separa la variable del rango; solo dentro de for |
| `break`    | `BREAK`    | Sale del ciclo                                   |
| `continue` | `CONTINUE` | Salta a la siguiente vuelta                      |
| `pass`     | `PASS`     | Instrucción vacía                                |
| `and`      | `AND`      | Y lógico (cortocircuito)                         |
| `or`       | `OR`       | O lógico (cortocircuito)                         |
| `not`      | `NOT`      | Negación lógica                                  |

### 1.2 Reconocidas pero no soportadas  `[EXT]`

El analizador les asigna su token y una fase posterior responde: «línea N: 'X' no está
soportado en ELYirs-Py».

`lambda`, `yield`, `match`, `case`, `is`, `import`, `from`, `as`, `class`, `global`, `nonlocal`, `del`, `try`, `except`, `finally`, `raise`, `assert`, `with`, `async`, `await`

## 2. Constantes

| Lexema  | Token   | Valor en ensamblador |          |
|---------|---------|----------------------|----------|
| `True`  | `TRUE`  | `1` (DWORD)          | `[CORE]` |
| `False` | `FALSE` | `0` (DWORD)          | `[CORE]` |
| `None`  | `NONE`  | —                    | `[EXT]`  |

## 3. Funciones integradas

En Python son identificadores. ELYirs-Py les da un token propio porque cada una necesita
una traducción distinta a ensamblador.

| Lexema  | Token           | Traducción prevista                 |          |
|---------|-----------------|-------------------------------------|----------|
| `print` | `BUILTIN_PRINT` | `WriteInt` / `WriteString` + `Crlf` | `[CORE]` |
| `input` | `BUILTIN_INPUT` | Solo dentro de `int(...)`           | `[CORE]` |
| `int`   | `BUILTIN_INT`   | `int(input())` → `ReadInt`          | `[CORE]` |
| `range` | `BUILTIN_RANGE` | Límites del ciclo `for`             | `[CORE]` |

Las otras 44 se reconocen pero no se admiten  `[EXT]`:

`abs`, `all`, `any`, `bin`, `bool`, `bytes`, `chr`, `complex`, `dict`, `divmod`, `enumerate`, `filter`, `float`, `format`, `frozenset`, `getattr`, `hasattr`, `hex`, `id`, `isinstance`, `iter`, `len`, `list`, `map`, `max`, `min`, `next`, `object`, `oct`, `open`, `ord`, `pow`, `repr`, `reversed`, `round`, `set`, `setattr`, `sorted`, `str`, `sum`, `super`, `tuple`, `type`, `zip`

## 4. Excepciones y módulos integrados  `[EXT]`

El analizador reconoce 23 excepciones y 12 módulos, para poder avisar que
ELYirs-Py no soporta `import` ni el manejo de excepciones.

**Excepciones:** `ArithmeticError`, `AssertionError`, `AttributeError`, `EOFError`, `Exception`, `FileNotFoundError`, `ImportError`, `IndexError`, `KeyError`, `KeyboardInterrupt`, `MemoryError`, `NameError`, `NotImplementedError`, `OSError`, `OverflowError`, `PermissionError`, `RecursionError`, `RuntimeError`, `StopIteration`, `TypeError`, `UnicodeDecodeError`, `ValueError`, `ZeroDivisionError`

**Módulos:** `csv`, `datetime`, `math`, `matplotlib`, `numpy`, `openpyxl`, `os`, `pandas`, `random`, `statistics`, `sys`, `time`

## 5. Identificadores

```
IDENTIFIER   ::=  [\p{L}_][\p{L}\p{N}_]*                          [CORE]
DUNDER_NAME  ::=  __[\p{L}\p{N}_]+__                              [EXT]
```

`\p{L}` es cualquier letra Unicode, incluidas la `ñ` y las vocales acentuadas; `\p{N}` es
cualquier carácter numérico. Así lo implementa `src/Scanner.py`, que usa `isalpha()` e `isalnum()` de
Python.

- Empiezan con una letra o guion bajo; siguen con letras, dígitos o guiones bajos.
- Distinguen mayúsculas de minúsculas: `Total` y `total` son nombres distintos.
- Admiten letras no ASCII: `año`, `canción` y `Ñandú` son identificadores válidos, igual
  que `anio`. Las etiquetas de MASM no admiten acentos, así que la fase de generación de
  código deberá renombrar estos identificadores o rechazarlos con un error semántico.
- No pueden ser una palabra reservada ni el nombre de una función integrada.

| Válidos                                | Inválidos                                                                       |
|----------------------------------------|---------------------------------------------------------------------------------|
| `total`, `suma_2`, `_aux`, `x1`, `año` | `2dato` y `2año` (`INVALID_IDENTIFIER`), `for` (reservada), `print` (integrada) |

## 6. Literales numéricos

| Token            | Patrón                             | Ejemplos           |          |
|------------------|------------------------------------|--------------------|----------|
| `INTEGER`        | `0 \| [1-9](_?[0-9])*`             | `0`, `40`, `1_000` | `[CORE]` |
| `HEX_INTEGER`    | `0[xX][0-9a-fA-F](_?[0-9a-fA-F])*` | `0xFF`, `0X1f`     | `[CORE]` |
| `BINARY_INTEGER` | `0[bB][01](_?[01])*`               | `0b1010`           | `[CORE]` |
| `OCTAL_INTEGER`  | `0[oO][0-7](_?[0-7])*`             | `0o17`             | `[EXT]`  |
| `FLOAT`          | `DIGITS \. DIGITS? \| \. DIGITS`   | `15.50`, `.5`      | `[EXT]`  |
| `SCIENTIFIC`     | `(DIGITS\|FLOAT)[eE][+-]?DIGITS`   | `1e10`, `2.5E-3`   | `[EXT]`  |
| `IMAGINARY`      | `(DIGITS\|FLOAT\|SCIENTIFIC)[jJ]`  | `3j`               | `[EXT]`  |

```
DIGITS    ::=  [0-9](_?[0-9])*
HEXDIGIT  ::=  [0-9a-fA-F]
```

- El guion bajo separa grupos de dígitos: `1_000` vale 1000.
- El signo negativo no forma parte del literal: `-5` son dos tokens, `MINUS` e `INTEGER`.
- Rango de los enteros: −2 147 483 648 a 2 147 483 647 (32 bits con signo).

## 7. Literales de cadena

| Token             | Patrón                                                  |          |
|-------------------|---------------------------------------------------------|----------|
| `STRING`          | `"(ESCAPE\|[^"\\\n])*"` o lo mismo con comilla simple   | `[CORE]` |
| `TRIPLE_STRING`   | `""" ... """` o `''' ... '''`                           | `[EXT]`  |
| `RAW_STRING`      | `[rR] STRING`                                           | `[EXT]`  |
| `BYTES`           | `[bB] STRING`                                           | `[EXT]`  |
| `RAW_BYTES`       | `([rR][bB]\|[bB][rR]) STRING`                           | `[EXT]`  |
| `F_STRING_START`  | `[fF][rR]?(" \| ')`                                     | `[EXT]`  |
| `F_STRING_MIDDLE` | contenido literal, con las expresiones `{...}` tal cual | `[EXT]`  |
| `F_STRING_END`    | `" \| '`                                                | `[EXT]`  |

```
ESCAPE  ::=  \\ ['"\\abfnrtv0xNuU]
```

En ELYirs-Py las cadenas solo se admiten como argumento de `print`.

## 8. Operadores

Se prueban de tres caracteres a uno, para respetar la coincidencia más larga.

### 8.1 Tres caracteres

| Lexema | Token                 | Significado              | Equivalente x86 |          |
|--------|-----------------------|--------------------------|-----------------|----------|
| `**=`  | `POWER_ASSIGN`        | Potencia y asigna        | —               | `[EXT]`  |
| `//=`  | `FLOOR_DIVIDE_ASSIGN` | División entera y asigna | IDIV            | `[CORE]` |
| `<<=`  | `LEFT_SHIFT_ASSIGN`   | Desplaza y asigna        | —               | `[EXT]`  |
| `>>=`  | `RIGHT_SHIFT_ASSIGN`  | Desplaza y asigna        | —               | `[EXT]`  |
| `...`  | `ELLIPSIS`            | Elipsis                  | —               | `[EXT]`  |

### 8.2 Dos caracteres

| Lexema | Token             | Significado                         | Equivalente x86              |          |
|--------|-------------------|-------------------------------------|------------------------------|----------|
| `**`   | `POWER`           | Potencia                            | —                            | `[EXT]`  |
| `//`   | `FLOOR_DIVIDE`    | División entera                     | CDQ + IDIV (cociente en EAX) | `[CORE]` |
| `==`   | `EQUAL`           | Igual que                           | CMP + JE                     | `[CORE]` |
| `!=`   | `NOT_EQUAL`       | Distinto de                         | CMP + JNE                    | `[CORE]` |
| `<=`   | `LESS_EQUAL`      | Menor o igual                       | CMP + JLE                    | `[CORE]` |
| `>=`   | `GREATER_EQUAL`   | Mayor o igual                       | CMP + JGE                    | `[CORE]` |
| `<<`   | `LEFT_SHIFT`      | Desplazamiento a la izquierda       | —                            | `[EXT]`  |
| `>>`   | `RIGHT_SHIFT`     | Desplazamiento a la derecha         | —                            | `[EXT]`  |
| `+=`   | `PLUS_ASSIGN`     | Suma y asigna                       | ADD                          | `[CORE]` |
| `-=`   | `MINUS_ASSIGN`    | Resta y asigna                      | SUB                          | `[CORE]` |
| `*=`   | `MULTIPLY_ASSIGN` | Multiplica y asigna                 | IMUL                         | `[CORE]` |
| `/=`   | `DIVIDE_ASSIGN`   | Divide y asigna                     | —                            | `[EXT]`  |
| `%=`   | `MODULO_ASSIGN`   | Residuo y asigna                    | IDIV                         | `[CORE]` |
| `&=`   | `BIT_AND_ASSIGN`  | Y de bits y asigna                  | —                            | `[EXT]`  |
| `\|=`  | `BIT_OR_ASSIGN`   | O de bits y asigna                  | —                            | `[EXT]`  |
| `^=`   | `BIT_XOR_ASSIGN`  | XOR de bits y asigna                | —                            | `[EXT]`  |
| `@=`   | `MATMUL_ASSIGN`   | Multiplicación de matrices y asigna | —                            | `[EXT]`  |
| `:=`   | `WALRUS`          | Asignación en expresión (morsa)     | —                            | `[EXT]`  |
| `->`   | `ARROW`           | Anotación de retorno                | —                            | `[EXT]`  |

### 8.3 Un carácter

| Lexema | Token          | Significado      | Equivalente x86             |          |
|--------|----------------|------------------|-----------------------------|----------|
| `+`    | `PLUS`         | Suma             | ADD                         | `[CORE]` |
| `-`    | `MINUS`        | Resta o negativo | SUB / NEG                   | `[CORE]` |
| `*`    | `MULTIPLY`     | Multiplicación   | IMUL                        | `[CORE]` |
| `/`    | `DIVIDE`       | División real    | —                           | `[EXT]`  |
| `%`    | `MODULO`       | Residuo          | CDQ + IDIV (residuo en EDX) | `[CORE]` |
| `<`    | `LESS_THAN`    | Menor que        | CMP + JL                    | `[CORE]` |
| `>`    | `GREATER_THAN` | Mayor que        | CMP + JG                    | `[CORE]` |
| `=`    | `ASSIGN`       | Asignación       | MOV                         | `[CORE]` |
| `&`    | `BIT_AND`      | Y de bits        | —                           | `[EXT]`  |
| `\|`   | `BIT_OR`       | O de bits        | —                           | `[EXT]`  |
| `^`    | `BIT_XOR`      | XOR de bits      | —                           | `[EXT]`  |
| `~`    | `BIT_NOT`      | NOT de bits      | —                           | `[EXT]`  |

Los operadores lógicos `and`, `or` y `not` son palabras reservadas (sección 1), no símbolos.
Se traducen con saltos condicionales, con evaluación en cortocircuito.

## 9. Agrupación y puntuación

| Lexema | Token               | Función                           |          |
|--------|---------------------|-----------------------------------|----------|
| `(`    | `LPAREN`            | Abre agrupación                   | `[CORE]` |
| `)`    | `RPAREN`            | Cierra agrupación                 | `[CORE]` |
| `[`    | `LBRACKET`          | Abre índice                       | `[EXT]`  |
| `]`    | `RBRACKET`          | Cierra índice                     | `[EXT]`  |
| `{`    | `LBRACE`            | Abre llave                        | `[EXT]`  |
| `}`    | `RBRACE`            | Cierra llave                      | `[EXT]`  |
| `,`    | `COMMA`             | Separa elementos                  | `[CORE]` |
| `.`    | `DOT`               | Acceso a miembro                  | `[EXT]`  |
| `:`    | `COLON`             | Cierra el encabezado de un bloque | `[CORE]` |
| `;`    | `SEMICOLON`         | Separa instrucciones              | `[EXT]`  |
| `@`    | `AT`                | Decorador                         | `[EXT]`  |
| `\`    | `LINE_CONTINUATION` | Continuación de línea             | `[EXT]`  |

## 10. Estructura del código

Estas reglas dependen del contexto y no se pueden expresar solo con expresiones regulares:
el analizador lleva una pila de niveles de sangría y una pila de agrupadores abiertos.

| Token               | Regla                                                                       |          |
|---------------------|-----------------------------------------------------------------------------|----------|
| `COMMENT`           | `#[^\n]*` — se reconoce y se descarta                                       | `[CORE]` |
| `NEWLINE`           | Salto de línea **con la pila de agrupadores vacía**: termina la instrucción | `[CORE]` |
| `NL`                | Salto de línea **con un `(` abierto**: no termina la instrucción            | `[CORE]` |
| `INDENT`            | Abre un bloque (equivale a `{` en C)                                        | `[CORE]` |
| `DEDENT`            | Cierra un bloque (equivale a `}` en C)                                      | `[CORE]` |
| `LINE_CONTINUATION` | `\` al final de la línea: la instrucción sigue abajo                        | `[EXT]`  |
| `EOF`               | Último token del archivo                                                    | `[CORE]` |

Los espacios y tabuladores dentro de una línea se descartan.

### 10.1 Algoritmo de la sangría

La pila empieza en `[0]`. Al comenzar cada línea lógica se cuentan los espacios iniciales;
un tabulador avanza hasta el siguiente múltiplo de 8. Después se compara con el tope:

- **Más espacios que el tope:** se apila el nuevo nivel y se emite un `INDENT`.
- **Menos espacios:** se desapila, emitiendo un `DEDENT` por cada nivel, hasta igualar.
- **No coincide con ningún nivel de la pila:** se emite `INVALID_INDENTATION`.

Las líneas en blanco y las que solo llevan comentario no afectan la pila. Al terminar el
archivo se emite un `DEDENT` por cada nivel que siga abierto.

## 11. Reglas de error  `[ERR]`

El analizador no se detiene en el primer error: emite un token de error con su línea y
columna y sigue leyendo, de modo que una sola corrida reporta todos los problemas del
archivo. `src/ErrorHandler.py` traduce cada token al mensaje que ve el usuario.

| Token                        | Patrón o condición                                     | Ejemplo               | Mensaje                                                       |
|------------------------------|--------------------------------------------------------|-----------------------|---------------------------------------------------------------|
| `INVALID_CHARACTER`          | Carácter fuera del alfabeto del lenguaje               | `x = 5 $`             | Carácter no válido o no reconocido                            |
| `INVALID_IDENTIFIER`         | `[0-9][\p{L}\p{N}_]*[\p{L}_][\p{L}\p{N}_]*`            | `2dato = 1`           | Identificador inválido (posiblemente comienza con números)    |
| `LEADING_ZERO_NUMBER`        | `0(_?[0-9])+`                                          | `x = 007`             | Los números enteros no pueden tener ceros a la izquierda      |
| `INVALID_UNDERSCORE_NUMBER`  | `[0-9][0-9_]*(__\|_)[0-9_]*`                           | `x = 1__000`          | Uso inválido de guiones bajos en el número                    |
| `INVALID_NUMBER`             | Dos puntos decimales, o base sin dígitos válidos       | `12.3.4`, `0xZZ`      | Formato numérico inválido                                     |
| `UNTERMINATED_STRING`        | Comilla de apertura y fin de línea sin cierre          | `print("hola)`        | Cadena de texto sin comilla de cierre                         |
| `UNTERMINATED_TRIPLE_STRING` | `"""` sin cerrar al terminar el archivo                | `"""nota`             | Cadena de texto multilínea sin cerrar                         |
| `INVALID_ESCAPE`             | `\` seguida de una letra que no es escape válido       | `"\q"`                | Secuencia de escape inválida en la cadena                     |
| `INVALID_INDENTATION`        | La sangría no coincide con ningún nivel abierto        | sangría de 3 espacios | La indentación no coincide con ningún nivel de bloque abierto |
| `MIXED_TABS_SPACES`          | Tabuladores y espacios en la misma sangría             | —                     | Uso mixto de tabuladores y espacios en la indentación         |
| `UNMATCHED_BRACKET`          | `)`, `]` o `}` sin apertura pendiente                  | `x = 1 + 2)`          | Símbolo de cierre sin su pareja de apertura                   |
| `UNCLOSED_BRACKET`           | `(`, `[` o `{` sin cerrar al llegar al fin del archivo | `x = (1 + 2`          | Símbolo de agrupación sin cerrar al finalizar el archivo      |
| `UNKNOWN`                    | No encaja en ninguna regla anterior                    | —                     | Componente léxico desconocido                                 |

Cada error se reporta con su línea, su columna, el lexema problemático y un apuntador:

```
2. [Léxico] Línea 6, Columna 9: Carácter no válido o no reconocido.
   Lexema problemático: '$'
    w = 007 $
            ^
```

## 12. Diferencias respecto a los ejemplos de la especificación

Dos casos del documento de especificación se resuelven distinto en ELYirs-Py, por decisión
de diseño y no por omisión:

- **`#` no es un símbolo desconocido.** La especificación lo pone como ejemplo de símbolo no
  reconocido. En ELYirs-Py abre un comentario de línea, porque el lenguaje es un subconjunto
  de Python.
- **`@var` no es un identificador inválido.** Se tokeniza como `AT` seguido de `IDENTIFIER`,
  porque `@` es un símbolo válido del lenguaje base. Una fase posterior rechaza el decorador.

## 13. Verificación

Los patrones de este documento no se escribieron a mano sobre el código: se comprobaron
contra la salida real de `src/Scanner.py`.

- Las reglas de las secciones 1 a 9 se aplicaron como expresiones regulares, con coincidencia
  más larga, sobre los dos programas de `tests/valid/`. Las 69 líneas de código producen la
  misma secuencia de tokens que el analizador.
- Los patrones de error de la sección 11 se contrastaron con los 12 tokens de error que el
  analizador produce en los dos programas de `tests/invalid/`. Los nueve que tienen patrón
  regular coinciden; los tres restantes (`UNTERMINATED_STRING`, `UNMATCHED_BRACKET`,
  `UNCLOSED_BRACKET`) son contextuales y se verificaron por su condición.

Para repetir la comprobación:

```
python src/main_lexer.py tests/valid/programa1.elypy
python src/main_lexer.py tests/valid/programa2.elypy
python src/main_lexer.py tests/invalid/errores1.elypy
python src/main_lexer.py tests/invalid/errores2.elypy
```
~~~~