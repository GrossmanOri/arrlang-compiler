#define MAX_VARS 100

typedef enum {NoType=0, Scl, Arr} varType;

typedef struct {
	char* name;
	varType typ;
	int size;
} symEntry;

typedef struct {			/* txt = C code / array name, typ, size */
	char* txt;
	varType typ;
	int size;
} exprT;

extern symEntry SymTable[MAX_VARS];
