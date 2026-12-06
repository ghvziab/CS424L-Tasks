# Lab 7 — Parsing Through Bison with Ambiguous Grammars

| | |
|---|---|
| **Name** | Syed Ghazi Abbas |
| **Reg. No** | 2023679 |
| **Program** | Computer Science |
| **Lab Instructor** | Urooj Akmal |
| **Course** | Compiler Construction Lab (CS424L) |

---

## 1. Task

- **Examples 1 and 2:** parse an ambiguous grammar with Bison, inspect its conflicts, then remove the ambiguity using precedence declarations.
- **Exercise 1:** modify Example 2 to evaluate `+`, `-`, `*`, `/` and exponentiation (`^`, using `pow` from `math.h`) on integer or floating-point numbers.

## 2. Example 1 — Ambiguous Grammar

The grammar `expr -> expr '*' expr | expr '+' expr | NUM` has no precedence or associativity information, so an input such as `2 + 3 * 4` has more than one parse tree.

```bash
bison -d -v example1.y
flex example1.l
g++ example1.tab.c lex.yy.c -o example1
grep -i conflicts example1.output
./example1 input1.txt
```

Bison reports shift/reduce conflicts (2 in State 8 and 2 in State 9, 4 in total). By default Bison resolves a shift/reduce conflict by **shifting**. The input is still accepted, so the output is `expression parsed` for each of the 3 lines.


**Effect of the default shift** (`example1b.y`, the same grammar with evaluation actions):

```bash
bison -d example1b.y
flex example1b.l
g++ example1b.tab.c lex.yy.c -o example1b
./example1b input1.txt
```

| Input | Correct value | Output | Reason |
|-------|---------------|--------|--------|
| `2 + 3 * 4` | 14 | `14` | correct by chance |
| `2 * 3 + 4` | 10 | `14` | **wrong**: shifting `+` gives `2 * (3 + 4)` |
| `5 * 6` | 30 | `30` | correct |


## 3. Example 2 — Removing Ambiguity with Precedence

Declaring operator precedence (lowest to highest) removes the conflicts without rewriting the grammar:

```
%left '+' '-'
%left '*' '/'
```

```bash
bison -d example2.y
flex example2.l
g++ example2.tab.c lex.yy.c -o example2
./example2 input2.txt
```

| Input | Output |
|-------|--------|
| `2 + 3 * 4` | `result: 14` |
| `2 * 3 + 4` | `result: 10` (now correct) |
| `5 * 6 + 1 * 2` | `result: 32` |


## 4. Exercise 1 — Calculator with `+ - * / ^`

**Changes made to Example 2:**
- `%union { double value; }` so numbers can be integers or floating point; Flex converts with `atof`.
- Added rules for `-`, `/` and `^`, where `^` is computed with `pow()`.
- Precedence, lowest to highest: `%left '+' '-'`, `%left '*' '/'`, `%right UMINUS`, `%right '^'`.
  - `^` is right associative: `2 ^ 3 ^ 2 = 2 ^ 9`.
  - Unary minus binds looser than `^`: `-2 ^ 2 = -4`.
- Extras: parentheses, unary minus, division-by-zero check, and error recovery (`exprlist error '\n'`) so one bad line does not stop the program.

```bash
bison -d exercise1.y
flex exercise1.l
g++ exercise1.tab.c lex.yy.c -o exercise1
./exercise1 input3.txt
```

| Input | Tests | Output |
|-------|-------|--------|
| `2 + 3 * 4` | Precedence | `14` |
| `10 - 4 - 3` | Left associativity | `3` |
| `2 ^ 3 ^ 2` | Right associativity | `512` |
| `(1.5 + 2.5) * 3` | Parentheses, decimals | `12` |
| `7 / 2` | Division | `3.5` |
| `-3 + 5` | Unary minus | `2` |
| `2 ^ 10` | Exponentiation | `1024` |
| `3.14 * 2 * 2` | Floating point | `12.56` |
| `-2 ^ 2` | Unary minus vs `^` | `-4` |
| `8 / 2 / 2` | Left associativity | `2` |
| `1 / 0` | Division by zero | `error: division by zero`, then `result: 0` |
| `2 + * 3` | Syntax error | `syntax error`, parser continues |
| `100 - 2 * (3 + 4) ^ 2` | Mixed | `2` |


## 5. Conclusion

An ambiguous grammar gives shift/reduce conflicts in Bison, which are resolved by shifting by default and can produce wrong results (`2 * 3 + 4` evaluated as 14). Declaring precedence and associativity with `%left`, `%right` and `%prec` removes the ambiguity, and was used to build a correct floating-point calculator supporting `+`, `-`, `*`, `/` and `^`.
