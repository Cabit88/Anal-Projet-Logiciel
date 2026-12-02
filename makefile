CC = gcc
CFLAGS = -Wall -Wextra -g -Isrc -Iobj
LDFLAGS = -lfl

YACC_BASE = tcp-2026-2027
LEX_SRC = src/TPC.flex
TREE_SRC = src/tree.c
EXEC = bin/tpcas

all: $(EXEC)

$(EXEC): obj/lex.yy.o obj/$(YACC_BASE).tab.o obj/tree.o
	mkdir -p bin
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

obj/$(YACC_BASE).tab.c: src/$(YACC_BASE).y
	mkdir -p obj
	bison -d src/$(YACC_BASE).y -o $@

obj/$(YACC_BASE).tab.h: obj/$(YACC_BASE).tab.c

obj/lex.yy.c: $(LEX_SRC) obj/$(YACC_BASE).tab.h
	mkdir -p obj
	flex -o $@ $<

obj/%.o: obj/%.c
	mkdir -p obj
	$(CC) $(CFLAGS) -c $< -o $@

obj/tree.o: $(TREE_SRC) src/tree.h
	mkdir -p obj
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -rf obj/* $(EXEC)

.PHONY: all clean