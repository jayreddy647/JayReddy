#ifndef TREE_H
#define TREE_H

#include <stdio.h>

typedef struct TreeNode {
    char type; // 'H', 'V', 'L'
    int label;
    int width, height;
    struct TreeNode *left, *right, *parent;
    int out_w, out_h; // Dimensions of T_out(v)
    int total_w, total_h; // Dimensions of re-rooted tree
} TreeNode;

TreeNode* createLeaf(int label, int w, int h);
TreeNode* createOp(char type, TreeNode* left, TreeNode* right);
void freeTree(TreeNode* node);
TreeNode* loadTree(const char* filename);
void printPreOrder(FILE* fp, TreeNode* node);
TreeNode* copySubtree(TreeNode* node);

#endif
