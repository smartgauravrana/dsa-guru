/** Problem flow: intro (scenario + hints) → solve (drill) → solution. */
import { useState } from 'react';
import { motion } from 'framer-motion';
import { useNavigate, useParams } from 'react-router-dom';

import type { Problem as ProblemModel } from '../api/types';
import { useTopic } from '../api/content';
import { AppCard } from '../components/AppCard';
import { AsyncView } from '../components/AsyncView';
import { PrimaryButton } from '../components/Button';
import { CalloutBanner } from '../components/CalloutBanner';
import { CodeBlock } from '../components/CodeBlock';
import { Icon } from '../components/Icon';
import { Mascot } from '../components/Mascot';
import { Chip, DifficultyBadge } from '../components/Pills';
import { SectionEyebrow } from '../components/Text';
import { TopBar } from '../components/TopBar';
import { DrillRunner } from '../features/quiz/DrillRunner';
import { useProgress } from '../store/progress';
import { useReview } from '../store/review';
import { colors, space, type } from '../theme/tokens';

type Phase = 'intro' | 'solving' | 'solved';

export function Problem() {
  const { id = '', problemId = '' } = useParams();
  const nav = useNavigate();
  const topic = useTopic(id);
  const completeProblem = useProgress((s) => s.completeProblem);
  const schedule = useReview((s) => s.schedule);

  const [phase, setPhase] = useState<Phase>('intro');
  const [score, setScore] = useState(0);
  const [revealedHints, setRevealedHints] = useState(0);

  const solved = (problem: ProblemModel, correct: number) => {
    completeProblem(problem.id);
    schedule(problem, id);
    setScore(correct);
    setPhase('solved');
  };

  return (
    <div style={{ minHeight: '100dvh', display: 'flex', flexDirection: 'column' }}>
      <TopBar onBack={() => nav(-1)} />
      <AsyncView query={topic}>
        {(t) => {
          const problem = t.problems.find((p) => p.id === problemId);
          if (!problem) return null;
          if (phase === 'intro')
            return (
              <Intro
                problem={problem}
                revealedHints={revealedHints}
                onRevealHint={() => setRevealedHints((h) => h + 1)}
                onStart={() => setPhase('solving')}
              />
            );
          if (phase === 'solving')
            return (
              <div style={{ flex: 1, padding: space.xl, display: 'flex', flexDirection: 'column' }}>
                <DrillRunner questions={problem.questions} finishLabel="See solution" onFinished={(c) => solved(problem, c)} />
              </div>
            );
          return <Solved problem={problem} score={score} onDone={() => nav(-1)} />;
        }}
      </AsyncView>
    </div>
  );
}

function Intro({
  problem,
  revealedHints,
  onRevealHint,
  onStart,
}: {
  problem: ProblemModel;
  revealedHints: number;
  onRevealHint: () => void;
  onStart: () => void;
}) {
  return (
    <div style={{ flex: 1, display: 'flex', flexDirection: 'column' }}>
      <div style={{ flex: 1, overflowY: 'auto', padding: `0 ${space.xl}px ${space.lg}px` }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: space.sm }}>
          <DifficultyBadge difficulty={problem.difficulty} />
          <Chip label={problem.pattern.replace(/-/g, ' ')} />
        </div>
        <div style={{ ...type.displayLg, marginTop: space.md }}>{problem.title}</div>

        <div style={{ marginTop: space.lg }}>
          <SectionEyebrow>The scenario</SectionEyebrow>
        </div>
        <div style={{ marginTop: space.sm }}>
          <CalloutBanner callout={{ kind: 'note', text: problem.realWorld }} />
        </div>

        <div style={{ marginTop: space.lg }}>
          <SectionEyebrow>The task</SectionEyebrow>
        </div>
        <div style={{ ...type.bodyMd, marginTop: space.sm, whiteSpace: 'pre-wrap' }}>{problem.statement}</div>

        {problem.hints.length > 0 && (
          <div style={{ marginTop: space.xl }}>
            <SectionEyebrow>Stuck? Reveal a hint</SectionEyebrow>
            <div style={{ display: 'flex', flexDirection: 'column', gap: space.sm, marginTop: space.sm }}>
              {problem.hints.slice(0, revealedHints).map((hint, i) => (
                <AppCard key={i} padding={space.md}>
                  <div style={{ display: 'flex', gap: space.xs }}>
                    <span style={{ ...type.bodySmStrong, color: colors.primaryActive }}>{i + 1}.</span>
                    <span style={type.bodySm}>{hint}</span>
                  </div>
                </AppCard>
              ))}
              {revealedHints < problem.hints.length && (
                <button onClick={onRevealHint} style={{ display: 'flex', alignItems: 'center', gap: space.xs, padding: `${space.xs}px 0` }}>
                  <Icon name="lightbulb" size={18} color={colors.primaryActive} />
                  <span style={{ ...type.bodySmStrong, color: colors.linkTeal }}>
                    {revealedHints === 0 ? 'Reveal first hint' : 'Reveal next hint'}
                  </span>
                </button>
              )}
            </div>
          </div>
        )}
      </div>
      <div style={{ padding: `0 ${space.xl}px ${space.lg}px` }}>
        <PrimaryButton label="Start solving" expand onClick={onStart} />
      </div>
    </div>
  );
}

function Solved({ problem, score, onDone }: { problem: ProblemModel; score: number; onDone: () => void }) {
  const sol = problem.solution;
  return (
    <div style={{ flex: 1, display: 'flex', flexDirection: 'column' }}>
      <div style={{ flex: 1, overflowY: 'auto', padding: `0 ${space.xl}px ${space.lg}px` }}>
        <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', textAlign: 'center' }}>
          <motion.div initial={{ scale: 0 }} animate={{ scale: 1 }} transition={{ type: 'spring', bounce: 0.5, duration: 0.6 }}>
            <Mascot size={96} />
          </motion.div>
          <div style={{ ...type.displayLg, marginTop: space.sm }}>Solved!</div>
          <div style={type.bodySm}>
            Scored {score} / {problem.questions.length} · +40 XP
          </div>
        </div>

        <div style={{ marginTop: space.lg }}>
          <CalloutBanner
            callout={{
              kind: 'success',
              text: "Added to your review deck. We'll resurface this pattern over the coming days so it sticks for interviews.",
            }}
          />
        </div>

        <div style={{ marginTop: space.xl }}>
          <SectionEyebrow>Reference solution</SectionEyebrow>
        </div>
        <div style={{ marginTop: space.sm }}>
          <CodeBlock snippet={{ language: sol.language, content: sol.content }} />
        </div>
        <div style={{ ...type.bodyMd, marginTop: space.lg, whiteSpace: 'pre-wrap' }}>{sol.walkthrough}</div>
        {sol.complexity && (
          <div style={{ display: 'flex', gap: space.sm, marginTop: space.lg }}>
            <Chip icon="clock" label={`Time ${sol.complexity.time}`} background={colors.surfaceSoft} />
            <Chip icon="memory" label={`Space ${sol.complexity.space}`} background={colors.surfaceSoft} />
          </div>
        )}
      </div>
      <div style={{ padding: `0 ${space.xl}px ${space.lg}px` }}>
        <PrimaryButton label="Done" expand onClick={onDone} />
      </div>
    </div>
  );
}
