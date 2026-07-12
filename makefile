# ArrLang compiler - built and tested on MAC (flex + bison + gcc)

arrcc: lex.yy.c ArrLang.tab.c Arrcc.c
	gcc lex.yy.c ArrLang.tab.c Arrcc.c -o arrcc

lex.yy.c: ArrLang.tab.c ArrLang.l
	flex ArrLang.l

ArrLang.tab.c: ArrLang.y
	bison -d ArrLang.y

example.c: arrcc example.arr
	./arrcc < example.arr > example.c

example: example.c
	gcc example.c -o example

clean:
	rm -f lex.yy.c ArrLang.tab.c ArrLang.tab.h arrcc example example.c
