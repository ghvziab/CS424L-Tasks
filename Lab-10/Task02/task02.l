%option noyywrap
%{
/* Lab 10 - Task 02 lexer.
 *
 * Adds the 'else' keyword and the brace characters to the Task 01 lexer.
 *   if   -> T_IF        else -> T_ELSE
 *   &&   -> T_AND       ||   -> T_OR
 *   { }  -> returned literally (block delimiters)
 */
#include <cstdio>
#include <iostream>
#include <string>
#include "ast.h"
#include "task02.tab.h"
using namespace std;
%}
alpha    [a-zA-Z_]
alphanum [0-9a-zA-Z_]
digit    [0-9]
%%
[ \t\r]+                ; /* ignore whitespace */
\n                      ; /* ignore newlines   */
"if"                    { return T_IF; }
"else"                  { return T_ELSE; }
"&&"                    { return T_AND; }
"||"                    { return T_OR; }
"<="|">="|"=="|"!="|"<"|">"  { yylval.relop = new std::string(yytext); return T_RELOP; }
{alpha}{alphanum}*      { yylval.id = new std::string(yytext); return T_ID; }
{digit}+                { yylval.value = atoi(yytext); return NUM; }
[-+*/(){};=!]           { return *yytext; }
.                       { return *yytext; }
%%
