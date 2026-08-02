# ArrLang: an array-oriented language compiled to C

A small compiler for **ArrLang**, an array-first toy language, built with **flex** (lexer) and **bison** (parser) in C. The compiler (`arrcc`) reads an ArrLang program and emits equivalent, readable **C code**, which is then compiled with gcc.

Final project for the **Automata & Compilation** course at Shenkar College of Engineering, Design and Art.

## The language

ArrLang has two types, scalars (`scl`) and fixed-size integer arrays (`arr Name{size}`), and makes array manipulation first-class:

| Syntax | Meaning |
|---|---|
| `[1, 2, 3]` | array literal |
| `A + B`, `A - 1`, `A * 2` | element-wise arithmetic (arrays and scalars mix) |
| `A # B` | concatenation |
| `A:i` | indexing |
| `~A` | reverse (in place) |
| `$A` | sort (in place) |
| `!A` | size of array |
| `loop !A { ... }` | loop `!A` times |
| `if expr { } else { }` | conditional (non-zero = true) |
| `print "label": expr` | formatted output |

### Example

```text
{
    arr Even4{4};
    scl i;

    Even4 = [1, 2, 3, 4];
    Even4 = Even4 * 2;        // element-wise: [2, 4, 6, 8]
    $Even4;                   // sort in place
    print "Values": Even4;

    loop !Even4 {             // runs 4 times
        print "", Even4:i;
        i = i + 1;
    }
}
```

Run `./arrcc < example.arr > example.c` to see the generated C.

## How it works

- **`ArrLang.l`**: flex lexer with keywords, identifiers (max 32 chars), numbers, strings, operators.
- **`ArrLang.y`**: bison grammar with the full expression precedence table, plus all code generation. That covers a symbol table, temporary-array allocation for intermediate results, and C emission for every construct (definitions, assignments, element-wise ops, `if`/`loop`, printing).
- **`Arrcc.c`**: compiler driver.
- Semantic checks at compile time: undeclared variables, redeclaration, type/size mismatches in array operations.

## Build & run

Requires flex, bison, and gcc (tested on macOS and Linux):

```bash
make            # builds the compiler ./arrcc
make example    # compiles example.arr → example.c → ./example
./example
```

## Authors

Ori Grossman. Software Engineering, Shenkar.
