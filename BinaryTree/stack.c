#include <stdio.h>
#include <stdlib.h>
#include "pa2.h"

Stack* createStack(int size)
{
    Stack* stk = malloc(sizeof(Stack));
    if(stk == NULL) return NULL;
    stk -> size = size;
    stk -> top = -1;
    stk -> items = malloc(size * sizeof(void*));
    if(stk -> items == NULL)
    {
        free(stk);
        return NULL;
    }
    return stk;
}

void push(Stack *stk, void *item)
{
    if(stk -> top == stk -> size - 1)
    {
        int new_size = stk -> size * 2;
        void **new_items = realloc(stk -> items, new_size * sizeof(void*));
        if(new_items == NULL)
        {
            return;
        }
        stk -> size = new_size;
        stk -> items = new_items;
    }
    stk -> top++;
    stk -> items[stk -> top] = item;
}

void* pop(Stack *stk)
{
    if(stk -> top == -1) return NULL;
    void* item = stk -> items[stk -> top];
    stk -> top--;
    return item;
}

void* peek(Stack *stk)
{
    if(stk -> top == -1) return NULL;
    return stk -> items[stk -> top];
}

int isEmpty(Stack *stk)
{
    return stk -> top == -1;
}

void destroyStack(Stack *stk)
{
    if(stk == NULL) return;
    free(stk -> items);
    free(stk);
}
