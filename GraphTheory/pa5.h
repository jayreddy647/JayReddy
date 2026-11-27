#ifndef PA5_H
#define PA5_H

#include <stdio.h>

typedef long long idx_t;

typedef struct {
    int m;
    int n;
    char *pre;
} Board;

int get_h_idx(const Board *b, int r, int c);
int get_v_idx(const Board *b, int r, int c);
int is_vertical(const Board *b, idx_t idx);
int is_pre(const Board *b, idx_t idx);
void get_neighbors(const Board *b, idx_t idx, idx_t *neighbors, int *count);

int *run_solver(const Board *b, idx_t **deque_out, idx_t *k_out);
void write_path(FILE *fp, const Board *b, const int *dist, int start_row);
void write_distances(FILE *fp, const Board *b, const int *dist);

#endif
