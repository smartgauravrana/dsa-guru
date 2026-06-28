/** Flat card: surface on cream, 1px hairline border, 6px radius, NO shadow. */
import type { CSSProperties, ReactNode } from 'react';

import { colors, radii, space } from '../theme/tokens';

export function AppCard({
  children,
  onClick,
  color = colors.surfaceCard,
  borderColor = colors.hairline,
  padding = space.xl,
  style,
}: {
  children: ReactNode;
  onClick?: () => void;
  color?: string;
  borderColor?: string;
  padding?: number | string;
  style?: CSSProperties;
}) {
  const tappable = !!onClick;
  return (
    <div
      onClick={onClick}
      role={tappable ? 'button' : undefined}
      tabIndex={tappable ? 0 : undefined}
      onKeyDown={
        tappable
          ? (e) => {
              if (e.key === 'Enter' || e.key === ' ') {
                e.preventDefault();
                onClick!();
              }
            }
          : undefined
      }
      style={{
        background: color,
        border: `1px solid ${borderColor}`,
        borderRadius: radii.md,
        padding,
        cursor: tappable ? 'pointer' : undefined,
        transition: 'background 120ms ease, border-color 120ms ease',
        ...style,
      }}
    >
      {children}
    </div>
  );
}
