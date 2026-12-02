%{
#include <stdio.h>
#include "tree.h"
int yylex();
void yyerror(char *);
Node *root = NULL;
%}

%union {
    char byte;
    int num;
    char ident[64];
    char comp[3];
    Node * node;
}

%token <byte> CHARACTER ADDSUB DIVSTAR
%token <num> NUM
%token <ident> IDENT
%token <comp> ORDER EQ
%token OR
%token AND
%token IF ELSE RETURN TYPE VOID WHILE

%type <node> Prog DeclVars DeclFoncts

%%

Prog:  DeclVars DeclFoncts {
        $$ = makeNode(Prog);
        if ($1 != NULL) addChild($$, $1);
        if ($2 != NULL) addChild($$, $2);
        root = $$;
    }
    ;
DeclVars:
       DeclVars TYPE Declarateurs ';' { $$ = NULL; }
    |  { $$ = NULL; }
    ;
Declarateurs:
       Declarateurs ',' IDENT
    |  IDENT
    ;
DeclVarsLoc:
       DeclVarsLoc TYPE DeclarateursLoc ';'
    |
    ;
DeclarateursLoc:
       DeclarateursLoc ',' DeclarateurLoc
    |  DeclarateurLoc
    ;
DeclarateurLoc:
       IDENT
    |  IDENT '=' Exp
    ;
DeclFoncts:
       DeclFoncts DeclFonct { $$ = NULL; }
    |  { $$ = NULL; }
    ;
DeclFonct:
       EnTeteFonct Corps
    ;
EnTeteFonct:
       TYPE IDENT '(' Parametres ')'
    |  VOID IDENT '(' Parametres ')'
    ;
Parametres:
       VOID
    |  ListTypVar
    ;
ListTypVar:
       ListTypVar ',' TYPE IDENT
    |  TYPE IDENT
    ;
Corps: '{' DeclVarsLoc SuiteInstr '}'
    ;
SuiteInstr:
       SuiteInstr Instr
    |
    ;
Instr:
       IDENT '=' Exp ';'
    |  IF '(' Exp ')' Instr
    |  IF '(' Exp ')' Instr ELSE Instr
    |  WHILE '(' Exp ')' Instr
    |  IDENT '(' Arguments  ')' ';'
    |  RETURN Exp ';'
    |  RETURN ';'
    |  '{' SuiteInstr '}'
    |  ';'
    ;
Exp :  Exp OR TB
    |  TB
    ;
TB  :  TB AND FB
    |  FB
    ;
FB  :  FB EQ M
    |  M
    ;
M   :  M ORDER E
    |  E
    ;
E   :  E ADDSUB T
    |  T
    ;    
T   :  T DIVSTAR F 
    |  F
    ;
F   :  ADDSUB F
    |  '!' F
    |  '(' Exp ')'
    |  NUM
    |  CHARACTER
    |  IDENT
    |  IDENT '(' Arguments  ')'
    ;
Arguments:
       ListExp
    |
    ;
ListExp:
       ListExp ',' Exp
    |  Exp
    ;
%%

extern int column;
extern int yylineno;

void yyerror(char *s) {
    fprintf(stderr, "Erreur de syntaxe : Ligne %d, Colonne %d, mot : %s\n", yylineno, column, s);
}

int main(void) {
    if(yyparse() == 0) {
        return 0;
    }
    return 1;
}
