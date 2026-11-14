%option noyywrap
%{
#include <cstdio>
#include <cstdlib>
#include <iostream>
#include "ast.h"
using namespace std;

const int T_IF = 310;
const int T_WHILE = 311;
const int T_DO = 312;
const int T_ID = 350;
const int T_NUM = 360;
int look;
int line = 1;

void match(int t);
void error();
ast::stmt* program();
ast::stmt* block();
ast::stmt* stmts();
ast::stmt* stmt();
ast::expr* expr();
ast::expr* rp();
ast::expr* rel();
ast::expr* factor();
%}
alpha [a-zA-Z_]
alphanum [a-zA-Z0-9_]
digit [0-9]
%%
[ \t\r]+          {}
\n                { line++; }
"if"              { return T_IF; }
"while"           { return T_WHILE; }
"do"              { return T_DO; }
{alpha}{alphanum}* { return T_ID; }
{digit}+          { return T_NUM; }
.                 { return yytext[0]; }
%%

void match(int t) {
    if (look == t)
        look = yylex();
    else
        error();
}

void error() {
    cerr << "syntax error on line " << line << "\n";
    exit(1);
}

ast::stmt* program() {
    return block();
}

ast::stmt* block() {
    match('{');
    ast::stmt* s = stmts();
    match('}');
    return s;
}

ast::stmt* stmts() {
    if (look == T_ID || look == T_NUM || look == T_IF ||
        look == T_WHILE || look == T_DO || look == '{') {
        ast::stmt* left = stmt();
        ast::stmt* right = stmts();
        return new ast::seq(left, right);
    }
    return NULL;
}

ast::stmt* stmt() {
    ast::expr* e;
    ast::stmt* s;
    switch (look) {
        case T_ID:
        case T_NUM:
            e = expr();
            match(';');
            return new ast::eval(e);
        case T_IF:
            match(T_IF);
            match('(');
            e = expr();
            match(')');
            s = stmt();
            return new ast::if_stmt(e, s);
        case T_WHILE:
            match(T_WHILE);
            match('(');
            e = expr();
            match(')');
            s = stmt();
            return new ast::while_stmt(e, s);
        case T_DO:
            match(T_DO);
            s = stmt();
            match(T_WHILE);
            match('(');
            e = expr();
            match(')');
            match(';');
            return new ast::do_stmt(e, s);
        case '{':
            return block();
        default:
            error();
    }
    return NULL;
}

ast::expr* expr() {
    ast::expr* left = rel();
    ast::expr* right = rp();
    if (right == NULL)
        return left;
    return new ast::assign(left, right);
}

ast::expr* rp() {
    if (look == '=') {
        match('=');
        return expr();
    }
    if (look == ')' || look == ';')
        return NULL;
    error();
    return NULL;
}

ast::expr* rel() {
    return factor();
}

ast::expr* factor() {
    string name(yytext);
    if (look == T_ID) {
        match(T_ID);
        return new ast::id(name);
    }
    if (look == T_NUM) {
        int n = atoi(yytext);
        match(T_NUM);
        return new ast::num(n);
    }
    error();
    return NULL;
}

int main(int argc, char* argv[]) {
    if (argc != 2) {
        cerr << "use: " << argv[0] << " file\n";
        return 1;
    }
    yyin = fopen(argv[1], "r");
    if (yyin == NULL) {
        cerr << "file not found\n";
        return 1;
    }
    look = yylex();
    ast::stmt* s = program();
    if (look != 0)
        error();
    // generate code after parsing the whole input
    if (s) s->gen();
    fclose(yyin);
    return 0;
}