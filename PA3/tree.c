#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "tree.h"
#include "stack.h"

TreeNode* createLeaf(int label, int w, int h) {
    TreeNode* node = calloc(1, sizeof(TreeNode));
    node->type = 'L';
    node->label = label;
    node->width = w;
    node->height = h;
    return node;
}

TreeNode* createOp(char type, TreeNode* left, TreeNode* right) {
    TreeNode* node = calloc(1, sizeof(TreeNode));
    node->type = type;
    node->left = left;
    node->right = right;
    if (left) left->parent = node;
    if (right) right->parent = node;
    return node;
}

void freeTree(TreeNode* node) {
    if (!node) return;
    freeTree(node->left);
    freeTree(node->right);
    free(node);
}

TreeNode* loadTree(const char* filename) {
    FILE* fp = fopen(filename, "r");
    if (!fp) return NULL;
    Stack* stk = createStack(100);
    char line[128];
    while (fgets(line, sizeof(line), fp)) {
        if (line[0] == 'H' || line[0] == 'V') {
            TreeNode* right = pop(stk);
            TreeNode* left = pop(stk);
            push(stk, createOp(line[0], left, right));
        } else {
            int label, w, h;
            if (sscanf(line, "%d(%d,%d)", &label, &w, &h) == 3) {
                push(stk, createLeaf(label, w, h));
            }
        }
    }
    fclose(fp);
    TreeNode* root = pop(stk);
    destroyStack(stk);
    return root;
}

void printPreOrder(FILE* fp, TreeNode* node) {
    if (!node) return;
    if (node->type == 'L') fprintf(fp, "%d(%d,%d)\n", node->label, node->width, node->height);
    else {
        fprintf(fp, "%c\n", node->type);
        printPreOrder(fp, node->left);
        printPreOrder(fp, node->right);
    }
}

TreeNode* copySubtree(TreeNode* node) {
    if (!node) return NULL;
    TreeNode* copy = malloc(sizeof(TreeNode));
    memcpy(copy, node, sizeof(TreeNode));
    copy->left = copySubtree(node->left);
    copy->right = copySubtree(node->right);
    if (copy->left) copy->left->parent = copy;
    if (copy->right) copy->right->parent = copy;
    return copy;
}
