%{
#include <string>
#include <cstdlib>
#include "parser.tab.h"
%}
%option noyywrap
%%
"if"        { return T_IF; }
"while"     { return T_WHILE; }
"do"        { return T_DO; }
[0-9]+      { yylval.value = atoi(yytext); return NUM; }
[A-Za-z_][A-Za-z_0-9]* { yylval.id = new std::string(yytext); return T_ID; }
[ \t\r\n]+  { /* skip whitespace */ }
.           { return yytext[0]; }
%%
