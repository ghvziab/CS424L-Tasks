#include <string>
#include <iostream>
#include <cstdlib>
#include <sstream>
using namespace std;

namespace ast {
int l_idx = 0;

string label() {
    stringstream s;
    s << ".L" << l_idx++;
    return s.str();
}

class node {};

class stmt : public node {
public:
    virtual void gen() {}
};

class expr : public node {
public:
    virtual expr* lvalue() {
        cerr << "invalid lvalue\n";
        exit(1);
    }
    virtual expr* rvalue() { return this; }
    virtual string str() { return ""; }
};

class if_stmt : public stmt {
public:
    expr* left;
    stmt* right;
    string end;

    if_stmt(expr* e, stmt* s) : left(e), right(s) {
        end = label();
    }
    void gen() {
        expr* e = left->rvalue();
        cout << "ifFalse " << e->str() << " goto " << end << "\n";
        if (right) right->gen();
        cout << end << ":\n";
    }
};

class while_stmt : public stmt {
public:
    expr* left;
    stmt* right;
    string start, end;

    while_stmt(expr* e, stmt* s) : left(e), right(s) {
        start = label();
        end = label();
    }
    void gen() {
        // check the condition before the body
        cout << start << ":\n";
        expr* e = left->rvalue();
        cout << "ifFalse " << e->str() << " goto " << end << "\n";
        if (right) right->gen();
        cout << "goto " << start << "\n";
        cout << end << ":\n";
    }
};

class do_stmt : public stmt {
public:
    expr* left;
    stmt* right;
    string start;

    do_stmt(expr* e, stmt* s) : left(e), right(s) {
        start = label();
    }
    void gen() {
        // run the body before checking the condition
        cout << start << ":\n";
        if (right) right->gen();
        expr* e = left->rvalue();
        cout << "if " << e->str() << " goto " << start << "\n";
    }
};

class eval : public stmt {
public:
    expr* left;
    eval(expr* e) : left(e) {}
    void gen() { left->rvalue(); }
};

class seq : public stmt {
public:
    stmt *left, *right;
    seq(stmt* l, stmt* r) : left(l), right(r) {}
    void gen() {
        if (left) left->gen();
        if (right) right->gen();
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

class id : public expr {
public:
    string name;
    id(string s) : name(s) {}
    expr* lvalue() { return this; }
    string str() { return name; }
};

class num : public expr {
public:
    int value;
    num(int n) : value(n) {}
    string str() {
        stringstream s;
        s << value;
        return s.str();
    }
};
}
