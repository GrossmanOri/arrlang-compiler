%{
#include <stdio.h>     /* C declarations used in actions */
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

#include "ArrLang.h"

extern char* yytext;
extern int yylineno;
static int idx=0;			/* next free slot in the symbol table */
static int tmpCnt=0;		/* counter for temporary array names */
static int loopCnt=0;		/* counter for loop variable names */
static int firstElem=1;		/* first element of a print statement */

//	===	CompileTime Helper Functions	=============================================
void yyerror (char *s);
int yylex();

void insert(char* varName, varType typ, int size);
symEntry* find(char* varName);
char* NewTemp(int size);					//declare a fresh temp array in the output
exprT SclConst(int num);
exprT VarExp(char* varName);
exprT LitExp(exprT lst);					//array literal [n1, n2, ...]
exprT ParenExp(exprT e);
exprT AddNum(exprT lst, int num);
exprT FirstNum(int num);

void GenerateSclDef(char* varName);
void GenerateArrDef(char* varName, int size);
void GenerateAssign(char* varName, exprT e);
void GenerateIf(exprT cond);
void GenerateLoop(exprT count);
void GeneratePrompt(char* str);
void GenerateElem(exprT e);
exprT GenerateBinOp(char op, exprT e1, exprT e2);
exprT GenerateConcat(exprT e1, exprT e2);
exprT GenerateIndex(exprT a, exprT i);
exprT GenerateRev(exprT e);
exprT GenerateSort(exprT e);
exprT GenerateSize(exprT e);

%}

%union {exprT e; char *str; int num;}         /* Yacc definitions */

%token <num> t_NUM
%token <str> t_ID t_STRING
%token t_SCL t_ARR t_IF t_ELSE t_LOOP t_PRINT

%type <e> EXPR NUM_LIST

%nonassoc t_IFX
%nonassoc t_ELSE

/* precedence, lowest first. ':' binds tighter than + - (needed for a:i-n) */
%left '+' '-'
%left ':'
%left '*' '/'
%left '#'
%right t_UNARY

%%
/* descriptions of expected inputs     corresponding actions (in C) */
PROG :				BLOCK
	;
BLOCK :				'{'								{fprintf(stdout, "{\n");}
					STMT_LIST '}'					{fprintf(stdout, "}\n");}
	;
STMT_LIST :			STMT_LIST STMT
	|				STMT
	;
STMT :				t_SCL t_ID ';'					{GenerateSclDef($2);}
	|				t_ARR t_ID '{' t_NUM '}' ';'	{GenerateArrDef($2, $4);}
	|				EXPR ';'
	|				t_ID '=' EXPR ';'				{GenerateAssign($1, $3);}
	|				IF_STMT
	|				LOOP_STMT
	|				PRINT_STMT
	;
IF_STMT :			t_IF EXPR						{GenerateIf($2);}
					BLOCK ELSE_PART
	;
ELSE_PART :			t_ELSE							{fprintf(stdout, "else\n");}
					BLOCK
	|				%prec t_IFX
	;
LOOP_STMT :			t_LOOP EXPR						{GenerateLoop($2);}
					BLOCK
	;
PRINT_STMT :		t_PRINT t_STRING				{GeneratePrompt($2);}
					P_SEP ELEM_LIST ';'				{fprintf(stdout, "printf(\"\\n\");\n");}
	;
P_SEP :				':'
	|				','
	;
ELEM_LIST :			ELEM_LIST ',' ELEM
	|				ELEM
	;
ELEM :				EXPR							{GenerateElem($1);}
	;
EXPR :				t_NUM							{$$ = SclConst($1);}
	|				t_ID							{$$ = VarExp($1);}
	|				'[' NUM_LIST ']'				{$$ = LitExp($2);}
	|				EXPR '+' EXPR					{$$ = GenerateBinOp('+', $1, $3);}
	|				EXPR '-' EXPR					{$$ = GenerateBinOp('-', $1, $3);}
	|				EXPR '*' EXPR					{$$ = GenerateBinOp('*', $1, $3);}
	|				EXPR '/' EXPR					{$$ = GenerateBinOp('/', $1, $3);}
	|				EXPR '#' EXPR					{$$ = GenerateConcat($1, $3);}
	|				EXPR ':' EXPR					{$$ = GenerateIndex($1, $3);}
	|				'~' EXPR %prec t_UNARY			{$$ = GenerateRev($2);}
	|				'$' EXPR %prec t_UNARY			{$$ = GenerateSort($2);}
	|				'!' EXPR %prec t_UNARY			{$$ = GenerateSize($2);}
	|				'(' EXPR ')'					{$$ = ParenExp($2);}
	;
NUM_LIST :			NUM_LIST ',' t_NUM				{$$ = AddNum($1, $3);}
	|				t_NUM							{$$ = FirstNum($1);}
	;

%%
//	===	YACC Helper Functions	============================

void insert(char* varName, varType typ, int size)	//Symbol Table PUT <name, type, size>
{
	SymTable[idx].name = malloc(strlen(varName)+1);
	strcpy(SymTable[idx].name, varName);
	SymTable[idx].typ = typ;
	SymTable[idx].size = size;
	++idx;
}

symEntry* find(char* varName)						//Symbol Table GET entry by name
{
	for (int i=0 ; i<idx ; ++i)
		if (strcmp(SymTable[i].name, varName)==0)
			return &SymTable[i];
	return NULL;									//NULL if it doesn't exist
}

char* NewTemp(int size)			//declare a fresh temp array in the generated code
{
	char* name = malloc(16);
	sprintf(name, "_t_%d", ++tmpCnt);
	fprintf(stdout, "int %s[%d];\n", name, size);
	return name;
}

exprT SclConst(int num)
{
	exprT e;
	e.txt = malloc(16);
	sprintf(e.txt, "%d", num);
	e.typ = Scl;
	e.size = 0;
	return e;
}

exprT VarExp(char* varName)
{
	char msg[100];
	exprT e;
	symEntry* ent = find(varName);

	if (!ent) {
		sprintf(msg, "%s not defined", varName);
		yyerror(msg);
	}
	e.txt = varName;
	e.typ = ent->typ;
	e.size = ent->size;
	return e;
}

exprT LitExp(exprT lst)				//array literal: put the values in a temp array
{
	exprT e;
	e.typ = Arr;
	e.size = lst.size;
	e.txt = malloc(16);
	sprintf(e.txt, "_t_%d", ++tmpCnt);
	fprintf(stdout, "int %s[%d] = {%s};\n", e.txt, lst.size, lst.txt);
	return e;
}

exprT ParenExp(exprT e)
{
	exprT r = e;

	if (e.typ == Scl) {
		r.txt = malloc(strlen(e.txt)+3);
		sprintf(r.txt, "(%s)", e.txt);
	}
	return r;
}

exprT FirstNum(int num)
{
	exprT lst;
	lst.txt = malloc(16);
	sprintf(lst.txt, "%d", num);
	lst.typ = Arr;
	lst.size = 1;
	return lst;
}

exprT AddNum(exprT lst, int num)
{
	exprT r;
	r.txt = realloc(lst.txt, strlen(lst.txt)+16);
	sprintf(r.txt+strlen(r.txt), ", %d", num);
	r.typ = Arr;
	r.size = lst.size + 1;
	return r;
}

//	===	Code Generation Functions	===========================================

void GenerateSclDef(char* varName)					//scl variable definition
{
	insert(varName, Scl, 0);
	fprintf(stdout, "int %s = 0;\n", varName);
}

void GenerateArrDef(char* varName, int size)		//arr variable definition
{
	insert(varName, Arr, size);
	fprintf(stdout, "int %s[%d] = {0};\n", varName, size);
}

void GenerateAssign(char* varName, exprT e)
{
	char msg[100];
	symEntry* ent = find(varName);

	if (!ent) {
		sprintf(msg, "%s not defined", varName);
		yyerror(msg);
	}
	if (ent->typ != e.typ) {
		sprintf(msg, "type mismatch in assignment to %s", varName);
		yyerror(msg);
	}

	if (e.typ == Scl)
		fprintf(stdout, "%s = %s;\n", varName, e.txt);
	else {
		if (ent->size != e.size) {
			sprintf(msg, "size mismatch in assignment to %s", varName);
			yyerror(msg);
		}
		fprintf(stdout, "memcpy(%s, %s, %d * sizeof(int));\n", varName, e.txt, e.size);
	}
}

void GenerateIf(exprT cond)
{
	if (cond.typ != Scl)
		yyerror("if condition must be a scalar");
	fprintf(stdout, "if (%s)\n", cond.txt);
}

void GenerateLoop(exprT count)
{
	if (count.typ != Scl)
		yyerror("loop count must be a scalar");
	++loopCnt;
	fprintf(stdout, "for (int _l_%d = (%s); _l_%d > 0; --_l_%d)\n",
			loopCnt, count.txt, loopCnt, loopCnt);
}

void GeneratePrompt(char* str)						//str still holds the quotes
{
	str[strlen(str)-1] = '\0';						//drop closing quote
	if (str[1] != '\0')								//empty prompt - no ':' printed
		fprintf(stdout, "printf(\"%s: \");\n", str+1);
	firstElem = 1;
}

void GenerateElem(exprT e)
{
	if (!firstElem)
		fprintf(stdout, "printf(\" \");\n");
	firstElem = 0;

	if (e.typ == Scl)
		fprintf(stdout, "printf(\"%%d\", %s);\n", e.txt);
	else
		fprintf(stdout, "RT_printArr(%s, %d);\n", e.txt, e.size);
}

exprT GenerateBinOp(char op, exprT e1, exprT e2)
{
	char msg[100];
	exprT r = {NULL, NoType, 0};

	if (e1.typ == Scl && e2.typ == Scl) {			//as in C
		r.typ = Scl;
		r.size = 0;
		r.txt = malloc(strlen(e1.txt)+strlen(e2.txt)+6);
		sprintf(r.txt, "%s %c %s", e1.txt, op, e2.txt);
		return r;
	}

	if (e1.typ == Arr && e2.typ == Scl) {			//op on each element
		r.typ = Arr;
		r.size = e1.size;
		r.txt = NewTemp(e1.size);
		fprintf(stdout, "RT_arrOpScl(%s, %s, %d, %s, '%c');\n",
				r.txt, e1.txt, e1.size, e2.txt, op);
		return r;
	}

	if (e1.typ == Arr && e2.typ == Arr) {			//element by element
		if (e1.size != e2.size) {
			sprintf(msg, "array sizes must be equal for '%c'", op);
			yyerror(msg);
		}
		r.typ = Arr;
		r.size = e1.size;
		r.txt = NewTemp(e1.size);
		fprintf(stdout, "RT_arrOpArr(%s, %s, %s, %d, '%c');\n",
				r.txt, e1.txt, e2.txt, e1.size, op);
		return r;
	}

	sprintf(msg, "scalar %c array is not supported", op);
	yyerror(msg);
	return r;
}

exprT GenerateConcat(exprT e1, exprT e2)
{
	exprT r;

	if (e1.typ != Arr || e2.typ != Arr)
		yyerror("'#' expects two arrays");

	r.typ = Arr;
	r.size = e1.size + e2.size;
	r.txt = NewTemp(r.size);
	fprintf(stdout, "memcpy(%s, %s, %d * sizeof(int));\n", r.txt, e1.txt, e1.size);
	fprintf(stdout, "memcpy(%s + %d, %s, %d * sizeof(int));\n", r.txt, e1.size, e2.txt, e2.size);
	return r;
}

exprT GenerateIndex(exprT a, exprT i)
{
	exprT r;

	if (a.typ != Arr || i.typ != Scl)
		yyerror("':' expects <arr>:<scl>");

	r.typ = Scl;
	r.size = 0;
	r.txt = malloc(strlen(a.txt)+strlen(i.txt)+4);
	sprintf(r.txt, "%s[%s]", a.txt, i.txt);
	return r;
}

exprT GenerateRev(exprT e)							//in-place
{
	if (e.typ != Arr)
		yyerror("'~' expects an array");
	fprintf(stdout, "RT_revArr(%s, %d);\n", e.txt, e.size);
	return e;
}

exprT GenerateSort(exprT e)							//in-place
{
	if (e.typ != Arr)
		yyerror("'$' expects an array");
	fprintf(stdout, "RT_sortArr(%s, %d);\n", e.txt, e.size);
	return e;
}

exprT GenerateSize(exprT e)			//size of array
{
	exprT r;

	if (e.typ != Arr)
		yyerror("'!' expects an array");

	r.typ = Scl;
	r.size = 0;
	r.txt = malloc(16);
	sprintf(r.txt, "%d", e.size);
	return r;
}

void yyerror(char *s)
{
	fprintf(stderr, "%s in line %d... bye\n", s, yylineno);
	exit(1);
}
