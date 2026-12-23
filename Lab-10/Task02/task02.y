%{
/* Lab 10 - Task 02 (Exercise 2): if / else statements.
 *
 * Adds an else branch to the if statement and a brace block { ... } so that a
 * branch may contain several statements and if/else can be deeply nested.
 *
 *   S -> if ( B ) S
 *      | if ( B ) S else S
 *      | { Seq }
 *      | id = expr ;
 *
 * The classic dangling-else ambiguity (which if does an else belong to?) is
 * resolved with precedence: the plain if is given a precedence LOWER than the
 * token 'else', so on seeing 'else' Bison SHIFTS, attaching it to the nearest
 * (innermost) if - exactly the C rule. See if_else_stmt in ast.h for the jump
 * layout; because every if/else allocates its own labels, the jumps stay
 * correct no matter how deeply the statements are nested.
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
%token T_ELSE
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

%left '+' '-'
%left '*' '/'
%left T_OR
%left T_AND
%right '!'

/* Dangling-else: a plain if is lower precedence than 'else', so 'else' is
 * shifted and binds to the innermost if. */
%nonassoc LOWER_THAN_ELSE
%nonassoc T_ELSE

%%
P: Seq { if ($1) $1->gen(); }
 ;

Seq: Seq S   { $$ = new ast::seq($1, $2); }
   | %empty  { $$ = NULL; }
   ;

S: A { $$ = $1; }
 | '{' Seq '}' {
        $$ = $2 ? $2 : new ast::seq(NULL, NULL);
   }
 | T_IF '(' B ')' S              %prec LOWER_THAN_ELSE {
        $$ = new ast::if_stmt($3, $5);
   }
 | T_IF '(' B ')' S T_ELSE S {
        $$ = new ast::if_else_stmt($3, $5, $7);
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
