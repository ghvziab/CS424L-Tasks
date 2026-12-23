/* Lab 11 - Example: Type Checking and Type Coercion.
 *
 * Builds on the Lab 10 jumping-code translator and adds basic type checking
 * and type coercion. The language now has two types, int and float, introduced
 * by declarations:
 *      float a;
 *      int   b;
 * The declared type of every identifier is kept in a symbol table (symtab) and
 * every expression node carries a 'type'.
 *
 * Type coercion is the implicit conversion int -> float. An int may be widened
 * to a float (using an assumed conversion function 'float(...)'), but the
 * reverse (float -> int) is INVALID and reported as an error.
 *
 *   - op (a + b):  the result type is the LARGER of the two operand types; the
 *                  smaller operand is widened with float(...).
 *   - assign (a = e): the right side is coerced to the type of the left side;
 *                  assigning a float to an int is an error.
 *
 * For example, with 'float a; int b; int c;' the statement  a = b + c;  gives
 *      .t0=b+c            (b+c is int)
 *      .t1=float(.t0)     (widen the int result to float)
 *      a=.t1
 * and inside a condition  a + b  (a float, b int) gives
 *      .tK=float(b)
 *      .tM=a+.tK
 */
#include <string>
#include <iostream>
#include <cstdlib>
#include <sstream>
#include <map>
using namespace std;

namespace ast {

inline int t_idx = 0;
inline string temp() {
    stringstream ss;
    ss << ".t" << t_idx++;
    return ss.str();
}

inline int l_idx = 0;
inline string label() {
    stringstream ss;
    ss << ".L" << l_idx++;
    return ss.str();
}

/* Symbol table: identifier name -> declared type ("int" or "float"). It is
 * populated by declarations while the parser reduces them, and read back when
 * an identifier is used in an expression. */
inline map<string, string> symtab;

/* Rank of a type for coercion. A higher rank is a "wider" type, so float is
 * wider than int. (bool is added in Task 01.) */
inline int rank(const string& t) {
    if (t == "float") return 2;
    if (t == "int")   return 1;
    if (t == "bool")  return 0;
    return 1; // default to int for anything undeclared
}

class node {
};

class stmt : public node {
public:
    virtual void gen() {
    }
};

class expr : public node {
public:
    string type = "int";           // every expression carries a type
    virtual expr* lvalue() {
        cerr << "Error: invalid lvalue\n";
        exit(1);
    }
    virtual expr* rvalue() {
        return this;
    }
    virtual string str() {
        return "Not implemented";
    }
};

class id : public expr {
public:
    string lexeme;
    id(string name) : lexeme(name) {
        // the type of an identifier is its declared type
        if (symtab.count(name))
            type = symtab[name];
    }
    expr* lvalue() {
        return this;
    }
    string str() {
        return lexeme;
    }
};

class num : public expr {
public:
    int value;
    num(int n) : value(n) {
        type = "int";
    }
    string str() {
        stringstream t;
        t << value;
        return t.str();
    }
};

/* Coerce (widen) an expression to the target type.
 *   int   -> float : emit  .t = float(e)   and return the new temp
 *   same type      : nothing to do
 *   float -> int   : error (narrowing is not allowed)
 */
inline expr* widen(expr* e, const string& target) {
    if (e->type == target)
        return e;
    if (rank(e->type) < rank(target)) {
        // widening: wrap in the target's conversion function
        id* t = new id(temp());
        t->type = target;
        cout << t->str() << "=" << target << "(" << e->str() << ")\n";
        return t;
    }
    cerr << "Type error: cannot coerce " << e->type
         << " to " << target << "\n";
    exit(1);
}

/* Binary arithmetic operator with type checking + coercion. The result type is
 * the wider of the two operands; the narrower operand is widened first. The
 * result temporary is allocated AFTER the operands so their types are known. */
class op : public expr {
public:
    string _op;
    expr *left, *right;
    op(string o, expr* l, expr* r) : _op(o), left(l), right(r) {}
    expr* rvalue() {
        expr* l = left->rvalue();
        expr* r = right->rvalue();
        string rt = (rank(l->type) >= rank(r->type)) ? l->type : r->type;
        l = widen(l, rt);
        r = widen(r, rt);
        id* tid = new id(temp());
        tid->type = rt;
        cout << tid->str() << "=" << l->str() << _op << r->str() << "\n";
        return tid;
    }
};

class assign : public expr {
public:
    expr *left, *right;
    assign(expr* l, expr* r) : left(l), right(r) {}
    expr* rvalue() {
        expr* l = left->lvalue();
        expr* r = right->rvalue();
        // coerce the right-hand side to the type of the left-hand side
        r = widen(r, l->type);
        cout << l->str() << "=" << r->str() << "\n";
        type = l->type;
        return r;
    }
};

/* ---- Boolean (logical / relational) expressions : jumping code ---- */

class boolean_expr : public node {
public:
    virtual void jumping(string tlabel, string flabel) = 0;
};

class relational_expr : public boolean_expr {
public:
    expr *left, *right;
    string relop;
    relational_expr(expr* l, expr* r, string op)
        : left(l), right(r), relop(op) {}
    void jumping(string tlabel, string flabel) {
        expr* l = left->rvalue();
        expr* r = right->rvalue();
        cout << "if " << l->str() << " " << relop << " " << r->str()
             << " goto " << tlabel << "\n";
        cout << "goto " << flabel << "\n";
    }
};

class logical_expr : public boolean_expr {
public:
    boolean_expr *left, *right;
    string _op;
    logical_expr(boolean_expr* l, boolean_expr* r, string o)
        : left(l), right(r), _op(o) {}
    void jumping(string tlabel, string flabel) {
        string mid = label();
        if (_op == "&&") {
            left->jumping(mid, flabel);
            cout << mid << ":\n";
            right->jumping(tlabel, flabel);
        } else { // "||"
            left->jumping(tlabel, mid);
            cout << mid << ":\n";
            right->jumping(tlabel, flabel);
        }
    }
};

class not_expr : public boolean_expr {
public:
    boolean_expr* operand;
    not_expr(boolean_expr* b) : operand(b) {}
    void jumping(string tlabel, string flabel) {
        operand->jumping(flabel, tlabel);
    }
};

/* ---- Statements ---- */

class if_stmt : public stmt {
public:
    boolean_expr* cond;
    stmt* body;
    if_stmt(boolean_expr* c, stmt* s) : cond(c), body(s) {}
    void gen() {
        string ltrue = label();
        string lnext = label();
        cond->jumping(ltrue, lnext);
        cout << ltrue << ":\n";
        body->gen();
        cout << lnext << ":\n";
    }
};

class eval : public stmt {
public:
    expr* left;
    eval(expr* e) : left(e) {}
    void gen() {
        left->rvalue();
    }
};

// A declaration produces no code; it only records the type in the symbol
// table (done in the parser action). This node is just a no-op placeholder.
class decl : public stmt {
public:
    void gen() {
    }
};

class seq : public stmt {
public:
    stmt* left;
    stmt* right;
    seq(stmt* l, stmt* r) : left(l), right(r) {}
    void gen() {
        if (left)
            left->gen();
        if (right)
            right->gen();
    }
};

}
