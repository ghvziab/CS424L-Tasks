%option noyywrap
%{
/* Lab 11 - Task 01 lexer.
 *
 * Adds the 'bool' type keyword and the 'true' / 'false' constants to the
 * Lab 11 lexer (which also recognises int, float, if, && and the relational
 * operators). || and ! are added so the full set of logical operators is
 * available inside conditions.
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
"int"                   { return T_INT; }
"float"                 { return T_FLOAT; }
"bool"                  { return T_BOOL; }
"true"                  { return T_TRUE; }
"false"                 { return T_FALSE; }
"&&"                    { return T_AND; }
"||"                    { return T_OR; }
"<="|">="|"=="|"!="|"<"|">"  { yylval.relop = new std::string(yytext); return T_RELOP; }
{alpha}{alphanum}*      { yylval.id = new std::string(yytext); return T_ID; }
{digit}+                { yylval.value = atoi(yytext); return NUM; }
[-+*/();=!]             { return *yytext; }
.                       { return *yytext; }
%%
