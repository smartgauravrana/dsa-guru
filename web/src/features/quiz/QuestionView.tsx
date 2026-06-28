/** Renders one interactive drill of any QuestionType and reports the outcome
 * once via onAnswered. Instant correct/incorrect feedback + explanation. */
import { useState } from 'react';
import { motion } from 'framer-motion';

import { isChoice, type Question, type QuestionType } from '../../api/types';
import { CodeBlock } from '../../components/CodeBlock';
import { Icon, type IconName } from '../../components/Icon';
import { colors, mono, radii, space, type } from '../../theme/tokens';

type OptState = 'idle' | 'correct' | 'wrong' | 'muted';

const TYPE_LABEL: Record<QuestionType, string> = {
  mcq: 'Multiple choice',
  predictOutput: 'Predict the output',
  fillBlank: 'Fill in the blank',
  patternMatch: 'Spot the pattern',
};

function OptionTile({ label, state, onClick }: { label: string; state: OptState; onClick: () => void }) {
  const map: Record<OptState, [string, string, string, IconName | null]> = {
    idle: [colors.surfaceCard, colors.hairline, colors.ink, null],
    correct: [colors.accentGreenSoft, colors.accentGreen, colors.ink, 'check-circle'],
    wrong: [colors.accentRedSoft, colors.accentRed, colors.ink, 'x-circle'],
    muted: [colors.surfaceCard, colors.hairlineSoft, colors.mute, null],
  };
  const [bg, border, fg, icon] = map[state];
  const thin = state === 'idle' || state === 'muted';
  const tile = (
    <button
      onClick={onClick}
      style={{
        width: '100%',
        display: 'flex',
        alignItems: 'center',
        textAlign: 'left',
        gap: space.sm,
        padding: `${space.md}px ${space.lg}px`,
        background: bg,
        borderRadius: radii.md / 2 + 0, // 3px to match Flutter md/2
        border: `${thin ? 1 : 2}px solid ${border}`,
        transition: 'background 120ms ease, border-color 120ms ease',
        ...type.bodyStrong,
        color: fg,
      }}
    >
      <span style={{ flex: 1 }}>{label}</span>
      {icon && <Icon name={icon} size={20} color={border} />}
    </button>
  );
  if (state === 'wrong') {
    return (
      <motion.div animate={{ x: [0, -3, 3, -3, 3, 0] }} transition={{ duration: 0.32 }}>
        {tile}
      </motion.div>
    );
  }
  return tile;
}

function ExplanationBanner({ correct, text }: { correct: boolean; text: string }) {
  return (
    <motion.div
      initial={{ opacity: 0, y: 8 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.2 }}
      style={{
        padding: space.md,
        background: correct ? colors.accentGreenSoft : colors.accentBlueSoft,
        borderRadius: radii.md / 2,
      }}
    >
      <div style={{ ...type.bodySmStrong, color: colors.ink }}>
        {correct ? '✅ Correct!' : "💡 Here's why"}
      </div>
      <div style={{ ...type.bodySm, color: colors.ink, marginTop: space.xs }}>{text}</div>
    </motion.div>
  );
}

export function QuestionView({
  question,
  onAnswered,
}: {
  question: Question;
  onAnswered: (correct: boolean) => void;
}) {
  const [selected, setSelected] = useState<number | null>(null);
  const [answered, setAnswered] = useState(false);
  const [wasCorrect, setWasCorrect] = useState(false);
  const [text, setText] = useState('');

  const resolve = (correct: boolean) => {
    setAnswered(true);
    setWasCorrect(correct);
    onAnswered(correct);
  };

  const choose = (i: number) => {
    if (answered) return;
    setSelected(i);
    resolve(i === question.correctIndex);
  };

  const checkBlank = () => {
    if (answered || !question.blanks?.length) return;
    const blank = question.blanks[0];
    const norm = text.trim().toLowerCase();
    const ok =
      blank.accept.some((a) => a.trim().toLowerCase() === norm) ||
      blank.answer.trim().toLowerCase() === norm;
    resolve(ok);
  };

  const optState = (i: number): OptState => {
    if (!answered) return 'idle';
    if (i === question.correctIndex) return 'correct';
    if (i === selected) return 'wrong';
    return 'muted';
  };

  const template = question.codeTemplate ?? '';
  const filled = answered ? template.replace('___', text.trim()) : template;

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 0 }}>
      <div style={{ ...type.utilityXs, color: colors.mute }}>{TYPE_LABEL[question.type]}</div>
      <div style={{ ...type.headingSm, marginTop: space.sm }}>{question.prompt}</div>
      {question.code && (
        <div style={{ marginTop: space.md }}>
          <CodeBlock snippet={question.code} />
        </div>
      )}
      <div style={{ marginTop: space.lg, display: 'flex', flexDirection: 'column', gap: space.sm }}>
        {isChoice(question) ? (
          (question.options ?? []).map((opt, i) => (
            <OptionTile key={i} label={opt} state={optState(i)} onClick={() => choose(i)} />
          ))
        ) : (
          <>
            <div style={{ padding: space.md, background: colors.surfaceDark, borderRadius: space.xs + 2, ...mono(14, colors.onDark), whiteSpace: 'pre-wrap' }}>
              {filled}
            </div>
            <input
              value={text}
              disabled={answered}
              autoCorrect="off"
              autoComplete="off"
              spellCheck={false}
              onChange={(e) => setText(e.target.value)}
              onKeyDown={(e) => e.key === 'Enter' && checkBlank()}
              placeholder="Type the missing code…"
              style={{
                ...mono(14, colors.ink),
                padding: `${space.sm}px ${space.md}px`,
                background: colors.surfaceCard,
                borderRadius: space.xs + 2,
                border: `${answered ? 2 : 1}px solid ${answered ? (wasCorrect ? colors.accentGreen : colors.accentRed) : colors.hairline}`,
                outline: 'none',
              }}
            />
            {!answered && (
              <button
                onClick={checkBlank}
                style={{ alignSelf: 'flex-start', padding: `${space.sm}px ${space.lg}px`, background: colors.surfaceSoft, borderRadius: 99, ...type.buttonMd, color: colors.ink }}
              >
                Check
              </button>
            )}
            {answered && !wasCorrect && (
              <div style={{ ...type.bodySmStrong, color: colors.accentGreen }}>
                Answer: {question.blanks?.[0]?.answer ?? ''}
              </div>
            )}
          </>
        )}
      </div>
      {answered && (
        <div style={{ marginTop: space.lg }}>
          <ExplanationBanner correct={wasCorrect} text={question.explanation} />
        </div>
      )}
    </div>
  );
}
