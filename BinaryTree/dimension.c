#include <stdio.h>
#include <stdlib.h>
#include "pa2.h"
#include "dimension.h"

void computeDimensions(Tnode *node)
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
                // Post-order action
                if(peekNode->type != 'L')
                {
                    int xL = peekNode->left->x;
                    int xR = peekNode->right->x;
                    int yL = peekNode->left->y;
                    int yR = peekNode->right->y;
                    
                    if(peekNode->type == 'V')
                    {
                        peekNode->x = xL + xR;
                        peekNode->y = getMax(yL, yR);
                    }
                    else if(peekNode->type == 'H')
                    {
                        peekNode->x = getMax(xL, xR);
                        peekNode->y = yL + yR;
                    }
                }
                lastVisited = (Tnode*)pop(stk);
            }
        }
    }
    destroyStack(stk);
}

int getMax(int x, int y)
{
    return (x > y) ? x : y; 
}