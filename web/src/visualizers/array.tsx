/** Array-index (O(1) random access) and converging two-pointer visualizers. */
import { useEffect, useRef, useState } from 'react';
import { AnimatePresence, motion } from 'framer-motion';

import { colors, mono, space, type } from '../theme/tokens';
import { Icon } from '../components/Icon';
import { ArrayCells, type CellRole } from './shared';

export function ArrayIndexVisualizer({ values = [12, 7, 25, 9, 30, 4] }: { values?: number[] }) {
  const [active, setActive] = useState(0);
  const ref = useRef(0);
  useEffect(() => {
    const id = setInterval(() => {
      let next: number;
      do {
        next = Math.floor(Math.random() * values.length);
      } while (next === ref.current && values.length > 1);
      ref.current = next;
      setActive(next);
    }, 1300);
    return () => clearInterval(id);
  }, [values.length]);

  const roles: CellRole[] = values.map((_, i) => (i === active ? 'active' : 'normal'));
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: space.md }}>
      <ArrayCells values={values} roles={roles} />
      <div
        style={{
          padding: `${space.sm}px ${space.md}px`,
          background: colors.surfaceDark,
          borderRadius: space.xs + 2,
          ...mono(13, colors.onDark),
        }}
      >
        arr[{active}] → {values[active]}{'   // jumped here directly, O(1)'}
      </div>
    </div>
  );
}

interface Step {
  left: number;
  right: number;
  label: string;
  found: boolean;
}

function buildSteps(v: number[], target: number): Step[] {
  const steps: Step[] = [];
  let left = 0;
  let right = v.length - 1;
  while (left < right) {
    const sum = v[left] + v[right];
    if (sum === target) {
      steps.push({ left, right, found: true, label: `${v[left]} + ${v[right]} = ${sum}  ✓ found the pair!` });
      break;
    }
    const tooSmall = sum < target;
    steps.push({
      left,
      right,
      found: false,
      label: tooSmall
        ? `${v[left]} + ${v[right]} = ${sum}  <  ${target}  →  move left ▶`
        : `${v[left]} + ${v[right]} = ${sum}  >  ${target}  →  ◀ move right`,
    });
    if (tooSmall) left++;
    else right--;
  }
  return steps;
}

export function TwoPointerVisualizer({
  values = [1, 3, 4, 5, 7, 11],
  target = 9,
}: {
  values?: number[];
  target?: number;
}) {
  const stepsRef = useRef(buildSteps(values, target));
  const steps = stepsRef.current;
  const [i, setI] = useState(0);
  const [playing, setPlaying] = useState(true);

  useEffect(() => {
    if (!playing) return;
    const id = setInterval(() => setI((p) => (p + 1) % steps.length), 1500);
    return () => clearInterval(id);
  }, [playing, steps.length]);

  const step = steps[i];
  const roles: CellRole[] = values.map((_, idx) => {
    if (step.found && (idx === step.left || idx === step.right)) return 'found';
    if (idx === step.left) return 'left';
    if (idx === step.right) return 'right';
    if (idx < step.left || idx > step.right) return 'discarded';
    return 'normal';
  });

  const dot = (c: string, label: string) => (
    <span style={{ display: 'inline-flex', alignItems: 'center', gap: 4 }}>
      <span style={{ width: 10, height: 10, background: c, borderRadius: 3 }} />
      <span style={{ ...type.captionSm, color: colors.mute }}>{label}</span>
    </span>
  );

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: space.md }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <span style={{ ...type.bodySmStrong, color: colors.charcoal }}>target = {target}</span>
        <button onClick={() => setPlaying((p) => !p)} style={{ display: 'flex' }}>
          <Icon name={playing ? 'pause-circle' : 'play-circle'} size={26} color={colors.primaryActive} />
        </button>
      </div>
      <ArrayCells values={values} roles={roles} />
      <div style={{ display: 'flex', justifyContent: 'center', gap: space.lg }}>
        {dot(colors.accentBlue, 'left')}
        {dot(colors.accentPurple, 'right')}
        {dot(colors.hairlineSoft, 'discarded')}
      </div>
      <AnimatePresence mode="wait">
        <motion.div
          key={i}
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          exit={{ opacity: 0 }}
          transition={{ duration: 0.22 }}
          style={{
            padding: `${space.sm}px ${space.md}px`,
            background: step.found ? colors.accentGreenSoft : colors.surfaceSoft,
            borderRadius: space.xs + 2,
            textAlign: 'center',
            ...mono(13, colors.ink),
          }}
        >
          {step.label}
        </motion.div>
      </AnimatePresence>
    </div>
  );
}
