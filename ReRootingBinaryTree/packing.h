#ifndef PACKING_H
#define PACKING_H

#include "tree.h"

void combine(char type, int w1, int h1, int w2, int h2, int* rw, int* rh);
void computeDimensions(TreeNode* node);
void computeOutDimensions(TreeNode* node);
void writeRdim(FILE* fp, TreeNode* node);

#endif
