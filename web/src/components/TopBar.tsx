/** Minimal back-button app bar for full-screen secondary screens. */
import { useNavigate } from 'react-router-dom';

import { colors, space } from '../theme/tokens';
import { Icon } from './Icon';

export function TopBar({ onBack }: { onBack?: () => void }) {
  const nav = useNavigate();
  return (
    <div style={{ padding: `${space.sm}px ${space.sm}px`, display: 'flex' }}>
      <button
        aria-label="Back"
        onClick={onBack ?? (() => nav(-1))}
        style={{ padding: space.sm, display: 'flex' }}
      >
        <Icon name="arrow-left" size={24} color={colors.ink} />
      </button>
    </div>
  );
}
