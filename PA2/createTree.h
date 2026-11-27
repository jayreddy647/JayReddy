#ifndef __createTree_H__
#define __createTree_H__

#include "pa2.h"

char **readFromFile(char *filename, int* size);
Tnode *buildTree(char **lines, int *index, int n);
Tnode *createLeafNode(int num, int x, int y);
Tnode *createNonLeafNode(char type);

#endif