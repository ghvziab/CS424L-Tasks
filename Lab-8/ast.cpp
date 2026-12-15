#include "ast.h"
#include <iostream>
using namespace std;

namespace ast {

static int tempCount = 0, labelCount = 0;
string Temp()  { return "t" + to_string(tempCount++); }
string Label() { return "L" + to_string(labelCount++); }

string id::gen()  { return name; }
string num::gen() { return to_string(value); }

string op::gen() {
    string t = Temp();            // reserve temp first (gives t0 for the root)
    string a = l->gen();
    string b = r->gen();
    cout << t << " = " << a << " " << o << " " << b << endl;
    return t;
}

string assign::gen() {
    string v = rhs->gen();
    cout << lhs->name << " = " << v << endl;
    return lhs->name;
}

void eval::gen() { e->gen(); }

void seq::gen() {
    if (first)  first->gen();
    if (second) second->gen();
}

void if_stmt::gen() {
    string c = cond->gen();
    string end = Label();
    cout << "ifFalse " << c << " goto " << end << endl;
    if (body) body->gen();
    cout << end << ":" << endl;
}

void while_stmt::gen() {
    string top = Label(), end = Label();
    cout << top << ":" << endl;
    string c = cond->gen();
    cout << "ifFalse " << c << " goto " << end << endl;
    if (body) body->gen();
    cout << "goto " << top << endl;
    cout << end << ":" << endl;
}

void do_while_stmt::gen() {
    string top = Label();
    cout << top << ":" << endl;
    if (body) body->gen();
    string c = cond->gen();
    cout << "if " << c << " goto " << top << endl;
}

}
