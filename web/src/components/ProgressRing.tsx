/** Flat circular progress ring (SVG), used for daily goal and XP/level. */
import type { ReactNode } from 'react';

import { colors } from '../theme/tokens';

export function ProgressRing({
  value,
  size = 64,
  stroke = 7,
  color = colors.primary,
  track = colors.surfaceSoft,
  center,
}: {
  value: number;
  size?: number;
  stroke?: number;
  color?: string;
  track?: string;
  center?: ReactNode;
}) {
  const v = Math.max(0, Math.min(1, value));
  const r = (size - stroke) / 2;
  const c = 2 * Math.PI * r;
  return (
    <div style={{ position: 'relative', width: size, height: size, flexShrink: 0 }}>
      <svg width={size} height={size} style={{ transform: 'rotate(-90deg)' }}>
        <circle cx={size / 2} cy={size / 2} r={r} fill="none" stroke={track} strokeWidth={stroke} />
        <circle
          cx={size / 2}
          cy={size / 2}
          r={r}
          fill="none"
          stroke={color}
          strokeWidth={stroke}
          strokeLinecap="round"
          strokeDasharray={c}
          strokeDashoffset={c * (1 - v)}
          style={{ transition: 'stroke-dashoffset 400ms ease' }}
        />
      </svg>
      {center && (
        <div
          style={{
            position: 'absolute',
            inset: 0,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
          }}
        >
          {center}
        </div>
      )}
    </div>
  );
}

/** Thin rounded linear progress bar (lesson/drill headers). */
export function LinearProgress({ value }: { value: number }) {
  const v = Math.max(0, Math.min(1, value));
  return (
    <div
      style={{
        height: 8,
        borderRadius: 99,
        background: colors.surfaceSoft,
        overflow: 'hidden',
        flex: 1,
      }}
    >
      <div
        style={{
          height: '100%',
          width: `${v * 100}%`,
          background: colors.primary,
          borderRadius: 99,
          transition: 'width 300ms ease',
        }}
      />
    </div>
  );
}
