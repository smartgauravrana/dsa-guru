/** Topic detail: lessons + practice problems with completion status. */
import { useNavigate, useParams } from 'react-router-dom';

import type { Lesson, Problem } from '../api/types';
import { useTopic } from '../api/content';
import { AppCard } from '../components/AppCard';
import { AsyncView } from '../components/AsyncView';
import { Icon, type IconName } from '../components/Icon';
import { Chip, DifficultyBadge } from '../components/Pills';
import { SectionEyebrow } from '../components/Text';
import { TopBar } from '../components/TopBar';
import { useProgress } from '../store/progress';
import { colors, radii, space, type } from '../theme/tokens';

export function Topic() {
  const { id = '' } = useParams();
  const nav = useNavigate();
  const topic = useTopic(id);
  const progress = useProgress((s) => s.progress);

  return (
    <div>
      <TopBar />
      <AsyncView query={topic}>
        {(t) => (
          <div style={{ padding: `0 ${space.xl}px ${space.xl}px` }}>
            <div style={type.displayLg}>{t.title}</div>
            <div style={{ display: 'flex', alignItems: 'center', gap: space.xs, flexWrap: 'wrap', marginTop: space.sm }}>
              <DifficultyBadge difficulty={t.difficulty} />
              {t.patterns.map((p) => (
                <Chip key={p} label={p.replace(/-/g, ' ')} />
              ))}
            </div>
            <div style={{ ...type.bodyMd, marginTop: space.md }}>{t.blurb}</div>

            {t.lessons.length > 0 && (
              <>
                <div style={{ marginTop: space.xl }}>
                  <SectionEyebrow>Lessons</SectionEyebrow>
                </div>
                <div style={{ display: 'flex', flexDirection: 'column', gap: space.sm, marginTop: space.sm }}>
                  {t.lessons.map((lesson) => (
                    <LessonRow
                      key={lesson.id}
                      lesson={lesson}
                      done={progress.completedLessons.includes(`${id}:${lesson.id}`)}
                      onOpen={() => nav(`/topic/${id}/lesson/${lesson.id}`)}
                    />
                  ))}
                </div>
              </>
            )}

            <div style={{ marginTop: space.lg }}>
              <SectionEyebrow>Practice problems</SectionEyebrow>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: space.sm, marginTop: space.sm }}>
              {t.problems.map((problem) => (
                <ProblemRow
                  key={problem.id}
                  problem={problem}
                  done={progress.completedProblems.includes(problem.id)}
                  onOpen={() => nav(`/topic/${id}/problem/${problem.id}`)}
                />
              ))}
            </div>
          </div>
        )}
      </AsyncView>
    </div>
  );
}

function LeadingIcon({ done, icon }: { done: boolean; icon: IconName }) {
  return (
    <div style={{ width: 40, height: 40, borderRadius: space.sm, background: done ? colors.accentGreenSoft : colors.surfaceSoft, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
      <Icon name={done ? 'check' : icon} size={20} color={done ? colors.accentGreen : colors.charcoal} />
    </div>
  );
}

function LessonRow({ lesson, done, onOpen }: { lesson: Lesson; done: boolean; onOpen: () => void }) {
  return (
    <AppCard onClick={onOpen} padding={space.lg} style={{ borderRadius: radii.md }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: space.md }}>
        <LeadingIcon done={done} icon="menu-book" />
        <div style={{ flex: 1 }}>
          <div style={type.bodyStrong}>{lesson.title}</div>
          <div style={{ ...type.captionSm, color: colors.mute }}>
            {lesson.estMinutes} min · {lesson.cards.length} cards
          </div>
        </div>
        <Icon name="chevron-right" size={22} color={colors.mute} />
      </div>
    </AppCard>
  );
}

function ProblemRow({ problem, done, onOpen }: { problem: Problem; done: boolean; onOpen: () => void }) {
  return (
    <AppCard onClick={onOpen} padding={space.lg}>
      <div style={{ display: 'flex', alignItems: 'center', gap: space.md }}>
        <LeadingIcon done={done} icon="puzzle" />
        <div style={{ flex: 1 }}>
          <div style={type.bodyStrong}>{problem.title}</div>
          <div style={{ marginTop: space.xxs }}>
            <DifficultyBadge difficulty={problem.difficulty} />
          </div>
        </div>
        <Icon name="chevron-right" size={22} color={colors.mute} />
      </div>
    </AppCard>
  );
}
