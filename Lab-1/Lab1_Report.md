# Lab 1 — Lexical Analyzer Generation using Flex

| | |
|---|---|
| **Name** | Syed Ghazi Abbas |
| **Reg. No** | 2023679 |
| **Program** | Computer Science |
| **Lab Instructor** | Urooj Akmal |
| **Course** | Compiler Construction Lab (CS424L) |

---

## 1. Introduction

A lexical analyzer reads source code and breaks it into tokens (keywords, identifiers, numbers, operators), discarding whitespace and comments. Flex generates a lexical analyzer in C (`lex.yy.c`) from a `.l` file of regular expressions and C actions. Flex always takes the **longest match**, and if two rules match the same length it takes the **first** rule.

## 2. Commands (Linux Mint)

```bash
sudo apt install build-essential flex      # one time
```

Run from inside the `Lab1` folder:

```bash
flex task1_identifiers.l && gcc lex.yy.c -o task1
./task1 tests/sample.c
./task1 tests/Student.java

flex task2_numbers.l && gcc lex.yy.c -o task2
./task2 tests/sample.c

flex task3_wordcount.l && gcc lex.yy.c -o task3
./task3 tests/text.txt
wc tests/text.txt                           # to compare

flex task4_tokenizer.l && gcc lex.yy.c -o task4
./task4 tests/sample.c
```

## 3. Tasks

### Task 1 — Identifiers with first line number

**Problem:** read a C or Java file and list every alphanumeric name (keywords, types, variables, function and class names) with the line where it was first found.

**Approach:** the pattern `{LETTER}({LETTER}|{DIGIT})*` matches a name. `%option yylineno` gives line numbers. Names are stored in an array so each prints once. Comments, strings and numbers are matched first and ignored, so `count2` stays one name and words in comments or strings are not counted.

**Test files:** `tests/sample.c`, `tests/Student.java`

**Output (sample.c):**
```
NAME                 FIRST FOUND ON LINE
----                 -------------------
include              1
stdio                1
h                    1
float                4
average              4
int                  4
marks                4
n                    4
sum                  5
for                  6
i                    6
return               10
main                 13
count2               15
avg                  16
double               17
rate                 17
offset               17
tiny                 17
if                   18
printf               19
else                 20

Total distinct names: 22
```

**Output (Student.java), first lines:**
```
NAME                 FIRST FOUND ON LINE
----                 -------------------
public               2
class                2
Student              2
private              3
String               3
name                 3
int                  4
regNo                4
this                 7
double               11
...
```
Total for `Student.java`: 26 distinct names.

### Task 2 — Numerical constants

**Problem:** find all numeric constants in a file, such as `123`, `123.10`, `-1234`.

**Approach:** separate patterns for integers, decimals and exponent numbers (`1.5e-3`), with an optional leading `-`. The identifier rule comes first so the `2` in `count2` is not reported. Comments and strings are skipped.

**Test file:** `tests/sample.c`

**Output:**
```
LINE      TYPE       CONSTANT
Line 5    INTEGER    0
Line 6    INTEGER    0
Line 14   INTEGER    5
Line 14   INTEGER    78
Line 14   INTEGER    92
Line 14   INTEGER    65
Line 14   INTEGER    88
Line 14   INTEGER    100
Line 15   INTEGER    5
Line 17   FLOAT      123.10
Line 17   INTEGER    -1234
Line 17   FLOAT      1.5e-3
Line 18   FLOAT      80.5
Line 18   INTEGER    0
Line 23   INTEGER    0

Total numerical constants found: 15
```
`123.10`, `-1234` and `1.5e-3` on line 17 are found correctly. Limitation: an expression like `x-1` would give `-1`; this is fixed in Lab 2.

### Task 3 — Character, word and line count

**Problem:** count the characters, words and lines in a text file.

**Approach:** a word is `[^ \t\n]+` (adds `yyleng` to characters); a newline adds 1 to lines and 1 to characters; spaces and tabs add 1 to characters only.

**Test file:** `tests/text.txt`

**Output:**
```
Characters : 216
Words      : 34
Lines      : 5
```
`wc tests/text.txt` gives `5  34 216 tests/text.txt` (lines, words, characters), which matches.

### Task 4 — Tokenizer for C

**Problem:** convert a C file into a token stream, e.g. `if (a<b)` becomes `<IF><LPAREN><ID><LT><ID><RPAREN>`. Ignore whitespace and `//` comments.

**Approach:** keyword rules come before the `ID` rule so `if` becomes `<IF>`. Longer operators (`<=`, `==`, `++`) win over `<`, `=`, `+` by longest match. `#include` lines print as `<PREPROCESSOR>`. A newline is printed at each line end, and unrecognised characters print as `<UNKNOWN:c>`.

**Test file:** `tests/sample.c`

**Output, first lines:**
```
<PREPROCESSOR>


<FLOAT><ID><LPAREN><INT><ID><LBRACKET><RBRACKET><COMMA><INT><ID><RPAREN><LBRACE>
<INT><ID><ASSIGN><NUM><SEMI>
<FOR><LPAREN><INT><ID><ASSIGN><NUM><SEMI><ID><LT><ID><SEMI><ID><INC><RPAREN><LBRACE>
<ID><ASSIGN><ID><PLUS><ID><LBRACKET><ID><RBRACKET><SEMI>
<RBRACE>

<RETURN><LPAREN><FLOAT><RPAREN><ID><DIV><ID><SEMI>
<RBRACE>

...
```
Line 18, `if (avg >= 80.5 && rate != 0) {`, becomes `<IF><LPAREN><ID><GE><FLOAT_NUM><AND><ID><NE><NUM><RPAREN><LBRACE>`.

## 4. Conclusion

Flex builds a lexical analyzer from regular expressions. Rule order matters: because Flex takes the longest match and then the first rule, keywords must come before identifiers, and comments and strings must be handled before other tokens.

