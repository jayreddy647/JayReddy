#include <stdio.h>
#include <stdlib.h>
#include "reroot.h"
#include "packing.h"

TreeNode* buildOutTree(TreeNode* v) {
    if (!v->parent) return NULL;
    TreeNode* u = v->parent;
    if (!u->parent) return copySubtree((u->left == v) ? u->right : u->left);
    TreeNode* p = u->parent;
    TreeNode* z = (u->left == v) ? u->right : u->left;
    TreeNode* out_u = buildOutTree(u);
    TreeNode* z_copy = copySubtree(z);
    if (p->left == u) return createOp(p->type, z_copy, out_u);
    else return createOp(p->type, out_u, z_copy);
}

TreeNode* getReRooted(TreeNode* v) {
    if (!v || !v->parent || !v->parent->parent) return NULL;
    TreeNode* u = v->parent;
    TreeNode* v_copy = copySubtree(v);
    TreeNode* out_v = buildOutTree(v);
    if (u->left == v) return createOp(u->type, v_copy, out_v);
    else return createOp(u->type, out_v, v_copy);
}

void findMinArea(TreeNode* node, long* min_area, TreeNode** min_node) {
    if (!node) return;
    if (node->parent && node->parent->parent) {
        long area = (long)node->total_w * node->total_h;
        if (area < *min_area) { *min_area = area; *min_node = node; }
    }
    findMinArea(node->left, min_area, min_node);
    findMinArea(node->right, min_area, min_node);
}
