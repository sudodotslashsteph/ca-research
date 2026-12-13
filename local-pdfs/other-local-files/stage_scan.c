// Single-deletion lifetimes for a periodic Gilbreath sieve, for every phase.
// cc -O3 -march=native -fopenmp stage_scan.c -o stage_scan   (OpenMP optional)
// ./stage_scan 2 3 5 7 43 67
// Used by stage_growth.py; see stage-growth.md.
//
// Row model (as in isolated_merges.py): odd survivors n >= 3 that are coprime
// to every odd prime in S, or belong to S; normalized gaps (gap/2 - 1).
// The row is a prefix (survivors <= max S) followed by a period of
// P = prod(p-1) gaps. One evolution step is |row[i+1]-row[i]|, with
// row[prefix] appended at the end (exact periodic evolution).
//
// For every phase j of the period, a single deletion joins tail gaps j, j+1
// into g[j]+g[j+1]+1. The cone of changed cells at depth t is [j-t, j].
// lifetime(j) = 1 + last depth at which the cone holds a value > 1.
// W = max(D, max lifetime), D = first binary depth of the old row.
// This is the model of isolated_merges.py. Here each cone is updated in place,
// 64 phases at a time, from the background triangle of a block of phases:
//   c_t[0] = |c_{t-1}[0] - b_{t-1}[j-t]|, c_t[k] = |c_{t-1}[k] - c_{t-1}[k-1]|,
//   c_t[t] = |b_{t-1}[j+2] - c_{t-1}[t-1]|, with c_t[k] the cell at j-t+k.
// Once t >= D the background is binary, so a binary cone stays binary.
// The span and threshold lines repeat the sufficient condition of
// isolated_merges.py: 2r > longest span of W+1 old gaps, r*kmin beyond the
// last prefix endpoint that a window can reach.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef uint8_t u8;
typedef unsigned __int128 u128;

#define LANES 64
#define TMAX 250

static int cmp_int(const void *a, const void *b) {
  return (*(const int *)a > *(const int *)b) - (*(const int *)a < *(const int *)b);
}

static inline u8 ad(u8 a, u8 b) { return a > b ? a - b : b - a; }

static uint64_t gcd64(uint64_t a, uint64_t b) {
  while (b) { uint64_t t = a % b; a = b; b = t; }
  return a;
}

static int is_prime(uint64_t n) {
  if (n < 2) return 0;
  for (uint64_t d = 2; d * d <= n; d++) if (n % d == 0) return 0;
  return 1;
}

int main(int argc, char **argv) {
  int ns = argc - 1;
  if (ns < 1) { fprintf(stderr, "usage: stage_scan p1 p2 ... [-B block]\n"); return 2; }
  int S[64]; int k = 0; uint64_t B = 1 << 16;
  for (int i = 1; i < argc; i++) {
    if (!strcmp(argv[i], "-B")) { B = strtoull(argv[++i], 0, 10); continue; }
    S[k++] = atoi(argv[i]);
  }
  ns = k;
  qsort(S, ns, sizeof(int), cmp_int);
  if (S[0] != 2) { fprintf(stderr, "S must contain 2\n"); return 2; }
  uint64_t r = S[ns - 1];
  u128 M128 = 1, P128 = 1;
  for (int i = 0; i < ns; i++) { M128 *= S[i]; P128 *= (S[i] - 1); }
  if (M128 > ((u128)1 << 40)) { fprintf(stderr, "modulus too large\n"); return 2; }
  uint64_t M = (uint64_t)M128, P = (uint64_t)P128;

  // ---- generate survivors 3..r+M (odd), segmented ----
  uint64_t lo = 3, hi = r + M;          // inclusive
  uint64_t nodd = (hi - lo) / 2 + 1;    // odd numbers lo, lo+2, ...
  uint64_t cap = P + 4096;
  u8 *row = malloc(cap);
  if (!row) { fprintf(stderr, "alloc row\n"); return 1; }
  uint64_t seg = 1 << 24;
  u8 *mark = malloc(seg);
  uint64_t count = 0, prefix = 0, prev = 0, first_tail = 0;
  int have_prev = 0;
  for (uint64_t s0 = 0; s0 < nodd; s0 += seg) {
    uint64_t len = nodd - s0 < seg ? nodd - s0 : seg;
    memset(mark, 1, len);
    uint64_t base = lo + 2 * s0;  // number at index 0
    for (int i = 1; i < ns; i++) {
      uint64_t p = S[i];
      // first odd multiple of p >= base
      uint64_t m = (base + p - 1) / p * p;
      if (m % 2 == 0) m += p;
      for (uint64_t x = m; x <= base + 2 * (len - 1); x += 2 * p) {
        if (x != p) mark[(x - base) / 2] = 0;
      }
    }
    for (uint64_t q = 0; q < len; q++) {
      if (!mark[q]) continue;
      uint64_t n = base + 2 * q;
      if (n <= r) prefix++;
      if (have_prev) {
        uint64_t g = (n - prev) / 2 - 1;
        if (g > 255) { fprintf(stderr, "gap too large\n"); return 1; }
        if (count >= cap) { fprintf(stderr, "too many gaps\n"); return 1; }
        row[count++] = (u8)g;
      }
      if (!have_prev || (prev <= r && n > r)) { if (n > r) first_tail = n; }
      prev = n; have_prev = 1;
    }
  }
  free(mark);
  // close the period: last endpoint is first_tail + M (which is <= r+M? it is
  // the first survivor > r shifted by M, beyond hi unless first_tail == r+1).
  {
    uint64_t n = first_tail + M;
    uint64_t g = (n - prev) / 2 - 1;
    row[count++] = (u8)g;
  }
  uint64_t len_row = count;  // prefix + P gaps
  if (len_row != prefix + P) {
    fprintf(stderr, "count mismatch: %llu vs prefix %llu + P %llu\n",
            (unsigned long long)len_row, (unsigned long long)prefix, (unsigned long long)P);
    return 1;
  }
  u8 *tail = malloc(P);
  memcpy(tail, row + prefix, P);
  int gmax = 0, g2max = 0;
  for (uint64_t i = 0; i < P; i++) {
    if (tail[i] > gmax) gmax = tail[i];
    int s2 = tail[i] + tail[(i + 1) % P] + 1;
    if (s2 > g2max) g2max = s2;
  }

  // ---- parity persistence: tail parity not invariant under shift d ----
  uint64_t d2 = P & (~P + 1);
  int persists = 0;
  for (uint64_t j = 0; j < P && !persists; j++)
    if ((tail[j] ^ tail[(j + d2) % P]) & 1) persists = 1;

  // ---- old binary depth D, wall check ----
  int D = -1, wall_ok = 1, wallmax = 0;
  {
    u8 *w = row;  // evolve in place (row not needed afterwards except prefix sums)
    // keep a copy of ordinary gaps for spans before evolving
    for (int t = 0; t <= TMAX; t++) {
      u8 mx = 0;
      for (uint64_t i = 0; i < len_row; i++) if (w[i] > mx) mx = w[i];
      if (w[0] > 1) wall_ok = 0;
      if (w[0] > wallmax) wallmax = w[0];
      if (mx <= 1) { D = t; break; }
      u8 x = w[prefix];
      for (uint64_t i = 0; i + 1 < len_row; i++) w[i] = ad(w[i + 1], w[i]);
      w[len_row - 1] = ad(x, w[len_row - 1]);
    }
  }
  if (D < 0) { fprintf(stderr, "old row not binary by %d\n", TMAX); return 1; }

  // ---- single-deletion lifetimes ----
  uint64_t hist[TMAX + 2]; memset(hist, 0, sizeof hist);
  int Lmax = 0; uint64_t argmax_first = 0, argmax_count = 0;
  int Tm = TMAX;
  uint64_t nblocks = (P + B - 1) / B;
  int fail = 0;
#pragma omp parallel
  {
    uint64_t L0 = B + 2 * (uint64_t)Tm + 1;
    u8 **w = malloc((Tm + 1) * sizeof(u8 *));
    for (int t = 0; t <= Tm; t++) w[t] = malloc(L0);
    u8 (*c)[LANES] = malloc((Tm + 2) * LANES);
    uint64_t lhist[TMAX + 2]; memset(lhist, 0, sizeof lhist);
    int lmax = 0; uint64_t lfirst = 0, lcount = 0;
#pragma omp for schedule(dynamic, 1)
    for (uint64_t b = 0; b < nblocks; b++) {
      uint64_t j0 = b * B;
      uint64_t nb = P - j0 < B ? P - j0 : B;
      // row 0 window: x -> tail[(j0 - Tm + x) mod P]
      uint64_t o = (j0 + P * ((Tm / P) + 1) - Tm) % P;
      for (uint64_t x = 0; x < L0; x++) w[0][x] = tail[(o + x) % P];
      int computed = 1;  // rows 0..computed-1 are available
      for (uint64_t g0 = 0; g0 < nb; g0 += LANES) {
        int nl = nb - g0 < LANES ? (int)(nb - g0) : LANES;
        int last[LANES];
        uint64_t xq = g0 + Tm;  // x index of phase j0+g0 at depth 0
        for (int l = 0; l < LANES; l++) {
          int v = w[0][xq + l] + w[0][xq + l + 1] + 1;
          c[0][l] = (u8)v;
          last[l] = v > 1 ? 0 : -1;
        }
        int t;
        for (t = 1; t <= Tm; t++) {
          while (computed <= t - 1) {
            int s = computed;
            uint64_t n = L0 - s;
            u8 *a = w[s - 1], *z = w[s];
            for (uint64_t x = 0; x < n; x++) z[x] = ad(a[x + 1], a[x]);
            computed++;
          }
          const u8 *left = w[t - 1] + (xq + Tm - t - Tm);  // x = q + Tm - t
          const u8 *right = w[t - 1] + (xq + 2);
          u8 m[LANES];
          for (int l = 0; l < LANES; l++) {
            u8 v = ad(right[l], c[t - 1][l]);
            c[t][l] = v; m[l] = v;
          }
          for (int kk = t - 1; kk >= 1; kk--) {
            for (int l = 0; l < LANES; l++) {
              u8 v = ad(c[kk][l], c[kk - 1][l]);
              c[kk][l] = v; m[l] = m[l] > v ? m[l] : v;
            }
          }
          int any = 0;
          for (int l = 0; l < LANES; l++) {
            u8 v = ad(c[0][l], left[l]);
            c[0][l] = v; if (v > m[l]) m[l] = v;
            if (m[l] > 1) { last[l] = t; if (l < nl) any = 1; }
          }
          if (!any && t >= D) break;
        }
        if (t > Tm) {
#pragma omp atomic write
          fail = 1;
        }
        for (int l = 0; l < nl; l++) {
          int life = last[l] + 1;
          lhist[life]++;
          if (life > lmax) { lmax = life; lfirst = j0 + g0 + l; lcount = 1; }
          else if (life == lmax) { lcount++; if (j0 + g0 + l < lfirst) lfirst = j0 + g0 + l; }
        }
      }
    }
#pragma omp critical
    {
      for (int i = 0; i <= TMAX + 1; i++) hist[i] += lhist[i];
      if (lmax > Lmax) { Lmax = lmax; argmax_first = lfirst; argmax_count = lcount; }
      else if (lmax == Lmax) { argmax_count += lcount; if (lfirst < argmax_first) argmax_first = lfirst; }
    }
    for (int t = 0; t <= Tm; t++) free(w[t]);
    free(w); free(c);
  }
  if (fail) { fprintf(stderr, "some phase still has excess at depth %d\n", Tm); return 1; }
  int W = D > Lmax ? D : Lmax;

  // ---- spans of W+1 consecutive old gaps (ordinary units) ----
  // need the original row again: regenerate from tail and prefix (prefix gaps
  // were overwritten); recompute prefix gaps directly.
  // ordinary(i) = 2*(g+1). Sequence: prefix gaps, tail, tail.
  // Recover prefix gaps by regenerating survivors <= first_tail.
  uint64_t pre_g[4096]; uint64_t npre = 0;
  {
    uint64_t prv = 0; int hp = 0;
    for (uint64_t n = 3; n <= first_tail; n += 2) {
      int ok = 1;
      for (int i = 1; i < ns; i++) if (n % S[i] == 0 && n != (uint64_t)S[i]) { ok = 0; break; }
      if (!ok) continue;
      if (hp) pre_g[npre++] = (n - prv) / 2 - 1;
      prv = n; hp = 1;
    }
  }
  if (npre != prefix) { fprintf(stderr, "prefix mismatch %llu %llu\n", (unsigned long long)npre, (unsigned long long)prefix); return 1; }
  uint64_t total = prefix + 2 * P;
#define ORD(i) (2 * ((uint64_t)((i) < prefix ? pre_g[i] : tail[((i) - prefix) % P]) + 1))
  uint64_t win = W + 1, sum = 0, longest = 0;
  for (uint64_t i = 0; i < win && i < total; i++) sum += ORD(i);
  longest = sum;
  for (uint64_t j = 1; j + win <= total && j < prefix + P; j++) {
    sum += ORD(j + win - 1) - ORD(j - 1);
    if (sum > longest) longest = sum;
  }
  uint64_t last_prefix_endpoint = 3;
  for (uint64_t i = 0; i < prefix + W; i++) last_prefix_endpoint += ORD(i);
  uint64_t kmin = 2; while (gcd64(kmin, M) != 1) kmin++;
  uint64_t thr = r + 1, thr3 = 0;
  for (;; thr++) {
    if (!is_prime(thr)) continue;
    if (2 * thr > longest && thr * kmin > last_prefix_endpoint) break;
  }
  for (thr3 = thr;; thr3++) if (is_prime(thr3) && thr3 % 4 == 3) break;

  // ---- density factor of S's odd primes: prod (1 - 1/p) ----
  double dens = 1.0; for (int i = 1; i < ns; i++) dens *= 1.0 - 1.0 / S[i];

  printf("S={");
  for (int i = 0; i < ns; i++) printf(i ? ",%d" : "%d", S[i]);
  printf("} M=%llu P=%llu prefix=%llu d2=%llu persists=%d maxgap=%d maxmerged=%d\n",
         (unsigned long long)M, (unsigned long long)P, (unsigned long long)prefix,
         (unsigned long long)d2, persists, gmax, g2max);
  printf("D=%d wall_ok=%d max_single_lifetime=%d W=%d argmax_phase=%llu n_argmax=%llu\n",
         D, wall_ok, Lmax, W, (unsigned long long)argmax_first, (unsigned long long)argmax_count);
  printf("span(W+1=%llu gaps)=%llu last_prefix_endpoint=%llu kmin=%llu threshold_prime=%llu threshold_prime_3mod4=%llu odd_density_factor=%.6f\n",
         (unsigned long long)win, (unsigned long long)longest, (unsigned long long)last_prefix_endpoint,
         (unsigned long long)kmin, (unsigned long long)thr, (unsigned long long)thr3, dens);
  printf("hist:");
  for (int i = 0; i <= TMAX; i++) if (hist[i]) printf(" %d:%llu", i, (unsigned long long)hist[i]);
  printf("\n");
  return 0;
}
