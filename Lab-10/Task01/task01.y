%{
/* Lab 10 - Task 01 (Exercise 1): complete set of logical operators.
 *
 * Extends the Example's boolean grammar with the OR (||) and NOT (!) operators
 * and parentheses around a boolean expression, so a full condition such as
 *      if( (a<b && c<d) || !(e<f) )  ...
 * can be translated with short-circuit jumping code (see ast.h).
 *
 *   B -> B && B | B || B | ! B | ( B ) | expr relop expr
 *
 * Precedence (low to high): || , && , ! . This makes && bind tighter than ||
 * and makes ! the tightest, matching C.
 */
#include <cstdio>
#include <iostream>
#include <string>
#include "ast.h"
using namespace std;

int yylex(void);
extern FILE* yyin;
void yyerror(const char *);
%}

%union {
    int value;
    std::string* id;
    std::string* relop;
    ast::expr* pe;
    ast::boolean_expr* be;
    ast::stmt* ps;
};

%token T_IF
%token T_AND
%token T_OR
%token <relop> T_RELOP
%token <id>    T_ID
%token <value> NUM
%type  <pe>    expr
%type  <be>    B
%type  <ps>    A
%type  <ps>    S
%type  <ps>    Seq

/* Arithmetic precedence. */
%left '+' '-'
%left '*' '/'
/* Logical precedence: || lowest, then &&, then unary ! highest. */
%left T_OR
%left T_AND
%right '!'

%%
P: Seq { $1->gen(); }
 ;

Seq: Seq S   { $$ = new ast::seq($1, $2); }
   | %empty  { $$ = NULL; }
   ;

S: A { $$ = $1; }
 | T_IF '(' B ')' S {
        $$ = new ast::if_stmt($3, $5);
   }
 ;

A: T_ID '=' expr ';' {
        ast::id* t = new ast::id(*$1);
        ast::expr* p = new ast::assign(t, $3);
        $$ = new ast::eval(p);
   }
 ;

expr: expr '+' expr { $$ = new ast::op("+", $1, $3); }
    | expr '*' expr { $$ = new ast::op("*", $1, $3); }
    | NUM           { $$ = new ast::num($1); }
    | T_ID          { $$ = new ast::id(*$1); }
    ;

B: B T_AND B           { $$ = new ast::logical_expr($1, $3, "&&"); }
 | B T_OR  B           { $$ = new ast::logical_expr($1, $3, "||"); }
 | '!' B               { $$ = new ast::not_expr($2); }
 | '(' B ')'           { $$ = $2; }
 | expr T_RELOP expr   { $$ = new ast::relational_expr($1, $3, *$2); }
 ;
%%

void yyerror(const char* error)
{
    std::cerr << error << "\n";
}

int main(int argc, char* argv[])
{
    if (argc == 2)
        yyin = fopen(argv[1], "r");
    yyparse();
    return 0;
}
