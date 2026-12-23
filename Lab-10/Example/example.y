%{
/* Lab 10 - Example: Translating Logical and Relational Expressions
 *
 * A bottom-up (Bison) parser that builds a syntax tree and walks it to emit
 * three-address code. Logical and relational operators inside an if condition
 * are translated using JUMPING CODE (see ast.h): the && operator short-circuits
 * and the relational operators turn into conditional jumps.
 *
 *   program -> seq
 *   seq     -> seq stmt | e
 *   stmt    -> id = expr ;
 *   stmt    -> if ( B ) stmt
 *   expr    -> expr + expr | expr * expr | num | id
 *   B       -> B && B | expr relop expr
 *
 * For the input
 *      if(a+b<b+c&&c<d)
 *          a=1;
 *      a=2;
 * this prints the relational tests as conditional jumps, with the && handled
 * by a short-circuit jump to the false label.
 *
 * This Example only handles &&. The OR and NOT operators are an exercise
 * (Task 01); if/else is Task 02.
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

/* This sets the type of yylval. */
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
%token <relop> T_RELOP
%token <id>    T_ID
%token <value> NUM
%type  <pe>    expr
%type  <be>    B
%type  <ps>    A
%type  <ps>    S
%type  <ps>    Seq

/* Operators in increasing order of precedence. */
%left '+' '-'
%left '*' '/'
%left T_AND

%%
P: Seq {
        /* walk the syntax tree to generate code */
        $1->gen();
     }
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
