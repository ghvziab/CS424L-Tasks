%{
#include <cstdio>
#include <cstdlib>
#include <iostream>
using namespace std;
// declare lexical analyzer. This will be generated using flex.
int yylex(void);
// input file pointer
extern FILE *yyin;
// This function is called on error
void yyerror(const char *);
%}

/* tokens are declared in the .y file */
%token NUM

%%
exprlist : exprlist expr '\n'   { printf("result: %d\n", $2); }
         | /* empty */
         ;

expr : expr '*' expr   { $$ = $1 * $3; }
     | expr '+' expr   { $$ = $1 + $3; }
     | NUM             { $$ = $1; }
     ;
%%
void yyerror(const char *error)
{
    std::cerr << error << "\n";
}

int main(int argc, char *argv[]) {
    if (argc == 2)
        yyin = fopen(argv[1], "r");
    // run parser
    yyparse();
    return 0;
}
