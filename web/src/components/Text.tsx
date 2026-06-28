/** Tiny helpers: a typographic <Txt> and the uppercase section eyebrow. */
import type { CSSProperties, ReactNode } from 'react';

import { colors, type as T } from '../theme/tokens';

type Variant = keyof typeof T;

export function Txt({
  v,
  children,
  color,
  style,
  as: As = 'div',
}: {
  v: Variant;
  children: ReactNode;
  color?: string;
  style?: CSSProperties;
  as?: 'div' | 'span' | 'p' | 'h1' | 'h2' | 'h3';
}) {
  return (
    <As style={{ margin: 0, ...(T[v] as CSSProperties), ...(color ? { color } : null), ...style }}>
      {children}
    </As>
  );
}

export function SectionEyebrow({
  children,
  color = colors.mute,
}: {
  children: ReactNode;
  color?: string;
}) {
  return (
    <div style={{ ...(T.utilityXs as CSSProperties), color }}>
      {typeof children === 'string' ? children.toUpperCase() : children}
    </div>
  );
}
