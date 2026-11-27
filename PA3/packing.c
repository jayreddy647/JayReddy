#include <stdio.h>
#include "packing.h"

void combine(char type, int w1, int h1, int w2, int h2, int* rw, int* rh) {
    if (type == 'H') {
        *rw = (w1 > w2) ? w1 : w2;
        *rh = h1 + h2;
    } else {
        *rw = w1 + w2;
        *rh = (h1 > h2) ? h1 : h2;
    }
}

void computeDimensions(TreeNode* node) {
    if (!node || node->type == 'L') return;
    computeDimensions(node->left);
    computeDimensions(node->right);
    combine(node->type, node->left->width, node->left->height, node->right->width, node->right->height, &node->width, &node->height);
}

void computeOutDimensions(TreeNode* node) {
    if (!node) return;
    if (!node->parent) {
        node->out_w = node->out_h = 0;
    } else if (!node->parent->parent) {
        TreeNode* sib = (node->parent->left == node) ? node->parent->right : node->parent->left;
        node->out_w = sib->width;
        node->out_h = sib->height;
    } else {
        TreeNode* u = node->parent;
        TreeNode* p = u->parent;
        TreeNode* z = (u->left == node) ? u->right : u->left;
        if (p->left == u) combine(p->type, z->width, z->height, u->out_w, u->out_h, &node->out_w, &node->out_h);
        else combine(p->type, u->out_w, u->out_h, z->width, z->height, &node->out_w, &node->out_h);
    }
    if (node->parent && node->parent->parent) {
        TreeNode* u = node->parent;
        if (u->left == node) combine(u->type, node->width, node->height, node->out_w, node->out_h, &node->total_w, &node->total_h);
        else combine(u->type, node->out_w, node->out_h, node->width, node->height, &node->total_w, &node->total_h);
    }
    computeOutDimensions(node->left);
    computeOutDimensions(node->right);
}

void writeRdim(FILE* fp, TreeNode* node) {
    if (!node) return;
    if (node->parent && node->parent->parent) {
        if (node->type == 'L') fprintf(fp, "%d(%d,%d)\n", node->label, node->total_w, node->total_h);
        else fprintf(fp, "%c(%d,%d)\n", node->type, node->total_w, node->total_h);
    } else {
        if (node->type == 'L') fprintf(fp, "%d\n", node->label);
        else fprintf(fp, "%c\n", node->type);
    }
    writeRdim(fp, node->left);
    writeRdim(fp, node->right);
}
