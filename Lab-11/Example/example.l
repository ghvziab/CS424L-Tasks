%option noyywrap
%{
/* Lab 11 - Example lexer.
 *
 * Adds the type keywords 'int' and 'float' to the Lab 10 lexer so that
 * declarations can be recognised.
 *   int   -> T_INT      float -> T_FLOAT
 *   if    -> T_IF       &&    -> T_AND
 *   < <= > >= == !=     -> T_RELOP
 */
#include <cstdio>
#include <iostream>
#include <string>
#include "ast.h"
#include "example.tab.h"
using namespace std;
%}
alpha    [a-zA-Z_]
alphanum [0-9a-zA-Z_]
digit    [0-9]
%%
[ \t\r]+                ; /* ignore whitespace */
\n                      ; /* ignore newlines   */
"if"                    { return T_IF; }
"int"                   { return T_INT; }
"float"                 { return T_FLOAT; }
"&&"                    { return T_AND; }
"<="|">="|"=="|"!="|"<"|">"  { yylval.relop = new std::string(yytext); return T_RELOP; }
{alpha}{alphanum}*      { yylval.id = new std::string(yytext); return T_ID; }
{digit}+                { yylval.value = atoi(yytext); return NUM; }
[-+*/();=]              { return *yytext; }
.                       { return *yytext; }
%%
