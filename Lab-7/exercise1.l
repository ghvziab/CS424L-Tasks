%option noyywrap
%{
#include <cstdio>
#include <cstdlib>
#include "exercise1.tab.h"
%}

%%
[ \t]+                  ; /* ignore whitespace */
[0-9]+(\.[0-9]+)?       {
                          /* yylval is a union */
                          yylval.value = atof(yytext);
                          return NUM;
                        }
\n                      { return '\n'; }
.                       { return *yytext; }
%%
