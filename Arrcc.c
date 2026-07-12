#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "ArrLang.h"

extern int yyparse(void);

symEntry SymTable[MAX_VARS];

int main(void)
{
    fprintf(stdout, "#include <stdio.h>\n");
    fprintf(stdout, "#include <stdlib.h>\n");
    fprintf(stdout, "#include <string.h>\n\n");

    /* runtime helper functions, copied to the top of every generated program */

    fprintf(stdout, "void RT_printArr(int *a, int n)\n");
    fprintf(stdout, "{\n");
    fprintf(stdout, "	printf(\"[\");\n");
    fprintf(stdout, "	for (int i = 0; i < n; ++i)\n");
    fprintf(stdout, "	{\n");
    fprintf(stdout, "		if (i > 0) printf(\", \");\n");
    fprintf(stdout, "		printf(\"%%d\", a[i]);\n");
    fprintf(stdout, "	}\n");
    fprintf(stdout, "	printf(\"]\");\n");
    fprintf(stdout, "}\n");
    fprintf(stdout, "\n");
    fprintf(stdout, "void RT_revArr(int *a, int n)\n");
    fprintf(stdout, "{\n");
    fprintf(stdout, "	for (int i = 0, j = n-1; i < j; ++i, --j)\n");
    fprintf(stdout, "	{\n");
    fprintf(stdout, "		int t = a[i]; a[i] = a[j]; a[j] = t;\n");
    fprintf(stdout, "	}\n");
    fprintf(stdout, "}\n");
    fprintf(stdout, "\n");
    fprintf(stdout, "void RT_sortArr(int *a, int n)	/* bubble sort */\n");
    fprintf(stdout, "{\n");
    fprintf(stdout, "	for (int i = 0; i < n-1; ++i)\n");
    fprintf(stdout, "		for (int j = 0; j < n-1-i; ++j)\n");
    fprintf(stdout, "			if (a[j] > a[j+1])\n");
    fprintf(stdout, "			{\n");
    fprintf(stdout, "				int t = a[j]; a[j] = a[j+1]; a[j+1] = t;\n");
    fprintf(stdout, "			}\n");
    fprintf(stdout, "}\n");
    fprintf(stdout, "\n");
    fprintf(stdout, "void RT_arrOpScl(int *dst, int *src, int n, int s, char op)\n");
    fprintf(stdout, "{\n");
    fprintf(stdout, "	for (int i = 0; i < n; ++i)\n");
    fprintf(stdout, "		switch (op)\n");
    fprintf(stdout, "		{\n");
    fprintf(stdout, "		case '+': dst[i] = src[i] + s; break;\n");
    fprintf(stdout, "		case '-': dst[i] = src[i] - s; break;\n");
    fprintf(stdout, "		case '*': dst[i] = src[i] * s; break;\n");
    fprintf(stdout, "		case '/': dst[i] = src[i] / s; break;\n");
    fprintf(stdout, "		}\n");
    fprintf(stdout, "}\n");
    fprintf(stdout, "\n");
    fprintf(stdout, "void RT_arrOpArr(int *dst, int *a, int *b, int n, char op)\n");
    fprintf(stdout, "{\n");
    fprintf(stdout, "	for (int i = 0; i < n; ++i)\n");
    fprintf(stdout, "		switch (op)\n");
    fprintf(stdout, "		{\n");
    fprintf(stdout, "		case '+': dst[i] = a[i] + b[i]; break;\n");
    fprintf(stdout, "		case '-': dst[i] = a[i] - b[i]; break;\n");
    fprintf(stdout, "		case '*': dst[i] = a[i] * b[i]; break;\n");
    fprintf(stdout, "		case '/': dst[i] = a[i] / b[i]; break;\n");
    fprintf(stdout, "		}\n");
    fprintf(stdout, "}\n");
    fprintf(stdout, "\n");

    fprintf(stdout, "int main(void)\n");

    yyparse();          /* the program block generates its own { } */

    return 0;
}
