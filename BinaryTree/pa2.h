#ifndef __PA2_H__
#define __PA2_H__

typedef struct _Tnode {
   char type;
   int num;
   int x;
   int y;
   int px;
   int py;
   struct _Tnode *left;
   struct _Tnode *right;
} Tnode;

typedef struct _Stack {
    void **items;
    int top;
    int size;
} Stack;

Stack* createStack(int size);
void push(Stack *stk, void *item);
void* pop(Stack *stk);
void* peek(Stack *stk);
int isEmpty(Stack *stk);
void destroyStack(Stack *stk);

void destroyTree(Tnode *node);

#endif