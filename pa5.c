#include "pa5.h"
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    if (argc != 4) return 1;

    FILE *in = fopen(argv[1], "r");
    if (!in) return 1;

    Board b;
    if (fscanf(in, "%d %d", &b.m, &b.n) != 2) { fclose(in); return 1; }

    b.pre = malloc((idx_t)(b.m - 1) * b.n);
    for (idx_t i = 0; i < (idx_t)(b.m - 1) * b.n; ) {
        int c = fgetc(in);
        if (c == EOF) break;
        if (c == '0' || c == '1') b.pre[i++] = (char)c;
    }
    fclose(in);

    idx_t *deque = NULL, k = 0;
    int *dist = run_solver(&b, &deque, &k);
    if (!dist) { free(b.pre); return 1; }

    int min_total = -1, start_row = -1;
    for (int r = 0; r < b.m; r++) {
        int idx = get_h_idx(&b, r, -1);
        if (dist[idx] != -1 && (min_total == -1 || dist[idx] < min_total)) {
            min_total = dist[idx]; start_row = r;
        }
    }

    FILE *out1 = fopen(argv[2], "w");
    if (out1) { write_path(out1, &b, dist, start_row); fclose(out1); }

    FILE *out2 = fopen(argv[3], "w");
    if (out2) { write_distances(out2, &b, dist); fclose(out2); }

    free(b.pre); free(dist); free(deque);
    return 0;
}
