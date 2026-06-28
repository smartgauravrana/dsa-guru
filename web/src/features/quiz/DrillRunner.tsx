/** Steps through a list of Questions one at a time with a progress bar,
 * tracking first-try correctness, then calls onFinished(correct, total). */
import { useState } from 'react';

import type { Question } from '../../api/types';
import { PrimaryButton } from '../../components/Button';
import { LinearProgress } from '../../components/ProgressRing';
import { colors, space, type } from '../../theme/tokens';
import { QuestionView } from './QuestionView';

export function DrillRunner({
  questions,
  onFinished,
  finishLabel = 'Finish',
}: {
  questions: Question[];
  onFinished: (correct: number, total: number) => void;
  finishLabel?: string;
}) {
  const [index, setIndex] = useState(0);
  const [correct, setCorrect] = useState(0);
  const [answeredCurrent, setAnsweredCurrent] = useState(false);

  const total = questions.length;
  const isLast = index + 1 >= total;

  const onAnswered = (ok: boolean) => {
    setAnsweredCurrent(true);
    if (ok) setCorrect((c) => c + 1);
  };

  const next = () => {
    if (isLast) {
      onFinished(correct, total);
      return;
    }
    setIndex((i) => i + 1);
    setAnsweredCurrent(false);
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', flex: 1, minHeight: 0 }}>
      <div style={{ display: 'flex' }}>
        <LinearProgress value={(index + (answeredCurrent ? 1 : 0)) / total} />
      </div>
      <div style={{ ...type.captionSm, color: colors.mute, marginTop: space.xs }}>
        Question {index + 1} of {total}
      </div>
      <div style={{ flex: 1, overflowY: 'auto', marginTop: space.lg, paddingBottom: space.md }}>
        {/* key resets per-question state as we advance */}
        <QuestionView key={index} question={questions[index]} onAnswered={onAnswered} />
      </div>
      <PrimaryButton
        label={isLast ? finishLabel : 'Next'}
        expand
        disabled={!answeredCurrent}
        onClick={next}
      />
    </div>
  );
}
