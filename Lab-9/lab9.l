%option noyywrap
%{
#include <iostream>
#include <cstdlib>
#include <string>
#include "ast.h"

using namespace std;

const int T_IF    = 310;
const int T_OTHER = 320;
const int T_ID    = 350;
const int T_NUM   = 360;
const int T_RELOP = 370;
const int T_ADDOP = 380;
const int T_MULOP = 390;

int lookahead;
int line = 1;

void match(int);
void error();

ast::stmt* program();
ast::stmt* block();
ast::stmt* stmts();
ast::stmt* stmt();
ast::expr* expr();
ast::expr* rp();
ast::expr* rel();
ast::expr* add();
ast::op*   addp();
ast::expr* term();
ast::op*   termp();
ast::expr* factor();
%}

alpha     [a-zA-Z_]
alphanum  [0-9a-zA-Z_]
digit     [0-9]

%%
[ \t\r]+                ;
\n                      { line++; }
\<|\<=|\>=|==|\>|\!=    { return T_RELOP; }
\+|\-                   { return T_ADDOP; }
\*|\/                   { return T_MULOP; }
"if"                    { return T_IF; }
{alpha}{alphanum}*      { return T_ID; }
{digit}+                { return T_NUM; }
.                       { return *yytext; }
%%

int main(int argc, char* argv[]) {
    if (argc == 2) {
        yyin = fopen(argv[1], "r");
        if (!yyin) {
            perror("fopen");
            return 1;
        }
    }
    lookahead = yylex();
    ast::stmt* s = program();
    if (lookahead)
        error();
    s->gen();
    return 0;
}

ast::stmt* program() {
    return block();
}

ast::stmt* block() {
    if (lookahead == '{') {
        match('{');
        ast::stmt* s = stmts();
        match('}');
        return s;
    } else {
        error();
        return nullptr;
    }
}

ast::stmt* stmts() {
    switch (lookahead) {
        case T_ID:
        case T_IF: {
            ast::stmt* l = stmt();
            ast::stmt* r = stmts();
            return new ast::seq(l, r);
        }
        case '{': {
            ast::stmt* l = block();
            ast::stmt* r = stmts();
            return new ast::seq(l, r);
        }
        default:
            return nullptr;
    }
}

ast::stmt* stmt() {
    ast::expr* e;
    ast::stmt* s;
    switch (lookahead) {
        case T_ID:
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
        case '{':
            s = block();
            return s;
        default:
            error();
            return nullptr;
    }
}

ast::expr* expr() {
    switch (lookahead) {
        case T_ID:
        case T_NUM: {
            ast::expr* left = rel();
            ast::expr* right = rp();
            if (right == nullptr)
                return left;
            else
                return new ast::assign(left, right);
        }
        default:
            error();
            return nullptr;
    }
}

ast::expr* rp() {
    switch (lookahead) {
        case '=': {
            match('=');
            ast::expr* e = expr();
            return e;
        }
        case ')':
        case ';':
            return nullptr;
        default:
            error();
            return nullptr;
    }
}

ast::expr* rel() {
    return add();
}

ast::expr* add() {
    ast::expr* operand = term();
    ast::op* rest = addp();
    if (rest != nullptr) {
        rest->left = operand;
        return rest;
    }
    return operand;
}

ast::op* addp() {
    if (lookahead == T_ADDOP) {
        string sop = string(yytext);
        match(T_ADDOP);
        ast::expr* operand = term();
        ast::op* next = addp();
        ast::op* t_op = new ast::op(nullptr, nullptr, sop);
        if (next != nullptr) {
            next->left = operand;
            t_op->right = next;
        } else {
            t_op->right = operand;
        }
        return t_op;
    }
    return nullptr;
}

ast::expr* term() {
    ast::expr* operand = factor();
    ast::op* rest = termp();
    if (rest != nullptr) {
        rest->left = operand;
        return rest;
    }
    return operand;
}

ast::op* termp() {
    if (lookahead == T_MULOP) {
        string sop = string(yytext);
        match(T_MULOP);
        ast::expr* operand = factor();
        ast::op* next = termp();
        ast::op* t_op = new ast::op(nullptr, nullptr, sop);
        if (next != nullptr) {
            next->left = operand;
            t_op->right = next;
        } else {
            t_op->right = operand;
        }
        return t_op;
    }
    return nullptr;
}

ast::expr* factor() {
    string name(yytext);
    switch (lookahead) {
        case T_ID:
            match(T_ID);
            return new ast::id(name);
        case T_NUM: {
            int value = atoi(yytext);
            match(T_NUM);
            return new ast::num(value);
        }
        default:
            error();
            return nullptr;
    }
}

void match(int terminal) {
    if (lookahead == terminal) {
        lookahead = yylex();
    } else {
        error();
    }
}

void error() {
    cerr << "syntax error on line " << line << "\n";
    exit(1);
}