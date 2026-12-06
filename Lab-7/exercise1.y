%{
#include <cstdio>
#include <cstdlib>
#include <cmath>
#include <iostream>
using namespace std;
int yylex(void);
extern FILE *yyin;
void yyerror(const char *);
%}

/* type of yylval is now a union with a single double inside */
%union {
    double value;
}

%token <value> NUM
%type  <value> expr

/* operators appear in increasing order of precedence */
%left '+' '-'
%left '*' '/'
%right UMINUS          /* unary minus, binds tighter than * and / */
%right '^'             /* exponentiation: right associative, highest */

%%
exprlist : exprlist expr '\n'    { printf("result: %g\n", $2); }
         | exprlist error '\n'   { yyerrok; }   /* recover at end of line */
         | /* empty */
         ;

expr : expr '+' expr          { $$ = $1 + $3; }
     | expr '-' expr          { $$ = $1 - $3; }
     | expr '*' expr          { $$ = $1 * $3; }
     | expr '/' expr          {
                                 if ($3 == 0) {
                                     std::cerr << "error: division by zero\n";
                                     $$ = 0;
                                 } else
                                     $$ = $1 / $3;
                              }
     | expr '^' expr          { $$ = pow($1, $3); }
     | '-' expr %prec UMINUS  { $$ = -$2; }
     | '(' expr ')'           { $$ = $2; }
     | NUM                    { $$ = $1; }
     ;
%%
void yyerror(const char *error)
{
    std::cerr << error << "\n";
}

int main(int argc, char *argv[]) {
    if (argc == 2)
        yyin = fopen(argv[1], "r");
    yyparse();
    return 0;
}
