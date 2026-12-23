%option noyywrap
%{
/* Lab 10 - Example lexer. Feeds tokens to the Bison parser (example.y).
 *
 * In addition to the Lab 8 tokens it recognises
 *   &&                 -> T_AND
 *   < <= > >= == !=    -> T_RELOP  (the operator text is passed up in yylval)
 * Identifiers are returned as a heap std::string through yylval.id, numbers
 * as an int through yylval.value.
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
"&&"                    { return T_AND; }
"<="|">="|"=="|"!="|"<"|">"  { yylval.relop = new std::string(yytext); return T_RELOP; }
{alpha}{alphanum}*      { yylval.id = new std::string(yytext); return T_ID; }
{digit}+                { yylval.value = atoi(yytext); return NUM; }
[-+*/();=]              { return *yytext; }
.                       { return *yytext; }
%%
