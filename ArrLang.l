%{
#include <string.h>
#include "ArrLang.h"
#include "ArrLang.tab.h"
void yyerror (char *s);
int yylex();
%}
%option yylineno

%%
scl						{return t_SCL;}
arr						{return t_ARR;}
if						{return t_IF;}
else					{return t_ELSE;}
loop					{return t_LOOP;}
print					{return t_PRINT;}
\"[^\"\n]*\"				{yylval.str = strdup(yytext); return t_STRING;}
[a-zA-Z_][a-zA-Z0-9]{0,31}	{yylval.str = strdup(yytext); return t_ID;}
[a-zA-Z_][a-zA-Z0-9]*	{yyerror("identifier too long");}
[0-9]+					{yylval.num = atoi(yytext); return t_NUM;}
[{}()\[\];,=:#+\-*/~$!]	{return yytext[0];}
[ \t\r\n]				{}
.						{ECHO; yyerror ("unexpected character");}

%%
int yywrap (void) {return 1;}
