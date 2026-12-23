# Lab 11 — Type Checking and Type Coercion

| | |
|---|---|
| **Name** | Syed Ghazi Abbas |
| **Reg. No** | 2023679 |
| **Program** | Computer Science |
| **Lab Instructor** | Urooj Akmal |
| **Course** | Compiler Construction Lab (CS424L) |

---

## 1. Task

Extend the Lab 10 translator with declarations and types, so that expressions are type-checked and implicit conversions are inserted where needed.

- **Example:** types `int` and `float`, with automatic `int -> float` conversion.
- **Exercise 1 (Task01):** add a `bool` type with `true` / `false`, coercion of `bool` to `int` / `float`, and a single-argument `if (a)`.

## 2. Approach

- **Symbol table.** A declaration such as `float a;` stores `a -> float` in a table (`symtab`) and generates no code.
- **Type ranks.** Types are ordered from narrow to wide: `bool < int < float`.
- **Coercion rules.**
  - In `x op y`, the narrower operand is widened to the wider type by emitting `float(...)` or `int(...)`.
  - In an assignment, the right side is widened to the type of the variable.
  - A narrowing conversion, such as `float` to `int`, is a **type error**.
- **Single-argument `if (a)`.** If the condition is not `bool`, it is coerced by testing `a != 0`. Bison picks between `if (B)` and `if (expr)` by looking at the token after the first expression: a relational operator continues a boolean expression, while `)` gives the single-argument form.

## 3. Commands (Linux Mint)

```bash
sudo apt install build-essential flex bison      # one time
```

Run from inside each folder (`Lab11/Example`, `Lab11/Task01`), using `example` or `task01` for `<name>`:

```bash
bison -d <name>.y
flex <name>.l
g++ <name>.tab.c lex.yy.c -o <name>
./<name> input.txt
```

For example, for the Example:

```bash
cd Lab11/Example
bison -d example.y
flex example.l
g++ example.tab.c lex.yy.c -o example
./example input.txt
```

## 4. Results

### Example — `int` and `float`

Input:
```
float a;
int b;
int c;
b = 2;
c = 3;
a = b+c;
if(a+b<c && b+2<3)
b=3;
```
Output:
```
b=2
c=3
.t0=b+c
.t1=float(.t0)
a=.t1
.t2=float(b)
.t3=a+.t2
if .t3 < c goto .L2
goto .L1
.L2:
.t4=b+2
if .t4 < 3 goto .L0
goto .L1
.L0:
b=3
.L1:
```
What to observe:
- Declarations produce no code.
- `a = b+c`: the sum is `int`, but `a` is `float`, so it is converted with `float(.t0)` before assignment.
- `a+b`: `b` is `int` and `a` is `float`, so `b` is widened with `float(b)`.
- `&&` still short-circuits with jumping code as in Lab 10.


### Exercise 1 — `bool`, `true`/`false`, `if(a)` (Task01)

Input:
```
bool flag;  int b;  int c;  float a;
flag = true;
b = 2;  c = 3;  a = 5;
b = flag;
if(flag)    b = 1;
if(b)       a = a+1;
if(a<b && b<c)  c = c+1;
```
Output:
```
flag=true
b=2
c=3
.t0=float(5)
a=.t0
.t1=int(flag)
b=.t1
if flag goto .L0
goto .L1
.L0:
b=1
.L1:
if b != 0 goto .L2
goto .L3
.L2:
.t2=float(1)
.t3=a+.t2
a=.t3
.L3:
if a < b goto .L6
goto .L5
.L6:
if b < c goto .L4
goto .L5
.L4:
.t4=c+1
c=.t4
.L5:
```
What to observe:
- `b = flag` widens `bool` to `int` with `int(flag)`; `a = 5` widens `int` to `float`.
- `if(flag)`: the condition is already `bool`, so it is used directly.
- `if(b)`: `b` is `int`, so it is coerced to `bool` by the test `b != 0`.
- `a = a+1`: the constant `1` is widened to `float(1)` before the addition.


## 5. Conclusion

A symbol table plus a ranking of types (`bool < int < float`) is enough to type-check expressions and to insert implicit widening conversions during code generation. Narrowing conversions are rejected, and a non-boolean condition in `if (a)` is converted with a non-zero test.

