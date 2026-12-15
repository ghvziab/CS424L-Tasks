#ifndef AST_H
#define AST_H
#include <string>

namespace ast {

std::string Temp();    // new temporary: t0, t1, ...
std::string Label();   // new label: L0, L1, ...

// Expressions: gen() prints code and returns the operand holding the result
struct expr {
    virtual ~expr() {}
    virtual std::string gen() = 0;
};

// Statements: gen() prints code
struct stmt {
    virtual ~stmt() {}
    virtual void gen() = 0;
};

struct id : expr {
    std::string name;
    id(const std::string &n) : name(n) {}
    std::string gen();
};

struct num : expr {
    int value;
    num(int v) : value(v) {}
    std::string gen();
};

struct op : expr {
    std::string o; expr *l, *r;
    op(const std::string &o, expr *l, expr *r) : o(o), l(l), r(r) {}
    std::string gen();
};

struct assign : expr {
    id *lhs; expr *rhs;
    assign(id *l, expr *r) : lhs(l), rhs(r) {}
    std::string gen();
};

struct eval : stmt {          // expression used as a statement
    expr *e;
    eval(expr *e) : e(e) {}
    void gen();
};

struct seq : stmt {
    stmt *first, *second;
    seq(stmt *a, stmt *b) : first(a), second(b) {}
    void gen();
};

struct if_stmt : stmt {
    expr *cond; stmt *body;
    if_stmt(expr *c, stmt *b) : cond(c), body(b) {}
    void gen();
};

struct while_stmt : stmt {
    expr *cond; stmt *body;
    while_stmt(expr *c, stmt *b) : cond(c), body(b) {}
    void gen();
};

struct do_while_stmt : stmt {
    stmt *body; expr *cond;
    do_while_stmt(stmt *b, expr *c) : body(b), cond(c) {}
    void gen();
};

}
#endif
