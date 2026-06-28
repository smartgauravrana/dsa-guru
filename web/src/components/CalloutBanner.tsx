/** Pastel tip/warning/note panel — lesson/doc content only. */
import type { Callout, CalloutKind } from '../api/types';
import { colors, radii, space, type } from '../theme/tokens';

const MAP: Record<CalloutKind, { bg: string; emoji: string; label: string }> = {
  info: { bg: colors.accentBlueSoft, emoji: '💡', label: 'Tip' },
  success: { bg: colors.accentGreenSoft, emoji: '✅', label: 'Success' },
  warning: { bg: colors.accentRedSoft, emoji: '⚠️', label: 'Watch out' },
  note: { bg: colors.accentPurpleSoft, emoji: '📘', label: 'Note' },
};

export function CalloutBanner({ callout }: { callout: Callout }) {
  const { bg, emoji, label } = MAP[callout.kind] ?? MAP.info;
  return (
    <div
      style={{
        display: 'flex',
        alignItems: 'flex-start',
        gap: space.sm,
        padding: `${space.md}px ${space.lg}px`,
        background: bg,
        borderRadius: radii.md,
      }}
    >
      <span style={{ fontSize: 16, lineHeight: '1.5' }}>{emoji}</span>
      <div style={{ ...type.bodySm, color: colors.ink }}>
        <span style={{ ...type.bodySmStrong, color: colors.ink }}>{label}&nbsp;&nbsp;</span>
        {callout.text}
      </div>
    </div>
  );
}
