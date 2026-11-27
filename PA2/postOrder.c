#include <stdio.h>
#include <stdlib.h>
#include "pa2.h"
#include "postOrder.h"

void writePostOrder(Tnode* root, char *filename, int count)
{
    FILE *f = fopen(filename, "w");
    if (root == NULL || f == NULL)
    {
        if(f != NULL) fclose(f);
        return;
    }
    
    Stack *stk = createStack(100);
    Tnode *curr = root;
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
                if(count == 1)
                {
                    if (peekNode->type == 'L') fprintf(f, "%d(%d,%d)\n", peekNode->num, peekNode->x, peekNode->y);
                    else fprintf(f, "%c\n", peekNode->type);
                }
                else if(count == 2)
                {
                    if (peekNode->type == 'L') fprintf(f, "%d(%d,%d)\n", peekNode->num, peekNode->x, peekNode->y);
                    else fprintf(f, "%c(%d,%d)\n", peekNode->type, peekNode->x, peekNode->y);
                }
                else if(count == 3)
                {
                    if(peekNode->type == 'L') fprintf(f, "%d((%d,%d)(%d,%d))\n", peekNode->num, peekNode->x, peekNode->y, peekNode->px, peekNode->py);
                }
                
                lastVisited = (Tnode*)pop(stk);
            }
        }
    }
    
    destroyStack(stk);
    fclose(f);
}