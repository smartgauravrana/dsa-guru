/** SVG-rendered visualizers: binary tree (pre-order), min-heap sift-up, BFS,
 * trie insertion, and backtracking over the subset tree. */
import { useState } from 'react';

import { colors, mono, radii, space, type } from '../theme/tokens';
import { StatusChip, useFrames } from './shared';

const W = 300;

function Edge({ x1, y1, x2, y2, lit }: { x1: number; y1: number; x2: number; y2: number; lit: boolean }) {
  return (
    <line
      x1={x1}
      y1={y1}
      x2={x2}
      y2={y2}
      stroke={lit ? colors.primaryActive : colors.hairline}
      strokeWidth={lit ? 3 : 2}
      style={{ transition: 'stroke 250ms ease' }}
    />
  );
}

function Node({ cx, cy, label, fill, stroke, strokeWidth = 1.5, textColor = colors.ink, r = 16 }: {
  cx: number; cy: number; label: string; fill: string; stroke: string; strokeWidth?: number; textColor?: string; r?: number;
}) {
  return (
    <g>
      <circle cx={cx} cy={cy} r={r} fill={fill} stroke={stroke} strokeWidth={strokeWidth} style={{ transition: 'all 250ms ease' }} />
      <text x={cx} y={cy} textAnchor="middle" dominantBaseline="central" fill={textColor} style={{ ...type.bodyStrong, fontSize: 14 }}>
        {label}
      </text>
    </g>
  );
}

/* ------------------------------- Binary tree ------------------------------ */

const TREE_POS: Record<number, [number, number]> = {
  1: [0.5, 0.15], 2: [0.27, 0.5], 3: [0.73, 0.5],
  4: [0.13, 0.85], 5: [0.4, 0.85], 6: [0.6, 0.85], 7: [0.87, 0.85],
};
const TREE_EDGES = [[1, 2], [1, 3], [2, 4], [2, 5], [3, 6], [3, 7]];
const PREORDER = [1, 2, 4, 5, 3, 6, 7];

export function BinaryTreeVisualizer() {
  const H = 180;
  const step = useFrames(PREORDER.length, 950);
  const visited = new Set(PREORDER.slice(0, step + 1));
  const active = PREORDER[step];
  const p = (v: number): [number, number] => [TREE_POS[v][0] * W, TREE_POS[v][1] * H];

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: space.sm, alignItems: 'center' }}>
      <svg width="100%" viewBox={`0 0 ${W} ${H}`} style={{ display: 'block' }}>
        {TREE_EDGES.map(([a, b], i) => {
          const [x1, y1] = p(a); const [x2, y2] = p(b);
          return <Edge key={i} x1={x1} y1={y1} x2={x2} y2={y2} lit={false} />;
        })}
        {Object.keys(TREE_POS).map((k) => {
          const v = Number(k); const [cx, cy] = p(v);
          const isActive = v === active; const isVisited = visited.has(v);
          return (
            <Node key={v} cx={cx} cy={cy} label={`${v}`} r={18}
              fill={isActive ? colors.primary : isVisited ? colors.accentGreenSoft : colors.surfaceCard}
              stroke={isActive ? colors.primaryActive : isVisited ? colors.accentGreen : colors.hairline}
              strokeWidth={isActive ? 3 : 1.5}
              textColor={isActive ? colors.onPrimary : colors.ink} />
          );
        })}
      </svg>
      <StatusChip label={`visit order: ${PREORDER.slice(0, step + 1).join(' → ')}`} />
    </div>
  );
}

/* ---------------------------------- Heap ---------------------------------- */

interface HeapFrame { heap: number[]; active: number; compare: number; label: string }

function buildHeapFrames(): HeapFrame[] {
  const heap = [2, 4, 3, 8, 9, 6, 5];
  const frames: HeapFrame[] = [{ heap: [...heap], active: -1, compare: -1, label: 'valid min-heap' }];
  heap.push(1);
  let i = heap.length - 1;
  frames.push({ heap: [...heap], active: i, compare: -1, label: 'insert 1 in the last slot' });
  while (i > 0) {
    const par = (i - 1) >> 1;
    frames.push({ heap: [...heap], active: i, compare: par, label: `compare ${heap[i]} < ${heap[par]} ?` });
    if (heap[i] < heap[par]) {
      [heap[i], heap[par]] = [heap[par], heap[i]];
      i = par;
      frames.push({ heap: [...heap], active: i, compare: -1, label: 'smaller → swap up' });
    } else break;
  }
  frames.push({ heap: [...heap], active: 0, compare: -1, label: '1 is the new minimum' });
  return frames;
}

const HEAP_POS: [number, number][] = [
  [0.5, 0.13], [0.27, 0.42], [0.73, 0.42], [0.15, 0.71], [0.39, 0.71], [0.61, 0.71], [0.85, 0.71], [0.15, 0.95],
];

export function HeapVisualizer() {
  const H = 190;
  const [frames] = useState(buildHeapFrames);
  const step = useFrames(frames.length, 1100);
  const f = frames[step];
  const p = (i: number): [number, number] => [HEAP_POS[i][0] * W, HEAP_POS[i][1] * H];

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: space.sm, alignItems: 'center' }}>
      <svg width="100%" viewBox={`0 0 ${W} ${H}`} style={{ display: 'block' }}>
        {f.heap.map((_, i) => {
          if (i === 0) return null;
          const par = (i - 1) >> 1;
          const lit = (i === f.active && par === f.compare) || (par === f.active && i === f.compare);
          const [x1, y1] = p(i); const [x2, y2] = p(par);
          return <Edge key={i} x1={x1} y1={y1} x2={x2} y2={y2} lit={lit} />;
        })}
        {f.heap.map((v, i) => {
          const isActive = i === f.active; const isCompare = i === f.compare;
          const [cx, cy] = p(i);
          return (
            <Node key={i} cx={cx} cy={cy} label={`${v}`} r={17}
              fill={isActive ? colors.primary : isCompare ? colors.accentBlueSoft : colors.surfaceCard}
              stroke={isActive ? colors.primaryActive : isCompare ? colors.accentBlue : colors.hairline}
              strokeWidth={isActive ? 3 : 1.5}
              textColor={isActive ? colors.onPrimary : colors.ink} />
          );
        })}
      </svg>
      <div style={{ display: 'flex', justifyContent: 'center', gap: 4 }}>
        {f.heap.map((v, i) => (
          <div key={i} style={{
            width: 30, height: 30, display: 'flex', alignItems: 'center', justifyContent: 'center',
            background: i === f.active ? colors.primary : i === f.compare ? colors.accentBlueSoft : colors.surfaceCard,
            borderRadius: radii.sm,
            border: `${i === f.active ? 2 : 1}px solid ${i === f.active ? colors.primaryActive : i === f.compare ? colors.accentBlue : colors.hairline}`,
            transition: 'all 250ms ease', ...mono(13, colors.ink),
          }}>{v}</div>
        ))}
      </div>
      <StatusChip label={f.label} />
    </div>
  );
}

/* ---------------------------------- Graph (BFS) --------------------------- */

const GRAPH_POS: [number, number][] = [
  [0.13, 0.5], [0.4, 0.22], [0.4, 0.78], [0.65, 0.12], [0.65, 0.5], [0.65, 0.88], [0.9, 0.5],
];
const GRAPH_EDGES = [[0, 1], [0, 2], [1, 3], [1, 4], [2, 4], [2, 5], [3, 6], [4, 6], [5, 6]];
const ADJ: Record<number, number[]> = { 0: [1, 2], 1: [0, 3, 4], 2: [0, 4, 5], 3: [1, 6], 4: [1, 2, 6], 5: [2, 6], 6: [3, 4, 5] };

interface GraphFrame { active: number; visited: Set<number>; queue: number[]; added: Set<number>; label: string }

function buildGraphFrames(): GraphFrame[] {
  const frames: GraphFrame[] = [];
  const visited = new Set<number>();
  const discovered = new Set<number>([0]);
  const queue = [0];
  frames.push({ active: -1, visited: new Set(), queue: [...queue], added: new Set([0]), label: 'start BFS from 0' });
  while (queue.length) {
    const u = queue.shift()!;
    visited.add(u);
    const added = new Set<number>();
    for (const v of ADJ[u]) {
      if (!discovered.has(v)) {
        discovered.add(v); queue.push(v); added.add(v);
      }
    }
    const tail = added.size === 0 ? 'no new neighbours' : `enqueue ${[...added].join(', ')}`;
    frames.push({ active: u, visited: new Set(visited), queue: [...queue], added, label: `visit ${u} · ${tail}` });
  }
  frames.push({ active: -1, visited: new Set(visited), queue: [], added: new Set(), label: 'queue empty → done' });
  return frames;
}

export function GraphVisualizer() {
  const H = 180;
  const [frames] = useState(buildGraphFrames);
  const step = useFrames(frames.length, 1100);
  const f = frames[step];
  const front = f.queue.length ? f.queue[0] : -1;
  const p = (i: number): [number, number] => [GRAPH_POS[i][0] * W, GRAPH_POS[i][1] * H];

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: space.sm, alignItems: 'center' }}>
      <svg width="100%" viewBox={`0 0 ${W} ${H}`} style={{ display: 'block' }}>
        {GRAPH_EDGES.map(([a, b], i) => {
          const lit = (a === f.active && f.added.has(b)) || (b === f.active && f.added.has(a));
          const [x1, y1] = p(a); const [x2, y2] = p(b);
          return (
            <line key={i} x1={x1} y1={y1} x2={x2} y2={y2}
              stroke={lit ? colors.accentBlue : colors.hairline} strokeWidth={lit ? 3 : 2}
              style={{ transition: 'stroke 250ms ease' }} />
          );
        })}
        {GRAPH_POS.map((_, i) => {
          const isActive = i === f.active; const isVisited = f.visited.has(i); const inQueue = f.queue.includes(i);
          const [cx, cy] = p(i);
          return (
            <Node key={i} cx={cx} cy={cy} label={`${i}`} r={16}
              fill={isActive ? colors.primary : isVisited ? colors.accentGreenSoft : inQueue ? colors.accentBlueSoft : colors.surfaceCard}
              stroke={isActive ? colors.primaryActive : isVisited ? colors.accentGreen : inQueue ? colors.accentBlue : colors.hairline}
              strokeWidth={isActive || i === front ? 3 : 1.5}
              textColor={isActive ? colors.onPrimary : colors.ink} />
          );
        })}
      </svg>
      <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', gap: 4 }}>
        <span style={{ ...type.captionXs, color: colors.mute }}>queue </span>
        {f.queue.length === 0 ? (
          <span style={{ ...type.captionXs, color: colors.ash }}>empty</span>
        ) : (
          f.queue.map((q, i) => (
            <div key={i} style={{
              width: 26, height: 26, display: 'flex', alignItems: 'center', justifyContent: 'center',
              background: f.added.has(q) ? colors.accentBlueSoft : colors.surfaceCard,
              borderRadius: radii.sm,
              border: `${i === 0 ? 2 : 1}px solid ${i === 0 ? colors.primaryActive : colors.hairline}`,
              transition: 'all 250ms ease', ...mono(12, colors.ink),
            }}>{q}</div>
          ))
        )}
      </div>
      <StatusChip label={f.label} />
    </div>
  );
}

/* ---------------------------------- Trie ---------------------------------- */

interface TrieNode { char: string; pos: [number, number]; isEnd?: boolean }
const TRIE_NODES: Record<string, TrieNode> = {
  root: { char: '•', pos: [0.5, 0.08] },
  c: { char: 'c', pos: [0.3, 0.3] },
  d: { char: 'd', pos: [0.74, 0.3] },
  ca: { char: 'a', pos: [0.22, 0.53] },
  do: { char: 'o', pos: [0.74, 0.53], isEnd: true },
  car: { char: 'r', pos: [0.12, 0.76], isEnd: true },
  cat: { char: 't', pos: [0.34, 0.76], isEnd: true },
  dog: { char: 'g', pos: [0.74, 0.76], isEnd: true },
  cart: { char: 't', pos: [0.12, 0.97], isEnd: true },
};
const TRIE_EDGES = [['root', 'c'], ['root', 'd'], ['c', 'ca'], ['d', 'do'], ['ca', 'car'], ['ca', 'cat'], ['car', 'cart'], ['do', 'dog']];
const TRIE_WORDS = [
  ['root', 'c', 'ca', 'car'],
  ['root', 'c', 'ca', 'car', 'cart'],
  ['root', 'c', 'ca', 'cat'],
  ['root', 'd', 'do'],
  ['root', 'd', 'do', 'dog'],
];

interface TrieFrame { path: string[]; label: string; complete: boolean }
function buildTrieFrames(): TrieFrame[] {
  const frames: TrieFrame[] = [];
  for (const path of TRIE_WORDS) {
    const word = path.slice(1).map((id) => TRIE_NODES[id].char).join('');
    for (let k = 2; k <= path.length; k++) {
      const prefix = path.slice(0, k);
      const walked = prefix.slice(1).map((id) => TRIE_NODES[id].char).join('');
      const atEnd = k === path.length;
      frames.push({ path: prefix, complete: atEnd, label: atEnd ? `insert "${word}" → ends here` : `insert "${word}": ${walked}` });
    }
  }
  return frames;
}

export function TrieVisualizer() {
  const H = 210;
  const [frames] = useState(buildTrieFrames);
  const step = useFrames(frames.length, 850);
  const f = frames[step];
  const active = f.path[f.path.length - 1];
  const p = (id: string): [number, number] => [TRIE_NODES[id].pos[0] * W, TRIE_NODES[id].pos[1] * H];
  const onPath = (a: string, b: string) => {
    const i = f.path.indexOf(a);
    return i >= 0 && i + 1 < f.path.length && f.path[i + 1] === b;
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: space.sm, alignItems: 'center' }}>
      <svg width="100%" viewBox={`0 0 ${W} ${H}`} style={{ display: 'block' }}>
        {TRIE_EDGES.map(([a, b], i) => {
          const [x1, y1] = p(a); const [x2, y2] = p(b);
          return <Edge key={i} x1={x1} y1={y1} x2={x2} y2={y2} lit={onPath(a, b)} />;
        })}
        {Object.entries(TRIE_NODES).map(([id, node]) => {
          const isActive = id === active;
          const onWalk = f.path.includes(id);
          const endHere = isActive && f.complete && node.isEnd;
          const fill = endHere ? colors.accentGreenSoft : isActive ? colors.primary : onWalk ? 'rgba(247,165,1,0.18)' : colors.surfaceCard;
          const stroke = endHere ? colors.accentGreen : isActive ? colors.primaryActive : onWalk ? colors.primaryActive : colors.hairline;
          const [cx, cy] = p(id);
          return (
            <Node key={id} cx={cx} cy={cy} label={node.char} r={16}
              fill={fill} stroke={stroke} strokeWidth={isActive ? 3 : 1.5}
              textColor={isActive && !endHere ? colors.onPrimary : colors.ink} />
          );
        })}
      </svg>
      <StatusChip label={f.label} />
    </div>
  );
}

/* ------------------------------ Backtracking ------------------------------ */

interface BtNode { subset: number[]; pos: [number, number] }
const BT_NODES: Record<string, BtNode> = {
  root: { subset: [], pos: [0.5, 0.1] },
  '1': { subset: [1], pos: [0.22, 0.4] },
  '2': { subset: [2], pos: [0.5, 0.4] },
  '3': { subset: [3], pos: [0.78, 0.4] },
  '12': { subset: [1, 2], pos: [0.13, 0.7] },
  '13': { subset: [1, 3], pos: [0.31, 0.7] },
  '23': { subset: [2, 3], pos: [0.5, 0.7] },
  '123': { subset: [1, 2, 3], pos: [0.13, 0.95] },
};
const BT_CHILDREN: Record<string, string[]> = { root: ['1', '2', '3'], '1': ['12', '13'], '2': ['23'], '12': ['123'] };

interface BtFrame { active: string; label: string; unchoose: boolean }
function buildBtFrames(): BtFrame[] {
  const frames: BtFrame[] = [];
  const visit = (id: string) => {
    const subset = BT_NODES[id].subset;
    frames.push({
      active: id,
      unchoose: false,
      label: id === 'root' ? 'start: path = { }' : `choose ${subset[subset.length - 1]} → record {${subset.join(', ')}}`,
    });
    for (const child of BT_CHILDREN[id] ?? []) visit(child);
    if (id !== 'root') frames.push({ active: id, unchoose: true, label: `un-choose ${subset[subset.length - 1]} → backtrack` });
  };
  visit('root');
  return frames;
}

function pathTo(id: string): Set<string> {
  const path = [id];
  let cur = id;
  while (cur !== 'root') {
    const parent = Object.entries(BT_CHILDREN).find(([, v]) => v.includes(cur))![0];
    path.unshift(parent);
    cur = parent;
  }
  return new Set(path);
}

export function BacktrackingVisualizer() {
  const H = 210;
  const [frames] = useState(buildBtFrames);
  const step = useFrames(frames.length, 950);
  const f = frames[step];
  const path = pathTo(f.active);
  const subset = BT_NODES[f.active].subset;
  const p = (id: string): [number, number] => [BT_NODES[id].pos[0] * W, BT_NODES[id].pos[1] * H];

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: space.sm, alignItems: 'center' }}>
      <svg width="100%" viewBox={`0 0 ${W} ${H}`} style={{ display: 'block' }}>
        {Object.entries(BT_CHILDREN).flatMap(([parent, kids]) =>
          kids.map((child) => {
            const lit = path.has(parent) && path.has(child);
            const [x1, y1] = p(parent); const [x2, y2] = p(child);
            return <Edge key={`${parent}-${child}`} x1={x1} y1={y1} x2={x2} y2={y2} lit={lit} />;
          }),
        )}
        {Object.entries(BT_NODES).map(([id, node]) => {
          const isActive = id === f.active;
          const onPathNode = path.has(id);
          const fill = isActive ? (f.unchoose ? colors.accentRedSoft : colors.primary) : onPathNode ? 'rgba(247,165,1,0.18)' : colors.surfaceCard;
          const stroke = isActive ? (f.unchoose ? colors.accentRed : colors.primaryActive) : onPathNode ? colors.primaryActive : colors.hairline;
          const label = node.subset.length === 0 ? '{ }' : `{${node.subset.join(',')}}`;
          const [cx, cy] = p(id);
          const w = label.length * 7 + 18;
          return (
            <g key={id}>
              <rect x={cx - w / 2} y={cy - 13} width={w} height={26} rx={radii.md}
                fill={fill} stroke={stroke} strokeWidth={isActive ? 2.5 : 1.5}
                style={{ transition: 'all 250ms ease' }} />
              <text x={cx} y={cy} textAnchor="middle" dominantBaseline="central"
                fill={isActive && !f.unchoose ? colors.onPrimary : colors.ink} style={{ ...mono(11) }}>
                {label}
              </text>
            </g>
          );
        })}
      </svg>
      <StatusChip label={f.unchoose ? f.label : `path = [${subset.join(', ')}]`} />
    </div>
  );
}
