/** Bottom-nav shell for the 4 main tabs. Cream bar, hairline top rule, active
 * tab in ink — matching the Flutter AppShellScaffold. */
import { Outlet, useLocation, useNavigate } from 'react-router-dom';

import { colors, space, type } from '../theme/tokens';
import { Icon, type IconName } from './Icon';

const ITEMS: { path: string; icon: IconName; label: string }[] = [
  { path: '/', icon: 'home', label: 'Home' },
  { path: '/learn', icon: 'book', label: 'Learn' },
  { path: '/review', icon: 'bolt', label: 'Review' },
  { path: '/progress', icon: 'insights', label: 'Progress' },
];

export function AppShell() {
  const nav = useNavigate();
  const { pathname } = useLocation();

  return (
    <div style={{ display: 'flex', flexDirection: 'column', minHeight: '100dvh' }}>
      <div style={{ flex: 1, overflowY: 'auto', WebkitOverflowScrolling: 'touch' }}>
        <Outlet />
      </div>
      <nav
        style={{
          height: 60,
          display: 'flex',
          background: colors.canvas,
          borderTop: `1px solid ${colors.hairline}`,
        }}
      >
        {ITEMS.map((it) => {
          const selected = pathname === it.path;
          const color = selected ? colors.ink : colors.mute;
          return (
            <button
              key={it.path}
              onClick={() => nav(it.path)}
              style={{
                flex: 1,
                display: 'flex',
                flexDirection: 'column',
                alignItems: 'center',
                justifyContent: 'center',
                gap: space.xxs,
              }}
            >
              <Icon name={it.icon} size={24} color={color} />
              <span style={{ ...type.captionXs, color }}>{it.label}</span>
            </button>
          );
        })}
      </nav>
    </div>
  );
}
