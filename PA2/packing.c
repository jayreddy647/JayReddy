#include <stdio.h>
#include <stdlib.h>
#include "pa2.h"
#include "packing.h"

void assignCoords(Tnode *node, int x, int y)
{
    if(node == NULL) return;
    
    node->px = x;
    node->py = y;
    
    Stack *stk = createStack(100);
    push(stk, node);
    
    while(!isEmpty(stk))
    {
        Tnode *curr = (Tnode*)pop(stk);
        if(curr->type == 'L') continue;
        
        if(curr->type == 'V')
        {
            curr->left->px = curr->px;
            curr->left->py = curr->py;
            curr->right->px = curr->px + curr->left->x;
            curr->right->py = curr->py;
            push(stk, curr->right);
            push(stk, curr->left);
        }
        else if(curr->type == 'H')
        {
            curr->right->px = curr->px;
            curr->right->py = curr->py;
            curr->left->px = curr->px;
            curr->left->py = curr->py + curr->right->y;
            push(stk, curr->left);
            push(stk, curr->right);
        }
    }
    destroyStack(stk);
}