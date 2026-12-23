/* Lab 10 - Task 01 (Exercise 1): the COMPLETE set of logical operators.
 *
 * The Example only translated the AND operator. This task completes the set
 * by adding OR (||) and NOT (!) as jumping code, so a condition such as
 *      (a<b && c<d) || !(e<f)
 * is translated with correct short-circuit jumps.
 *
 * Jumping-code rules (each boolean node jumps to tlabel when true, flabel when
 * false):
 *
 *   B1 && B2  with (t, f):          B1 || B2  with (t, f):
 *      B1.jumping(mid, f)              B1.jumping(t, mid)   // true  short-circuits
 *      mid:                            mid:
 *      B2.jumping(t,   f)              B2.jumping(t, f)
 *
 *   ! B       with (t, f):  B.jumping(f, t)   // simply swap the two labels
 */
#include <string>
#include <iostream>
#include <cstdlib>
#include <sstream>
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

class node {
};

class stmt : public node {
public:
    virtual void gen() {
    }
};

class expr : public node {
public:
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
    id(string name) : lexeme(name) {}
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
    num(int n) : value(n) {}
    string str() {
        stringstream t;
        t << value;
        return t.str();
    }
};

class op : public expr {
public:
    string _op;
    expr *left, *right;
    op(string o, expr* l, expr* r) : _op(o), left(l), right(r) {}
    expr* rvalue() {
        id* tid = new id(temp());
        expr* l = left->rvalue();
        expr* r = right->rvalue();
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
        cout << l->str() << "=" << r->str() << "\n";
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

// Handles both AND (&&) and OR (||): the operator string selects the scheme.
class logical_expr : public boolean_expr {
public:
    boolean_expr *left, *right;
    string _op;
    logical_expr(boolean_expr* l, boolean_expr* r, string o)
        : left(l), right(r), _op(o) {}
    void jumping(string tlabel, string flabel) {
        string mid = label();
        if (_op == "&&") {
            // If the left side is false, the whole AND is false -> flabel.
            left->jumping(mid, flabel);
            cout << mid << ":\n";
            right->jumping(tlabel, flabel);
        } else { // "||"
            // If the left side is true, the whole OR is true -> tlabel.
            left->jumping(tlabel, mid);
            cout << mid << ":\n";
            right->jumping(tlabel, flabel);
        }
    }
};

// Logical NOT (!B): swap the true and false labels.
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
