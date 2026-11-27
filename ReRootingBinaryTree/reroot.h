#ifndef REROOT_H
#define REROOT_H

#include "tree.h"

TreeNode* buildOutTree(TreeNode* v);
TreeNode* getReRooted(TreeNode* v);
void findMinArea(TreeNode* node, long* min_area, TreeNode** min_node);

#endif
