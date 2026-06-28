/** Shared bits for the visualizers: the frame-stepping hook, the dark status
 * pill, and the array-cell row. Replaces Timer.periodic + AnimatedContainer. */
import { useEffect, useRef, useState } from 'react';
import { AnimatePresence, motion } from 'framer-motion';

import { colors, mono, radii, space, type } from '../theme/tokens';

/** Steps a 0..count-1 index forward every `intervalMs`, looping. */
export function useFrames(count: number, intervalMs: number, playing = true) {
  const [i, setI] = useState(0);
  useEffect(() => {
    if (!playing || count <= 0) return;
    const id = setInterval(() => setI((p) => (p + 1) % count), intervalMs);
    return () => clearInterval(id);
  }, [count, intervalMs, playing]);
  // Keep index in range if count shrinks.
  useEffect(() => {
    if (i >= count) setI(0);
  }, [count, i]);
  return i;
}

/** Like useFrames but advances a counter that the caller maps to state — used
 * by the replay-based visualizers (stack/queue, hashmap). */
export function useStep(cycle: number, intervalMs: number) {
  const [s, setS] = useState(0);
  const ref = useRef(0);
  useEffect(() => {
    const id = setInterval(() => {
      ref.current = (ref.current + 1) % cycle;
      setS(ref.current);
    }, intervalMs);
    return () => clearInterval(id);
  }, [cycle, intervalMs]);
  return s;
}

/** Dark mono status pill shared across the topic visualizers (fades on change). */
export function StatusChip({ label, size = 12 }: { label: string; size?: number }) {
  return (
    <AnimatePresence mode="wait">
      <motion.div
        key={label}
        initial={{ opacity: 0 }}
        animate={{ opacity: 1 }}
        exit={{ opacity: 0 }}
        transition={{ duration: 0.2 }}
        style={{
          padding: `${space.sm}px ${space.md}px`,
          background: colors.surfaceDark,
          borderRadius: space.xs + 2,
          textAlign: 'center',
          ...mono(size, colors.onDark),
        }}
      >
        {label}
      </motion.div>
    </AnimatePresence>
  );
}

export type CellRole = 'normal' | 'left' | 'right' | 'found' | 'active' | 'discarded';

const ROLE: Record<CellRole, [string, string, string]> = {
  normal: [colors.surfaceCard, colors.hairline, colors.ink],
  left: [colors.accentBlueSoft, colors.accentBlue, colors.ink],
  right: [colors.accentPurpleSoft, colors.accentPurple, colors.ink],
  found: [colors.accentGreenSoft, colors.accentGreen, colors.ink],
  active: [colors.primary, colors.primaryActive, colors.onPrimary],
  discarded: [colors.surfaceSoft, colors.hairlineSoft, colors.ash],
};

/** A horizontal row of labelled array boxes (value on top, index below). */
export function ArrayCells({
  values,
  roles,
  showIndices = true,
}: {
  values: number[];
  roles: CellRole[];
  showIndices?: boolean;
}) {
  return (
    <div style={{ display: 'flex', justifyContent: 'center', gap: 6 }}>
      {values.map((v, i) => {
        const [bg, border, fg] = ROLE[roles[i]];
        const normal = roles[i] === 'normal';
        return (
          <div key={i} style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
            <div
              style={{
                height: 46,
                width: '100%',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                background: bg,
                borderRadius: radii.md,
                border: `${normal ? 1 : 2}px solid ${border}`,
                transition: 'background 280ms ease, border-color 280ms ease',
                ...type.bodyStrong,
                color: fg,
              }}
            >
              {v}
            </div>
            {showIndices && (
              <div style={{ marginTop: 4, ...type.captionXs, color: colors.ash }}>{i}</div>
            )}
          </div>
        );
      })}
    </div>
  );
}

/** Shared layout for an SVG-rendered graph/tree visualizer. */
export function SvgStage({
  height,
  children,
}: {
  height: number;
  children: React.ReactNode;
}) {
  return (
    <svg width="100%" viewBox={`0 0 300 ${height}`} style={{ display: 'block' }}>
      {children}
    </svg>
  );
}

/** A circular node for the tree/graph visualizers. */
export function SvgNode({
  cx,
  cy,
  label,
  fill,
  stroke,
  strokeWidth = 1.5,
  textColor = colors.ink,
  r = 16,
}: {
  cx: number;
  cy: number;
  label: string;
  fill: string;
  stroke: string;
  strokeWidth?: number;
  textColor?: string;
  r?: number;
}) {
  return (
    <g style={{ transition: 'all 250ms ease' }}>
      <circle cx={cx} cy={cy} r={r} fill={fill} stroke={stroke} strokeWidth={strokeWidth} />
      <text
        x={cx}
        y={cy}
        textAnchor="middle"
        dominantBaseline="central"
        style={{ ...type.bodyStrong, fontSize: 14 }}
        fill={textColor}
      >
        {label}
      </text>
    </g>
  );
}
