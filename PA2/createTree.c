#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "pa2.h"
#include "createTree.h"

char **readFromFile(char *filename, int* size)
{
    FILE* f;
    f = fopen(filename, "r");
    if(f == NULL)
    {
        return NULL;
    }
    int cap = 100;
    char buffer[100];
    char ** lines = malloc(cap * sizeof(char*));
    if(lines == NULL)
    {
        fclose(f);
        return NULL;
    }
    *size = 0;
    while(fgets(buffer, sizeof(buffer), f) != 0)
    {
        buffer[strcspn(buffer, "\r\n")] = '\0'; //remove newline character
        if(*size == cap)
        {
            cap *= 2;
            char** new_lines = realloc(lines, cap * sizeof(*lines));
            if(new_lines == NULL)
            {
                for(int i = 0; i < *size; i++) free(lines[i]);
                free(lines);
                fclose(f);
                return NULL;
            }
            lines = new_lines;
        }
        lines[*size] = malloc(strlen(buffer) + 1);
        if(lines[*size] == NULL)
        {
            for(int i = 0; i < *size; i++) free(lines[i]);
            free(lines);
            fclose(f);
            return NULL;
        }
        strcpy(lines[*size], buffer);
        (*size)++;
    }
    fclose(f);
    return lines;
}

Tnode *buildTree(char **lines, int *index, int n)
{
    if(n == 0) return NULL;
    
    Tnode *root = NULL;
    Stack *stk = createStack(100);
    if(stk == NULL) return NULL;
    
    push(stk, &root);
    
    while(!isEmpty(stk) && *index < n)
    {
        Tnode **curr_ptr = (Tnode**)pop(stk);
        char *line = lines[*index];
        (*index)++;
        
        if(line[0] == 'H' || line[0] == 'V')
        {
            *curr_ptr = createNonLeafNode(line[0]);
            if(*curr_ptr == NULL)
            {
                destroyStack(stk);
                destroyTree(root);
                return NULL;
            }
            // For pre-order Root-Left-Right, pop order will be Left then Right.
            // But we push to stack, so push Right then Left.
            push(stk, &((*curr_ptr)->right));
            push(stk, &((*curr_ptr)->left));
        }
        else
        {
            int num, x, y;
            if(sscanf(line, "%d(%d,%d)", &num, &x, &y) == 3)
            {
                *curr_ptr = createLeafNode(num, x, y);
                if(*curr_ptr == NULL)
                {
                    destroyStack(stk);
                    destroyTree(root);
                    return NULL;
                }
            }
            else
            {
                // Invalid line format
                destroyStack(stk);
                destroyTree(root);
                return NULL;
            }
        }
    }
    
    if(!isEmpty(stk))
    {
        // Not enough nodes to build a full strictly binary tree
        destroyStack(stk);
        destroyTree(root);
        return NULL;
    }
    
    destroyStack(stk);
    return root;
}

Tnode *createLeafNode(int num, int x, int y)
{
    Tnode* node = malloc(sizeof(Tnode));
    if(node == NULL)
    {
        return NULL;
    }
    node -> type = 'L';
    node -> num = num;
    node -> x = x;
    node -> y = y;
    node -> px = -1;
    node -> py = -1;
    node -> left = NULL;
    node -> right = NULL;

    return node;
}

Tnode *createNonLeafNode(char type)
{
    Tnode* node = malloc(sizeof(Tnode));
    if(node == NULL)
    {
        return NULL;
    }
    node -> type = type;
    node -> num = -1;
    node -> x = -1;
    node -> y = -1;
    node -> px = -1;
    node -> py = -1;
    node -> left = NULL;
    node -> right = NULL;

    return node;
}