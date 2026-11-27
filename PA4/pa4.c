#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "hbt.h"

Tnode *insert_node(Tnode *root, int key, int *change);
Tnode *delete_node(Tnode *root, int key, int *change);
void free_tree(Tnode *root);
void write_tree(FILE *fp, Tnode *root);
int check_format(FILE *fp, int *is_bst, int *is_balanced);

int main(int argc, char **argv) {
    if (argc < 3) {
        return EXIT_FAILURE;
    }

    if (strcmp(argv[1], "-b") == 0) {
        if (argc != 4) {
            return EXIT_FAILURE;
        }

        FILE *infp = fopen(argv[2], "rb");
        if (!infp) {
            printf("-1\n");
            return EXIT_FAILURE;
        }

        Tnode *root = NULL;
        int key;
        char op;
        int change;
        int success = 1;

        while (fread(&key, sizeof(int), 1, infp) == 1) {
            if (fread(&op, sizeof(char), 1, infp) != 1) {
                success = 0;
                break;
            }
            if (op == 'i') {
                root = insert_node(root, key, &change);
                if (change == -100) {
                    success = 0;
                    break;
                }
            } else if (op == 'd') {
                root = delete_node(root, key, &change);
            } else {
                success = 0;
                break;
            }
        }
        fclose(infp);

        FILE *outfp = fopen(argv[3], "wb");
        if (outfp) {
            write_tree(outfp, root);
            fclose(outfp);
        }

        free_tree(root);
        printf("%d\n", success);
        return success ? EXIT_SUCCESS : EXIT_FAILURE;

    } else if (strcmp(argv[1], "-e") == 0) {
        if (argc != 3) {
            return EXIT_FAILURE;
        }

        FILE *infp = fopen(argv[2], "rb");
        if (!infp) {
            printf("-1,0,0\n");
            return EXIT_FAILURE;
        }

        int is_bst = 0, is_balanced = 0;
        int valid = check_format(infp, &is_bst, &is_balanced);
        fclose(infp);

        printf("%d,%d,%d\n", valid, is_bst, is_balanced);
        return (valid == 1) ? EXIT_SUCCESS : EXIT_FAILURE;
    }

    return EXIT_FAILURE;
}
