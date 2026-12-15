%code requires {
#include "ast.h"
#include <string>
}
%{
#include <cstdio>
#include <iostream>
#include <string>
using namespace std;
int yylex(void);
extern FILE *yyin;
void yyerror(const char *);
%}

%union {
    int value;
    std::string *id;
    ast::expr *pe;
    ast::stmt *ps;
}

%token T_IF T_WHILE T_DO
%token <id> T_ID
%token <value> NUM
%type <pe> expr
%type <ps> S A Seq

%left '+' '-'
%left '*' '/'

%%
P : Seq { if ($1) $1->gen(); }
  ;

Seq : Seq S { $$ = new ast::seq($1, $2); }
    | %empty { $$ = NULL; }
    ;

S : A { $$ = $1; }
  | T_IF '(' expr ')' S { $$ = new ast::if_stmt($3, $5); }
  | T_WHILE '(' expr ')' S { $$ = new ast::while_stmt($3, $5); }
  | T_DO S T_WHILE '(' expr ')' ';' { $$ = new ast::do_while_stmt($2, $5); }
  | '{' Seq '}' { $$ = $2; }
  ;

A : T_ID '=' expr ';' {
      ast::id *t = new ast::id(*$1);
      ast::expr *p = new ast::assign(t, $3);
      $$ = new ast::eval(p);
  }
  ;

expr : expr '+' expr { $$ = new ast::op("+", $1, $3); }
     | expr '-' expr { $$ = new ast::op("-", $1, $3); }
     | expr '*' expr { $$ = new ast::op("*", $1, $3); }
     | expr '/' expr { $$ = new ast::op("/", $1, $3); }
     | '(' expr ')'  { $$ = $2; }
     | NUM           { $$ = new ast::num($1); }
     | T_ID          { $$ = new ast::id(*$1); }
     ;
%%
void yyerror(const char *error) { cout << error << endl; }

int main(int argc, char *argv[]) {
    if (argc == 2) {
        yyin = fopen(argv[1], "r");
        if (!yyin) { perror(argv[1]); return 1; }
    }
    yyparse();
    return 0;
}
