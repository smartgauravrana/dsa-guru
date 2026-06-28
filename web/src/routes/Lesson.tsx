/** Lesson flow: swipeable concept cards → checkpoint quiz → completion. */
import { useState } from 'react';
import { AnimatePresence, motion } from 'framer-motion';
import { useNavigate, useParams } from 'react-router-dom';

import type { Lesson as LessonModel } from '../api/types';
import { useTopic } from '../api/content';
import { AsyncView } from '../components/AsyncView';
import { PrimaryButton, SecondaryButton } from '../components/Button';
import { Icon } from '../components/Icon';
import { LinearProgress } from '../components/ProgressRing';
import { Mascot } from '../components/Mascot';
import { ConceptCardView } from '../features/lesson/ConceptCardView';
import { DrillRunner } from '../features/quiz/DrillRunner';
import { useProgress } from '../store/progress';
import { colors, space, type } from '../theme/tokens';

const cardVariants = {
  enter: (d: number) => ({ opacity: 0, x: d * 40 }),
  center: { opacity: 1, x: 0 },
  exit: (d: number) => ({ opacity: 0, x: d * -40 }),
};

export function Lesson() {
  const { id = '', lessonId = '' } = useParams();
  const topic = useTopic(id);
  return (
    <AsyncView query={topic}>
      {(t) => {
        const lesson = t.lessons.find((l) => l.id === lessonId);
        if (!lesson) return null;
        return <LessonFlow topicId={id} lesson={lesson} />;
      }}
    </AsyncView>
  );
}

function LessonFlow({ topicId, lesson }: { topicId: string; lesson: LessonModel }) {
  const nav = useNavigate();
  const completeLesson = useProgress((s) => s.completeLesson);
  const [page, setPage] = useState(0);
  const [dir, setDir] = useState(1);
  const [inQuiz, setInQuiz] = useState(false);
  const [done, setDone] = useState(false);
  const [score, setScore] = useState(0);

  const hasQuiz = lesson.quiz.length > 0;

  const complete = (correct: number) => {
    completeLesson(`${topicId}:${lesson.id}`);
    setScore(correct);
    setDone(true);
  };

  const next = () => {
    if (page < lesson.cards.length - 1) {
      setDir(1);
      setPage((p) => p + 1);
    } else if (hasQuiz) {
      setInQuiz(true);
    } else {
      complete(0);
    }
  };
  const back = () => {
    if (page > 0) {
      setDir(-1);
      setPage((p) => p - 1);
    }
  };

  if (done) {
    return (
      <div style={{ minHeight: '100dvh', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', textAlign: 'center', padding: space.xl }}>
        <motion.div initial={{ scale: 0 }} animate={{ scale: 1 }} transition={{ type: 'spring', bounce: 0.5, duration: 0.6 }}>
          <Mascot size={120} />
        </motion.div>
        <div style={{ ...type.displayLg, marginTop: space.lg }}>Lesson complete!</div>
        <div style={{ ...type.bodyMd, marginTop: space.sm }}>
          {hasQuiz
            ? `You scored ${score} / ${lesson.quiz.length} on the checkpoint and earned +20 XP.`
            : 'Nice work — you earned +20 XP.'}
        </div>
        <div style={{ marginTop: space.xl, alignSelf: 'stretch' }}>
          <PrimaryButton label="Back to topic" expand onClick={() => nav(-1)} />
        </div>
      </div>
    );
  }

  const total = lesson.cards.length + (hasQuiz ? 1 : 0);
  const current = inQuiz ? lesson.cards.length : page;

  return (
    <div style={{ height: '100dvh', display: 'flex', flexDirection: 'column' }}>
      {/* Header */}
      <div style={{ display: 'flex', alignItems: 'center', gap: space.lg, padding: `${space.md}px ${space.lg}px ${space.sm}px` }}>
        <button onClick={() => nav(-1)} style={{ display: 'flex', padding: space.xs }}>
          <Icon name="close" size={24} color={colors.ink} />
        </button>
        <LinearProgress value={(current + 1) / total} />
      </div>

      {/* Body */}
      <div style={{ flex: 1, overflow: 'hidden', padding: `0 ${space.xl}px`, position: 'relative' }}>
        {inQuiz ? (
          <div style={{ height: '100%', padding: `${space.lg}px 0`, display: 'flex', flexDirection: 'column' }}>
            <DrillRunner questions={lesson.quiz} finishLabel="Complete lesson" onFinished={(c) => complete(c)} />
          </div>
        ) : (
          <div style={{ height: '100%', overflowY: 'auto' }}>
            <AnimatePresence mode="wait" custom={dir}>
              <motion.div
                key={page}
                custom={dir}
                variants={cardVariants}
                initial="enter"
                animate="center"
                exit="exit"
                transition={{ duration: 0.28, ease: 'easeOut' }}
              >
                <ConceptCardView card={lesson.cards[page]} />
              </motion.div>
            </AnimatePresence>
          </div>
        )}
      </div>

      {/* Footer */}
      {!inQuiz && (
        <div style={{ display: 'flex', gap: space.md, padding: `0 ${space.xl}px ${space.lg}px` }}>
          {page > 0 && (
            <div style={{ flex: 1 }}>
              <SecondaryButton label="Back" expand onClick={back} />
            </div>
          )}
          <div style={{ flex: 2 }}>
            <PrimaryButton
              label={page < lesson.cards.length - 1 ? 'Next' : hasQuiz ? 'Start checkpoint' : 'Finish'}
              expand
              onClick={next}
            />
          </div>
        </div>
      )}
    </div>
  );
}
