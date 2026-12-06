%{
#include <cstdio>
#include <cstdlib>
#include <iostream>
using namespace std;
int yylex(void);
extern FILE *yyin;
void yyerror(const char *);
%}

%token NUM
/* operators appear in increasing order of precedence */
%left '+' '-'
%left '*' '/'

%%
exprlist : exprlist expr '\n'   { printf("result: %d\n", $2); }
         | /* empty */
         ;

expr : expr '+' expr   { $$ = $1 + $3; }
     | expr '*' expr   { $$ = $1 * $3; }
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
    yyparse();
    return 0;
}
