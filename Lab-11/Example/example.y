%{
/* Lab 11 - Example: Type Checking and Type Coercion.
 *
 * Extends the Lab 10 translator with declarations and two types, int and
 * float. Declarations populate a symbol table; arithmetic operators and
 * assignments then type-check their operands and insert implicit int -> float
 * conversions (float(...)) where needed. See ast.h for the coercion rules.
 *
 *   program -> seq
 *   seq     -> seq stmt | e
 *   stmt    -> decl | id = expr ; | if ( B ) stmt
 *   decl    -> type id ;
 *   type    -> int | float
 *   expr    -> expr + expr | expr * expr | num | id
 *   B       -> B && B | expr relop expr
 *
 * Example input:
 *      float a; int b; int c;
 *      b = 2;  c = 3;  a = b+c;
 *      if(a+b<c && b+2<3) b=3;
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
%token T_INT
%token T_FLOAT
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
%left T_AND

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
 ;

/* A declaration records the identifier's type in the symbol table and emits
 * no code. */
D: Type T_ID ';' {
        ast::symtab[*$2] = *$1;
        $$ = new ast::decl();
   }
 ;

Type: T_INT   { $$ = new std::string("int"); }
    | T_FLOAT { $$ = new std::string("float"); }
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
