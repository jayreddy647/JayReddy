#include "pa5.h"
#include <stdlib.h>

int get_h_idx(const Board *b, int r, int c) {
    if (r < 0 || r >= b->m || c < -1 || c >= b->n) return -1;
    return r * (b->n + 1) + (c + 1);
}

int get_v_idx(const Board *b, int r, int c) {
    if (r < 0 || r >= b->m - 1 || c < 0 || c >= b->n) return -1;
    return (idx_t)b->m * (b->n + 1) + (idx_t)r * b->n + c;
}

int is_vertical(const Board *b, idx_t idx) {
    return idx >= (idx_t)b->m * (b->n + 1);
}

int is_pre(const Board *b, idx_t idx) {
    if (!is_vertical(b, idx)) return 0;
    idx_t v_idx = idx - (idx_t)b->m * (b->n + 1);
    return b->pre[v_idx] == '1';
}

void get_neighbors(const Board *b, idx_t idx, idx_t *neighbors, int *count) {
    *count = 0;
    int m = b->m, n = b->n;
    if (!is_vertical(b, idx)) {
        int r = (int)(idx / (n + 1));
        int c = (int)(idx % (n + 1)) - 1;
        if (c > -1) {
            int v1 = get_v_idx(b, r, c);
            if (v1 != -1) neighbors[(*count)++] = v1;
            int v2 = get_v_idx(b, r - 1, c);
            if (v2 != -1) neighbors[(*count)++] = v2;
        }
        if (c + 1 < n) {
            int v1 = get_v_idx(b, r, c + 1);
            if (v1 != -1) neighbors[(*count)++] = v1;
            int v2 = get_v_idx(b, r - 1, c + 1);
            if (v2 != -1) neighbors[(*count)++] = v2;
        }
    } else {
        idx_t v_idx = idx - (idx_t)m * (n + 1);
        int r = (int)(v_idx / n);
        int c = (int)(v_idx % n);
        int h_indices[] = {get_h_idx(b, r, c), get_h_idx(b, r, c - 1), 
                           get_h_idx(b, r + 1, c), get_h_idx(b, r + 1, c - 1)};
        for (int i = 0; i < 4; i++) if (h_indices[i] != -1) neighbors[(*count)++] = h_indices[i];
        int v_up = get_v_idx(b, r - 1, c);
        if (v_up != -1) neighbors[(*count)++] = v_up;
        int v_down = get_v_idx(b, r + 1, c);
        if (v_down != -1) neighbors[(*count)++] = v_down;
    }
}
