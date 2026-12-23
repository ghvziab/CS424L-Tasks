# Lab 10 — Translating Logical and Relational Expressions

| | |
|---|---|
| **Name** | Syed Ghazi Abbas |
| **Reg. No** | 2023679 |
| **Program** | Computer Science |
| **Lab Instructor** | Urooj Akmal |
| **Course** | Compiler Construction Lab (CS424L) |

---

## 1. Task

Translate logical and relational expressions inside `if` conditions into three-address code using **jumping code**. The Bison parser builds a syntax tree (`ast.h`), and walking the tree prints the code.

- **Example:** `&&` and the relational operators with a plain `if`.
- **Exercise 1 (Task01):** add `||`, `!` and parentheses.
- **Exercise 2 (Task02):** add `if / else` with `{ }` blocks, nested to any depth.

## 2. Approach

**Jumping code.** A condition is not evaluated to a value. It becomes conditional jumps to a *true* label or a *false* label:
- A relational test `a < b` becomes `if a < b goto Ltrue` followed by `goto Lfalse`.
- `B1 && B2`: if `B1` is true, fall into `B2`; if false, jump to the false label (short-circuit).
- `B1 || B2`: if `B1` is true, jump to the true label; if false, fall into `B2`.
- `!B`: swap the true and false labels.

**Precedence** (lowest to highest): `||`, `&&`, `!`, matching C.

**Dangling else (Task02).** The grammar `if (B) S` / `if (B) S else S` is ambiguous. A `%nonassoc LOWER_THAN_ELSE` below `%nonassoc T_ELSE` makes Bison shift on `else`, so it binds to the nearest `if`, as in C. Every `if/else` allocates its own labels, so deep nesting stays correct.

## 3. Commands (Linux Mint)

```bash
sudo apt install build-essential flex bison      # one time
```

Run from inside each folder (`Lab10/Example`, `Lab10/Task01`, `Lab10/Task02`), using that folder's name for `<name>` (`example`, `task01`, `task02`):

```bash
bison -d <name>.y
flex <name>.l
g++ <name>.tab.c lex.yy.c -o <name>
./<name> input.txt
```

For example, for Task01:

```bash
cd Lab10/Task01
bison -d task01.y
flex task01.l
g++ task01.tab.c lex.yy.c -o task01
./task01 input.txt
```

## 4. Results

### Example — `&&` with relational operators

Input:
```
if(a+b<b+c&&c<d)
a=1;
a=2;
```
Output:
```
.t0=a+b
.t1=b+c
if .t0 < .t1 goto .L2
goto .L1
.L2:
if c < d goto .L0
goto .L1
.L0:
a=1
.L1:
a=2
```
If the first test fails the code jumps straight to `.L1` (short-circuit), skipping `c < d` and `a=1`.


### Exercise 1 — `||`, `!` and parentheses (Task01)

Input:
```
if(a<b&&c<d||e<f)
x=1;
if(a<b||!(c<d&&e<f))
y=2;
z=3;
```
What to observe:
- Line 1 is `(a<b && c<d) || e<f`. If `a<b` or `c<d` fails, control goes on to test `e<f`. `x=1` runs when both of the first two hold, or when `e<f` holds.
- Line 3 uses `!( … )`, which is done by swapping the true and false labels, with no extra instructions. `y=2` runs when `a<b` holds, or when `c<d && e<f` does not hold.
- `z=3` runs in every case.


### Exercise 2 — `if / else`, nested (Task02)

Input (abridged):
```
if(a<b) x=1; else x=2;

if(a<b&&c<d)
{
  if(e<f) y=1;
  else { if(g<h) y=2; else y=3; }
}
else y=4;
z=5;
```
What to observe:
- After the `then` part, a `goto` skips over the `else` part (for example `x=1`, `goto .L2`, `.L1:`, `x=2`, `.L2:`).
- The inner `else` pairs with the nearest `if`. Each nesting level uses its own labels, so the jumps (`.L3` to `.L12`) do not clash.
- The outer `else` (`y=4`) is reached only when `a<b && c<d` fails. `z=5` always runs last.


## 5. Conclusion

Logical and relational expressions can be translated without computing boolean values by using jumping code with true and false labels. `&&` and `||` short-circuit, `!` just swaps the labels, and precedence declarations give C-like behaviour. Precedence also resolves the dangling-else ambiguity, so `if/else` statements nest correctly.
