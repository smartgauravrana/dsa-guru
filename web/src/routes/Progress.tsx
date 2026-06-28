/** Stats dashboard: XP/level ring, counts, achievements. */
import { AppCard } from '../components/AppCard';
import { Icon, type IconName } from '../components/Icon';
import { ProgressRing } from '../components/ProgressRing';
import { SectionEyebrow } from '../components/Text';
import {
  level,
  useProgress,
  xpForLevel,
  xpIntoLevel,
  type UserProgress,
} from '../store/progress';
import { useReview } from '../store/review';
import { colors, space, type } from '../theme/tokens';

export function Progress() {
  const progress = useProgress((s) => s.progress);
  const reviews = useReview((s) => s.items);

  const lessons = progress.completedLessons.length;
  const problems = progress.completedProblems.length;
  const patterns = new Set(reviews.map((r) => r.pattern)).size;

  return (
    <div style={{ padding: `${space.lg}px ${space.xl}px ${space.xl}px`, display: 'flex', flexDirection: 'column', gap: space.md }}>
      <div style={type.displayLg}>Your progress</div>

      <AppCard>
        <div style={{ display: 'flex', alignItems: 'center', gap: space.lg }}>
          <ProgressRing
            value={xpIntoLevel(progress) / xpForLevel}
            size={84}
            stroke={8}
            center={<span style={type.bodyStrong}>Lv {level(progress)}</span>}
          />
          <div style={{ flex: 1 }}>
            <div style={type.headingMd}>{progress.xp} XP</div>
            <div style={{ ...type.bodySm, marginTop: space.xxs }}>
              {xpForLevel - xpIntoLevel(progress)} XP to level {level(progress) + 1}
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: space.xs, marginTop: space.sm }}>
              <span style={{ fontSize: 16 }}>🔥</span>
              <span style={{ ...type.bodySmStrong, color: colors.ink }}>{progress.streak} day streak</span>
            </div>
          </div>
        </div>
      </AppCard>

      <div style={{ display: 'flex', gap: space.md }}>
        <StatTile value={lessons} label="Lessons" />
        <StatTile value={problems} label="Problems" />
        <StatTile value={patterns} label="Patterns" />
      </div>

      <div style={{ marginTop: space.sm }}>
        <SectionEyebrow>Achievements</SectionEyebrow>
      </div>
      <Achievements progress={progress} lessons={lessons} problems={problems} />
    </div>
  );
}

function StatTile({ value, label }: { value: number; label: string }) {
  return (
    <div style={{ flex: 1 }}>
      <AppCard padding={`${space.lg}px 0`}>
        <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
          <div style={type.displayLg}>{value}</div>
          <div style={{ ...type.captionSm, color: colors.mute }}>{label}</div>
        </div>
      </AppCard>
    </div>
  );
}

function Achievements({ progress, lessons, problems }: { progress: UserProgress; lessons: number; problems: number }) {
  const badges: [boolean, string, string, IconName][] = [
    [lessons >= 1, 'First steps', 'Finish your first lesson', 'menu-book'],
    [problems >= 1, 'Problem solver', 'Solve your first problem', 'puzzle'],
    [progress.streak >= 3, 'On a roll', 'Reach a 3-day streak', 'flame'],
    [progress.xp >= 250, 'Level up', 'Earn 250 XP', 'award'],
  ];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: space.sm }}>
      {badges.map(([earned, title, desc, icon], i) => (
        <AppCard key={i} padding={space.md}>
          <div style={{ display: 'flex', alignItems: 'center', gap: space.md, opacity: earned ? 1 : 0.5 }}>
            <div style={{ width: 40, height: 40, borderRadius: space.sm, background: earned ? colors.primary : colors.surfaceSoft, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <Icon name={icon} size={20} color={earned ? colors.onPrimary : colors.ash} />
            </div>
            <div style={{ flex: 1 }}>
              <div style={type.bodyStrong}>{title}</div>
              <div style={{ ...type.captionSm, color: colors.mute }}>{desc}</div>
            </div>
            {earned && <Icon name="check-circle" size={20} color={colors.accentGreen} />}
          </div>
        </AppCard>
      ))}
    </div>
  );
}
