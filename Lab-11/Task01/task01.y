%{
/* Lab 11 - Task 01 (Exercise 1): bool type, true/false, and if(a).
 *
 * Extends the Lab 11 Example with a bool type and its two constants, implicit
 * coercion of bool into int/float, and a single-argument if whose condition is
 * coerced to bool (see ast.h).
 *
 *   type -> int | float | bool
 *   expr -> ... | true | false
 *   B    -> B && B | B || B | ! B | ( B ) | expr relop expr
 *   S    -> if ( B ) S          (boolean condition, as in Lab 10)
 *         | if ( expr ) S        (single argument - coerced to bool)
 *
 * The two if forms share the prefix 'if ( expr'; Bison decides between them by
 * the token that follows the first expression: a relational operator continues
 * building a boolean expression B, while ')' takes the single-argument form.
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
%token T_INT
%token T_FLOAT
%token T_BOOL
%token T_TRUE
%token T_FALSE
%token <relop> T_RELOP
%token <id>    T_ID
%token <value> NUM
%type  <pe>    expr
%type  <be>    B
%type  <id>    Type
%type  <ps>    D
%type  <ps>    A
%type  <ps>    S
%type  <ps>    Seq

%left '+' '-'
%left '*' '/'
%left T_OR
%left T_AND
%right '!'

%%
P: Seq { if ($1) $1->gen(); }
 ;

Seq: Seq S   { $$ = new ast::seq($1, $2); }
   | %empty  { $$ = NULL; }
   ;

S: A { $$ = $1; }
 | D { $$ = $1; }
 | T_IF '(' B ')' S {
        $$ = new ast::if_stmt($3, $5);
   }
 | T_IF '(' expr ')' S {
        /* single-argument if: coerce the expression to a bool condition */
        $$ = new ast::if_stmt(new ast::bool_cond($3), $5);
   }
 ;

D: Type T_ID ';' {
        ast::symtab[*$2] = *$1;
        $$ = new ast::decl();
   }
 ;

Type: T_INT   { $$ = new std::string("int"); }
    | T_FLOAT { $$ = new std::string("float"); }
    | T_BOOL  { $$ = new std::string("bool"); }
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
    | T_TRUE        { $$ = new ast::bool_const(true); }
    | T_FALSE       { $$ = new ast::bool_const(false); }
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
