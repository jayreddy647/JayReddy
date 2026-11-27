#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "pa2.h"
#include "createTree.h"
#include "postOrder.h"
#include "dimension.h"
#include "packing.h"

int main(int argc, char *argv[])
{
    if(argc != 5)
    {
        return EXIT_FAILURE;
    }
    
    int size = 0;
    int index = 0;
    char** lines = readFromFile(argv[1], &size);
    if(lines == NULL)
    {
        return EXIT_FAILURE;
    }

    Tnode *root = buildTree(lines, &index, size);
    
    if(root != NULL)
    {
        writePostOrder(root, argv[2], 1);
        computeDimensions(root);
        writePostOrder(root, argv[3], 2);
        assignCoords(root, 0, 0);
        writePostOrder(root, argv[4], 3);
        destroyTree(root);
    }
    else
    {
        // Produce empty files as per section 4.1
        FILE *f;
        f = fopen(argv[2], "w"); if(f) fclose(f);
        f = fopen(argv[3], "w"); if(f) fclose(f);
        f = fopen(argv[4], "w"); if(f) fclose(f);
    }

    for(int i = 0; i < size; i++)
    {
        free(lines[i]);
    }
    free(lines);

    return (root != NULL) ? EXIT_SUCCESS : EXIT_FAILURE;
}

void destroyTree(Tnode *node)
{
    if(node == NULL) return;
    
    Stack *stk = createStack(100);
    Tnode *curr = node;
    Tnode *lastVisited = NULL;
    
    while(!isEmpty(stk) || curr != NULL)
    {
        if(curr != NULL)
        {
            push(stk, curr);
            curr = curr->left;
        }
        else
        {
            Tnode *peekNode = (Tnode*)peek(stk);
            if(peekNode->right != NULL && lastVisited != peekNode->right)
            {
                curr = peekNode->right;
            }
            else
            {
                lastVisited = (Tnode*)pop(stk);
                free(lastVisited);
            }
        }
    }
    destroyStack(stk);
}