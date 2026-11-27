#include <stdio.h>
#include <stdlib.h>
#include "tree.h"
#include "packing.h"
#include "reroot.h"

int main(int argc, char** argv) {
    if (argc < 6) return 1;
    
    TreeNode* root = loadTree(argv[1]);
    if (!root) return 1;
    
    computeDimensions(root);
    computeOutDimensions(root);

    // Task 2.1: First output file (left-right path)
    FILE* f1 = fopen(argv[2], "w");
    TreeNode* curr = root; 
    int turn = 0;
    while (curr->type != 'L') {
        if (turn == 0) { if (curr->left) curr = curr->left; else break; }
        else { if (curr->right) curr = curr->right; else break; }
        turn = 1 - turn;
    }
    TreeNode* re1 = getReRooted(curr);
    if (re1) { computeDimensions(re1); printPreOrder(f1, re1); freeTree(re1); }
    else printPreOrder(f1, root);
    fclose(f1);

    // Task 2.2: Second output file (right-left path)
    FILE* f2 = fopen(argv[3], "w");
    curr = root; 
    turn = 1;
    while (curr->type != 'L') {
        if (turn == 0) { if (curr->left) curr = curr->left; else break; }
        else { if (curr->right) curr = curr->right; else break; }
        turn = 1 - turn;
    }
    TreeNode* re2 = getReRooted(curr);
    if (re2) { computeDimensions(re2); printPreOrder(f2, re2); freeTree(re2); }
    else printPreOrder(f2, root);
    fclose(f2);

    // Task 2.3: Third output file (all re-rooted dimensions)
    FILE* f3 = fopen(argv[4], "w");
    writeRdim(f3, root);
    fclose(f3);

    // Task 2.4: Fourth output file (optimal re-rooted tree)
    long min_area = (long)root->width * root->height;
    TreeNode* min_node = NULL;
    findMinArea(root, &min_area, &min_node);
    
    FILE* f4 = fopen(argv[5], "w");
    if (min_node && min_area < (long)root->width * root->height) {
        TreeNode* re_opt = getReRooted(min_node);
        computeDimensions(re_opt);
        printPreOrder(f4, re_opt);
        freeTree(re_opt);
    } else {
        printPreOrder(f4, root);
    }
    fclose(f4);

    freeTree(root);
    return 0;
}
