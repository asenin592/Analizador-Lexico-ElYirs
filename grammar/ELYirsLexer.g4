/*
 * ===========================================================================
 *  ELYirsLexer.g4 — Gramática léxica de ELYirs-Py en formato ANTLR 4
 *  Programación de Sistemas de Base 1 — Grupo K
 * ===========================================================================
 *
 *  AVISO: ESTE ARCHIVO TODAVÍA NO SE USA EN LA IMPLEMENTACIÓN.
 *
 *  El analizador léxico del proyecto se programó a mano en src/Scanner.py
 *  (un autómata finito determinista), sin herramientas generadoras. Las reglas
 *  léxicas que sigue ese Scanner, y que son la especificación oficial del
 *  proyecto, están en grammar/reglas-lexicas.md.
 *
 *  Este archivo es una especificación complementaria: describe los mismos
 *  tokens en la notación de ANTLR, por si en una fase posterior se decide
 *  generar el lexer con la herramienta. Los nombres de los tokens son los de
 *  src/TokenTypes.py.
 *
 *  Comprobación: se generó con ANTLR 4.13.2 (destino Python 3) y se comparó
 *  token por token con Scanner.py (tipo, lexema, línea y columna):
 *    - Los cuatro archivos de tests/ dan exactamente los mismos tokens.
 *    - Un archivo con todo el catálogo (palabras reservadas, funciones,
 *      operadores, números, cadenas, sangrías y errores; 389 tokens) solo
 *      difiere en el caso 0X1F de la lista de abajo.
 *
 *  Cómo generarlo (requiere Java y el jar de ANTLR 4.13.2):
 *      java -jar antlr-4.13.2-complete.jar -Dlanguage=Python3 ELYirsLexer.g4
 *      pip install antlr4-python3-runtime==4.13.2
 *
 *  Las reglas de sangría (INDENT, DEDENT), de agrupadores sin pareja y de
 *  escapes inválidos dependen del contexto y no caben en una expresión regular.
 *  Igual que en la gramática oficial de Python para ANTLR, se resuelven con
 *  acciones escritas en Python (sección @lexer::members), que repiten la lógica
 *  de Scanner.py: una pila de niveles de sangría y una pila de agrupadores.
 *
 *  Simplificaciones respecto a Scanner.py (solo afectan a construcciones que
 *  ELYirs-Py no admite):
 *    - Las f-strings se cortan en la primera comilla; el Scanner también
 *      permite comillas dentro de las llaves { }.
 *    - No hay cadenas triples con prefijo (r""" """, b""" """, f""" """).
 *    - Un guion bajo mal puesto en un número hexadecimal, octal o binario
 *      (0x_FF) se reporta como INVALID_NUMBER, no como
 *      INVALID_UNDERSCORE_NUMBER.
 *    - El Scanner escribe en minúscula la letra de la base (0X1F queda con
 *      lexema 0x1F); aquí el lexema conserva el texto original.
 * ===========================================================================
 */

lexer grammar ELYirsLexer;

// Tokens que no tienen regla propia: los generan las acciones de abajo.
tokens {
    INDENT, DEDENT, NL,
    INVALID_INDENTATION, MIXED_TABS_SPACES,
    UNMATCHED_BRACKET, UNCLOSED_BRACKET,
    INVALID_ESCAPE, UNKNOWN,
    F_STRING_START, F_STRING_MIDDLE, F_STRING_END
}

@lexer::header {
from antlr4.Token import CommonToken
}

@lexer::members {
# ---------------------------------------------------------------------------
# Estado del autómata que no cabe en expresiones regulares.
# Es el mismo que guarda src/Scanner.py.
# ---------------------------------------------------------------------------
_cola = None           # tokens listos para entregar, en orden
_antes = None          # tokens que van ANTES del token actual (INVALID_ESCAPE)
_despues = None        # tokens que van DESPUÉS del token actual (INDENT, DEDENT)
_sangrias = None       # pila de niveles de sangría; empieza en [0]
_agrupadores = None    # pila de agrupadores abiertos: (símbolo, línea, columna, índice)
_linea_vacia = False   # la línea actual solo tiene espacios o un comentario
_ultimo = None         # último token entregado
_terminado = False
_inicio_fstring = None

BARRA = chr(92)
ESCAPES_VALIDOS = set("abfnrtv0xNuU\n") | set([chr(92), chr(39), chr(34)])
PARES = (("(", ")"), ("[", "]"), (chr(123), chr(125)))

def _nuevo(self, tipo, texto, linea, columna, inicio=-1, fin=-1):
    t = CommonToken(self._tokenFactorySourcePair, tipo, Token.DEFAULT_CHANNEL, inicio, fin)
    t.text = texto
    t.line = linea
    t.column = columna
    return t

def _es_linea_vacia(self, c):
    # Línea en blanco, con solo un comentario o fin de archivo: no cambia la sangría.
    return c in (10, 13, 35, Token.EOF)

def _preparar(self):
    self._cola, self._antes, self._despues = [], [], []
    self._sangrias, self._agrupadores = [0], []
    # El Scanner también mide la sangría de la primera línea.
    espacios, i = "", 1
    while self._input.LA(i) in (32, 9):
        espacios += chr(self._input.LA(i))
        i += 1
    if self._es_linea_vacia(self._input.LA(i)):
        self._linea_vacia = True
    else:
        self._medir_sangria(espacios, 1, 0)
    self._cola.extend(self._despues)
    self._despues = []

def nextToken(self):
    if self._cola is None:
        self._preparar()
    if self._cola:
        return self._entregar(self._cola.pop(0))
    if self._terminado:
        return self._ultimo
    t = super().nextToken()
    if t.type == Token.EOF:
        self._cerrar_archivo(t)
    else:
        self._cola.extend(self._antes)
        self._cola.append(t)
        self._cola.extend(self._despues)
    self._antes, self._despues = [], []
    return self._entregar(self._cola.pop(0))

def _entregar(self, t):
    self._ultimo = t
    return t

def _fin_de_linea(self):
    # Acción de NEWLINE: decide entre NEWLINE y NL y mide la sangría de la línea siguiente.
    texto = self.text
    sangria = texto[texto.index("\n") + 1:]
    self.text = "\n"
    if self._agrupadores:
        # Dentro de un agrupador abierto el salto no termina la instrucción ni cuenta la sangría.
        self.type = self.NL
        return
    if self._linea_vacia:
        self.type = self.NL
        self._tokenStartColumn = 0          # el Scanner lo reporta en la columna 1
    if self._es_linea_vacia(self._input.LA(1)):
        self._linea_vacia = True
        return
    self._linea_vacia = False
    self._medir_sangria(sangria, self.line, self._input.index - len(sangria))

def _medir_sangria(self, texto, linea, indice):
    espacios = tabs = 0
    for ch in texto:
        if ch == "\t":
            tabs += 1
            espacios += 8 - (espacios % 8)  # un tabulador avanza al siguiente múltiplo de 8
        else:
            espacios += 1
    fin = indice + len(texto) - 1
    if tabs and " " in texto:
        self._despues.append(self._nuevo(self.MIXED_TABS_SPACES, texto, linea, 0, indice, fin))
    tope = self._sangrias[-1]
    if espacios > tope:
        self._sangrias.append(espacios)
        self._despues.append(self._nuevo(self.INDENT, texto, linea, 0, indice, fin))
    elif espacios < tope:
        while self._sangrias[-1] > espacios:
            self._sangrias.pop()
            # Como en Token.py, el lexema de DEDENT es el nivel de sangría de la línea.
            self._despues.append(self._nuevo(self.DEDENT, str(espacios), linea, len(texto)))
        if self._sangrias[-1] != espacios:
            self._despues.append(self._nuevo(self.INVALID_INDENTATION, texto, linea, 0, indice, fin))
            self._sangrias.append(espacios)

def _abrir(self):
    self._agrupadores.append((self.text, self._tokenStartLine, self._tokenStartColumn,
                              self._tokenStartCharIndex))

def _cerrar(self):
    apertura = [a for a, c in self.PARES if c == self.text][0]
    if self._agrupadores and self._agrupadores[-1][0] == apertura:
        self._agrupadores.pop()
    else:
        self.type = self.UNMATCHED_BRACKET

def _revisar_escapes(self):
    # Un escape inválido se reporta como token aparte, antes de la cadena.
    texto = self.text
    prefijo = texto[:len(texto) - len(texto.lstrip("rRbB"))]
    if "r" in prefijo.lower():
        return                              # en las cadenas crudas no hay escapes
    linea, col, i = self._tokenStartLine, self._tokenStartColumn, 0
    while i < len(texto):
        ch = texto[i]
        if ch == self.BARRA and i + 1 < len(texto):
            esc = texto[i + 1]
            if esc not in self.ESCAPES_VALIDOS and not esc.isdigit():
                ini = self._tokenStartCharIndex + i
                self._antes.append(self._nuevo(self.INVALID_ESCAPE, self.BARRA + esc, linea, col, ini, ini + 1))
            if esc == "\n":
                linea, col = linea + 1, 0
            else:
                col += 2
            i += 2
            continue
        if ch == "\n":
            linea, col = linea + 1, 0
        else:
            col += 1
        i += 1

def _abrir_fstring(self):
    self._inicio_fstring = (self._tokenStartLine, self._tokenStartColumn, self._tokenStartCharIndex)

def _fstring_sin_cerrar(self):
    linea, col, ini = self._inicio_fstring
    fin = self._tokenStartCharIndex - 1
    self._antes.append(self._nuevo(self.UNTERMINATED_STRING, self._input.getText(ini, fin),
                                   linea, col, ini, fin))

def _cerrar_archivo(self, eof):
    # Igual que Scanner._cerrar_archivo(): NEWLINE final, agrupadores sin cerrar
    # (en la posición donde se abrieron), DEDENT pendientes y EOF.
    linea, col = eof.line, eof.column
    estructura = (self.NEWLINE, self.NL, self.INDENT, self.DEDENT)
    if self._ultimo is not None and self._ultimo.type not in estructura:
        self._cola.append(self._nuevo(self.NEWLINE, "\n", linea, col))
    for simbolo, l, c, i in reversed(self._agrupadores):
        self._cola.append(self._nuevo(self.UNCLOSED_BRACKET, simbolo, l, c, i, i))
    self._agrupadores = []
    while len(self._sangrias) > 1:
        self._sangrias.pop()
        self._cola.append(self._nuevo(self.DEDENT, str(self._sangrias[-1]), linea, col))
    self._cola.append(eof)
    self._terminado = True
}

// ===========================================================================
// 1. Estructura del código
// ===========================================================================

// Salto de línea + la sangría de la línea siguiente. La acción decide si es
// NEWLINE (termina la instrucción) o NL (línea vacía o dentro de paréntesis)
// y emite los INDENT / DEDENT que correspondan.
NEWLINE           : '\r'? '\n' [ \t]*  { self._fin_de_linea() } ;
LINE_CONTINUATION : '\\' ( '\r'? '\n' )? ;
WS                : [ \t]+ -> skip ;
COMMENT           : '#' ~[\r\n]* ;

// ===========================================================================
// 2. Palabras reservadas y constantes (antes que IDENTIFIER: con la misma
//    longitud, ANTLR elige la regla que aparece primero)
// ===========================================================================
TRUE                        : 'True' ;
FALSE                       : 'False' ;
NONE                        : 'None' ;
DEF                         : 'def' ;
RETURN                      : 'return' ;
LAMBDA                      : 'lambda' ;
YIELD                       : 'yield' ;
IF                          : 'if' ;
ELIF                        : 'elif' ;
ELSE                        : 'else' ;
MATCH                       : 'match' ;
CASE                        : 'case' ;
WHILE                       : 'while' ;
FOR                         : 'for' ;
IN                          : 'in' ;
BREAK                       : 'break' ;
CONTINUE                    : 'continue' ;
PASS                        : 'pass' ;
AND                         : 'and' ;
OR                          : 'or' ;
NOT                         : 'not' ;
IS                          : 'is' ;
IMPORT                      : 'import' ;
FROM                        : 'from' ;
AS                          : 'as' ;
CLASS                       : 'class' ;
GLOBAL                      : 'global' ;
NONLOCAL                    : 'nonlocal' ;
DEL                         : 'del' ;
TRY                         : 'try' ;
EXCEPT                      : 'except' ;
FINALLY                     : 'finally' ;
RAISE                       : 'raise' ;
ASSERT                      : 'assert' ;
WITH                        : 'with' ;
ASYNC                       : 'async' ;
AWAIT                       : 'await' ;

// ===========================================================================
// 3. Funciones integradas, excepciones y módulos
// ===========================================================================
BUILTIN_PRINT               : 'print' ;
BUILTIN_INPUT               : 'input' ;
BUILTIN_OPEN                : 'open' ;
BUILTIN_INT                 : 'int' ;
BUILTIN_FLOAT               : 'float' ;
BUILTIN_STR                 : 'str' ;
BUILTIN_BOOL                : 'bool' ;
BUILTIN_COMPLEX             : 'complex' ;
BUILTIN_BYTES               : 'bytes' ;
BUILTIN_BIN                 : 'bin' ;
BUILTIN_HEX                 : 'hex' ;
BUILTIN_OCT                 : 'oct' ;
BUILTIN_CHR                 : 'chr' ;
BUILTIN_ORD                 : 'ord' ;
BUILTIN_LIST                : 'list' ;
BUILTIN_DICT                : 'dict' ;
BUILTIN_TUPLE               : 'tuple' ;
BUILTIN_SET                 : 'set' ;
BUILTIN_FROZENSET           : 'frozenset' ;
BUILTIN_RANGE               : 'range' ;
BUILTIN_LEN                 : 'len' ;
BUILTIN_ABS                 : 'abs' ;
BUILTIN_ROUND               : 'round' ;
BUILTIN_POW                 : 'pow' ;
BUILTIN_DIVMOD              : 'divmod' ;
BUILTIN_MIN                 : 'min' ;
BUILTIN_MAX                 : 'max' ;
BUILTIN_SUM                 : 'sum' ;
BUILTIN_ENUMERATE           : 'enumerate' ;
BUILTIN_ZIP                 : 'zip' ;
BUILTIN_MAP                 : 'map' ;
BUILTIN_FILTER              : 'filter' ;
BUILTIN_SORTED              : 'sorted' ;
BUILTIN_REVERSED            : 'reversed' ;
BUILTIN_ANY                 : 'any' ;
BUILTIN_ALL                 : 'all' ;
BUILTIN_ITER                : 'iter' ;
BUILTIN_NEXT                : 'next' ;
BUILTIN_TYPE                : 'type' ;
BUILTIN_ISINSTANCE          : 'isinstance' ;
BUILTIN_ID                  : 'id' ;
BUILTIN_REPR                : 'repr' ;
BUILTIN_FORMAT              : 'format' ;
BUILTIN_SUPER               : 'super' ;
BUILTIN_OBJECT              : 'object' ;
BUILTIN_HASATTR             : 'hasattr' ;
BUILTIN_GETATTR             : 'getattr' ;
BUILTIN_SETATTR             : 'setattr' ;

EXC_EXCEPTION                   : 'Exception' ;
EXC_ARITHMETIC_ERROR            : 'ArithmeticError' ;
EXC_VALUE_ERROR                 : 'ValueError' ;
EXC_TYPE_ERROR                  : 'TypeError' ;
EXC_NAME_ERROR                  : 'NameError' ;
EXC_ZERO_DIVISION_ERROR         : 'ZeroDivisionError' ;
EXC_OVERFLOW_ERROR              : 'OverflowError' ;
EXC_INDEX_ERROR                 : 'IndexError' ;
EXC_KEY_ERROR                   : 'KeyError' ;
EXC_ATTRIBUTE_ERROR             : 'AttributeError' ;
EXC_FILE_NOT_FOUND_ERROR        : 'FileNotFoundError' ;
EXC_PERMISSION_ERROR            : 'PermissionError' ;
EXC_UNICODE_DECODE_ERROR        : 'UnicodeDecodeError' ;
EXC_RUNTIME_ERROR               : 'RuntimeError' ;
EXC_RECURSION_ERROR             : 'RecursionError' ;
EXC_NOT_IMPLEMENTED_ERROR       : 'NotImplementedError' ;
EXC_ASSERTION_ERROR             : 'AssertionError' ;
EXC_IMPORT_ERROR                : 'ImportError' ;
EXC_STOP_ITERATION              : 'StopIteration' ;
EXC_KEYBOARD_INTERRUPT          : 'KeyboardInterrupt' ;
EXC_MEMORY_ERROR                : 'MemoryError' ;
EXC_OS_ERROR                    : 'OSError' ;
EXC_EOF_ERROR                   : 'EOFError' ;

MODULE_MATH                 : 'math' ;
MODULE_RANDOM               : 'random' ;
MODULE_SYS                  : 'sys' ;
MODULE_OS                   : 'os' ;
MODULE_TIME                 : 'time' ;
MODULE_CSV                  : 'csv' ;
MODULE_DATETIME             : 'datetime' ;
MODULE_STATISTICS           : 'statistics' ;
MODULE_NUMPY                : 'numpy' ;
MODULE_PANDAS               : 'pandas' ;
MODULE_OPENPYXL             : 'openpyxl' ;
MODULE_MATPLOTLIB           : 'matplotlib' ;

// ===========================================================================
// 4. Cadenas
// ===========================================================================
TRIPLE_STRING              : ( '"""' ( '\\' . | . )*? '"""'
                             | '\'\'\'' ( '\\' . | . )*? '\'\'\''
                             ) { self._revisar_escapes() } ;
UNTERMINATED_TRIPLE_STRING : ( '"""' ( ~["\\] | '\\' . | '"' ~'"' | '""' ~'"' )* ( '"' | '""' )?
                             | '\'\'\'' ( ~['\\] | '\\' . | '\'' ~'\'' | '\'\'' ~'\'' )* ( '\'' | '\'\'' )?
                             ) { self._revisar_escapes() } ;
STRING                     : CUERPO_CADENA { self._revisar_escapes() } ;
BYTES                      : [bB] CUERPO_CADENA { self._revisar_escapes() } ;
RAW_STRING                 : [rR] CUERPO_CADENA ;
RAW_BYTES                  : ( [rR] [bB] | [bB] [rR] ) CUERPO_CADENA ;
UNTERMINATED_STRING        : ( [bB] | [rR] | [rR] [bB] | [bB] [rR] )?
                             ( '"' ( ~["\\\r\n] | '\\' . )* | '\'' ( ~['\\\r\n] | '\\' . )* )
                             { self._revisar_escapes() } ;

FSTRING_INICIO_DOBLE   : ( [fF] | [fF] [rR] | [rR] [fF] ) '"'  { self._abrir_fstring() } -> type(F_STRING_START), pushMode(FSTRING_DOBLE) ;
FSTRING_INICIO_SIMPLE  : ( [fF] | [fF] [rR] | [rR] [fF] ) '\'' { self._abrir_fstring() } -> type(F_STRING_START), pushMode(FSTRING_SIMPLE) ;

fragment CUERPO_CADENA : '"' ( ~["\\\r\n] | '\\' . )* '"'
                       | '\'' ( ~['\\\r\n] | '\\' . )* '\''
                       ;

// ===========================================================================
// 5. Números (el orden importa: con la misma longitud gana la regla de arriba)
// ===========================================================================
HEX_INTEGER     : '0' [xX] DIGITO_HEX ( '_'? DIGITO_HEX )* ;
OCTAL_INTEGER   : '0' [oO] [0-7] ( '_'? [0-7] )* ;
BINARY_INTEGER  : '0' [bB] [01] ( '_'? [01] )* ;
SCIENTIFIC      : MANTISA [eE] [+-]? DIGITOS ;
IMAGINARY       : MANTISA ( [eE] [+-]? DIGITOS )? [jJ] ;
FLOAT           : DIGITOS '.' DIGITOS
                | DIGITOS '.' { self._input.LA(1) != 46 }?   // "1." sí; "1.." no
                | '.' DIGITOS
                ;
INTEGER         : '0' | [1-9] ( '_'? [0-9] )* ;

// Errores léxicos de números
LEADING_ZERO_NUMBER       : '0' ( '_'? [0-9] )+ ;                             // 007
INVALID_UNDERSCORE_NUMBER : [0-9] [0-9_]* ( '__' [0-9_]* | '_' ) ;            // 1__000, 100_
INVALID_NUMBER            : ( DIGITOS '.' [0-9_]* | '.' DIGITOS ) '.' [0-9] [0-9._]*   // 12.3.4
                          | '0' [xXoObB] [\p{L}\p{N}_]*                          // 0xZZ, 0b102
                          ;
INVALID_IDENTIFIER        : [0-9] [0-9_]* ( '.' [0-9_]* )? ( [eE] [+-]? [0-9] [0-9_]* )? [jJ]?
                            [\p{L}_] [\p{L}\p{N}_]* ;                         // 2variable, 123abc

fragment DIGITOS    : [0-9] ( '_'? [0-9] )* ;
fragment MANTISA    : DIGITOS ( '.' DIGITOS? )? | '.' DIGITOS ;
fragment DIGITO_HEX : [0-9a-fA-F] ;

// ===========================================================================
// 6. Identificadores (\p{L}: cualquier letra Unicode, incluidas ñ y acentos)
// ===========================================================================
DUNDER_NAME : '__' [\p{L}\p{N}_]+ '__' ;
IDENTIFIER  : [\p{L}_] [\p{L}\p{N}_]* ;

// ===========================================================================
// 7. Agrupación: las acciones llevan la pila de agrupadores abiertos
// ===========================================================================
LPAREN   : '(' { self._abrir() } ;
LBRACKET : '[' { self._abrir() } ;
LBRACE   : '{' { self._abrir() } ;
RPAREN   : ')' { self._cerrar() } ;
RBRACKET : ']' { self._cerrar() } ;
RBRACE   : '}' { self._cerrar() } ;

// ===========================================================================
// 8. Operadores y puntuación (coincidencia más larga: ANTLR prefiere
//    siempre el lexema más largo, así que '//=' gana a '//' y a '/')
// ===========================================================================
POWER_ASSIGN          : '**=' ;
FLOOR_DIVIDE_ASSIGN   : '//=' ;
LEFT_SHIFT_ASSIGN     : '<<=' ;
RIGHT_SHIFT_ASSIGN    : '>>=' ;
ELLIPSIS              : '...' ;
POWER                 : '**' ;
FLOOR_DIVIDE          : '//' ;
EQUAL                 : '==' ;
NOT_EQUAL             : '!=' ;
LESS_EQUAL            : '<=' ;
GREATER_EQUAL         : '>=' ;
LEFT_SHIFT            : '<<' ;
RIGHT_SHIFT           : '>>' ;
PLUS_ASSIGN           : '+=' ;
MINUS_ASSIGN          : '-=' ;
MULTIPLY_ASSIGN       : '*=' ;
DIVIDE_ASSIGN         : '/=' ;
MODULO_ASSIGN         : '%=' ;
BIT_AND_ASSIGN        : '&=' ;
BIT_OR_ASSIGN         : '|=' ;
BIT_XOR_ASSIGN        : '^=' ;
MATMUL_ASSIGN         : '@=' ;
WALRUS                : ':=' ;
ARROW                 : '->' ;
PLUS                  : '+' ;
MINUS                 : '-' ;
MULTIPLY              : '*' ;
DIVIDE                : '/' ;
MODULO                : '%' ;
LESS_THAN             : '<' ;
GREATER_THAN          : '>' ;
ASSIGN                : '=' ;
BIT_AND               : '&' ;
BIT_OR                : '|' ;
BIT_XOR               : '^' ;
BIT_NOT               : '~' ;
COMMA                 : ',' ;
DOT                   : '.' ;
COLON                 : ':' ;
SEMICOLON             : ';' ;
AT                    : '@' ;

// ===========================================================================
// 9. Cualquier otro carácter: $ ? ¿ ` o ! solo
// ===========================================================================
INVALID_CHARACTER : . ;

// ===========================================================================
// Modos para el contenido de las f-strings: f"..." y f'...'
// ===========================================================================
mode FSTRING_DOBLE;
FSD_MEDIO      : ( ~["\\\r\n] | '\\' . )+ -> type(F_STRING_MIDDLE) ;
FSD_FIN        : '"' -> type(F_STRING_END), popMode ;
FSD_SIN_CIERRE : '\r'? '\n' [ \t]* { self._fstring_sin_cerrar(); self.type = self.NEWLINE; self._fin_de_linea() } -> popMode ;

mode FSTRING_SIMPLE;
FSS_MEDIO      : ( ~['\\\r\n] | '\\' . )+ -> type(F_STRING_MIDDLE) ;
FSS_FIN        : '\'' -> type(F_STRING_END), popMode ;
FSS_SIN_CIERRE : '\r'? '\n' [ \t]* { self._fstring_sin_cerrar(); self.type = self.NEWLINE; self._fin_de_linea() } -> popMode ;
