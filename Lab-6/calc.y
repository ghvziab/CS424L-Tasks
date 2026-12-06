%{
#include <cstdio>
#include <cstdlib>
#include <iostream>
using namespace std;

int yylex(void);
extern FILE* yyin;
void yyerror(const char*);
%}

%union {
  double value;
}
%token <value> NUM
%type <value> expr term factor

%%

exprlist:
    exprlist expr ';'  { printf("%f\n", $2); }
  | /* empty */
  ;

expr:
    term                { $$ = $1; }
  | expr '+' term       { $$ = $1 + $3; }
  | expr '-' term       { $$ = $1 - $3; }
  ;

term:
    factor              { $$ = $1; }
  | term '*' factor     { $$ = $1 * $3; }
  | term '/' factor     { $$ = $1 / $3; }
  ;

factor:
    NUM                 { $$ = $1; }
  | '(' expr ')'        { $$ = $2; }
  ;

%%

void yyerror(const char* error) {
  cerr << error << "\n";
}

int main(int argc, char* argv[]) {
  if (argc == 2) {
    yyin = fopen(argv[1], "r");
    if (!yyin) {
      cerr << "Cannot open file: " << argv[1] << "\n";
      return 1;
    }
  }
  yyparse();
  return 0;
}
