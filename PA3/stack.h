#ifndef STACK_H
#define STACK_H

#include <stdio.h>
#include <stdlib.h>

typedef struct Stack {
    int size;
    int top;
    void **items;
} Stack;

Stack* createStack(int size);
void push(Stack *stk, void *item);
void* pop(Stack *stk);
void* peek(Stack *stk);
int isEmpty(Stack *stk);
void destroyStack(Stack *stk);

#endif
