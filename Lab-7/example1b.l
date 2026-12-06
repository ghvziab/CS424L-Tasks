%option noyywrap
%{
#include <cstdio>
#include <cstdlib>
// token declarations are in the bison-generated header
#include "example1b.tab.h"
%}

%%
[ \t]+      ; /* ignore whitespace */
[0-9]+      { yylval = atoi(yytext); return NUM; }
\n          { return '\n'; }
.           { return *yytext; }
%%
