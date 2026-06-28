/** DOM-based visualizers: linked list, stack/queue, bubble sort, hash map. */
import { useEffect, useState } from 'react';

import { colors, mono, radii, space, type } from '../theme/tokens';
import { Icon } from '../components/Icon';
import { StatusChip, useStep } from './shared';

/* ------------------------------- Linked list ------------------------------ */

export function LinkedListVisualizer({ values = [7, 1, 4, 9, 2] }: { values?: number[] }) {
  const [current, setCurrent] = useState(0);
  useEffect(() => {
    const id = setInterval(() => setCurrent((c) => (c + 1) % (values.length + 1)), 1100);
    return () => clearInterval(id);
  }, [values.length]);
  const atNull = current === values.length;

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: space.md, alignItems: 'center' }}>
      <div style={{ display: 'flex', alignItems: 'flex-start', overflowX: 'auto', maxWidth: '100%' }}>
        {values.map((v, i) => {
          const active = i === current;
          return (
            <div key={i} style={{ display: 'flex', alignItems: 'flex-start' }}>
              <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
                <div style={{ height: 14, ...type.captionXs, color: colors.primaryActive }}>
                  {active ? 'current' : ''}
                </div>
                <div
                  style={{
                    display: 'flex',
                    borderRadius: radii.md,
                    background: active ? colors.primary : colors.surfaceCard,
                    border: `${active ? 2 : 1}px solid ${active ? colors.primaryActive : colors.hairline}`,
                    transition: 'all 250ms ease',
                  }}
                >
                  <div
                    style={{
                      width: 34,
                      height: 38,
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                      ...type.bodyStrong,
                      color: active ? colors.onPrimary : colors.ink,
                    }}
                  >
                    {v}
                  </div>
                  <div
                    style={{
                      width: 18,
                      height: 38,
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                      borderLeft: `1px solid ${active ? colors.primaryActive : colors.hairline}`,
                    }}
                  >
                    <span style={{ width: 6, height: 6, borderRadius: 6, background: active ? colors.onPrimary : colors.mute }} />
                  </div>
                </div>
              </div>
              <div style={{ paddingTop: 14 + 19 - 8 }}>
                <Icon name="chevron-right" size={16} color={colors.mute} />
              </div>
            </div>
          );
        })}
        <div style={{ paddingTop: 14, ...mono(13, atNull ? colors.accentRed : colors.ash) }}>null</div>
      </div>
      <div style={{ padding: `${space.sm}px ${space.md}px`, background: colors.surfaceDark, borderRadius: space.xs + 2, ...mono(13, colors.onDark), alignSelf: 'stretch' }}>
        {atNull
          ? 'current = null   // reached the end'
          : `current → ${values[current]}   // current = current.next`}
      </div>
    </div>
  );
}

/* ------------------------------- Stack/Queue ------------------------------ */

type Op = { push: boolean; value: string };
const SCRIPT: Op[] = [
  { push: true, value: 'A' },
  { push: true, value: 'B' },
  { push: true, value: 'C' },
  { push: false, value: '' },
  { push: true, value: 'D' },
  { push: false, value: '' },
  { push: false, value: '' },
];

// Replay the script up to step s (s in 0..SCRIPT.length); s===0 is the empty
// initial state, matching the Flutter reset-then-replay loop.
function replay(s: number, isStack: boolean): { items: string[]; label: string } {
  const items: string[] = [];
  let label = '';
  for (let k = 0; k < s; k++) {
    const op = SCRIPT[k];
    if (op.push) {
      items.push(op.value);
      label = isStack ? `push(${op.value})` : `enqueue(${op.value})`;
    } else if (items.length) {
      const removed = isStack ? items.pop()! : items.shift()!;
      label = isStack ? `pop() → ${removed}` : `dequeue() → ${removed}`;
    }
  }
  return { items, label };
}

function SeqVisualizer({ mode }: { mode: 'stack' | 'queue' }) {
  const isStack = mode === 'stack';
  const s = useStep(SCRIPT.length + 1, 1300);
  const { items, label } = replay(s, isStack);

  const Box = ({ label: l, highlight, tag, horizontal }: { label: string; highlight: boolean; tag?: string | null; horizontal?: boolean }) => {
    const box = (
      <div
        style={{
          width: 56,
          height: 38,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          margin: horizontal ? 3 : 2,
          background: highlight ? colors.primary : colors.surfaceCard,
          borderRadius: radii.md,
          border: `${highlight ? 2 : 1}px solid ${highlight ? colors.primaryActive : colors.hairline}`,
          transition: 'all 250ms ease',
          ...type.bodyStrong,
          color: highlight ? colors.onPrimary : colors.ink,
        }}
      >
        {l}
      </div>
    );
    return (
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
        {tag && !horizontal && <span style={{ ...type.captionXs, color: colors.mute }}>{tag}</span>}
        {box}
        {tag && horizontal && <span style={{ ...type.captionXs, color: colors.mute }}>{tag}</span>}
      </div>
    );
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: space.md, alignItems: 'center' }}>
      <div style={{ height: 150, display: 'flex', alignItems: 'flex-end', justifyContent: 'center' }}>
        {isStack ? (
          <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'flex-end' }}>
            {[...items.keys()].reverse().map((idx) => (
              <Box key={idx} label={items[idx]} highlight={idx === items.length - 1} tag={idx === items.length - 1 ? 'top' : null} />
            ))}
            <div style={{ width: 120, height: 3, marginTop: 2, background: colors.hairline }} />
          </div>
        ) : (
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            {items.map((it, idx) => (
              <Box key={idx} label={it} highlight={idx === 0} horizontal tag={idx === 0 ? 'front' : idx === items.length - 1 ? 'back' : null} />
            ))}
            {items.length === 0 && <span style={{ ...type.bodySm, color: colors.ash }}>empty</span>}
          </div>
        )}
      </div>
      <StatusChip label={label || (isStack ? 'LIFO' : 'FIFO')} size={13} />
    </div>
  );
}

export const StackVisualizer = () => <SeqVisualizer mode="stack" />;
export const QueueVisualizer = () => <SeqVisualizer mode="queue" />;

/* --------------------------------- Sorting -------------------------------- */

interface Frame {
  arr: number[];
  a: number;
  b: number;
  sortedFrom: number;
}

function buildSortFrames(values: number[]): Frame[] {
  const arr = [...values];
  const n = arr.length;
  const frames: Frame[] = [];
  for (let i = 0; i < n - 1; i++) {
    for (let j = 0; j < n - 1 - i; j++) {
      frames.push({ arr: [...arr], a: j, b: j + 1, sortedFrom: n - i });
      if (arr[j] > arr[j + 1]) {
        const t = arr[j];
        arr[j] = arr[j + 1];
        arr[j + 1] = t;
      }
    }
  }
  frames.push({ arr: [...arr], a: -1, b: -1, sortedFrom: 0 });
  return frames;
}

export function SortingVisualizer({ values = [5, 2, 8, 1, 6, 3, 7] }: { values?: number[] }) {
  const [frames] = useState(() => buildSortFrames(values));
  const [i, setI] = useState(0);
  useEffect(() => {
    const id = setInterval(() => setI((p) => (p + 1) % frames.length), 650);
    return () => clearInterval(id);
  }, [frames.length]);
  const f = frames[i];
  const maxVal = Math.max(...values);

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: space.sm, alignItems: 'center' }}>
      <div style={{ height: 120, display: 'flex', alignItems: 'flex-end', gap: 6, width: '100%' }}>
        {f.arr.map((val, k) => {
          const comparing = k === f.a || k === f.b;
          const sorted = f.sortedFrom !== 0 ? k >= f.sortedFrom : f.a < 0;
          const color = comparing ? colors.primary : sorted ? colors.accentGreen : colors.stone;
          return (
            <div key={k} style={{ flex: 1, display: 'flex', flexDirection: 'column', justifyContent: 'flex-end', alignItems: 'center' }}>
              <div
                style={{
                  width: '100%',
                  height: 20 + (val / maxVal) * 80,
                  background: color,
                  borderRadius: '4px 4px 0 0',
                  transition: 'height 300ms ease, background 300ms ease',
                }}
              />
              <span style={{ marginTop: 4, ...type.captionXs, color: colors.mute }}>{val}</span>
            </div>
          );
        })}
      </div>
      <span style={{ ...mono(12, colors.charcoal) }}>
        {f.a < 0 ? 'sorted ✓' : `compare ${f.arr[f.a]} and ${f.arr[f.b]}`}
      </span>
    </div>
  );
}

/* --------------------------------- HashMap -------------------------------- */

export function HashMapVisualizer({
  keys = [12, 7, 23, 5, 18, 9, 14],
  buckets = 5,
}: {
  keys?: number[];
  buckets?: number;
}) {
  // s in 0..keys.length; s===0 empty, s===k shows first k keys inserted.
  const s = useStep(keys.length + 1, 1200);
  const table: number[][] = Array.from({ length: buckets }, () => []);
  let activeBucket: number | null = null;
  let activeKey: number | null = null;
  for (let k = 0; k < s; k++) {
    const key = keys[k];
    const b = key % buckets;
    table[b].push(key);
    activeBucket = b;
    activeKey = key;
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: space.md }}>
      <div style={{ padding: `${space.sm}px ${space.md}px`, background: colors.surfaceDark, borderRadius: space.xs + 2, ...mono(13, colors.onDark) }}>
        {activeKey == null
          ? `hash(key) = key % ${buckets}`
          : `insert(${activeKey}) → ${activeKey} % ${buckets} = ${activeBucket}`}
      </div>
      {table.map((items, b) => {
        const active = b === activeBucket;
        return (
          <div key={b} style={{ display: 'flex', alignItems: 'center', gap: space.xs }}>
            <div
              style={{
                width: 30,
                height: 34,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                background: active ? colors.primary : colors.surfaceSoft,
                borderRadius: radii.md,
                border: `1px solid ${active ? colors.primaryActive : colors.hairline}`,
                transition: 'all 250ms ease',
                ...type.bodyStrong,
                color: active ? colors.onPrimary : colors.mute,
              }}
            >
              {b}
            </div>
            <Icon name="chevron-right" size={14} color={colors.mute} />
            <div style={{ display: 'flex', flexWrap: 'wrap', gap: 6, flex: 1 }}>
              {items.length === 0 && <span style={{ ...type.bodySm, color: colors.stone }}>·</span>}
              {items.map((k, idx) => {
                const hot = active && k === activeKey;
                return (
                  <span
                    key={idx}
                    style={{
                      padding: `${space.xs}px ${space.sm}px`,
                      background: hot ? colors.accentGreenSoft : colors.surfaceCard,
                      borderRadius: radii.md,
                      border: `1px solid ${hot ? colors.accentGreen : colors.hairline}`,
                      ...type.bodyXs,
                    }}
                  >
                    {k}
                  </span>
                );
              })}
            </div>
          </div>
        );
      })}
    </div>
  );
}
