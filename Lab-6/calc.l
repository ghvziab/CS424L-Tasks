%option noyywrap
%{
#include <cstdlib>
#include "calc.tab.h"
%}
%%
[ \t\n]+              { /* ignore whitespace */ }
[0-9]+(\.[0-9]+)?     { yylval.value = atof(yytext); return NUM; }
.                     { return *yytext; }
%%
