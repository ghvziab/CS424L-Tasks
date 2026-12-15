#ifndef AST_H
#define AST_H

#include <string>
#include <iostream>
#include <cstdlib>
#include <sstream>

using namespace std;

namespace ast {

int t_idx = 0;
string temp() {
    stringstream ss;
    ss << "t." << t_idx++;
    return ss.str();
}

int l_idx = 0;
string label() {
    stringstream ss;
    ss << ".L" << l_idx++;
    return ss.str();
}

class node {
public:
    virtual ~node() {}
};

class stmt : public node {
public:
    virtual void gen() {}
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
    expr* lvalue() override {
        return this;
    }
    string str() override {
        return lexeme;
    }
};

class num : public expr {
public:
    int value;
    num(int n) : value(n) {}
    string str() override {
        stringstream t;
        t << value;
        return t.str();
    }
};

class if_stmt : public stmt {
public:
    expr *left;
    stmt *right;
    string l;
    if_stmt(expr* e, stmt* s) : left(e), right(s) {
        l = label();
    }
    void gen() override {
        expr* e = left->rvalue();
        cout << "ifFalse " << e->str() << " goto " << l << "\n";
        right->gen();
        cout << l << ":\n";
    }
};

class eval : public stmt {
public:
    expr* left;
    eval(expr* e) : left(e) {}
    void gen() override {
        left->rvalue();
    }
};

class seq : public stmt {
public:
    stmt* left;
    stmt* right;
    seq(stmt* l, stmt* r) : left(l), right(r) {}
    void gen() override {
        left->gen();
        if (right)
            right->gen();
    }
};

class op : public expr {
public:
    string _op;
    expr *left, *right;
    op(expr* l, expr* r, string op_str) : _op(op_str), left(l), right(r) {}
    expr* rvalue() override {
        expr* l = left->rvalue();
        expr* r = right->rvalue();
        id* tid = new id(temp());
        cout << tid->str() << "=" << l->str() << _op << r->str() << "\n";
        return tid;
    }
};

class assign : public expr {
public:
    expr *left, *right;
    assign(expr* l, expr* r) : left(l), right(r) {}
    expr* rvalue() override {
        expr* l = left->lvalue();
        expr* r = right->rvalue();
        cout << l->str() << "=" << r->str() << "\n";
        return r;
    }
};

} // namespace ast

#endif