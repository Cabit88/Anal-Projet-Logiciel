%{

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "tree.h"
#include "tcp-2026-2027.tab.h"

int column = 1;

%}
%option nounput
%option noinput
%option noyywrap
%option yylineno

%x COMMENT

%%

\'([^'\\\n]|\\[nt\'\\])\' {
    column += yyleng;
    if(yytext[1] == '\\') {
        switch(yytext[2]) {
            case 'n': yylval.byte = '\n'; break;
            case 't': yylval.byte = '\t'; break;
            case '\'': yylval.byte = '\''; break;
            case '\\': yylval.byte = '\\'; break;
            default: yylval.byte = yytext[2]; break;
        }
    } else
        yylval.byte = yytext[1];
    return CHARACTER;
}

[0-9]+ {
    column += yyleng;
    yylval.num = atoi(yytext);
    return NUM;
}

"if"     { column += yyleng; return IF; }
"else"   { column += yyleng; return ELSE; }
"return" { column += yyleng; return RETURN; }
"void"   { column += yyleng; return VOID; }
"while"  { column += yyleng; return WHILE; }

"int"|"char" { 
    column += yyleng;
    return TYPE;
}

[a-zA-Z_][a-zA-Z_0-9]* { 
    column += yyleng; 
    strncpy(yylval.ident, yytext, 63);
    yylval.ident[63] = '\0';
    return IDENT; 
}

"=="|"!=" {
    column += yyleng;
    strncpy(yylval.comp, yytext, 2);
    yylval.comp[2] = '\0';
    return EQ;
}

"<"|"<="|">"|">=" {
    column += yyleng;
    strncpy(yylval.comp, yytext, 2);
    yylval.comp[2] = '\0';
    return ORDER;
}

[+-] {
    column += yyleng;
    yylval.byte = yytext[0];
    return ADDSUB;
}

[*\/%] {
    column += yyleng;
    yylval.byte = yytext[0];
    return DIVSTAR;
}

"/*" {
    column += yyleng;
    BEGIN(COMMENT);
}
<COMMENT>"*/" {
    column += yyleng;
    BEGIN(INITIAL);
}
<COMMENT>. { column += yyleng; }
<COMMENT>\n { column = 1; }

"//".* { column += yyleng; }

"||" {
    column += yyleng;
    return OR;
}

"&&" {
    column += yyleng;
    return AND;
}

[ \t]+    { column += yyleng; }

\n  { column = 1; }

[();{},=!] {
    column += yyleng;
    return yytext[0];
}

. {
    fprintf(stderr, "Erreur lexicale, ligne %d colonne %d : caracter %s\n", yylineno, column, yytext);
    exit(1);
}

%%
