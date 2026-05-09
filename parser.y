%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylex();
void yyerror(const char *s);

/* تعريف هيكل العقدة لبناء الشجرة */
#ifndef NODE_H
#define NODE_H
typedef struct Node {
    char* label;
    struct Node* left;
    struct Node* mid;
    struct Node* right;
} Node;
#endif

Node* create_node(char* label) {
    Node* n = (Node*)malloc(sizeof(Node));
    n->label = strdup(label);
    n->left = NULL;
    n->mid = NULL;
    n->right = NULL;
    return n;
}

int node_counter = 0;

/* دالة طباعة الشجرة بصيغة ملف DOT */
void print_dot(Node* node, FILE* f) {
    if (!node) return;
    int current_id = ++node_counter;
    fprintf(f, "  node%d [label=\"%s\"];\n", current_id, node->label);

    if (node->left) {
        fprintf(f, "  node%d -> node%d;\n", current_id, node_counter + 1);
        print_dot(node->left, f);
    }
    if (node->mid) {
        fprintf(f, "  node%d -> node%d;\n", current_id, node_counter + 1);
        print_dot(node->mid, f);
    }
    if (node->right) {
        fprintf(f, "  node%d -> node%d;\n", current_id, node_counter + 1);
        print_dot(node->right, f);
    }
}

%}

%union {
    struct Node* node;
}

%token ID CARET SEMICOLON
%type <node> S S_prime P R

%%

input: S {
    FILE* f = fopen("generated_tree.dot", "w");
    if(f) {
        fprintf(f, "digraph ParseTree {\n");
        node_counter = 0;
        print_dot($1, f);
        fprintf(f, "}\n");
        fclose(f);
        printf("Parsing successful. Tree exported to generated_tree.dot\n");
    }
};

S: P S_prime {
    $$ = create_node("S");
    $$->left = $1;
    $$->right = $2;
};

S_prime: SEMICOLON P S_prime {
    $$ = create_node("S'");
    $$->left = create_node(";");
    $$->mid = $2;
    $$->right = $3;
}
| /* empty (epsilon) */ {
    $$ = create_node("S'");
    $$->left = create_node("ε");
};

P: ID R {
    $$ = create_node("P");
    $$->left = create_node("id");
    $$->right = $2;
};

R: CARET ID R {
    $$ = create_node("R");
    $$->left = create_node("^");
    $$->mid = create_node("id");
    $$->right = $3;
}
| /* empty (epsilon) */ {
    $$ = create_node("R");
    $$->left = create_node("ε");
};

%%

void yyerror(const char *s) {
    fprintf(stderr, "Error: %s\n", s);
}

int main() {
    printf("Enter string to parse:\n");
    yyparse();
    return 0;
}