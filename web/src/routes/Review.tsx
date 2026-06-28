/** Spaced-repetition deck: recall which pattern solves each problem. */
import { useMemo, useState } from 'react';
import { motion } from 'framer-motion';

import { usePatterns } from '../api/content';
import { AppCard } from '../components/AppCard';
import { PrimaryButton } from '../components/Button';
import { Mascot } from '../components/Mascot';
import { SectionEyebrow } from '../components/Text';
import { daysBetween, today } from '../store/day';
import { useReview, type ReviewItem } from '../store/review';
import { colors, radii, space, type } from '../theme/tokens';

type OptState = 'idle' | 'correct' | 'wrong' | 'muted';

function strHash(s: string): number {
  let h = 0;
  for (let i = 0; i < s.length; i++) h = (Math.imul(31, h) + s.charCodeAt(i)) | 0;
  return h;
}

function titleCase(id: string): string {
  return id
    .split('-')
    .map((w) => (w ? w[0].toUpperCase() + w.slice(1) : w))
    .join(' ');
}

export function Review() {
  const patternsQ = usePatterns();
  const patterns = patternsQ.data ?? [];
  const items = useReview((s) => s.items);
  const grade = useReview((s) => s.grade);

  const due = useMemo(
    () => items.filter((i) => daysBetween(i.dueDate, today()) >= 0),
    [items],
  );

  const [session, setSession] = useState<ReviewItem[] | null>(null);
  const [index, setIndex] = useState(0);
  const [correct, setCorrect] = useState(0);
  const [picked, setPicked] = useState<number | null>(null);
  const [revealed, setRevealed] = useState(false);

  const start = () => {
    setSession([...due]);
    setIndex(0);
    setCorrect(0);
    setPicked(null);
    setRevealed(false);
  };

  const nameFor = (id: string) => patterns.find((p) => p.id === id)?.name ?? titleCase(id);

  const optionsFor = (item: ReviewItem): string[] => {
    const ids = new Set<string>([item.pattern]);
    for (const p of patterns) {
      if (ids.size >= 4) break;
      ids.add(p.id);
    }
    for (const fb of ['sliding-window', 'hashing', 'dfs', 'bfs']) {
      if (ids.size >= 4) break;
      ids.add(fb);
    }
    const key = strHash(item.problemId);
    return [...ids].sort((a, b) => (strHash(a) ^ key) - (strHash(b) ^ key));
  };

  if (session == null) {
    return <Intro dueCount={due.length} onStart={due.length > 0 ? start : undefined} />;
  }

  if (index >= session.length) {
    return <Summary correct={correct} total={session.length} onDone={() => setSession(null)} />;
  }

  const item = session[index];
  const options = optionsFor(item);
  const patternName = nameFor(item.pattern);

  const pick = (i: number) => {
    if (revealed) return;
    const ok = options[i] === item.pattern;
    grade(item.problemId, ok);
    setPicked(i);
    setRevealed(true);
    if (ok) setCorrect((c) => c + 1);
  };

  const stateFor = (i: number): OptState => {
    if (!revealed) return 'idle';
    if (options[i] === item.pattern) return 'correct';
    if (i === picked) return 'wrong';
    return 'muted';
  };

  const last = index + 1 >= session.length;

  return (
    <div style={{ padding: space.xl, display: 'flex', flexDirection: 'column', minHeight: 'calc(100dvh - 60px)' }}>
      <div style={{ ...type.captionSm, color: colors.mute }}>
        Card {index + 1} of {session.length}
      </div>
      <div style={{ marginTop: space.lg }}>
        <SectionEyebrow>Recall the pattern</SectionEyebrow>
      </div>
      <div style={{ ...type.headingLg, marginTop: space.sm }}>
        Which pattern solves “{item.title}”?
      </div>

      <div style={{ flex: 1, marginTop: space.xl, display: 'flex', flexDirection: 'column', gap: space.sm }}>
        {options.map((opt, i) => (
          <OptionTile key={opt} label={nameFor(opt)} state={stateFor(i)} onClick={() => pick(i)} />
        ))}
        {revealed && (
          <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ duration: 0.18 }} style={{ marginTop: space.sm }}>
            <AppCard color={colors.accentBlueSoft} borderColor={colors.accentBlueSoft} padding={space.md}>
              <div style={{ ...type.bodySm, color: colors.ink }}>
                {picked != null && options[picked] === item.pattern
                  ? `Correct — this is a ${patternName} problem. We'll show it again later.`
                  : `It's a ${patternName} problem. No worries — you'll see this again tomorrow.`}
              </div>
            </AppCard>
          </motion.div>
        )}
      </div>

      {revealed && (
        <PrimaryButton
          label={last ? 'Finish' : 'Next card'}
          expand
          onClick={() => {
            setIndex((i) => i + 1);
            setPicked(null);
            setRevealed(false);
          }}
        />
      )}
    </div>
  );
}

function OptionTile({ label, state, onClick }: { label: string; state: OptState; onClick: () => void }) {
  const map: Record<OptState, [string, string, string]> = {
    idle: [colors.surfaceCard, colors.hairline, colors.ink],
    correct: [colors.accentGreenSoft, colors.accentGreen, colors.ink],
    wrong: [colors.accentRedSoft, colors.accentRed, colors.ink],
    muted: [colors.surfaceCard, colors.hairlineSoft, colors.mute],
  };
  const [bg, border, fg] = map[state];
  const thin = state === 'idle' || state === 'muted';
  return (
    <button
      onClick={onClick}
      style={{
        textAlign: 'left',
        padding: `${space.md}px ${space.lg}px`,
        background: bg,
        borderRadius: radii.md / 2,
        border: `${thin ? 1 : 2}px solid ${border}`,
        transition: 'background 120ms ease, border-color 120ms ease',
        ...type.bodyStrong,
        color: fg,
      }}
    >
      {label}
    </button>
  );
}

function Intro({ dueCount, onStart }: { dueCount: number; onStart?: () => void }) {
  return (
    <div style={{ padding: space.xl, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', minHeight: 'calc(100dvh - 60px)', textAlign: 'center' }}>
      <Mascot size={110} />
      <div style={{ ...type.displayLg, marginTop: space.lg }}>{dueCount > 0 ? 'Time to review' : 'Nothing due'}</div>
      <div style={{ ...type.bodyMd, marginTop: space.sm }}>
        {dueCount > 0
          ? `${dueCount} pattern${dueCount === 1 ? '' : 's'} are due. A quick recall keeps them interview-ready.`
          : 'Solve practice problems to add patterns to your spaced-repetition deck.'}
      </div>
      {onStart && (
        <div style={{ marginTop: space.xl, alignSelf: 'stretch' }}>
          <PrimaryButton label="Start review" expand onClick={onStart} />
        </div>
      )}
    </div>
  );
}

function Summary({ correct, total, onDone }: { correct: number; total: number; onDone: () => void }) {
  return (
    <div style={{ padding: space.xl, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', minHeight: 'calc(100dvh - 60px)', textAlign: 'center' }}>
      <motion.div initial={{ scale: 0 }} animate={{ scale: 1 }} transition={{ type: 'spring', bounce: 0.5, duration: 0.6 }}>
        <Mascot size={110} />
      </motion.div>
      <div style={{ ...type.displayLg, marginTop: space.lg }}>Review done!</div>
      <div style={{ ...type.bodyMd, marginTop: space.sm }}>
        You recalled {correct} of {total} patterns correctly.
      </div>
      <div style={{ marginTop: space.xl, alignSelf: 'stretch' }}>
        <PrimaryButton label="Done" expand onClick={onDone} />
      </div>
    </div>
  );
}
