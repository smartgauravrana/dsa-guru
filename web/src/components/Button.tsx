/** Pill buttons. PrimaryButton = the single yellow CTA; SecondaryButton = soft. */
import { useState } from 'react';

import { colors, radii, space, type } from '../theme/tokens';
import { Icon, type IconName } from './Icon';

interface PillProps {
  label: string;
  onClick?: () => void;
  icon?: IconName;
  expand?: boolean;
  disabled?: boolean;
}

function PillButton({
  label,
  onClick,
  icon,
  expand = false,
  disabled = false,
  background,
  pressedBackground,
  foreground,
}: PillProps & { background: string; pressedBackground: string; foreground: string }) {
  const [pressed, setPressed] = useState(false);
  const enabled = !disabled && !!onClick;
  const bg = !enabled ? colors.surfaceSoft : pressed ? pressedBackground : background;
  const fg = enabled ? foreground : colors.ash;
  return (
    <button
      disabled={!enabled}
      onClick={onClick}
      onPointerDown={() => setPressed(true)}
      onPointerUp={() => setPressed(false)}
      onPointerLeave={() => setPressed(false)}
      style={{
        height: 44,
        width: expand ? '100%' : undefined,
        padding: `0 ${space.lg}px`,
        background: bg,
        color: fg,
        borderRadius: radii.full,
        display: 'inline-flex',
        alignItems: 'center',
        justifyContent: 'center',
        gap: space.sm,
        transition: 'background 90ms ease',
        cursor: enabled ? 'pointer' : 'default',
        fontSize: type.buttonMd.fontSize,
        fontWeight: type.buttonMd.fontWeight,
        lineHeight: type.buttonMd.lineHeight,
      }}
    >
      {icon && <Icon name={icon} size={18} color={fg} />}
      {label}
    </button>
  );
}

export function PrimaryButton(props: PillProps) {
  return (
    <PillButton
      {...props}
      background={colors.primary}
      pressedBackground={colors.primaryPressed}
      foreground={colors.onPrimary}
    />
  );
}

export function SecondaryButton(props: PillProps) {
  return (
    <PillButton
      {...props}
      background={colors.surfaceSoft}
      pressedBackground={colors.hairlineSoft}
      foreground={colors.ink}
    />
  );
}
