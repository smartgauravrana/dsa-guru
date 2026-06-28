/** Chip, DifficultyBadge, and PillTab — small labelled pills. */
import type { ReactNode } from 'react';

import { type Difficulty, difficultyLabel } from '../api/types';
import { colors, radii, space, type } from '../theme/tokens';
import { Icon, type IconName } from './Icon';

export function Chip({
  label,
  background = colors.surfaceSoft,
  foreground = colors.charcoal,
  icon,
}: {
  label: string;
  background?: string;
  foreground?: string;
  icon?: IconName;
}) {
  return (
    <span
      style={{
        display: 'inline-flex',
        alignItems: 'center',
        gap: space.xs,
        padding: `${space.xxs}px ${space.sm}px`,
        background,
        borderRadius: radii.full,
        ...type.captionSm,
        fontWeight: 600,
        color: foreground,
        whiteSpace: 'nowrap',
      }}
    >
      {icon && <Icon name={icon} size={12} color={foreground} />}
      {label}
    </span>
  );
}

export function DifficultyBadge({ difficulty }: { difficulty: Difficulty }) {
  const [bg, fg] =
    difficulty === 'beginner' || difficulty === 'easy'
      ? [colors.accentGreenSoft, colors.accentGreen]
      : difficulty === 'intermediate' || difficulty === 'medium'
        ? [colors.accentBlueSoft, colors.linkBlue]
        : [colors.accentRedSoft, colors.accentRed];
  return <Chip label={difficultyLabel[difficulty]} background={bg} foreground={fg} />;
}

export function Row({
  children,
  gap = space.sm,
  style,
}: {
  children: ReactNode;
  gap?: number;
  style?: React.CSSProperties;
}) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap, flexWrap: 'wrap', ...style }}>
      {children}
    </div>
  );
}
