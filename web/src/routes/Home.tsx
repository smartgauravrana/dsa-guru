/** Dashboard: daily goal ring, streak, review queue, continue-learning card. */
import { useMemo } from 'react';
import { useNavigate } from 'react-router-dom';

import { type Curriculum, allTopics, type TopicSummary } from '../api/types';
import { useCurriculum } from '../api/content';
import { AppCard } from '../components/AppCard';
import { PrimaryButton } from '../components/Button';
import { Icon } from '../components/Icon';
import { Mascot } from '../components/Mascot';
import { ProgressRing } from '../components/ProgressRing';
import { SectionEyebrow } from '../components/Text';
import { daysBetween, today } from '../store/day';
import { level, useProgress, type UserProgress } from '../store/progress';
import { useReview } from '../store/review';
import { colors, space, type } from '../theme/tokens';

function nextTopic(c: Curriculum, p: UserProgress): TopicSummary | null {
  const available = allTopics(c).filter((t) => t.available);
  for (const t of available) {
    const done = p.completedLessons.filter((id) => id.startsWith(`${t.id}:`)).length;
    if (done < t.lessonCount) return t;
  }
  return available[0] ?? allTopics(c)[0] ?? null;
}

export function Home() {
  const nav = useNavigate();
  const progress = useProgress((s) => s.progress);
  const items = useReview((s) => s.items);
  const dueCount = useMemo(
    () => items.filter((i) => daysBetween(i.dueDate, today()) >= 0).length,
    [items],
  );
  const curriculum = useCurriculum();

  const goalValue =
    progress.dailyGoal === 0
      ? 0
      : Math.min(1, progress.goalProgressCount / progress.dailyGoal);

  return (
    <div style={{ padding: `${space.lg}px ${space.xl}px ${space.xl}px`, display: 'flex', flexDirection: 'column', gap: space.md }}>
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
        <div>
          <div style={type.displayLg}>Hello, learner</div>
          <div style={{ ...type.bodyMd, marginTop: space.xxs }}>
            Level {level(progress)} · {progress.xp} XP
          </div>
        </div>
        <Mascot size={72} />
      </div>

      {/* Daily goal */}
      <AppCard>
        <div style={{ display: 'flex', alignItems: 'center', gap: space.lg }}>
          <ProgressRing
            value={goalValue}
            size={72}
            center={<span style={type.bodyStrong}>{progress.goalProgressCount}/{progress.dailyGoal}</span>}
          />
          <div style={{ flex: 1 }}>
            <div style={type.headingSm}>Today's goal</div>
            <div style={{ ...type.bodySm, marginTop: space.xxs }}>
              {goalValue >= 1
                ? 'Done! Come back tomorrow to keep the streak.'
                : `Complete ${progress.dailyGoal} activities to hit your goal.`}
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: space.xs, marginTop: space.sm }}>
              <span style={{ fontSize: 16 }}>🔥</span>
              <span style={{ ...type.bodySmStrong, color: colors.ink }}>{progress.streak} day streak</span>
            </div>
          </div>
        </div>
      </AppCard>

      {/* Review */}
      <AppCard onClick={() => nav('/review')}>
        <div style={{ display: 'flex', alignItems: 'center', gap: space.md }}>
          <div style={{ width: 44, height: 44, borderRadius: space.sm, background: dueCount > 0 ? colors.primary : colors.surfaceSoft, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <Icon name="bolt" size={22} color={dueCount > 0 ? colors.onPrimary : colors.ash} />
          </div>
          <div style={{ flex: 1 }}>
            <div style={type.bodyStrong}>Pattern reviews</div>
            <div style={{ ...type.captionSm, color: colors.mute }}>
              {dueCount > 0
                ? `${dueCount} due — keep patterns fresh for interviews`
                : 'All caught up. Solve a problem to add more.'}
            </div>
          </div>
          <Icon name="chevron-right" size={22} color={colors.mute} />
        </div>
      </AppCard>

      <div style={{ marginTop: space.sm }}>
        <SectionEyebrow>Continue learning</SectionEyebrow>
      </div>
      {curriculum.data ? (
        (() => {
          const topic = nextTopic(curriculum.data, progress);
          if (!topic) return null;
          return (
            <AppCard onClick={() => nav(`/topic/${topic.id}`)}>
              <div style={type.headingSm}>{topic.title}</div>
              <div style={{ ...type.bodySm, marginTop: space.xxs }}>{topic.blurb}</div>
              <div style={{ marginTop: space.md }}>
                <PrimaryButton label="Continue" icon="play" onClick={() => nav(`/topic/${topic.id}`)} />
              </div>
            </AppCard>
          );
        })()
      ) : (
        <div style={{ display: 'flex', justifyContent: 'center', height: 80, alignItems: 'center' }}>
          <div className="dsa-spinner" />
        </div>
      )}
    </div>
  );
}
