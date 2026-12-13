import { useState, useRef, useEffect, useMemo, useCallback } from 'react';
import { Play, Shuffle, Copy, X, Zap, Eye, Target, Layers, Activity, GitCompare, ChevronRight } from 'lucide-react';

// =============================================================================
// CA TRACE EXPLORER — V0.1
// Browser-based microscope for deterministic causality in elementary 1D binary CAs.
//
// Conventions (must be consistent across every callsite):
//   - Wolfram rule encoding:    code = (left << 2) | (center << 1) | right
//                               next = (rule >> code) & 1
//   - Fingerprint bit packing:  left-shift accumulation; leftmost cell → MSB
//                               fp = (fp << 1) | bit, iterating x from left to right
//   - Depth cap for 32-bit fp:  d ≤ 15 (2d+1 ≤ 31)
//   - Motif eligibility:        t ≥ d AND (for fixed0: x ∈ [d, width-1-d])
// =============================================================================

// ─── CORE: Simulation ──────────────────────────────────────────────────────
function buildRuleTable(rule) {
  const t = new Uint8Array(8);
  for (let k = 0; k < 8; k++) t[k] = (rule >> k) & 1;
  return t;
}

function singleCenterIC(width) {
  const row = new Uint8Array(width);
  row[Math.floor(width / 2)] = 1;
  return row;
}

// Simple seeded PRNG (xorshift32) for reproducible random ICs
function mulberry32(seed) {
  let a = seed | 0;
  return () => {
    a = (a + 0x6d2b79f5) | 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function randomIC(width, seed = 1) {
  const rng = mulberry32(seed);
  const row = new Uint8Array(width);
  for (let i = 0; i < width; i++) row[i] = rng() < 0.5 ? 0 : 1;
  return row;
}

function parseCustomIC(str, width) {
  const row = new Uint8Array(width);
  const clean = str.replace(/[^01]/g, '').slice(0, width);
  for (let i = 0; i < clean.length; i++) row[i] = clean.charCodeAt(i) - 48;
  return row;
}

function buildRun(rule, initialRow, steps, boundary) {
  const width = initialRow.length;
  const rows = new Uint8Array((steps + 1) * width);
  rows.set(initialRow, 0);
  const table = buildRuleTable(rule);
  for (let t = 1; t <= steps; t++) {
    const rowBase = t * width;
    const prevBase = (t - 1) * width;
    for (let x = 0; x < width; x++) {
      let l, r;
      if (boundary === 'wrap') {
        l = rows[prevBase + (x === 0 ? width - 1 : x - 1)];
        r = rows[prevBase + (x === width - 1 ? 0 : x + 1)];
      } else {
        l = x === 0 ? 0 : rows[prevBase + x - 1];
        r = x === width - 1 ? 0 : rows[prevBase + x + 1];
      }
      const c = rows[prevBase + x];
      rows[rowBase + x] = table[(l << 2) | (c << 1) | r];
    }
  }
  return { rule, width, steps, boundary, rows };
}

// ─── CORE: Fingerprinting ──────────────────────────────────────────────────
function isEligible(run, t, x, depth) {
  if (t < depth) return false;
  if (run.boundary === 'fixed0') return x >= depth && x < run.width - depth;
  return true;
}

function buildFingerprint(run, cell, depth) {
  // Returns unsigned 32-bit int. MSB = leftmost (x - depth), LSB = rightmost (x + depth).
  // Caller must ensure isEligible() for well-defined interior fingerprints.
  // For wrap boundary, wrap the column index; for fixed0, callers should check eligibility.
  const W = run.width;
  const baseT = cell.t - depth;
  if (baseT < 0) return -1;
  const rowBase = baseT * W;
  let fp = 0;
  for (let dx = -depth; dx <= depth; dx++) {
    let cx = cell.x + dx;
    if (run.boundary === 'wrap') cx = ((cx % W) + W) % W;
    else if (cx < 0 || cx >= W) { fp = (fp << 1) | 0; continue; }
    fp = (fp << 1) | run.rows[rowBase + cx];
  }
  return fp >>> 0;
}

// ─── CORE: Motif Index ─────────────────────────────────────────────────────
function buildMotifIndex(run, depth) {
  const counts = new Map();
  const refs = new Map();
  let eligible = 0;
  for (let t = depth; t <= run.steps; t++) {
    for (let x = 0; x < run.width; x++) {
      if (!isEligible(run, t, x, depth)) continue;
      eligible++;
      const fp = buildFingerprint(run, { t, x }, depth);
      counts.set(fp, (counts.get(fp) ?? 0) + 1);
      const list = refs.get(fp);
      if (list) list.push({ t, x });
      else refs.set(fp, [{ t, x }]);
    }
  }
  return { depth, counts, refsByFingerprint: refs, eligibleCount: eligible };
}

function surprisal(fp, index) {
  const count = index.counts.get(fp) ?? 0;
  if (count === 0 || index.eligibleCount === 0) return Infinity;
  return -Math.log2(count / index.eligibleCount);
}

// ─── CORE: Causal Cone ─────────────────────────────────────────────────────
function cellKey(t, x) { return `${t},${x}`; }

function materializeCone(run, root, depth) {
  const nodes = new Map();
  const edges = [];
  const W = run.width;
  const maxDepth = Math.min(depth, root.t);

  function visit(t, x, d) {
    // Normalize x for wrap
    let ax = x;
    if (run.boundary === 'wrap') ax = ((x % W) + W) % W;
    else if (x < 0 || x >= W) return null;

    const key = cellKey(t, ax);
    if (nodes.has(key)) return key;

    nodes.set(key, {
      ref: { t, x: ax },
      state: run.rows[t * W + ax],
      depth: d,
    });

    if (d >= maxDepth || t === 0) return key;

    const positions = [['left', -1], ['center', 0], ['right', 1]];
    for (const [pos, dx] of positions) {
      let px = ax + dx;
      if (run.boundary === 'wrap') px = ((px % W) + W) % W;
      else if (px < 0 || px >= W) continue;
      edges.push({
        from: { t: t - 1, x: px },
        to: { t, x: ax },
        position: pos,
        isStrict: false,
      });
      visit(t - 1, px, d + 1);
    }
    return key;
  }

  visit(root.t, root.x, 0);
  return { root, depth: maxDepth, nodes, edges };
}

function computeStrictEdges(run, cone) {
  const table = buildRuleTable(run.rule);
  const W = run.width;
  for (const edge of cone.edges) {
    const child = edge.to;
    // Get the three parent bits of the child under current rule
    const prevBase = (child.t - 1) * W;
    let l, r;
    if (run.boundary === 'wrap') {
      l = run.rows[prevBase + (child.x === 0 ? W - 1 : child.x - 1)];
      r = run.rows[prevBase + (child.x === W - 1 ? 0 : child.x + 1)];
    } else {
      l = child.x === 0 ? 0 : run.rows[prevBase + child.x - 1];
      r = child.x === W - 1 ? 0 : run.rows[prevBase + child.x + 1];
    }
    const c = run.rows[prevBase + child.x];
    const original = table[(l << 2) | (c << 1) | r];
    let fl = l, fc = c, fr = r;
    if (edge.position === 'left') fl ^= 1;
    else if (edge.position === 'center') fc ^= 1;
    else fr ^= 1;
    const flipped = table[(fl << 2) | (fc << 1) | fr];
    edge.isStrict = original !== flipped;
  }
}

// ─── CORE: Novelty ─────────────────────────────────────────────────────────
function computeNoveltyDepth(run, cell, maxDepth, indexCache) {
  for (let d = 1; d <= maxDepth; d++) {
    if (!isEligible(run, cell.t, cell.x, d)) continue;
    const index = indexCache.get(d);
    if (!index) return -1;
    const fp = buildFingerprint(run, cell, d);
    if ((index.counts.get(fp) ?? 0) === 1) return d;
  }
  return maxDepth + 1;
}

// ─── CORE: Divergence ──────────────────────────────────────────────────────
function divergenceDepth(run, a, b, maxDepth) {
  for (let d = 1; d <= maxDepth; d++) {
    if (!isEligible(run, a.t, a.x, d)) continue;
    if (!isEligible(run, b.t, b.x, d)) continue;
    const fpA = buildFingerprint(run, a, d);
    const fpB = buildFingerprint(run, b, d);
    if (fpA !== fpB) return d;
  }
  return maxDepth + 1;
}

// ─── CORE: Impact ──────────────────────────────────────────────────────────
function computeImpactDiff(run, origin) {
  const W = run.width;
  const alt = new Uint8Array(run.rows.length);
  alt.set(run.rows);
  alt[origin.t * W + origin.x] ^= 1;
  const table = buildRuleTable(run.rule);
  for (let t = origin.t + 1; t <= run.steps; t++) {
    const rowBase = t * W;
    const prevBase = (t - 1) * W;
    for (let x = 0; x < W; x++) {
      let l, r;
      if (run.boundary === 'wrap') {
        l = alt[prevBase + (x === 0 ? W - 1 : x - 1)];
        r = alt[prevBase + (x === W - 1 ? 0 : x + 1)];
      } else {
        l = x === 0 ? 0 : alt[prevBase + x - 1];
        r = x === W - 1 ? 0 : alt[prevBase + x + 1];
      }
      const c = alt[prevBase + x];
      alt[rowBase + x] = table[(l << 2) | (c << 1) | r];
    }
  }
  const changed = new Set();
  let count = 0;
  for (let t = origin.t; t <= run.steps; t++) {
    for (let x = 0; x < W; x++) {
      const i = t * W + x;
      if (run.rows[i] !== alt[i]) { changed.add(cellKey(t, x)); count++; }
    }
  }
  return { origin, changed, count };
}

// ─── Color LUTs ────────────────────────────────────────────────────────────
// Viridis, subsampled to 32 entries. Each is [r, g, b].
const VIRIDIS = [
  [68,1,84],[72,25,107],[71,45,122],[66,64,133],[58,82,139],[51,99,141],
  [44,114,142],[39,128,142],[34,143,141],[30,157,137],[33,172,129],[51,187,118],
  [82,199,103],[117,210,83],[156,218,61],[197,224,40],[236,229,27],[253,231,37],
];
function viridisRGB(t) {
  if (!isFinite(t)) return [60, 60, 60];
  const tt = Math.max(0, Math.min(1, t));
  const idx = tt * (VIRIDIS.length - 1);
  const i = Math.floor(idx);
  const f = idx - i;
  const a = VIRIDIS[i];
  const b = VIRIDIS[Math.min(i + 1, VIRIDIS.length - 1)];
  return [
    Math.round(a[0] + (b[0] - a[0]) * f),
    Math.round(a[1] + (b[1] - a[1]) * f),
    Math.round(a[2] + (b[2] - a[2]) * f),
  ];
}

// ─── Helpers ───────────────────────────────────────────────────────────────
function bitsToString(fp, nBits) {
  let s = '';
  for (let i = nBits - 1; i >= 0; i--) s += (fp >> i) & 1;
  return s;
}

// ═══════════════════════════════════════════════════════════════════════════
// REACT COMPONENTS
// ═══════════════════════════════════════════════════════════════════════════

function RuleBits({ rule }) {
  // Wolfram convention: bit k = rule output for neighborhood code k
  // Display neighborhoods in descending order: 111, 110, ..., 000
  const patterns = [];
  for (let k = 7; k >= 0; k--) {
    const l = (k >> 2) & 1, c = (k >> 1) & 1, r = k & 1;
    const out = (rule >> k) & 1;
    patterns.push({ l, c, r, out, k });
  }
  return (
    <div className="flex gap-1.5 flex-wrap">
      {patterns.map((p) => (
        <div key={p.k} className="flex flex-col items-center gap-0.5">
          <div className="flex gap-px">
            <div className={`w-2 h-2 ${p.l ? 'bg-stone-200' : 'bg-stone-700'}`} />
            <div className={`w-2 h-2 ${p.c ? 'bg-stone-200' : 'bg-stone-700'}`} />
            <div className={`w-2 h-2 ${p.r ? 'bg-stone-200' : 'bg-stone-700'}`} />
          </div>
          <div className={`w-2 h-2 ${p.out ? 'bg-amber-400' : 'bg-stone-800 border border-stone-700'}`} />
        </div>
      ))}
    </div>
  );
}

function Slider({ value, onChange, min, max, step = 1, label, suffix }) {
  return (
    <div className="flex flex-col gap-1">
      <div className="flex justify-between items-baseline text-[10px] uppercase tracking-widest text-stone-500">
        <span>{label}</span>
        <span className="text-stone-300 tabular-nums">{value}{suffix}</span>
      </div>
      <input
        type="range"
        min={min}
        max={max}
        step={step}
        value={value}
        onChange={(e) => onChange(Number(e.target.value))}
        className="w-full h-1 bg-stone-800 rounded-none appearance-none cursor-pointer accent-amber-400"
      />
    </div>
  );
}

function Seg({ options, value, onChange }) {
  return (
    <div className="flex border border-stone-800">
      {options.map((opt) => (
        <button
          key={opt.value}
          onClick={() => onChange(opt.value)}
          className={`flex-1 px-2 py-1.5 text-[10px] uppercase tracking-wider transition-colors ${
            value === opt.value
              ? 'bg-amber-400 text-stone-950 font-semibold'
              : 'bg-stone-950 text-stone-400 hover:text-stone-200'
          }`}
        >
          {opt.label}
        </button>
      ))}
    </div>
  );
}

function Label({ children }) {
  return <div className="text-[10px] uppercase tracking-widest text-stone-500 mb-1">{children}</div>;
}

// ─── Grid Canvas ───────────────────────────────────────────────────────────
function GridCanvas({
  run, viewMode, depth, cellSize, motifIndex, allIndices,
  selectedCell, hoveredCell, comparisonCell,
  cone, impact,
  onMouseMove, onClick, onMouseLeave,
}) {
  const canvasRef = useRef(null);
  const overlayRef = useRef(null);

  // Main render
  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas || !run) return;
    const W = run.width, H = run.steps + 1;
    const cw = W * cellSize, ch = H * cellSize;
    canvas.width = cw;
    canvas.height = ch;
    const ctx = canvas.getContext('2d');
    ctx.imageSmoothingEnabled = false;

    // Background
    ctx.fillStyle = '#f5f1e8';
    ctx.fillRect(0, 0, cw, ch);

    const drawCellRGB = (t, x, r, g, b, alpha = 1) => {
      ctx.fillStyle = `rgba(${r},${g},${b},${alpha})`;
      ctx.fillRect(x * cellSize, t * cellSize, cellSize, cellSize);
    };
    const drawCellHex = (t, x, hex) => {
      ctx.fillStyle = hex;
      ctx.fillRect(x * cellSize, t * cellSize, cellSize, cellSize);
    };

    const selectedFp = (selectedCell && motifIndex && isEligible(run, selectedCell.t, selectedCell.x, depth))
      ? buildFingerprint(run, selectedCell, depth) : null;

    if (viewMode === 'state') {
      for (let t = 0; t < H; t++) {
        for (let x = 0; x < W; x++) {
          if (run.rows[t * W + x]) drawCellHex(t, x, '#0a0a0a');
        }
      }
    } else if (viewMode === 'motifMatches' && motifIndex) {
      // dim base state
      for (let t = 0; t < H; t++) {
        for (let x = 0; x < W; x++) {
          if (run.rows[t * W + x]) drawCellHex(t, x, 'rgba(10,10,10,0.15)');
        }
      }
      if (selectedFp !== null) {
        const matches = motifIndex.refsByFingerprint.get(selectedFp) ?? [];
        for (const { t, x } of matches) drawCellHex(t, x, '#f59e0b');
      }
    } else if (viewMode === 'surprisal' && motifIndex) {
      // two-pass: compute surprisals, find range, render
      let minS = Infinity, maxS = -Infinity;
      const buf = new Float32Array(W * H);
      for (let t = 0; t < H; t++) {
        for (let x = 0; x < W; x++) {
          if (!isEligible(run, t, x, depth)) { buf[t * W + x] = NaN; continue; }
          const fp = buildFingerprint(run, { t, x }, depth);
          const s = surprisal(fp, motifIndex);
          buf[t * W + x] = s;
          if (isFinite(s)) { if (s < minS) minS = s; if (s > maxS) maxS = s; }
        }
      }
      const range = maxS - minS || 1;
      for (let t = 0; t < H; t++) {
        for (let x = 0; x < W; x++) {
          const s = buf[t * W + x];
          if (isNaN(s)) drawCellHex(t, x, '#2a2520');
          else {
            const [r, g, b] = viridisRGB((s - minS) / range);
            drawCellRGB(t, x, r, g, b);
          }
        }
      }
    } else if (viewMode === 'novelty' && allIndices) {
      const maxD = Math.max(...allIndices.keys());
      for (let t = 0; t < H; t++) {
        for (let x = 0; x < W; x++) {
          if (!isEligible(run, t, x, 1)) { drawCellHex(t, x, '#2a2520'); continue; }
          const nd = computeNoveltyDepth(run, { t, x }, maxD, allIndices);
          if (nd === -1) { drawCellHex(t, x, '#2a2520'); continue; }
          // Low novelty depth (fast uniqueness) = bright; high / never = dark
          const norm = nd > maxD ? 1 : (nd - 1) / Math.max(1, maxD - 1);
          // Invert so rare-quickly is bright
          const [r, g, b] = viridisRGB(1 - norm);
          drawCellRGB(t, x, r, g, b);
        }
      }
    } else if (viewMode === 'cone' && cone) {
      // dim base state
      for (let t = 0; t < H; t++) {
        for (let x = 0; x < W; x++) {
          if (run.rows[t * W + x]) drawCellHex(t, x, 'rgba(10,10,10,0.12)');
        }
      }
      // highlight cone cells
      for (const node of cone.nodes.values()) {
        const { t, x } = node.ref;
        const alpha = 0.35 + 0.65 * (1 - node.depth / Math.max(1, cone.depth));
        const base = node.state ? '10,10,10' : '245,241,232';
        drawCellRGB(t, x, ...(node.state ? [10, 10, 10] : [245, 241, 232]), 1);
        // accent outline
        ctx.strokeStyle = `rgba(245, 158, 11, ${alpha})`;
        ctx.lineWidth = Math.max(1, cellSize / 4);
        ctx.strokeRect(x * cellSize + 0.5, t * cellSize + 0.5, cellSize - 1, cellSize - 1);
      }
    } else if (viewMode === 'strictCausation' && cone) {
      // dim base
      for (let t = 0; t < H; t++) {
        for (let x = 0; x < W; x++) {
          if (run.rows[t * W + x]) drawCellHex(t, x, 'rgba(10,10,10,0.12)');
        }
      }
      // count strict incoming edges per node
      const strictIn = new Map();
      for (const e of cone.edges) {
        const k = cellKey(e.to.t, e.to.x);
        if (!strictIn.has(k)) strictIn.set(k, { strict: 0, total: 0 });
        const s = strictIn.get(k);
        s.total++;
        if (e.isStrict) s.strict++;
      }
      for (const node of cone.nodes.values()) {
        const { t, x } = node.ref;
        const s = strictIn.get(cellKey(t, x));
        let color;
        if (!s) color = node.state ? '#0a0a0a' : '#f5f1e8';
        else {
          const ratio = s.strict / s.total;
          const [r, g, b] = viridisRGB(ratio);
          color = `rgb(${r},${g},${b})`;
        }
        drawCellHex(t, x, color);
      }
    } else if (viewMode === 'impact' && impact) {
      // base dim
      for (let t = 0; t < H; t++) {
        for (let x = 0; x < W; x++) {
          if (run.rows[t * W + x]) drawCellHex(t, x, 'rgba(10,10,10,0.18)');
        }
      }
      for (const k of impact.changed) {
        const [t, x] = k.split(',').map(Number);
        drawCellHex(t, x, '#dc2626');
      }
      // origin marker
      const { t, x } = impact.origin;
      ctx.strokeStyle = '#f59e0b';
      ctx.lineWidth = 2;
      ctx.strokeRect(x * cellSize - 1, t * cellSize - 1, cellSize + 2, cellSize + 2);
    } else {
      // fallback to state
      for (let t = 0; t < H; t++) {
        for (let x = 0; x < W; x++) {
          if (run.rows[t * W + x]) drawCellHex(t, x, '#0a0a0a');
        }
      }
    }
  }, [run, viewMode, depth, cellSize, motifIndex, allIndices, selectedCell, cone, impact]);

  // Overlay (hover + selection rings)
  useEffect(() => {
    const canvas = overlayRef.current;
    if (!canvas || !run) return;
    const W = run.width;
    canvas.width = W * cellSize;
    canvas.height = (run.steps + 1) * cellSize;
    const ctx = canvas.getContext('2d');
    ctx.clearRect(0, 0, canvas.width, canvas.height);

    const ring = (cell, color, lw = 2, inset = 0) => {
      if (!cell) return;
      ctx.strokeStyle = color;
      ctx.lineWidth = lw;
      ctx.strokeRect(
        cell.x * cellSize - inset,
        cell.t * cellSize - inset,
        cellSize + inset * 2,
        cellSize + inset * 2
      );
    };

    if (hoveredCell) ring(hoveredCell, 'rgba(245, 158, 11, 0.6)', 1, 1);
    if (comparisonCell) ring(comparisonCell, '#06b6d4', 2, 2);
    if (selectedCell) ring(selectedCell, '#f59e0b', 2, 2);
  }, [run, cellSize, selectedCell, hoveredCell, comparisonCell]);

  if (!run) return <div className="text-stone-500 p-8">No run yet.</div>;

  return (
    <div
      className="relative inline-block cursor-crosshair"
      onMouseMove={onMouseMove}
      onClick={onClick}
      onMouseLeave={onMouseLeave}
    >
      <canvas ref={canvasRef} className="block" />
      <canvas ref={overlayRef} className="absolute inset-0 pointer-events-none" />
    </div>
  );
}

// ─── Cone SVG ──────────────────────────────────────────────────────────────
function ConeView({ cone, run, selectedCell, hoveredCell, onHoverNode, viewMode }) {
  if (!cone || !selectedCell) {
    return (
      <div className="h-full flex items-center justify-center text-stone-600 text-xs tracking-wider uppercase">
        Click a cell · cone depth {cone?.depth ?? '—'}
      </div>
    );
  }

  const W_SVG = 340, pad = 20;
  const rowH = Math.max(28, Math.min(50, 320 / Math.max(1, cone.depth + 1)));
  const H_SVG = (cone.depth + 1) * rowH + pad * 2;
  const rootT = cone.root.t;
  const minT = rootT - cone.depth;

  // x scaling: use the actual columns present in the cone
  const xs = Array.from(cone.nodes.values()).map(n => n.ref.x);
  const minX = Math.min(...xs), maxX = Math.max(...xs);
  const rangeX = Math.max(1, maxX - minX);

  const pos = (t, x) => ({
    cx: pad + ((x - minX) / rangeX) * (W_SVG - pad * 2),
    cy: pad + (t - minT) * rowH,
  });

  const hoverKey = hoveredCell ? cellKey(hoveredCell.t, hoveredCell.x) : null;

  return (
    <svg width={W_SVG} height={H_SVG} className="block">
      <defs>
        <marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="4" markerHeight="4" orient="auto">
          <path d="M0,0 L10,5 L0,10 z" fill="#78716c" />
        </marker>
        <marker id="arrowStrict" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="4" markerHeight="4" orient="auto">
          <path d="M0,0 L10,5 L0,10 z" fill="#f59e0b" />
        </marker>
      </defs>

      {/* row grid lines */}
      {Array.from({ length: cone.depth + 1 }, (_, i) => {
        const t = minT + i;
        const y = pad + i * rowH;
        return (
          <g key={`row-${i}`}>
            <line x1={0} x2={W_SVG} y1={y + rowH / 2} y2={y + rowH / 2} stroke="#292524" strokeWidth="0.5" strokeDasharray="2,3" opacity="0.5" />
            <text x={4} y={y + rowH / 2 - 4} fontSize="9" fill="#57534e" fontFamily="JetBrains Mono">t={t}</text>
          </g>
        );
      })}

      {/* edges */}
      {cone.edges.map((e, i) => {
        const pf = pos(e.from.t, e.from.x);
        const pt = pos(e.to.t, e.to.x);
        const showStrict = viewMode === 'strictCausation' && e.isStrict;
        const hideDimmed = viewMode === 'strictCausation' && !e.isStrict;
        return (
          <line
            key={`e-${i}`}
            x1={pf.cx} y1={pf.cy + rowH / 2}
            x2={pt.cx} y2={pt.cy + rowH / 2}
            stroke={showStrict ? '#f59e0b' : '#57534e'}
            strokeWidth={showStrict ? 1.5 : 1}
            strokeDasharray={showStrict || viewMode !== 'strictCausation' ? '0' : '2,3'}
            opacity={hideDimmed ? 0.25 : 0.85}
            markerEnd={showStrict ? 'url(#arrowStrict)' : 'url(#arrow)'}
          />
        );
      })}

      {/* nodes */}
      {Array.from(cone.nodes.values()).map((n) => {
        const p = pos(n.ref.t, n.ref.x);
        const k = cellKey(n.ref.t, n.ref.x);
        const isRoot = n.ref.t === cone.root.t && n.ref.x === cone.root.x;
        const isHover = k === hoverKey;
        return (
          <g
            key={k}
            onMouseEnter={() => onHoverNode(n.ref)}
            onMouseLeave={() => onHoverNode(null)}
            style={{ cursor: 'pointer' }}
          >
            <circle
              cx={p.cx} cy={p.cy + rowH / 2}
              r={isRoot ? 9 : isHover ? 7.5 : 6}
              fill={n.state ? '#0a0a0a' : '#f5f1e8'}
              stroke={isRoot ? '#f59e0b' : isHover ? '#f59e0b' : '#78716c'}
              strokeWidth={isRoot ? 2.5 : isHover ? 2 : 1}
            />
            <text
              x={p.cx} y={p.cy + rowH / 2 + 3}
              fontSize="8" textAnchor="middle"
              fill={n.state ? '#f5f1e8' : '#0a0a0a'}
              fontFamily="JetBrains Mono"
              pointerEvents="none"
            >
              {n.state}
            </text>
          </g>
        );
      })}
    </svg>
  );
}

// ─── Inspector ─────────────────────────────────────────────────────────────
function InspectorField({ label, value, mono = true }) {
  return (
    <div className="flex flex-col gap-0.5">
      <div className="text-[9px] uppercase tracking-widest text-stone-500">{label}</div>
      <div className={`text-sm text-stone-200 ${mono ? 'font-mono tabular-nums' : ''}`}>{value}</div>
    </div>
  );
}

function Inspector({
  run, selectedCell, comparisonCell, depth, motifIndex, allIndices, cone, impact,
  onClearComparison, onShowImpact, onComputeImpact, onClearImpact,
}) {
  if (!run) return null;

  if (!selectedCell) {
    return (
      <div className="text-xs text-stone-600 space-y-2">
        <div className="uppercase tracking-widest">Inspector</div>
        <div>Click a cell to inspect its local causal history.</div>
        <div className="pt-2 text-[10px]">
          <span className="text-stone-500">SHIFT+click</span> sets a comparison cell.
        </div>
      </div>
    );
  }

  const { t, x } = selectedCell;
  const state = run.rows[t * run.width + x];
  const eligible = isEligible(run, t, x, depth);
  const fp = eligible ? buildFingerprint(run, selectedCell, depth) : null;
  const match = (fp !== null && motifIndex) ? (motifIndex.counts.get(fp) ?? 0) : 0;
  const s = (fp !== null && motifIndex) ? surprisal(fp, motifIndex) : null;
  const maxD = allIndices && allIndices.size > 0 ? Math.max(...allIndices.keys()) : 1;
  const nd = allIndices && eligible ? computeNoveltyDepth(run, selectedCell, maxD, allIndices) : -1;

  const divergence = (selectedCell && comparisonCell)
    ? divergenceDepth(run, selectedCell, comparisonCell, Math.min(15, Math.min(selectedCell.t, comparisonCell.t)))
    : null;

  return (
    <div className="space-y-4 text-xs">
      <div className="flex items-center justify-between">
        <div className="uppercase tracking-widest text-stone-300">Selected Cell</div>
        <div className="px-1.5 py-0.5 bg-amber-400 text-stone-950 font-mono text-[10px] font-bold">PRIMARY</div>
      </div>

      <div className="grid grid-cols-3 gap-3">
        <InspectorField label="t" value={t} />
        <InspectorField label="x" value={x} />
        <InspectorField label="state" value={<span className={state ? 'text-amber-400' : 'text-stone-400'}>{state}</span>} />
      </div>

      <div className="border-t border-stone-800 pt-3 space-y-3">
        <div className="uppercase tracking-widest text-stone-500 text-[10px]">Depth-{depth} Motif</div>
        {!eligible ? (
          <div className="text-stone-500 italic">Not eligible (too close to grid boundary).</div>
        ) : (
          <>
            <div className="flex flex-col gap-1">
              <div className="text-[9px] uppercase tracking-widest text-stone-500">Base bits ({2 * depth + 1})</div>
              <div className="font-mono text-xs text-stone-200 break-all">
                {bitsToString(fp, 2 * depth + 1)}
              </div>
              <div className="text-[10px] text-stone-500 font-mono">fp = {fp} (0x{fp.toString(16)})</div>
            </div>
            <div className="grid grid-cols-2 gap-3">
              <InspectorField label="matches" value={match} />
              <InspectorField label="surprisal" value={`${s !== null && isFinite(s) ? s.toFixed(2) : '—'} bits`} />
              <InspectorField
                label="novelty depth"
                value={nd === -1 ? '…' : nd > maxD ? `>${maxD}` : nd}
              />
              <InspectorField
                label="frequency"
                value={motifIndex && motifIndex.eligibleCount > 0
                  ? `${((match / motifIndex.eligibleCount) * 100).toFixed(2)}%`
                  : '—'}
              />
            </div>
          </>
        )}
      </div>

      {comparisonCell && (
        <div className="border-t border-stone-800 pt-3 space-y-2">
          <div className="flex items-center justify-between">
            <div className="uppercase tracking-widest text-stone-500 text-[10px]">vs. Comparison</div>
            <button onClick={onClearComparison} className="text-stone-600 hover:text-stone-300">
              <X size={12} />
            </button>
          </div>
          <div className="flex items-center gap-2 text-xs">
            <span className="px-1.5 py-0.5 bg-cyan-500 text-stone-950 font-mono text-[10px] font-bold">COMP</span>
            <span className="font-mono text-stone-300">t={comparisonCell.t}, x={comparisonCell.x}</span>
          </div>
          {divergence !== null && (
            <InspectorField
              label="diverges at depth"
              value={divergence > Math.min(selectedCell.t, comparisonCell.t) ? 'identical' : divergence}
            />
          )}
        </div>
      )}

      {cone && (
        <div className="border-t border-stone-800 pt-3 space-y-1 text-[11px] text-stone-400">
          <div className="uppercase tracking-widest text-stone-500 text-[10px]">Cone</div>
          <div className="font-mono">
            {cone.nodes.size} nodes · {cone.edges.length} edges · depth {cone.depth}
          </div>
          {cone.edges.length > 0 && (
            <div className="font-mono">
              strict: {cone.edges.filter(e => e.isStrict).length} / {cone.edges.length}
            </div>
          )}
        </div>
      )}

      <div className="border-t border-stone-800 pt-3 flex flex-col gap-2">
        {!impact ? (
          <button
            onClick={onComputeImpact}
            className="flex items-center justify-center gap-2 py-2 bg-stone-900 hover:bg-stone-800 border border-stone-800 text-stone-300 text-[10px] uppercase tracking-widest transition"
          >
            <Zap size={12} /> Compute impact
          </button>
        ) : (
          <div className="space-y-2">
            <div className="flex items-center justify-between">
              <div className="uppercase tracking-widest text-stone-500 text-[10px]">Impact Cone</div>
              <button onClick={onClearImpact} className="text-stone-600 hover:text-stone-300"><X size={12} /></button>
            </div>
            <div className="font-mono text-xs text-red-400">{impact.count} cells changed</div>
          </div>
        )}
      </div>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════════════════════
// ROOT APP
// ═══════════════════════════════════════════════════════════════════════════
export default function App() {
  // ─── run params ─────────────────────────────────────────────────────────
  const [rule, setRule] = useState(110);
  const [ruleInput, setRuleInput] = useState('110');
  const [width, setWidth] = useState(151);
  const [steps, setSteps] = useState(120);
  const [boundary, setBoundary] = useState('wrap');
  const [icMode, setIcMode] = useState('center');
  const [seed, setSeed] = useState(42);
  const [generation, setGeneration] = useState(0); // bumped to force new run

  // ─── view state ─────────────────────────────────────────────────────────
  const [viewMode, setViewMode] = useState('state');
  const [depth, setDepth] = useState(4);
  const [cellSize, setCellSize] = useState(5);

  // ─── inspection state ──────────────────────────────────────────────────
  const [selectedCell, setSelectedCell] = useState(null);
  const [hoveredCell, setHoveredCell] = useState(null);
  const [comparisonCell, setComparisonCell] = useState(null);
  const [impact, setImpact] = useState(null);

  // ─── run computation ───────────────────────────────────────────────────
  const run = useMemo(() => {
    let ic;
    if (icMode === 'center') ic = singleCenterIC(width);
    else ic = randomIC(width, seed);
    return buildRun(rule, ic, steps, boundary);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [rule, width, steps, boundary, icMode, seed, generation]);

  // Clear inspection state on run change
  useEffect(() => {
    setSelectedCell(null);
    setHoveredCell(null);
    setComparisonCell(null);
    setImpact(null);
  }, [run]);

  // ─── motif indices ─────────────────────────────────────────────────────
  // All depths cached up to 10 for novelty view and inspector lookups.
  const allIndices = useMemo(() => {
    const cache = new Map();
    const maxD = Math.max(1, Math.min(10, Math.floor(Math.min(run.steps, (run.width - 1) / 2))));
    for (let d = 1; d <= maxD; d++) {
      cache.set(d, buildMotifIndex(run, d));
    }
    return cache;
  }, [run]);

  const motifIndex = useMemo(() => {
    if (viewMode === 'state' || viewMode === 'cone' || viewMode === 'strictCausation' || viewMode === 'impact') return null;
    return allIndices.get(depth) ?? buildMotifIndex(run, depth);
  }, [run, depth, viewMode, allIndices]);

  // ─── cone ───────────────────────────────────────────────────────────────
  const cone = useMemo(() => {
    if (!selectedCell) return null;
    const c = materializeCone(run, selectedCell, depth);
    computeStrictEdges(run, c);
    return c;
  }, [run, selectedCell, depth]);

  // ─── interaction handlers ──────────────────────────────────────────────
  const pixelToCell = useCallback((e) => {
    const rect = e.currentTarget.getBoundingClientRect();
    const px = e.clientX - rect.left;
    const py = e.clientY - rect.top;
    const x = Math.floor(px / cellSize);
    const t = Math.floor(py / cellSize);
    if (x < 0 || x >= run.width || t < 0 || t > run.steps) return null;
    return { t, x };
  }, [cellSize, run]);

  const onMouseMove = useCallback((e) => setHoveredCell(pixelToCell(e)), [pixelToCell]);
  const onMouseLeave = useCallback(() => setHoveredCell(null), []);
  const onClick = useCallback((e) => {
    const cell = pixelToCell(e);
    if (!cell) return;
    if (e.shiftKey) setComparisonCell(cell);
    else setSelectedCell(cell);
  }, [pixelToCell]);

  const onComputeImpact = useCallback(() => {
    if (!selectedCell) return;
    const diff = computeImpactDiff(run, selectedCell);
    setImpact(diff);
    setViewMode('impact');
  }, [run, selectedCell]);

  // ─── keyboard ──────────────────────────────────────────────────────────
  useEffect(() => {
    const handler = (e) => {
      if (e.target.tagName === 'INPUT') return;
      if (e.key === 'Escape') {
        setSelectedCell(null);
        setComparisonCell(null);
        setImpact(null);
      }
    };
    window.addEventListener('keydown', handler);
    return () => window.removeEventListener('keydown', handler);
  }, []);

  // ─── apply rule change ─────────────────────────────────────────────────
  const applyRule = () => {
    const n = parseInt(ruleInput, 10);
    if (!isNaN(n) && n >= 0 && n <= 255) setRule(n);
  };

  const viewModes = [
    { value: 'state', label: 'State', Icon: Eye },
    { value: 'motifMatches', label: 'Motif Matches', Icon: Target },
    { value: 'surprisal', label: 'Surprisal', Icon: Activity },
    { value: 'novelty', label: 'Novelty', Icon: Layers },
    { value: 'cone', label: 'Causal Cone', Icon: GitCompare },
    { value: 'strictCausation', label: 'Strict Causation', Icon: ChevronRight },
    { value: 'impact', label: 'Impact', Icon: Zap },
  ];

  const shortenedFamousRules = [30, 54, 60, 90, 102, 110, 126, 150, 182, 184];

  return (
    <div className="w-full min-h-screen bg-stone-950 text-stone-200" style={{ fontFamily: "'JetBrains Mono', ui-monospace, monospace" }}>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@300;400;500;600;700&display=swap');
        input[type="range"]::-webkit-slider-thumb {
          -webkit-appearance: none;
          appearance: none;
          width: 12px;
          height: 12px;
          background: #f59e0b;
          cursor: pointer;
          border-radius: 0;
        }
        input[type="range"]::-moz-range-thumb {
          width: 12px;
          height: 12px;
          background: #f59e0b;
          cursor: pointer;
          border-radius: 0;
          border: none;
        }
      `}</style>

      {/* HEADER */}
      <div className="border-b border-stone-800 px-4 py-3 flex items-baseline justify-between">
        <div className="flex items-baseline gap-4">
          <div className="text-sm font-bold tracking-widest uppercase">CA Trace Explorer</div>
          <div className="text-[10px] text-stone-500 tracking-widest uppercase">v0.1</div>
        </div>
        <div className="text-[10px] text-stone-500 tracking-widest uppercase hidden md:block">
          arrays show state · causal fingerprints show where the same happening happened before
        </div>
      </div>

      {/* MAIN LAYOUT */}
      <div className="flex flex-col lg:flex-row gap-0">
        {/* LEFT PANEL — controls */}
        <div className="w-full lg:w-72 border-b lg:border-b-0 lg:border-r border-stone-800 p-4 space-y-5 bg-stone-950">
          {/* Rule */}
          <div className="space-y-2">
            <Label>Rule</Label>
            <div className="flex gap-1">
              <input
                type="text"
                value={ruleInput}
                onChange={(e) => setRuleInput(e.target.value)}
                onKeyDown={(e) => e.key === 'Enter' && applyRule()}
                onBlur={applyRule}
                className="flex-1 bg-stone-950 border border-stone-800 px-2 py-1.5 text-sm font-mono focus:outline-none focus:border-amber-400"
              />
              <button
                onClick={applyRule}
                className="px-3 py-1.5 bg-amber-400 text-stone-950 text-[10px] uppercase tracking-widest font-semibold hover:bg-amber-300"
              >
                Set
              </button>
            </div>
            <RuleBits rule={rule} />
            <div className="flex flex-wrap gap-1 pt-1">
              {shortenedFamousRules.map((r) => (
                <button
                  key={r}
                  onClick={() => { setRule(r); setRuleInput(String(r)); }}
                  className={`px-1.5 py-0.5 text-[10px] font-mono border transition ${
                    rule === r
                      ? 'border-amber-400 text-amber-400'
                      : 'border-stone-800 text-stone-500 hover:text-stone-300 hover:border-stone-600'
                  }`}
                >
                  {r}
                </button>
              ))}
            </div>
          </div>

          {/* Initial condition */}
          <div className="space-y-2">
            <Label>Initial Condition</Label>
            <Seg
              value={icMode}
              onChange={setIcMode}
              options={[
                { value: 'center', label: 'Center' },
                { value: 'random', label: 'Random' },
              ]}
            />
            {icMode === 'random' && (
              <div className="flex gap-1 items-center">
                <input
                  type="number"
                  value={seed}
                  onChange={(e) => setSeed(parseInt(e.target.value, 10) || 0)}
                  className="flex-1 bg-stone-950 border border-stone-800 px-2 py-1 text-xs font-mono focus:outline-none focus:border-amber-400"
                />
                <button
                  onClick={() => setSeed(Math.floor(Math.random() * 100000))}
                  className="p-1.5 border border-stone-800 text-stone-400 hover:text-amber-400 hover:border-amber-400"
                  title="Random seed"
                >
                  <Shuffle size={12} />
                </button>
              </div>
            )}
          </div>

          {/* Boundary */}
          <div className="space-y-2">
            <Label>Boundary</Label>
            <Seg
              value={boundary}
              onChange={setBoundary}
              options={[
                { value: 'wrap', label: 'Wrap' },
                { value: 'fixed0', label: 'Fixed-0' },
              ]}
            />
          </div>

          {/* Width / Steps */}
          <Slider label="Width" value={width} onChange={setWidth} min={31} max={301} step={2} />
          <Slider label="Steps" value={steps} onChange={setSteps} min={30} max={250} step={10} />

          {/* Depth / CellSize */}
          <div className="border-t border-stone-800 pt-4 space-y-4">
            <Slider label="Motif Depth" value={depth} onChange={setDepth} min={1} max={10} />
            <Slider label="Cell Size" value={cellSize} onChange={setCellSize} min={2} max={10} suffix="px" />
          </div>

          {/* Re-run */}
          <button
            onClick={() => setGeneration((g) => g + 1)}
            className="w-full flex items-center justify-center gap-2 py-2 bg-amber-400 hover:bg-amber-300 text-stone-950 font-semibold text-[10px] uppercase tracking-widest transition"
          >
            <Play size={12} /> Re-simulate
          </button>
        </div>

        {/* CENTER + RIGHT */}
        <div className="flex-1 flex flex-col xl:flex-row gap-0 min-w-0">
          {/* Center: canvas */}
          <div className="flex-1 min-w-0 p-4 space-y-3">
            {/* View mode tabs */}
            <div className="flex flex-wrap gap-1">
              {viewModes.map((m) => {
                const I = m.Icon;
                return (
                  <button
                    key={m.value}
                    onClick={() => { setViewMode(m.value); if (m.value !== 'impact') setImpact(null); }}
                    className={`flex items-center gap-1.5 px-2.5 py-1.5 text-[10px] uppercase tracking-wider border transition ${
                      viewMode === m.value
                        ? 'bg-amber-400 text-stone-950 border-amber-400 font-semibold'
                        : 'bg-stone-950 text-stone-400 border-stone-800 hover:text-stone-200 hover:border-stone-600'
                    }`}
                  >
                    <I size={11} /> {m.label}
                  </button>
                );
              })}
            </div>

            {/* Legend per view mode */}
            <div className="text-[10px] text-stone-500 tracking-wider h-4">
              {viewMode === 'state' && <span>Raw spacetime — black = state 1, off-white = state 0</span>}
              {viewMode === 'motifMatches' && (
                selectedCell
                  ? <span>All cells sharing the selected cell's depth-{depth} base-bit fingerprint are highlighted in amber.</span>
                  : <span>Click a cell to highlight all others with the same depth-{depth} motif.</span>
              )}
              {viewMode === 'surprisal' && <span>Per-cell surprisal at depth {depth}. Bright (viridis) = rare motif, dark = common.</span>}
              {viewMode === 'novelty' && <span>Novelty depth per cell. Bright = quickly unique, dark = shares long histories.</span>}
              {viewMode === 'cone' && <span>Click any cell to materialize its depth-{depth} causal cone.</span>}
              {viewMode === 'strictCausation' && <span>Cone cells colored by ratio of incoming strict (counterfactual) edges.</span>}
              {viewMode === 'impact' && <span>Cells that change if the origin cell (amber outline) is flipped.</span>}
            </div>

            {/* Canvas */}
            <div className="overflow-auto border border-stone-800 bg-stone-900 max-h-[75vh]">
              <GridCanvas
                run={run}
                viewMode={viewMode}
                depth={depth}
                cellSize={cellSize}
                motifIndex={motifIndex}
                allIndices={allIndices}
                selectedCell={selectedCell}
                hoveredCell={hoveredCell}
                comparisonCell={comparisonCell}
                cone={cone}
                impact={impact}
                onMouseMove={onMouseMove}
                onClick={onClick}
                onMouseLeave={onMouseLeave}
              />
            </div>

            {/* Hover readout */}
            <div className="text-[10px] font-mono text-stone-500 tabular-nums h-4">
              {hoveredCell && run &&
                `hover: t=${hoveredCell.t}  x=${hoveredCell.x}  state=${run.rows[hoveredCell.t * run.width + hoveredCell.x]}`
              }
            </div>

            {/* Run summary */}
            <div className="border-t border-stone-800 pt-3 flex flex-wrap gap-x-6 gap-y-1 text-[10px] font-mono text-stone-500">
              <span>rule <span className="text-stone-300">{rule}</span></span>
              <span>width <span className="text-stone-300">{run.width}</span></span>
              <span>steps <span className="text-stone-300">{run.steps}</span></span>
              <span>cells <span className="text-stone-300">{((run.steps + 1) * run.width).toLocaleString()}</span></span>
              {motifIndex && (
                <>
                  <span>eligible@d={depth} <span className="text-stone-300">{motifIndex.eligibleCount.toLocaleString()}</span></span>
                  <span>unique motifs <span className="text-stone-300">{motifIndex.counts.size}</span></span>
                </>
              )}
            </div>
          </div>

          {/* Right: cone + inspector */}
          <div className="w-full xl:w-80 border-t xl:border-t-0 xl:border-l border-stone-800 p-4 space-y-4 bg-stone-950">
            <div className="border border-stone-800">
              <div className="px-3 py-2 border-b border-stone-800 flex items-center justify-between">
                <div className="text-[10px] uppercase tracking-widest text-stone-400">Causal Cone</div>
                {cone && (
                  <div className="text-[10px] font-mono text-stone-500">d={cone.depth}</div>
                )}
              </div>
              <div className="p-2">
                <ConeView
                  cone={cone}
                  run={run}
                  selectedCell={selectedCell}
                  hoveredCell={hoveredCell}
                  onHoverNode={setHoveredCell}
                  viewMode={viewMode}
                />
              </div>
            </div>

            <Inspector
              run={run}
              selectedCell={selectedCell}
              comparisonCell={comparisonCell}
              depth={depth}
              motifIndex={motifIndex || allIndices?.get(depth)}
              allIndices={allIndices}
              cone={cone}
              impact={impact}
              onClearComparison={() => setComparisonCell(null)}
              onComputeImpact={onComputeImpact}
              onClearImpact={() => { setImpact(null); setViewMode('state'); }}
            />
          </div>
        </div>
      </div>
    </div>
  );
}
