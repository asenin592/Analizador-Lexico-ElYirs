"""
ELYirs - Traductor de Python a Ensamblador
Programación de Sistemas de Base 1 - Grupo K

main_lexer.py
Punto de entrada del Front-End: lee un archivo con código ELYirs-Py, lo tokeniza
con el Scanner propio, construye la tabla de símbolos y muestra un solo reporte
de errores.

Los programas de ejemplo viven en tests/valid/ y tests/invalid/; este archivo no
guarda ninguna copia de ellos. Sin argumento se analiza tests/valid/programa1.elypy.

Uso:
    python main_lexer.py                           # tests/valid/programa1.elypy
    python main_lexer.py tests/invalid/errores1.elypy
    python main_lexer.py mi_archivo.py --solo-lexico     # sin tabla de símbolos
    python main_lexer.py mi_archivo.py --completa        # + predefinidos sin usar
    python main_lexer.py mi_archivo.py --csv tabla.csv   # exporta la tabla
"""

import argparse
from pathlib import Path

from Scanner import Scanner
from Token import Token
from ErrorHandler import ErrorManager, FaseError
from SymbolTable import TablaSimbolos

EJEMPLO_POR_OMISION = "../Tests/Valid/programa2.elypy"
#EJEMPLO_POR_OMISION = "../Tests/Invalid/errores2.elypy"

def leer_fuente(ruta: str) -> str:
    with open(ruta, "r", encoding="utf-8") as f:
        return f.read()

def ejemplo_por_omision() -> str:
    """Busca tests/valid/programa1.elypy junto a este archivo o en la carpeta de
    arriba, para que funcione lo mismo desde la raíz del repositorio que desde src/."""
    aqui = Path(__file__).resolve().parent
    for base in (aqui, aqui.parent, Path.cwd()):
        candidato = base / EJEMPLO_POR_OMISION
        if candidato.is_file():
            return str(candidato)
    return EJEMPLO_POR_OMISION

def imprimir_reporte(tokens: list[Token]) -> None:
    encabezado = f"{'LINEA':<6}{'COL':<5}{'TIPO':<22}{'CATEGORIA':<20}{'LEXEMA':<30}VALOR"
    print(encabezado)
    print("-" * len(encabezado))
    for tok in tokens:
        lexema = tok.lexema.replace("\n", "\\n")
        if len(lexema) > 28:
            lexema = lexema[:25] + "..."
        print(f"{tok.linea:<6}{tok.columna:<5}{tok.type.name:<22}{tok.categoria():<20}"
              f"{lexema:<30}{tok.value!r}")

def main() -> None:
    ap = argparse.ArgumentParser(description="Front-End de ELYirs: léxico + tabla de símbolos")
    ap.add_argument("archivo", nargs="?",
                    help=f"archivo a analizar (por omisión, {EJEMPLO_POR_OMISION})")
    ap.add_argument("--solo-lexico", action="store_true",
                    help="no construye la tabla de símbolos")
    ap.add_argument("--completa", action="store_true",
                    help="en la tabla, muestra también los predefinidos que el código no usa")
    ap.add_argument("--csv", metavar="SALIDA.csv", help="exporta la tabla de símbolos a CSV")
    args = ap.parse_args()

    origen = args.archivo or ejemplo_por_omision()
    try:
        codigo = leer_fuente(origen)
    except OSError as e:
        print(f"No se pudo abrir '{origen}': {e}")
        if not args.archivo:
            print("\nIndica un archivo a analizar, por ejemplo:")
            print("    python main_lexer.py tests/valid/programa1.elypy")
            print("    python main_lexer.py tests/invalid/errores1.elypy")
        raise SystemExit(1)

    print(f"Analizando: {origen}\n")

    # ---------- 1. Análisis léxico ----------
    tokens = Scanner(codigo).tokenize()
    imprimir_reporte(tokens)
    print(f"\nTotal de tokens generados: {len(tokens)}")

    gestor = ErrorManager(codigo)
    gestor.recolectar_errores_lexicos(tokens)

    # ---------- 2. Tabla de símbolos ----------
    if not args.solo_lexico:
        print()
        tabla = TablaSimbolos().construir(tokens)
        tabla.imprimir(solo_usados=not args.completa)
        if args.csv:
            tabla.exportar_csv(args.csv)
            print(f"CSV exportado a {args.csv}\n")
        for linea, columna, mensaje in sorted(tabla.incidencias):
            gestor.agregar_error(FaseError.SEMANTICO, mensaje, linea, columna, "")

    # ---------- 3. Reporte único de errores ----------
    gestor.imprimir_reporte()


if __name__ == "__main__":
    main()
