%{
#include "parser.tab.h"
%}

%%
"id"    { return ID; }
"^"     { return CARET; }
";"     { return SEMICOLON; }
[ \t\n] { /* تجاهل المسافات الفارغة */ }
.       { return yytext[0]; }
%%

int yywrap() {
    return 1;
}