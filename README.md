# ElYirs-py - Analizador léxico

Analizador léxico, escrito a mano en Python, nombrado como **ELYirs**: un subconjunto de Python que el
traductor ELYirs-py convertirá a ensamblador x86. Convierte archivos `.elypy` en una lista de tokens y
reporta cada error léxico con su línea y columna.

## Información del curso
- **Materia**: Programación de sistemas de base 1 - Grupo k
- **Institución**: Universidad autonoma de Tamaulipas
- **Semestre** : 2026 - 3 
- **Profesor**: Muñoz Quintero Dante Adolfo

## Integrantes del equipo

| nombre                             | matricula   |
|------------------------------------|-------------|
| Espinosa Vázquez Cristopher        | a2223390284 |
| Gonzalez Mercado Francisco Antonio | a2231330032 |
| Andrade Nieto Isaac Yireel         | a2193330125 |
| Hernández Flores Lluvia Rubí       | a2193330260 |

## Descripción del lenguaje

ELYirs sirve para escribir programas sencillos que leen números, hacen cálculos y muestran
resultados, con la sintaxis de Python. Conserva solo las construcciones que tienen una traducción.

- **Bloques por sangría:** una instrucción por línea; un bloque empieza después de `:` y se marca
  con 4 espacios.
- **Variables sin declaración:** se crean con la primera asignación (`total = 0`).
- **Números enteros:** decimales (`40`, `1_000`), hexadecimales (`0xFF`) y binarios (`0b1010`).
- **Operadores:** aritméticos (`+ - * // %`), de comparación (`== != < > <= >=`), lógicos
  (`and or not`) y de asignación compuesta (`+= -= *= //= %=`).
- **Control de flujo:** `if` / `elif` / `else`, `while`, `for i in range(...)`, `break`,
  `continue` y `pass`.
- **Funciones:** `def` y `return`.
- **Entrada y salida:** `int(input())` lee un entero y `print(...)` muestra un valor o una cadena.
- **Comentarios:** desde `#` hasta el final de la línea.

```python
def promedio(suma, cantidad):
    resultado = suma // cantidad
    return resultado

total = 0
cantidad = int(input())
while total < 100:
    total += cantidad
print(promedio(total, 2))
```

El analizador también reconoce el resto de los tokens de Python (listas, `import`, clases,
excepciones), para que una fase posterior avise que ELYirs-Py no los admite.

## Tokens reconocidos

El analizador léxico clasifica los elementos del código fuente en las siguientes categorías:

| Categoría                   | Descripción                                                               | Ejemplos / Tokens                                                                                                   |
|-----------------------------|---------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------|
| **Especiales y estructura** | Control de flujo del archivo, bloques de indentación y comentarios        | `INDENT`, `DEDENT`, `NEWLINE`, `COMMENT` (`#`), `EOF`                                                               |
| **Identificadores**         | Nombres de variables, funciones y atributos mágicos                       | `salario_bruto`, `__name__`, `__init__`                                                                             |
| **Literales numéricos**     | Enteros, flotantes, notación científica, bases numéricas e imaginarios    | `40`, `1_000`, `15.50`, `1e10`, `0xFF`, `0o17`, `0b1010`, `3j`                                                      |
| **Literales de cadena**     | Cadenas simples, multilínea, crudas (*raw*), bytes y *f-strings*          | `'Ana'`, `"""docstring"""`, `r"C:\ruta"`, `b"datos"`, `f"..."`                                                      |
| **Constantes**              | Valores booleanos y nulos integrados                                      | `True`, `False`, `None`                                                                                             |
| **Palabras reservadas**     | Estructuras de control, funciones, clases, excepciones y asincronía       | `def`, `return`, `if`, `elif`, `else`, `match`, `case`, `while`, `for`, `class`, `try`, `except`, `import`, `async` |
| **Operadores**              | Aritméticos, comparación, asignación, lógicos y manejo de bits            | `+`, `-`, `**`, `//`, `==`, `!=`, `+=`, `:=`, `and`, `or`, `not`, `&`, `<<`, `>>`                                   |
| **Agrupación y puntuación** | Delimitadores de bloques, colecciones y separadores sintácticos           | `( )`, `[ ]`, `{ }`, `,`, `.`, `:`, `;`, `->`, `@`, `...`                                                           |
| **Funciones integradas**    | Rutinas nativas (*built-ins*) reconocidas para traducción directa         | `print`, `input`, `len`, `range`, `int`, `str`, `list`, `dict`, `abs`, `sum`                                        |
| **Excepciones integradas**  | Errores estándar soportados para manejo de excepciones                    | `ValueError`, `TypeError`, `ZeroDivisionError`, `IndexError`, `FileNotFoundError`                                   |
| **Módulos soportados**      | Librerías estándar y científicas reconocidas por el traductor             | `math`, `random`, `sys`, `os`, `csv`, `datetime`, `numpy`, `pandas`, `matplotlib`                                   |
| **Errores léxicos**         | Detección de tokens mal formados, caracteres inválidos o sangría corrupta | `INVALID_CHARACTER`, `INVALID_NUMBER`, `UNTERMINATED_STRING`, `MIXED_TABS_SPACES`, `UNMATCHED_BRACKET`              |

En total son 204 tipos de token. Las reglas completas, con la expresión regular de cada uno y qué
parte admite el lenguaje, están en [`grammar/reglas-lexicas.md`](grammar/reglas-lexicas.md).

## Cómo ejecutar

**Requisitos previos**
- Python 3.10 o superior.
- No requiere librerías externas para ejecutar el análisis léxico, usa únicamente la biblioteca estándar de Python.

**Clonar el reposiotorio y entrar en la dirección del proyecto**

```bash
git clone <URL_DEL_REPOSITORIO>
cd <NOMBRE_DEL_REPOSITORIO>
```

**Ejecutar analizador léxico**

1. Ejecución por defecto
```bash
python Src/main_lexer.py
```

2. Analizar un archivo en especifico
```bash
python Src/main_lexer.py tests/Invalid/errores1.elypy
python Src/main_lexer.py tests/Valid/programa1.elypy
```

> **Nota**: Asegurate de ejecutarlo desde la raiz del proyecto

## Ejemplos de uso

> En main_lexer se encuentra una variable `EJEMPLO_POR_OMISION` la ruta para ejecutar los siguientes archivos de prueba.

Los archivos de prueba están en `Tests/`:

| Archivo                        | Tipo        | Resultado                                                                              |
|--------------------------------|-------------|----------------------------------------------------------------------------------------|
| `Tests/Valid/programa1.elypy`  | Válido      | 171 tokens, sin errores                                                                |
| `Tests/Valid/programa2.elypy`  | Válido      | 176 tokens, sin errores                                                                |
| `Tests/Invalid/errores1.elypy` | Con errores | 48 tokens, 5 errores: identificadores inválidos y símbolos desconocidos                |
| `Tests/Invalid/errores2.elypy` | Con errores | 47 tokens, 7 errores: números mal formados, cadena sin cerrar y agrupadores sin pareja |

```bash
python Src/main_lexer.py
```

> Por defecto, ya viene el programa1.elypy establecido para ejecutarse.

**Salida esperada de programa1.elypy**

```
LINEA COL  TIPO                  CATEGORIA           LEXEMA                        VALOR
----------------------------------------------------------------------------------------
1     1    COMMENT               ESPECIAL            # programa1.elypy - Bolet...  '# programa1.elypy - Boleta de calificaciones'
1     1    NL                    ESPECIAL            \n                            '\n'
2     1    COMMENT               ESPECIAL            # Ejercita: funciones, pa...  '# Ejercita: funciones, parametros, while, for, if/elif/else, += y entrada por teclado.'
2     1    NL                    ESPECIAL            \n                            '\n'
3     1    DEF                   PALABRA_RESERVADA   def                           'def'
3     5    IDENTIFIER            IDENTIFICADOR       promedio                      'promedio'
3     13   LPAREN                AGRUPACION          (                             '('
3     14   IDENTIFIER            IDENTIFICADOR       suma                          'suma'
3     18   COMMA                 PUNTUACION          ,                             ','
3     20   IDENTIFIER            IDENTIFICADOR       cantidad                      'cantidad'
3     28   RPAREN                AGRUPACION          )                             ')'
3     29   COLON                 PUNTUACION          :                             ':'
3     30   NEWLINE               ESPECIAL            \n                            '\n'
4     1    INDENT                ESPECIAL                                          4
4     5    IDENTIFIER            IDENTIFICADOR       resultado                     'resultado'
4     15   ASSIGN                OPERADOR_ASIGNACION =                             '='
4     17   IDENTIFIER            IDENTIFICADOR       suma                          'suma'
4     22   FLOOR_DIVIDE          OPERADOR_ARITMETICO //                            '//'
4     25   IDENTIFIER            IDENTIFICADOR       cantidad                      'cantidad'
4     33   NEWLINE               ESPECIAL            \n                            '\n'
5     5    RETURN                PALABRA_RESERVADA   return                        'return'
5     12   IDENTIFIER            IDENTIFICADOR       resultado                     'resultado'
5     21   NEWLINE               ESPECIAL            \n                            '\n'
6     1    NL                    ESPECIAL            \n                            '\n'
7     1    DEDENT                ESPECIAL            0                             0
7     1    DEF                   PALABRA_RESERVADA   def                           'def'
7     5    IDENTIFIER            IDENTIFICADOR       es_aprobatorio                'es_aprobatorio'
7     19   LPAREN                AGRUPACION          (                             '('
7     20   IDENTIFIER            IDENTIFICADOR       nota                          'nota'
7     24   RPAREN                AGRUPACION          )                             ')'
7     25   COLON                 PUNTUACION          :                             ':'
7     26   NEWLINE               ESPECIAL            \n                            '\n'
8     1    INDENT                ESPECIAL                                          4
8     5    RETURN                PALABRA_RESERVADA   return                        'return'
8     12   IDENTIFIER            IDENTIFICADOR       nota                          'nota'
8     17   GREATER_EQUAL         OPERADOR_COMPARACION>=                            '>='
8     20   INTEGER               NUMERO              70                            70
8     22   NEWLINE               ESPECIAL            \n                            '\n'
9     1    NL                    ESPECIAL            \n                            '\n'
10    1    DEDENT                ESPECIAL            0                             0
10    1    IDENTIFIER            IDENTIFICADOR       total                         'total'
10    7    ASSIGN                OPERADOR_ASIGNACION =                             '='
10    9    INTEGER               NUMERO              0                             0
10    10   NEWLINE               ESPECIAL            \n                            '\n'
11    1    IDENTIFIER            IDENTIFICADOR       cantidad                      'cantidad'
11    10   ASSIGN                OPERADOR_ASIGNACION =                             '='
11    12   BUILTIN_INT           FUNCION_INTEGRADA   int                           'int'
11    15   LPAREN                AGRUPACION          (                             '('
11    16   BUILTIN_INPUT         FUNCION_INTEGRADA   input                         'input'
11    21   LPAREN                AGRUPACION          (                             '('
11    22   RPAREN                AGRUPACION          )                             ')'
11    23   RPAREN                AGRUPACION          )                             ')'
11    24   NEWLINE               ESPECIAL            \n                            '\n'
12    1    IDENTIFIER            IDENTIFICADOR       contador                      'contador'
12    10   ASSIGN                OPERADOR_ASIGNACION =                             '='
12    12   INTEGER               NUMERO              0                             0
12    13   NEWLINE               ESPECIAL            \n                            '\n'
13    1    NL                    ESPECIAL            \n                            '\n'
14    1    WHILE                 PALABRA_RESERVADA   while                         'while'
14    7    IDENTIFIER            IDENTIFICADOR       contador                      'contador'
14    16   LESS_THAN             OPERADOR_COMPARACION<                             '<'
14    18   IDENTIFIER            IDENTIFICADOR       cantidad                      'cantidad'
14    26   COLON                 PUNTUACION          :                             ':'
14    27   NEWLINE               ESPECIAL            \n                            '\n'
15    1    INDENT                ESPECIAL                                          4
15    5    IDENTIFIER            IDENTIFICADOR       calificacion                  'calificacion'
15    18   ASSIGN                OPERADOR_ASIGNACION =                             '='
15    20   BUILTIN_INT           FUNCION_INTEGRADA   int                           'int'
15    23   LPAREN                AGRUPACION          (                             '('
15    24   BUILTIN_INPUT         FUNCION_INTEGRADA   input                         'input'
15    29   LPAREN                AGRUPACION          (                             '('
15    30   RPAREN                AGRUPACION          )                             ')'
15    31   RPAREN                AGRUPACION          )                             ')'
15    32   NEWLINE               ESPECIAL            \n                            '\n'
16    5    IDENTIFIER            IDENTIFICADOR       total                         'total'
16    11   PLUS_ASSIGN           OPERADOR_ASIGNACION +=                            '+='
16    14   IDENTIFIER            IDENTIFICADOR       calificacion                  'calificacion'
16    26   NEWLINE               ESPECIAL            \n                            '\n'
17    5    IDENTIFIER            IDENTIFICADOR       contador                      'contador'
17    14   PLUS_ASSIGN           OPERADOR_ASIGNACION +=                            '+='
17    17   INTEGER               NUMERO              1                             1
17    18   NEWLINE               ESPECIAL            \n                            '\n'
18    1    NL                    ESPECIAL            \n                            '\n'
19    1    DEDENT                ESPECIAL            0                             0
19    1    IF                    PALABRA_RESERVADA   if                            'if'
19    4    IDENTIFIER            IDENTIFICADOR       cantidad                      'cantidad'
19    13   GREATER_THAN          OPERADOR_COMPARACION>                             '>'
19    15   INTEGER               NUMERO              0                             0
19    16   COLON                 PUNTUACION          :                             ':'
19    17   NEWLINE               ESPECIAL            \n                            '\n'
20    1    INDENT                ESPECIAL                                          4
20    5    IDENTIFIER            IDENTIFICADOR       media                         'media'
20    11   ASSIGN                OPERADOR_ASIGNACION =                             '='
20    13   IDENTIFIER            IDENTIFICADOR       promedio                      'promedio'
20    21   LPAREN                AGRUPACION          (                             '('
20    22   IDENTIFIER            IDENTIFICADOR       total                         'total'
20    27   COMMA                 PUNTUACION          ,                             ','
20    29   IDENTIFIER            IDENTIFICADOR       cantidad                      'cantidad'
20    37   RPAREN                AGRUPACION          )                             ')'
20    38   NEWLINE               ESPECIAL            \n                            '\n'
21    5    BUILTIN_PRINT         FUNCION_INTEGRADA   print                         'print'
21    10   LPAREN                AGRUPACION          (                             '('
21    11   IDENTIFIER            IDENTIFICADOR       media                         'media'
21    16   RPAREN                AGRUPACION          )                             ')'
21    17   NEWLINE               ESPECIAL            \n                            '\n'
22    5    IF                    PALABRA_RESERVADA   if                            'if'
22    8    IDENTIFIER            IDENTIFICADOR       es_aprobatorio                'es_aprobatorio'
22    22   LPAREN                AGRUPACION          (                             '('
22    23   IDENTIFIER            IDENTIFICADOR       media                         'media'
22    28   RPAREN                AGRUPACION          )                             ')'
22    29   COLON                 PUNTUACION          :                             ':'
22    30   NEWLINE               ESPECIAL            \n                            '\n'
23    1    INDENT                ESPECIAL                                          8
23    9    BUILTIN_PRINT         FUNCION_INTEGRADA   print                         'print'
23    14   LPAREN                AGRUPACION          (                             '('
23    15   STRING                CADENA              "Aprobado"                    'Aprobado'
23    25   RPAREN                AGRUPACION          )                             ')'
23    26   NEWLINE               ESPECIAL            \n                            '\n'
24    5    DEDENT                ESPECIAL            4                             4
24    5    ELIF                  PALABRA_RESERVADA   elif                          'elif'
24    10   IDENTIFIER            IDENTIFICADOR       media                         'media'
24    16   GREATER_EQUAL         OPERADOR_COMPARACION>=                            '>='
24    19   INTEGER               NUMERO              60                            60
24    21   COLON                 PUNTUACION          :                             ':'
24    22   NEWLINE               ESPECIAL            \n                            '\n'
25    1    INDENT                ESPECIAL                                          8
25    9    BUILTIN_PRINT         FUNCION_INTEGRADA   print                         'print'
25    14   LPAREN                AGRUPACION          (                             '('
25    15   STRING                CADENA              "Extraordinario"              'Extraordinario'
25    31   RPAREN                AGRUPACION          )                             ')'
25    32   NEWLINE               ESPECIAL            \n                            '\n'
26    5    DEDENT                ESPECIAL            4                             4
26    5    ELSE                  PALABRA_RESERVADA   else                          'else'
26    9    COLON                 PUNTUACION          :                             ':'
26    10   NEWLINE               ESPECIAL            \n                            '\n'
27    1    INDENT                ESPECIAL                                          8
27    9    BUILTIN_PRINT         FUNCION_INTEGRADA   print                         'print'
27    14   LPAREN                AGRUPACION          (                             '('
27    15   STRING                CADENA              "Reprobado"                   'Reprobado'
27    26   RPAREN                AGRUPACION          )                             ')'
27    27   NEWLINE               ESPECIAL            \n                            '\n'
28    1    DEDENT                ESPECIAL            0                             0
28    1    DEDENT                ESPECIAL            0                             0
28    1    ELSE                  PALABRA_RESERVADA   else                          'else'
28    5    COLON                 PUNTUACION          :                             ':'
28    6    NEWLINE               ESPECIAL            \n                            '\n'
29    1    INDENT                ESPECIAL                                          4
29    5    BUILTIN_PRINT         FUNCION_INTEGRADA   print                         'print'
29    10   LPAREN                AGRUPACION          (                             '('
29    11   STRING                CADENA              "Sin datos"                   'Sin datos'
29    22   RPAREN                AGRUPACION          )                             ')'
29    23   NEWLINE               ESPECIAL            \n                            '\n'
30    1    NL                    ESPECIAL            \n                            '\n'
31    1    DEDENT                ESPECIAL            0                             0
31    1    FOR                   PALABRA_RESERVADA   for                           'for'
31    5    IDENTIFIER            IDENTIFICADOR       i                             'i'
31    7    IN                    PALABRA_RESERVADA   in                            'in'
31    10   BUILTIN_RANGE         FUNCION_INTEGRADA   range                         'range'
31    15   LPAREN                AGRUPACION          (                             '('
31    16   INTEGER               NUMERO              3                             3
31    17   RPAREN                AGRUPACION          )                             ')'
31    18   COLON                 PUNTUACION          :                             ':'
31    19   NEWLINE               ESPECIAL            \n                            '\n'
32    1    INDENT                ESPECIAL                                          4
32    5    BUILTIN_PRINT         FUNCION_INTEGRADA   print                         'print'
32    10   LPAREN                AGRUPACION          (                             '('
32    11   IDENTIFIER            IDENTIFICADOR       i                             'i'
32    12   RPAREN                AGRUPACION          )                             ')'
32    13   NEWLINE               ESPECIAL            \n                            '\n'
33    1    DEDENT                ESPECIAL            0                             0
33    1    EOF                   ESPECIAL                                          None

Total de tokens generados: 171

Compilación exitosa. No se encontraron errores.
```

**Salida esperada de errores1.elypy**

```
SE ENCONTRARON 5 ERROR(ES):

1. [Léxico] Línea 5, Columna 1: Identificador inválido (posiblemente comienza con números).
   Lexema problemático: '123abc'
    123abc = 5                 # identificador que empieza con digito
    ^

2. [Léxico] Línea 6, Columna 22: Carácter no válido o no reconocido.
   Lexema problemático: '$'
    total = contador + 7 $     # simbolo desconocido '$'
                         ^

3. [Léxico] Línea 7, Columna 1: Identificador inválido (posiblemente comienza con números).
   Lexema problemático: '2variable'
    2variable = contador       # identificador que empieza con digito
    ^

4. [Léxico] Línea 8, Columna 18: Carácter no válido o no reconocido.
   Lexema problemático: '?'
    promedio = total ? 2       # simbolo desconocido '?'
                     ^

5. [Léxico] Línea 9, Columna 26: Carácter no válido o no reconocido.
   Lexema problemático: '¿'
    resultado = promedio & 1 ¿ # simbolo desconocido '¿'
                           ^
```
