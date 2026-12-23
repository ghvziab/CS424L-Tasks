/* Lab 10 - Example: Translating Logical & Relational Expressions (jumping code)
 *
 * This header extends the Lab 8 syntax tree with special nodes for logical and
 * relational operators. Logical operators (&&, ||, !) never appear in the
 * generated code; they are translated using JUMPS ("jumping code"). Each
 * boolean node is given two inherited labels and emits code that:
 *
 *      jumps to  'tlabel'  when the condition is TRUE
 *      jumps to  'flabel'  when the condition is FALSE
 *
 * A relational node ( a < b ) is the base case; it emits
 *      if a < b goto tlabel
 *      goto flabel
 * A logical AND node ( B1 && B2 ) short-circuits: if B1 is false we jump
 * straight to flabel, otherwise we fall through and test B2.
 *
 *   B1 && B2  with (t, f):
 *      B1.jumping(mid, f)     // false  -> f, true -> fall through to mid
 *      mid:
 *      B2.jumping(t,   f)
 *
 * This Example only implements AND and the relational operators; OR and NOT
 * are added in Task 01. if/else is added in Task 02.
 *
 * NOTE on formatting: the handout prints some labels inline with the next
 * instruction (".L8:a=1"). To stay consistent with the Lab 8/9 code in this
 * project, labels are emitted on their own line here; the jump logic is
 * identical and the label numbers are illustrative.
 */
#include <string>
#include <iostream>
#include <cstdlib>
#include <sstream>
using namespace std;

namespace ast {

/* 'inline' lets this header be included in both translation units
 * (the Bison parser and the Flex lexer) without multiple-definition errors. */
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

// Binary arithmetic operator node (+, -, *, /). The temporary for the result
// is allocated BEFORE the operands are visited, which reproduces the Lab 8
// numbering (.t0=a+b then .t1=b+c).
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

/* ---------------------------------------------------------------------------
 * Boolean (logical / relational) expressions - translated with jumping code.
 * ------------------------------------------------------------------------- */

// Abstract base for everything that appears inside an if condition.
class boolean_expr : public node {
public:
    // Emit code that jumps to tlabel when the condition is true and to
    // flabel when it is false.
    virtual void jumping(string tlabel, string flabel) = 0;
};

// Relational test:  expr  <|<=|>|>=|==|!=  expr   (the base case of jumping).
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

// Logical AND:  B1 && B2   (short-circuit).
class logical_expr : public boolean_expr {
public:
    boolean_expr *left, *right;
    string _op;
    logical_expr(boolean_expr* l, boolean_expr* r, string o)
        : left(l), right(r), _op(o) {}
    void jumping(string tlabel, string flabel) {
        // B1 && B2 : if B1 is false jump to flabel, otherwise test B2.
        string mid = label();
        left->jumping(mid, flabel);
        cout << mid << ":\n";
        right->jumping(tlabel, flabel);
    }
};

/* ---------------------------------------------------------------------------
 * Statements
 * ------------------------------------------------------------------------- */

// if ( B ) S    - B is a boolean_expr translated with jumping code.
//      B.jumping(ltrue, lnext)
//      ltrue:
//          S
//      lnext:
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
