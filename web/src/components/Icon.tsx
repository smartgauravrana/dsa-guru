/**
 * Compact inline-SVG icon set (Feather-style, 24×24 stroke) replacing the
 * Material Icons used in the Flutter app. Only the glyphs the app needs.
 */
import type { CSSProperties } from 'react';

export type IconName =
  | 'home'
  | 'book'
  | 'bolt'
  | 'insights'
  | 'chevron-right'
  | 'arrow-left'
  | 'close'
  | 'play'
  | 'play-circle'
  | 'pause-circle'
  | 'lightbulb'
  | 'clock'
  | 'memory'
  | 'check'
  | 'check-circle'
  | 'x-circle'
  | 'lock'
  | 'dumbbell'
  | 'puzzle'
  | 'menu-book'
  | 'award'
  | 'flame'
  | 'cloud-off';

const PATHS: Record<IconName, { d: string; fill?: boolean }[]> = {
  home: [{ d: 'M3 11l9-8 9 8' }, { d: 'M5 10v10h14V10' }],
  book: [{ d: 'M4 4h11a3 3 0 0 1 3 3v13a3 3 0 0 0-3-3H4z' }, { d: 'M18 7v13' }],
  bolt: [{ d: 'M13 2L3 14h8l-1 8 10-12h-8z', fill: true }],
  insights: [{ d: 'M22 12h-4l-3 9-6-18-3 9H2' }],
  'chevron-right': [{ d: 'M9 6l6 6-6 6' }],
  'arrow-left': [{ d: 'M19 12H5' }, { d: 'M12 19l-7-7 7-7' }],
  close: [{ d: 'M18 6L6 18' }, { d: 'M6 6l12 12' }],
  play: [{ d: 'M6 4l14 8-14 8z', fill: true }],
  'play-circle': [{ d: 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z' }, { d: 'M10 8.5l5 3.5-5 3.5z', fill: true }],
  'pause-circle': [
    { d: 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z' },
    { d: 'M10 9v6' },
    { d: 'M14 9v6' },
  ],
  lightbulb: [
    { d: 'M9 18h6' },
    { d: 'M10 21h4' },
    { d: 'M12 3a6 6 0 0 0-4 10.5c.7.7 1 1.3 1 2.5h6c0-1.2.3-1.8 1-2.5A6 6 0 0 0 12 3z' },
  ],
  clock: [{ d: 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z' }, { d: 'M12 7v5l3 2' }],
  memory: [
    { d: 'M6 6h12v12H6z' },
    { d: 'M9 9h6v6H9z' },
    { d: 'M9 3v3M15 3v3M9 18v3M15 18v3M3 9h3M3 15h3M18 9h3M18 15h3' },
  ],
  check: [{ d: 'M20 6L9 17l-5-5' }],
  'check-circle': [{ d: 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z' }, { d: 'M8.5 12l2.5 2.5 4.5-5' }],
  'x-circle': [{ d: 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z' }, { d: 'M15 9l-6 6M9 9l6 6' }],
  lock: [{ d: 'M6 11h12v9H6z' }, { d: 'M8 11V7a4 4 0 0 1 8 0v4' }],
  dumbbell: [
    { d: 'M3 9v6M6 7v10M18 7v10M21 9v6M6 12h12' },
  ],
  puzzle: [
    {
      d: 'M9 4a2 2 0 0 1 4 0c0 1 .5 1.5 1.5 1.5H17v2.5c0 1 .5 1.5 1.5 1.5a2 2 0 0 1 0 4c-1 0-1.5.5-1.5 1.5V19h-3.5C12.5 19 12 18.5 12 17.5a2 2 0 0 0-4 0c0 1-.5 1.5-1.5 1.5H4v-3.5C4 14.5 3.5 14 2.5 14a0 0 0 0 1 0 0',
    },
  ],
  'menu-book': [{ d: 'M12 6c-2-1.5-5-1.5-8 0v13c3-1.5 6-1.5 8 0 2-1.5 5-1.5 8 0V6c-3-1.5-6-1.5-8 0z' }, { d: 'M12 6v15' }],
  award: [{ d: 'M12 3a5 5 0 1 0 0 10 5 5 0 0 0 0-10z' }, { d: 'M9 12l-2 8 5-3 5 3-2-8' }],
  flame: [
    { d: 'M12 3c1 3 4 4.5 4 8a4 4 0 0 1-8 0c0-1 .3-1.8 1-2.5C9 9.5 11 8 12 3z' },
  ],
  'cloud-off': [
    { d: 'M5 18a4 4 0 0 1 0-8 6 6 0 0 1 10-3' },
    { d: 'M3 3l18 18' },
  ],
};

export function Icon({
  name,
  size = 24,
  color = 'currentColor',
  style,
}: {
  name: IconName;
  size?: number;
  color?: string;
  style?: CSSProperties;
}) {
  const parts = PATHS[name];
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke={color}
      strokeWidth={2}
      strokeLinecap="round"
      strokeLinejoin="round"
      style={{ flexShrink: 0, display: 'block', ...style }}
      aria-hidden
    >
      {parts.map((p, i) =>
        p.fill ? (
          <path key={i} d={p.d} fill={color} stroke="none" />
        ) : (
          <path key={i} d={p.d} />
        ),
      )}
    </svg>
  );
}
