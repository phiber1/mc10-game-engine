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
 * A ramp (mode 1 up, 2 down; flf, glf) is not a loop but a passage: the
 * speaker's mean eased from off (-1) to the middle (0) or
 * back, with no tones.  Only the trellis runs, once, from rest; its error
 * filter gains a second path, a low-pass at flf Hz weighed glf, so that it
 * feels the mean drifting off (the first path alone can't: it would rather
 * leave the speaker off than add the lone pulses a low mean needs).
 *
 * A loop's last bit is always 0 (the player's handover to what follows
 * holds it longer: knowing its level, the next passage can allow for it);
 * `pre` cycles of the speaker off are taken to come before a passage.
 *
 * Mode 3, a bridge: free bits between fixed ones (what is played before
 * and after it), aiming at a target given cycle by cycle (a tone faded in
 * or out): the joins are seamless, the noise shaping running through them.
 *   stdin:  n 0 fc band top wout clock 3 flf glf 0
 *           d[0..n-1]; then n codes (0, 1: a fixed bit; 2: free); then
 *           the target, one value a cycle
 *
 * wout < 0: the error weighed as heard (a first-order low-pass at fc, as a
 * TV's de-emphasis and the ear's falling keenness, and a second-order one
 * at top), in both stages; `band` unused.
 *
 * A ramp's curve: off + (1 - u)^rp up, -u^rp down (u: 0 to 1 over it):
 * gentle where it meets the tone, quick near off, where the speaker can
 * only give lone pulses (each a tick, heard through the TV's coupling).
 *
 * stdin (text):  n ntones fc band top wout clock mode flf glf pre rp
 *                d[0..n-1]                   (cycles a bit)
 *                ntones lines: cycles amplitude   (sine cycles a loop)
 * stdout:        the n bits, 0/1, one line
 */
#include <complex.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MMAX 512                /* paths kept, at most */
static int M = 64;              /* paths kept (a bridge: MMAX) */
#define PASSES 3                /* the trellis's times round the loop */

typedef struct { double z[3][2]; double cost; int node; } path;

static double B[3][5];          /* the filters: biquads, b0 b1 b2 a1 a2 */

static double biquad(const double *b, double *z, double u)
{
    double y = b[0] * u + z[0];
    z[0] = b[1] * u - b[3] * y + z[1];
    z[1] = b[2] * u - b[4] * y;
    return y;
}

static double filt(double z[3][2], double u)
{
    return biquad(B[1], z[1], biquad(B[0], z[0], u));
}

static void lowpass(double *b, double fc, double Q, double clock)
{
    double K = tan(M_PI * fc / clock), nm = 1 / (1 + K / Q + K * K);
    b[0] = K * K * nm; b[1] = 2 * b[0]; b[2] = b[0];
    b[3] = 2 * (K * K - 1) * nm; b[4] = (1 - K / Q + K * K) * nm;
}

static int bycost(const void *a, const void *b)
{
    double x = ((const path *)a)->cost, y = ((const path *)b)->cost;
    return x < y ? -1 : x > y;
}

int main(void)
{
    int n, nt, mode, pre;
    double fc, band, top, wout, clock, flf, glf, rp;
    if (scanf("%d %d %lf %lf %lf %lf %lf %d %lf %lf %d %lf", &n, &nt, &fc, &band, &top, &wout,
              &clock, &mode, &flf, &glf, &pre, &rp) != 12)
        return 1;
    int *d = malloc(n * sizeof *d), *start = malloc(n * sizeof *start);
    int cycles = 0;
    for (int i = 0; i < n; i++) {
        if (scanf("%d", &d[i]) != 1) return 1;
        start[i] = cycles;
        cycles += d[i];
    }
    int *tc = malloc((nt + 1) * sizeof *tc);
    double *ta = malloc((nt + 1) * sizeof *ta);
    for (int j = 0; j < nt; j++) if (scanf("%d %lf", &tc[j], &ta[j]) != 2) return 1;
    int *fix = malloc(n * sizeof *fix);
    for (int i = 0; i < n; i++) fix[i] = 2;
    double *x = malloc(cycles * sizeof *x);
    if (mode == 3) {                            /* a bridge */
        M = MMAX;
        for (int i = 0; i < n; i++) if (scanf("%d", &fix[i]) != 1) return 1;
        for (int c = 0; c < cycles; c++) if (scanf("%lf", &x[c]) != 1) return 1;
    }

    /* the target, cycle by cycle */
    for (int c = 0; c < cycles && mode != 3; c++) {
        double v = 0;
        for (int j = 0; j < nt; j++) v += ta[j] * sin(2 * M_PI * tc[j] * (c + 0.5) / cycles);
        double u = (c + 0.5) / cycles;
        x[c] = mode == 1 ? v - pow(1 - u, rp) : mode == 2 ? v - pow(u, rp) : v;
    }
    /* the filters (bilinear transform, prewarped): 4th-order Butterworth,
       and for a ramp the low path (2nd order) */
    if (wout < 0) {                             /* the ear's (and a TV's) curve: */
        double K = tan(M_PI * fc / clock);      /* 1st order at fc, 2nd at top */
        B[0][0] = B[0][1] = K / (1 + K); B[0][2] = 0;
        B[0][3] = (K - 1) / (1 + K); B[0][4] = 0;
        lowpass(B[1], top, M_SQRT1_2, clock);
    } else
        for (int q = 0; q < 2; q++)
            lowpass(B[q], fc, 1 / (2 * cos(M_PI * (2 * q + 1) / 8)), clock);
    if (mode) lowpass(B[2], flf, M_SQRT1_2, clock);
    if (mode == 3) mode = 1;                    /* (a passage, as a ramp) */

    /* ---- 1: the trellis */
    long steps = (long)n * (mode ? 1 : PASSES);
    int *par = malloc(steps * 2 * M * sizeof *par);
    unsigned char *bit = malloc(steps * 2 * M);
    static path cur[MMAX], nxt[2 * MMAX];
    int ncur = 1;
    memset(cur, 0, sizeof cur);
    cur[0].node = -1;
    for (int c = 0; c < pre; c++) {             /* what came before: off */
        double u = -1.0 - x[0];
        double e = filt(cur[0].z, u);
        if (mode) biquad(B[2], cur[0].z[2], u);
        (void)e;
    }
    long nodes = 0;
    for (long s = 0; s < steps; s++) {
        int i = s % n, nn = 0;
        for (int p = 0; p < ncur; p++)
            for (int b = 0; b < 2; b++) {
                if (!mode && i == n - 1 && b) continue;   /* (a loop ends on 0) */
                if (fix[i] != 2 && b != fix[i]) continue; /* (a fixed bit) */
                path q = cur[p];
                double y = b ? 1.0 : -1.0;
                for (int c = 0; c < d[i]; c++) {
                    double u = y - x[start[i] + c];
                    double e = filt(q.z, u);
                    q.cost += e * e;
                    if (mode) {
                        double l = biquad(B[2], q.z[2], u);
                        q.cost += glf * l * l;
                    }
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

    if (mode) goto done;

    /* ---- 2: the polish */
    int H = (int)(top * (wout < 0 ? 1.5 : 1) * cycles / clock);   /* harmonics weighed */
    double complex *E = malloc((size_t)n * H * sizeof *E);
    double *W = malloc(H * sizeof *W), *Q = malloc(n * sizeof *Q);
    for (int k = 0; k < H; k++) {
        double f = (k + 1) * clock / cycles;
        W[k] = wout < 0 ? 1 / (1 + (f / fc) * (f / fc)) / (1 + pow(f / top, 4))
                        : f <= band ? 1.0 : wout;
    }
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
        for (int i = 0; i < n - 1; i++) {       /* single bits (not the last) */
            const double complex *e = E + (size_t)i * H;
            double dot = 0;
            for (int k = 0; k < H; k++) dot += W[k] * creal(conj(R[k]) * e[k]);
            if (-4 * s[i] * dot + 4 * Q[i] < -1e-15) {
                for (int k = 0; k < H; k++) R[k] -= 2 * s[i] * e[k];
                s[i] = -s[i];
                flips++;
            }
        }
        for (int i = 0; i < n - 2; i++) {       /* neighbors swapped (not the last) */
            int j = i + 1;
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
done:
    for (int i = 0; i < n; i++) putchar(s[i] > 0 ? '1' : '0');
    putchar('\n');
    return 0;
}
