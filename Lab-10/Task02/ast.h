/* Lab 10 - Task 02 (Exercise 2): if / else statements.
 *
 * Builds on Task 01 (full set of logical operators) and adds an if/else
 * statement whose jumps work even when the statements are deeply nested.
 *
 *   if ( B ) S1 else S2    with a fresh ltrue / lfalse / lafter:
 *      B.jumping(ltrue, lfalse)
 *      ltrue:
 *          S1
 *          goto lafter          // skip the else branch
 *      lfalse:
 *          S2
 *      lafter:
 *
 * Because every if/else allocates its own three labels and the boolean nodes
 * take their true/false targets as parameters, nesting an if/else inside either
 * branch just threads a different set of labels through - the jumps stay
 * correct to any depth.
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

// if ( B ) then_body else else_body
class if_else_stmt : public stmt {
public:
    boolean_expr* cond;
    stmt* then_body;
    stmt* else_body;
    if_else_stmt(boolean_expr* c, stmt* t, stmt* e)
        : cond(c), then_body(t), else_body(e) {}
    void gen() {
        string ltrue = label();
        string lfalse = label();
        string lafter = label();
        cond->jumping(ltrue, lfalse);
        cout << ltrue << ":\n";
        then_body->gen();
        cout << "goto " << lafter << "\n";
        cout << lfalse << ":\n";
        else_body->gen();
        cout << lafter << ":\n";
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
