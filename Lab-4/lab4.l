%option noyywrap
%{
#include <cstdio>
#include <cstdlib>
#include <iostream>
#include "symtab.h"
using namespace std;

const int T_TYPE = 350;
const int T_ID = 351;
const int T_NUM = 352;

int look;
int line = 1;
sym_tab* top = NULL;

void program();
void block();
void decls();
void decl();
void stmts();
void stmt();
void expr();
void exprp();
void term();
void termp();
void factor();
void id();
void match(int t);
void error();
%}
letter [A-Za-z]
digit [0-9]
name {letter}({letter}|{digit})*
%%
[ \t\r]+           {}
\n                 { line++; }
int|float|bool|char { return T_TYPE; }
{name}             { return T_ID; }
{digit}+           { return T_NUM; }
.                  { return yytext[0]; }
%%

void match(int t) {
    if (look == t)
        look = yylex();
    else
        error();
}

void error() {
    cout << "syntax error on line " << line << "\n";
    exit(1);
}

void program() {
    block();
}

void block() {
    match('{');
    // start a new scope
    sym_tab* saved = top;
    top = new sym_tab(top);
    cout << "{\n";
    decls();
    stmts();
    match('}');
    // return to the outer scope
    delete top;
    top = saved;
    cout << "}\n";
}

void decls() {
    if (look == T_TYPE) {
        decl();
        decls();
    }
}

void decl() {
    string type(yytext);
    match(T_TYPE);
    string name(yytext);
    match(T_ID);
    match(';');

    sym_ent* s = new sym_ent;
    s->type = type;
    if (!top->put(name, s)) {
        delete s;
        cout << "multiple declarations of " << name << "\n";
        exit(1);
    }
}

void stmts() {
    if (look == '{' || look == T_ID) {
        stmt();
        stmts();
    }
}

void stmt() {
    if (look == '{') {
        block();
    }
    else if (look == T_ID) {
        id();
        match('=');
        cout << " = ";
        expr();
        match(';');
        cout << ";\n";
    }
    else
        error();
}

void id() {
    string name(yytext);
    sym_ent* s = top->get(name);
    if (s == NULL) {
        cout << "undeclared variable " << name << "\n";
        exit(1);
    }
    cout << name << ":" << s->type;
    match(T_ID);
}

void expr() {
    term();
    exprp();
}

void exprp() {
    if (look == '+') {
        match('+');
        cout << " + ";
        term();
        exprp();
    }
}

void term() {
    factor();
    termp();
}

void termp() {
    if (look == '*') {
        match('*');
        cout << " * ";
        factor();
        termp();
    }
}

void factor() {
    if (look == T_ID) {
        id();
    }
    else if (look == T_NUM) {
        cout << yytext;
        match(T_NUM);
    }
    else if (look == '(') {
        match('(');
        cout << "(";
        expr();
        match(')');
        cout << ")";
    }
    else
        error();
}

int main(int argc, char* argv[]) {
    if (argc != 2) {
        cout << "use: " << argv[0] << " file\n";
        return 1;
    }
    yyin = fopen(argv[1], "r");
    if (yyin == NULL) {
        cout << "file not found\n";
        return 1;
    }
    look = yylex();
    program();
    if (look != 0)
        error();
    cout << "valid input\n";
    fclose(yyin);
    return 0;
}