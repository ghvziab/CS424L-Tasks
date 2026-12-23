# Lab 2 — Lexical Analysis using Flex II (Advanced Topics)

| | |
|---|---|
| **Name** | Syed Ghazi Abbas |
| **Reg. No** | 2023679 |
| **Program** | Computer Science |
| **Lab Instructor** | Urooj Akmal |
| **Course** | Compiler Construction Lab (CS424L) |

---

## 1. Introduction

In a compiler the parser calls `yylex()` repeatedly. Each call returns a token code and leaves the text in `yytext`; it returns `0` at end of input. This lab also uses **start conditions**: with `%x COMMENT` the lexer enters a separate state on `/*` and stays there until `*/`, which makes multi-line comments easy to skip. The tasks improve the Lab 1 programs.

## 2. Commands (Linux Mint)

```bash
sudo apt install build-essential flex      # one time
```

Run from inside the `Lab2` folder:

```bash
flex task1_numbers.l && gcc lex.yy.c -o task1
./task1 tests/program.c

flex task2_identifiers.l && gcc lex.yy.c -o task2
./task2 tests/program.c
./task2 tests/Shapes.java

flex task3_tokenizer.l && gcc lex.yy.c -o task3
./task3 tests/program.c
./task3 tests/errors.c
```

## 3. Tasks

### Task 1 — Numerical constants (improved)

**Problem:** find all numeric constants such as `123`, `123.10`, `-1234`.

**Approach:**
- Handles integers, decimals, exponents (`6.02e23`), hex (`0xFF`) and octal (`0755`).
- A variable `prev_is_operand` fixes the Lab 1 bug where `x-1` gave `-1`. If the token before the `-` was a name, number or `)`, the `-` is subtraction and only the number is printed. Otherwise it is a sign (`limit = -1234`).
- Multi-line comments are skipped with the `COMMENT` start condition, and numbers inside strings are skipped.

**Test file:** `tests/program.c`

**Output:**
```
LINE      TYPE     CONSTANT
Line 2    INTEGER  100
Line 10   INTEGER  1
Line 14   INTEGER  0
Line 14   INTEGER  -1234
Line 15   FLOAT    123.10
Line 15   FLOAT    -0.5
Line 15   FLOAT    6.02e23
Line 16   HEX      0xFF
Line 16   OCTAL    0755
Line 17   INTEGER  10
Line 17   INTEGER  -20
Line 21   INTEGER  0
Line 22   INTEGER  2
Line 22   INTEGER  0
Line 23   INTEGER  -3
Line 25   INTEGER  1
Line 27   INTEGER  2
Line 29   INTEGER  0

Total numerical constants found: 18
```
Line 10 (`value * factor - 1`) and line 25 (`count-1`) give `1`, not `-1`. Line 17 (`{ 10, -20 }`) and line 23 (`scale(i, -3)`) give `-20` and `-3`. `999` and `3.14` in the top comment are not reported.

### Task 2 — Identifiers with first line and use count

**Problem:** list all identifiers (variables, functions, classes) in a C or Java file with the line where each was first found, after removing comments and whitespace.

**Approach:** `//` comments are removed by one rule and `/* */` comments by the `COMMENT` start condition. Whitespace, strings, numbers and `#include` lines are skipped. Every word is checked against a list of C and Java keywords so keywords are not reported. A counter records how many times each identifier is used.

**Test files:** `tests/program.c`, `tests/Shapes.java`

**Output (program.c), first lines:**
```
IDENTIFIER         FIRST LINE   OCCURRENCES
----------         ----------   -----------
MAX                2            2
point              7            2
x                  7            2
y                  7            1
scale              9            2
value              9            2
factor             9            2
main               13           1
count              14           6
limit              14           2
...
```
Total: 20 distinct identifiers.

**Output (Shapes.java), first lines:**
```
IDENTIFIER         FIRST LINE   OCCURRENCES
----------         ----------   -----------
java               1            1
util               1            1
ArrayList          1            3
Shapes             7            1
Shape              8            4
area               8            3
Circle             10           3
radius             11           6
Math               14           1
PI                 14           1
...
```
Total: 20 distinct identifiers. Words that appear only in comments (`ghost`, `hidden`, `secret`) are not listed, and keywords are not listed either.

### Task 3 — Tokenizer using `yylex()`

**Problem:** generate a token stream for a C file, for example `if (a<b)` becomes `<IF><LPAREN><ID><LT><ID><RPAREN>`. Ignore whitespace and `//` comments.

**Approach:** every rule returns a token code and `main()` calls `yylex()` in a loop until it returns `0`. All C keywords and operators are handled, with longer operators (such as `<<=`) written before shorter ones. IDs, numbers, strings and chars also print their value, e.g. `<ID,count>`, `<NUM,0xFF>`. The line number starts each output line. An invalid character prints `<ERROR,c>`, and errors and unclosed comments are listed at the end.

**Test files:** `tests/program.c`, `tests/errors.c`

**Output (program.c), selected lines:**
```
 14: <INT><ID,count><ASSIGN><NUM,0><COMMA><ID,limit><ASSIGN><MINUS><NUM,1234><SEMI>
 22: <IF><LPAREN><ID,i><MOD><NUM,2><EQ><NUM,0><AND><ID,count><LE><ID,limit><RPAREN>
 27: <ID,p><DOT><ID,x><SHL_ASSIGN><NUM,2><SEMI>
Tokens: 158   Lexical errors: 0
```
Lines 4 to 6 of `program.c` are a comment, so they produce no tokens.

**Output (errors.c):**
```
  1: <INT><ID,main><LPAREN><RPAREN><LBRACE>
  2: <INT><ID,a><ASSIGN><NUM,5><ERROR,@><NUM,3><SEMI>
  3: <INT><ID,b><ASSIGN><ID,a><ERROR,$><NUM,2><SEMI>

Tokens: 19   Lexical errors: 3
  error at line 2: unknown character '@'
  error at line 3: unknown character '$'
  error at line 4: unterminated comment
```
The `@` on line 2, the `$` on line 3 and the comment opened on line 4 that is never closed are all reported.

## 4. Conclusion

`yylex()` returns tokens one at a time, which is how a parser will use it later. Start conditions handle multi-line comments cleanly, a keyword list keeps keywords out of the identifier table, and line numbers allow useful error reports.


