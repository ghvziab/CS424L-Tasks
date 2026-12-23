/* Lab 11 - Task 01 (Exercise 1): a bool type, true/false, and if(a).
 *
 * Extends the Lab 11 Example with:
 *   1. A new type 'bool' and two constants 'true' and 'false'.
 *   2. Implicit coercion of bool into int or float (bool is the narrowest
 *      type, so  bool -> int -> float).  bool -> int emits int(x) and
 *      bool -> float emits float(x).
 *   3. A single-argument if of the form  if ( expr ) S .  The condition must
 *      have type bool; if it does not, it is coerced to bool by testing
 *      whether the value is non-zero ( e != 0 ).
 *
 * Type ranks (narrow -> wide):  bool(0) < int(1) < float(2).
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

inline map<string, string> symtab;

inline int rank(const string& t) {
    if (t == "float") return 2;
    if (t == "int")   return 1;
    if (t == "bool")  return 0;
    return 1;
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
    string type = "int";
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

// Boolean constant: the two literals true and false, both of type bool.
class bool_const : public expr {
public:
    bool value;
    bool_const(bool b) : value(b) {
        type = "bool";
    }
    string str() {
        return value ? "true" : "false";
    }
};

/* Coerce (widen) an expression to the target type. Widening only:
 *   bool -> int    : emit  .t = int(e)
 *   bool -> float  : emit  .t = float(e)
 *   int  -> float  : emit  .t = float(e)
 * A narrowing conversion (e.g. float -> int) is an error.
 */
inline expr* widen(expr* e, const string& target) {
    if (e->type == target)
        return e;
    if (rank(e->type) < rank(target)) {
        id* t = new id(temp());
        t->type = target;
        cout << t->str() << "=" << target << "(" << e->str() << ")\n";
        return t;
    }
    cerr << "Type error: cannot coerce " << e->type
         << " to " << target << "\n";
    exit(1);
}

class op : public expr {
public:
    string _op;
    expr *left, *right;
    op(string o, expr* l, expr* r) : _op(o), left(l), right(r) {}
    expr* rvalue() {
        expr* l = left->rvalue();
        expr* r = right->rvalue();
        string rt = (rank(l->type) >= rank(r->type)) ? l->type : r->type;
        // bool is not an arithmetic result type: widen a bool operand to int.
        if (rt == "bool")
            rt = "int";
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

/* Wraps a plain expression used directly as a condition, e.g. if(a). The
 * condition must have type bool; if it does not, it is coerced to bool by
 * testing the value against zero (a non-zero value is true). */
class bool_cond : public boolean_expr {
public:
    expr* e;
    bool_cond(expr* x) : e(x) {}
    void jumping(string tlabel, string flabel) {
        expr* v = e->rvalue();
        if (v->type == "bool")
            cout << "if " << v->str() << " goto " << tlabel << "\n";
        else
            // coerce int/float to bool: true when non-zero
            cout << "if " << v->str() << " != 0 goto " << tlabel << "\n";
        cout << "goto " << flabel << "\n";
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
