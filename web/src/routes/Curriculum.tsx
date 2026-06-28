/** Learning roadmap: tracks → topic cards, plus the problem-bank entry. */
import { useNavigate } from 'react-router-dom';

import type { TopicSummary } from '../api/types';
import { useCurriculum } from '../api/content';
import { AppCard } from '../components/AppCard';
import { AsyncView } from '../components/AsyncView';
import { Icon } from '../components/Icon';
import { DifficultyBadge } from '../components/Pills';
import { SectionEyebrow } from '../components/Text';
import { useProgress, type UserProgress } from '../store/progress';
import { colors, space, type } from '../theme/tokens';

export function Curriculum() {
  const nav = useNavigate();
  const curriculum = useCurriculum();
  const progress = useProgress((s) => s.progress);

  return (
    <div style={{ padding: `${space.lg}px ${space.xl}px ${space.xl}px` }}>
      <div style={type.displayLg}>Learning roadmap</div>
      <div style={{ ...type.bodyMd, marginTop: space.xs }}>Zero to advanced, one pattern at a time.</div>

      <div style={{ marginTop: space.lg }}>
        <AppCard onClick={() => nav('/bank')} color={colors.ink} borderColor={colors.ink} padding={space.lg}>
          <div style={{ display: 'flex', alignItems: 'center', gap: space.md }}>
            <div style={{ width: 44, height: 44, borderRadius: space.sm, background: colors.primary, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <Icon name="dumbbell" size={22} color={colors.onPrimary} />
            </div>
            <div style={{ flex: 1 }}>
              <div style={{ ...type.headingSm, color: colors.onDark }}>Practice by Pattern</div>
              <div style={{ ...type.captionSm, color: colors.stone }}>Drill the problem bank, grouped by pattern</div>
            </div>
            <Icon name="chevron-right" size={22} color={colors.stone} />
          </div>
        </AppCard>
      </div>

      <AsyncView query={curriculum}>
        {(c) =>
          c.tracks.map((track) => (
            <div key={track.id} style={{ marginTop: space.lg }}>
              <SectionEyebrow>{track.title}</SectionEyebrow>
              <div style={{ ...type.bodySm, marginTop: space.xs }}>{track.blurb}</div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: space.md, marginTop: space.md }}>
                {track.topics.map((topic) => (
                  <TopicCard key={topic.id} topic={topic} progress={progress} onOpen={() => nav(`/topic/${topic.id}`)} />
                ))}
              </div>
            </div>
          ))
        }
      </AsyncView>
    </div>
  );
}

function TopicCard({ topic, progress, onOpen }: { topic: TopicSummary; progress: UserProgress; onOpen: () => void }) {
  const completed = progress.completedLessons.filter((id) => id.startsWith(`${topic.id}:`)).length;
  const locked = !topic.available;
  const done = topic.lessonCount > 0 && completed >= topic.lessonCount;

  return (
    <div style={{ opacity: locked ? 0.6 : 1 }}>
      <AppCard onClick={locked ? undefined : onOpen}>
        <div style={{ display: 'flex', alignItems: 'center' }}>
          <div style={{ ...type.headingSm, flex: 1 }}>{topic.title}</div>
          {locked ? (
            <Icon name="lock" size={18} color={colors.ash} />
          ) : done ? (
            <Icon name="check-circle" size={20} color={colors.accentGreen} />
          ) : (
            <Icon name="chevron-right" size={22} color={colors.mute} />
          )}
        </div>
        <div style={{ ...type.bodySm, marginTop: space.xs }}>{topic.blurb}</div>
        <div style={{ display: 'flex', alignItems: 'center', gap: space.sm, marginTop: space.md }}>
          <DifficultyBadge difficulty={topic.difficulty} />
          {locked ? (
            <span style={{ ...type.captionSm, color: colors.ash }}>Coming soon</span>
          ) : (
            <span style={{ ...type.captionSm, color: colors.mute }}>
              {completed} / {topic.lessonCount} lessons
            </span>
          )}
        </div>
      </AppCard>
    </div>
  );
}
