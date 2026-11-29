/* sdopt.c: a loop of speaker bits that sounds as near as it can to a sum
 * of sines, for tools/tonegen.py.
 *
 * The MC-10 player holds bit i of the loop for d[i] cycles (not all alike:
 * its own instructions fall between some bits).  Two stages:
 *
 * 1. A trellis search (the M-algorithm).  The error, the speaker (+1/-1)
 *    less the target, goes cycle by cycle through a filter that keeps what
 *    is heard (a 4th-order Butterworth low-pass), and the bits are chosen to
 *    keep its energy least: the M best paths so far are each tried with a
 *    0 and a 1 and the M best of those kept, so each bit is in effect
 *    chosen with the bits after it in view.  The loop is run round a few
 *    times and the last time kept.
 *
 * 2. A polish that knows the loop repeats (the trellis can't: its last time
 *    round needn't join its first).  The loop's sound is exactly the sum of
 *    its harmonics; up to `top` Hz each harmonic's error is weighed (1 up to
 *    `band`, `wout` above), and single bits are flipped, and neighbors
 *    swapped, while that lowers the total.  The tones' phases are taken
 *    from the trellis's bits: only their amplitudes matter.
 *
 * stdin (text):  n ntones fc band top wout clock
 *                d[0..n-1]                   (cycles a bit)
 *                ntones lines: cycles amplitude   (sine cycles a loop)
 * stdout:        the n bits, 0/1, one line
 */
#include <complex.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifndef M
#define M 64                    /* paths kept */
#endif
#define PASSES 3                /* the trellis's times round the loop */

typedef struct { double z[2][2]; double cost; int node; } path;

static double B[2][5];          /* the filter: two biquads, b0 b1 b2 a1 a2 */

static double filt(double z[2][2], double u)
{
    for (int q = 0; q < 2; q++) {
        double y = B[q][0] * u + z[q][0];
        z[q][0] = B[q][1] * u - B[q][3] * y + z[q][1];
        z[q][1] = B[q][2] * u - B[q][4] * y;
        u = y;
    }
    return u;
}

static int bycost(const void *a, const void *b)
{
    double x = ((const path *)a)->cost, y = ((const path *)b)->cost;
    return x < y ? -1 : x > y;
}

int main(void)
{
    int n, nt;
    double fc, band, top, wout, clock;
    if (scanf("%d %d %lf %lf %lf %lf %lf", &n, &nt, &fc, &band, &top, &wout, &clock) != 7)
        return 1;
    int *d = malloc(n * sizeof *d), *start = malloc(n * sizeof *start);
    int cycles = 0;
    for (int i = 0; i < n; i++) {
        if (scanf("%d", &d[i]) != 1) return 1;
        start[i] = cycles;
        cycles += d[i];
    }
    int *tc = malloc(nt * sizeof *tc);
    double *ta = malloc(nt * sizeof *ta);
    for (int j = 0; j < nt; j++) if (scanf("%d %lf", &tc[j], &ta[j]) != 2) return 1;

    /* the target, cycle by cycle */
    double *x = malloc(cycles * sizeof *x);
    for (int c = 0; c < cycles; c++) {
        double v = 0;
        for (int j = 0; j < nt; j++) v += ta[j] * sin(2 * M_PI * tc[j] * (c + 0.5) / cycles);
        x[c] = v;
    }
    /* the filter (bilinear transform, prewarped) */
    double K = tan(M_PI * fc / clock);
    for (int q = 0; q < 2; q++) {
        double Q = 1 / (2 * cos(M_PI * (2 * q + 1) / 8));
        double nm = 1 / (1 + K / Q + K * K), b0 = K * K * nm;
        B[q][0] = b0; B[q][1] = 2 * b0; B[q][2] = b0;
        B[q][3] = 2 * (K * K - 1) * nm; B[q][4] = (1 - K / Q + K * K) * nm;
    }

    /* ---- 1: the trellis */
    long steps = (long)n * PASSES;
    int *par = malloc(steps * 2 * M * sizeof *par);
    unsigned char *bit = malloc(steps * 2 * M);
    static path cur[M], nxt[2 * M];
    int ncur = 1;
    memset(cur, 0, sizeof cur);
    cur[0].node = -1;
    long nodes = 0;
    for (long s = 0; s < steps; s++) {
        int i = s % n, nn = 0;
        for (int p = 0; p < ncur; p++)
            for (int b = 0; b < 2; b++) {
                path q = cur[p];
                double y = b ? 1.0 : -1.0;
                for (int c = 0; c < d[i]; c++) {
                    double e = filt(q.z, y - x[start[i] + c]);
                    q.cost += e * e;
                }
                par[nodes] = q.node;
                bit[nodes] = b;
                q.node = nodes++;
                nxt[nn++] = q;
            }
        qsort(nxt, nn, sizeof *nxt, bycost);
        ncur = nn < M ? nn : M;
        for (int p = 0; p < ncur; p++) { cur[p] = nxt[p]; cur[p].cost -= nxt[0].cost; }
    }
    int *s = malloc(n * sizeof *s);
    long node = cur[0].node;
    for (int i = n - 1; i >= 0; i--) { s[i] = bit[node] ? 1 : -1; node = par[node]; }

    /* ---- 2: the polish */
    int H = (int)(top * cycles / clock);       /* harmonics weighed */
    double complex *E = malloc((size_t)n * H * sizeof *E);
    double *W = malloc(H * sizeof *W), *Q = malloc(n * sizeof *Q);
    for (int k = 0; k < H; k++) W[k] = (k + 1) * clock / cycles <= band ? 1.0 : wout;
    for (int i = 0; i < n; i++) {
        double a = start[i], b = a + d[i], q = 0;
        for (int k = 0; k < H; k++) {
            double w = 2 * M_PI * (k + 1) / cycles;
            double complex e = (cexp(-I * w * a) - cexp(-I * w * b)) / (I * w * cycles);
            E[(size_t)i * H + k] = e;
            q += W[k] * creal(e * conj(e));
        }
        Q[i] = q;
    }
    double complex *R = calloc(H, sizeof *R);   /* the error, harmonic by harmonic */
    for (int i = 0; i < n; i++)
        for (int k = 0; k < H; k++) R[k] += s[i] * E[(size_t)i * H + k];
    for (int j = 0; j < nt; j++) {
        int k = tc[j] - 1;
        if (k < 0 || k >= H) continue;
        double complex c = R[k];
        R[k] -= ta[j] / 2 * (cabs(c) > 0 ? c / cabs(c) : -I);
    }
    for (int pass = 0; pass < 200; pass++) {
        int flips = 0;
        for (int i = 0; i < n; i++) {           /* single bits */
            const double complex *e = E + (size_t)i * H;
            double dot = 0;
            for (int k = 0; k < H; k++) dot += W[k] * creal(conj(R[k]) * e[k]);
            if (-4 * s[i] * dot + 4 * Q[i] < -1e-15) {
                for (int k = 0; k < H; k++) R[k] -= 2 * s[i] * e[k];
                s[i] = -s[i];
                flips++;
            }
        }
        for (int i = 0; i < n; i++) {           /* neighbors swapped */
            int j = (i + 1) % n;
            if (s[i] == s[j]) continue;
            const double complex *e = E + (size_t)i * H, *f = E + (size_t)j * H;
            double dot = 0, qq = 0;
            for (int k = 0; k < H; k++) {
                double complex D = -2.0 * s[i] * e[k] - 2.0 * s[j] * f[k];
                dot += W[k] * creal(conj(R[k]) * D);
                qq += W[k] * creal(D * conj(D));
            }
            if (2 * dot + qq < -1e-15) {
                for (int k = 0; k < H; k++) R[k] += -2.0 * s[i] * e[k] - 2.0 * s[j] * f[k];
                s[i] = -s[i];
                s[j] = -s[j];
                flips++;
            }
        }
        if (!flips) break;
    }
    for (int i = 0; i < n; i++) putchar(s[i] > 0 ? '1' : '0');
    putchar('\n');
    return 0;
}
