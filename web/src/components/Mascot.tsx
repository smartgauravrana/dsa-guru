/**
 * Flat-color hedgehog mascot — the brand's signature decoration. Ported from
 * mascot.dart's CustomPainter into an SVG (viewBox 0..100), so it scales
 * crisply and needs no asset. Faces left, sitting.
 */

const SPIKE = '#7a6a4f';
const SPIKE_DARK = '#5f5340';
const FACE = '#e8d9be';
const FACE_SHADE = '#d8c3a0';
const INK = '#23251d';

const SPIKES = 7;
const startX = 0.42;
const startY = 0.2;
const endX = 0.88;
const endY = 0.74;

function buildBody(): string {
  // Belly underside (left -> right), then a spiked back arcing over the top.
  let d = `M ${18} ${70} C ${10} ${55} ${18} ${30} ${42} ${26}`;
  for (let i = 0; i < SPIKES; i++) {
    const t2 = (i + 0.5) / SPIKES;
    const t3 = (i + 1) / SPIKES;
    const tipX = startX + (endX - startX) * t2;
    const tipY = startY + (endY - startY) * t2 - 0.06 + 0.12 * t2;
    const baseX = startX + (endX - startX) * t3;
    const baseY = startY + (endY - startY) * t3;
    d += ` L ${tipX * 100} ${tipY * 100} L ${baseX * 100} ${baseY * 100}`;
  }
  d += ` L 78 84 L 30 84 Z`;
  return d;
}

const BODY = buildBody();

const FACE_PATH =
  'M 14 66 C 10 50 30 44 44 52 C 50 62 42 78 30 80 C 22 80 16 74 14 66 Z';

const accents = Array.from({ length: SPIKES - 1 }, (_, k) => {
  const i = k + 1;
  const t = i / SPIKES;
  return {
    x1: (0.5 + 0.18 * t) * 100,
    y1: (0.55 + 0.12 * t) * 100,
    x2: (startX + (endX - startX) * t) * 100,
    y2: (startY + (endY - startY) * t) * 100,
  };
});

export function Mascot({ size = 96 }: { size?: number }) {
  return (
    <svg width={size} height={size} viewBox="0 0 100 100" aria-hidden>
      {/* Feet */}
      <ellipse cx="40" cy="92" rx="8" ry="4.5" fill={FACE_SHADE} />
      <ellipse cx="66" cy="92" rx="8" ry="4.5" fill={FACE_SHADE} />
      {/* Spiky body */}
      <path d={BODY} fill={SPIKE} />
      {/* Darker spike accents */}
      {accents.map((a, i) => (
        <line
          key={i}
          x1={a.x1}
          y1={a.y1}
          x2={a.x2}
          y2={a.y2}
          stroke={SPIKE_DARK}
          strokeWidth={1.2}
          strokeLinecap="round"
        />
      ))}
      {/* Face */}
      <path d={FACE_PATH} fill={FACE} />
      {/* Cheek */}
      <circle cx="26" cy="70" r="3.5" fill="#e6a6a0" opacity={0.6} />
      {/* Nose */}
      <circle cx="13" cy="62" r="3.5" fill={INK} />
      {/* Eye + sparkle */}
      <circle cx="30" cy="58" r="3" fill={INK} />
      <circle cx="31" cy="56.5" r="1" fill="#ffffff" />
    </svg>
  );
}
