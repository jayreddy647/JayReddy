#include <stdio.h>
#include <stdlib.h>
#include "hbt.h"

Tnode *insert_node(Tnode *root, int key, int *change);
Tnode *delete_node(Tnode *root, int key, int *change);
void free_tree(Tnode *root);
void write_tree(FILE *fp, Tnode *root);
int check_format(FILE *fp, int *is_bst, int *is_balanced);

static Tnode *rotate_right(Tnode *y) {
    Tnode *x = y->left;
    Tnode *T2 = x->right;
    x->right = y;
    y->left = T2;
    return x;
}

static Tnode *rotate_left(Tnode *x) {
    Tnode *y = x->right;
    Tnode *T2 = y->left;
    y->left = x;
    x->right = T2;
    return y;
}

Tnode *insert_node(Tnode *root, int key, int *change) {
    if (!root) {
        Tnode *node = malloc(sizeof(Tnode));
        if (!node) {
            *change = -100;
            return NULL;
        }
        node->key = key;
        node->balance = 0;
        node->left = node->right = NULL;
        *change = 1;
        return node;
    }
    if (key <= (int)root->key) {
        root->left = insert_node(root->left, key, change);
        if (*change == -100) return root;
        if (*change) {
            root->balance++;
        } else {
            return root;
        }
    } else {
        root->right = insert_node(root->right, key, change);
        if (*change == -100) return root;
        if (*change) {
            root->balance--;
        } else {
            return root;
        }
    }

    if (root->balance == 0) {
        *change = 0;
    } else if (root->balance == 2) {
        if (root->left->balance == 1) {
            root = rotate_right(root);
            root->balance = 0;
            root->right->balance = 0;
        } else {
            root->left = rotate_left(root->left);
            root = rotate_right(root);
            if (root->balance == 1) {
                root->left->balance = 0;
                root->right->balance = -1;
            } else if (root->balance == -1) {
                root->left->balance = 1;
                root->right->balance = 0;
            } else {
                root->left->balance = 0;
                root->right->balance = 0;
            }
            root->balance = 0;
        }
        *change = 0;
    } else if (root->balance == -2) {
        if (root->right->balance == -1) {
            root = rotate_left(root);
            root->balance = 0;
            root->left->balance = 0;
        } else {
            root->right = rotate_right(root->right);
            root = rotate_left(root);
            if (root->balance == -1) {
                root->left->balance = 1;
                root->right->balance = 0;
            } else if (root->balance == 1) {
                root->left->balance = 0;
                root->right->balance = -1;
            } else {
                root->left->balance = 0;
                root->right->balance = 0;
            }
            root->balance = 0;
        }
        *change = 0;
    }
    return root;
}

static Tnode *replace_predecessor(Tnode *root, Tnode *target, int *change) {
    if (root->right) {
        root->right = replace_predecessor(root->right, target, change);
        if (*change) root->balance++;
    } else {
        target->key = root->key;
        Tnode *temp = root->left;
        free(root);
        *change = 1;
        return temp;
    }

    if (*change && (root->balance == 1 || root->balance == -1)) {
        *change = 0;
    }

    if (root->balance == 2) {
        int b = root->left->balance;
        if (b >= 0) {
            root = rotate_right(root);
            if (b == 0) {
                root->balance = -1;
                root->right->balance = 1;
                *change = 0;
            } else {
                root->balance = 0;
                root->right->balance = 0;
            }
        } else {
            root->left = rotate_left(root->left);
            root = rotate_right(root);
            if (root->balance == 1) {
                root->left->balance = 0;
                root->right->balance = -1;
            } else if (root->balance == -1) {
                root->left->balance = 1;
                root->right->balance = 0;
            } else {
                root->left->balance = 0;
                root->right->balance = 0;
            }
            root->balance = 0;
        }
    }
    return root;
}

Tnode *delete_node(Tnode *root, int key, int *change) {
    if (!root) {
        *change = 0;
        return NULL;
    }

    if (key == (int)root->key) {
        if (!root->left || !root->right) {
            Tnode *temp = root->left ? root->left : root->right;
            free(root);
            *change = 1;
            return temp;
        }
        root->left = replace_predecessor(root->left, root, change);
        if (*change) root->balance--;
    } else if (key < (int)root->key) {
        root->left = delete_node(root->left, key, change);
        if (*change) root->balance--;
    } else {
        root->right = delete_node(root->right, key, change);
        if (*change) root->balance++;
    }

    if (*change && (root->balance == 1 || root->balance == -1)) {
        *change = 0;
    }

    if (root->balance == 2) {
        int b = root->left->balance;
        if (b >= 0) {
            root = rotate_right(root);
            if (b == 0) {
                root->balance = -1;
                root->right->balance = 1;
                *change = 0;
            } else {
                root->balance = 0;
                root->right->balance = 0;
            }
        } else {
            root->left = rotate_left(root->left);
            root = rotate_right(root);
            if (root->balance == 1) {
                root->left->balance = 0;
                root->right->balance = -1;
            } else if (root->balance == -1) {
                root->left->balance = 1;
                root->right->balance = 0;
            } else {
                root->left->balance = 0;
                root->right->balance = 0;
            }
            root->balance = 0;
        }
    } else if (root->balance == -2) {
        int b = root->right->balance;
        if (b <= 0) {
            root = rotate_left(root);
            if (b == 0) {
                root->balance = 1;
                root->left->balance = -1;
                *change = 0;
            } else {
                root->balance = 0;
                root->left->balance = 0;
            }
        } else {
            root->right = rotate_right(root->right);
            root = rotate_left(root);
            if (root->balance == -1) {
                root->left->balance = 1;
                root->right->balance = 0;
            } else if (root->balance == 1) {
                root->left->balance = 0;
                root->right->balance = -1;
            } else {
                root->left->balance = 0;
                root->right->balance = 0;
            }
            root->balance = 0;
        }
    }
    return root;
}

void free_tree(Tnode *root) {
    if (root) {
        free_tree(root->left);
        free_tree(root->right);
        free(root);
    }
}

void write_tree(FILE *fp, Tnode *root) {
    if (!root) return;
    int k = root->key;
    unsigned char c = (root->left ? 2 : 0) | (root->right ? 1 : 0);
    fwrite(&k, sizeof(int), 1, fp);
    fwrite(&c, 1, 1, fp);
    write_tree(fp, root->left);
    write_tree(fp, root->right);
}

static Tnode *read_node(FILE *fp, int *v) {
    int k;
    unsigned char c;
    if (fread(&k, sizeof(int), 1, fp) != 1 || fread(&c, 1, 1, fp) != 1) {
        *v = 0;
        return NULL;
    }
    Tnode *n = malloc(sizeof(Tnode));
    if (!n) {
        *v = 0;
        return NULL;
    }
    n->key = k;
    n->left = n->right = NULL;
    if (c & 2) n->left = read_node(fp, v);
    if (*v && (c & 1)) n->right = read_node(fp, v);
    return n;
}

static int is_bst_func(Tnode *r, long min, long max) {
    return !r || (r->key >= min && r->key <= max && is_bst_func(r->left, min, (long)r->key) && is_bst_func(r->right, (long)r->key, max));
}

static int check_balanced(Tnode *r, int *h) {
    if (!r) {
        *h = -1;
        return 1;
    }
    int lh, rh;
    if (!check_balanced(r->left, &lh) || !check_balanced(r->right, &rh)) return 0;
    *h = 1 + (lh > rh ? lh : rh);
    int b = lh - rh;
    return b >= -1 && b <= 1;
}

int check_format(FILE *fp, int *bst, int *bal) {
    int v = 1;
    Tnode *r = read_node(fp, &v);
    unsigned char d;
    if (fread(&d, 1, 1, fp) != 0) v = 0;
    if (!v) {
        free_tree(r);
        return 0;
    }
    *bst = is_bst_func(r, HBT_MIN, HBT_MAX);
    int h;
    *bal = check_balanced(r, &h);
    free_tree(r);
    return 1;
}
