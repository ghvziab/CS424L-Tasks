%option noyywrap
%{
/* Lab 10 - Task 01 lexer.
 *
 * Adds the OR operator to the Example lexer:
 *   &&   -> T_AND
 *   ||   -> T_OR
 *   !    -> '!'        (returned literally; note "!=" is matched first as a relop)
 *   < <= > >= == !=    -> T_RELOP
 */
#include <cstdio>
#include <iostream>
#include <string>
#include "ast.h"
#include "task01.tab.h"
using namespace std;
%}
alpha    [a-zA-Z_]
alphanum [0-9a-zA-Z_]
digit    [0-9]
%%
[ \t\r]+                ; /* ignore whitespace */
\n                      ; /* ignore newlines   */
"if"                    { return T_IF; }
"&&"                    { return T_AND; }
"||"                    { return T_OR; }
"<="|">="|"=="|"!="|"<"|">"  { yylval.relop = new std::string(yytext); return T_RELOP; }
{alpha}{alphanum}*      { yylval.id = new std::string(yytext); return T_ID; }
{digit}+                { yylval.value = atoi(yytext); return NUM; }
[-+*/();=!]             { return *yytext; }
.                       { return *yytext; }
%%
