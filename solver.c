#include "pa5.h"
#include <stdlib.h>

int *run_solver(const Board *b, idx_t **deque_out, idx_t *k_out) {
    idx_t k = (idx_t)b->m * (b->n + 1) + (idx_t)(b->m - 1) * b->n;
    int *dist = malloc(k * sizeof(int));
    if (!dist) return NULL;
    for (idx_t i = 0; i < k; i++) dist[i] = -1;

    idx_t *deque = malloc(k * sizeof(idx_t));
    if (!deque) { free(dist); return NULL; }
    idx_t head = 0, tail = 0;

    for (int r = 0; r < b->m; r++) {
        int idx = get_h_idx(b, r, b->n - 1);
        if (idx != -1) { dist[idx] = 0; deque[tail++] = idx; }
    }

    while (head != tail) {
        idx_t u = deque[head]; head = (head + 1) % k;
        idx_t neighbors[6]; int count;
        get_neighbors(b, u, neighbors, &count);
        for (int i = 0; i < count; i++) {
            idx_t v = neighbors[i]; int w = -1;
            if (is_pre(b, u)) w = 0;
            else if (is_vertical(b, u) != is_vertical(b, v)) w = 1;
            if (w != -1) {
                if (dist[v] == -1 || dist[u] + w < dist[v]) {
                    dist[v] = dist[u] + w;
                    if (w == 0) { head = (head - 1 + k) % k; deque[head] = v; }
                    else { deque[tail] = v; tail = (tail + 1) % k; }
                }
            }
        }
    }
    *deque_out = deque; *k_out = k;
    return dist;
}

void write_path(FILE *fp, const Board *b, const int *dist, int start_row) {
    if (start_row == -1) return;
    idx_t curr = get_h_idx(b, start_row, -1);
    while (dist[curr] > 0) {
        int r, c;
        if (is_vertical(b, curr)) {
            idx_t v = curr - (idx_t)b->m * (b->n + 1);
            r = (int)(v / b->n); c = (int)(v % b->n);
            fprintf(fp, "(%d,%d)(%d,%d)\n", r, c, r + 1, c);
        } else {
            r = (int)(curr / (b->n + 1)); c = (int)(curr % (b->n + 1)) - 1;
            fprintf(fp, "(%d,%d)(%d,%d)\n", r, c, r, c + 1);
        }
        idx_t neighbors[6]; int count; get_neighbors(b, curr, neighbors, &count);
        for (int i = 0; i < count; i++) {
            idx_t next = neighbors[i]; if (dist[next] == -1) continue;
            int w = -1; if (is_pre(b, next)) w = 0;
            else if (is_vertical(b, curr) != is_vertical(b, next)) w = 1;
            if (w != -1 && dist[curr] == dist[next] + w) { curr = next; break; }
        }
    }
    int r, c;
    if (is_vertical(b, curr)) {
        idx_t v = curr - (idx_t)b->m * (b->n + 1);
        r = (int)(v / b->n); c = (int)(v % b->n);
        fprintf(fp, "(%d,%d)(%d,%d)\n", r, c, r + 1, c);
    } else {
        r = (int)(curr / (b->n + 1)); c = (int)(curr % (b->n + 1)) - 1;
        fprintf(fp, "(%d,%d)(%d,%d)\n", r, c, r, c + 1);
    }
}

void write_distances(FILE *fp, const Board *b, const int *dist) {
    for (int r = 0; r < b->m; r++) {
        int idx = get_h_idx(b, r, -1);
        fprintf(fp, "%d\n", dist[idx]);
    }
}
