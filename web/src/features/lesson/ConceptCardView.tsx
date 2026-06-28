/** Renders one ConceptCard: heading + body, plus any embedded visualizer, code
 * sample, and callout banner. */
import type { ConceptCard } from '../../api/types';
import { AppCard } from '../../components/AppCard';
import { CalloutBanner } from '../../components/CalloutBanner';
import { CodeBlock } from '../../components/CodeBlock';
import { colors, space, type } from '../../theme/tokens';
import { Visualizer } from '../../visualizers';

export function ConceptCardView({ card }: { card: ConceptCard }) {
  return (
    <div style={{ padding: `${space.lg}px 0`, display: 'flex', flexDirection: 'column' }}>
      <div style={type.headingLg}>{card.heading}</div>
      <div style={{ ...type.bodyMd, marginTop: space.md, whiteSpace: 'pre-wrap' }}>{card.body}</div>
      {card.visualizer && (
        <div style={{ marginTop: space.xl }}>
          <AppCard color={colors.surfaceDoc} padding={space.lg}>
            <Visualizer id={card.visualizer} />
          </AppCard>
        </div>
      )}
      {card.code && (
        <div style={{ marginTop: space.lg }}>
          <CodeBlock snippet={card.code} />
        </div>
      )}
      {card.callout && (
        <div style={{ marginTop: space.lg }}>
          <CalloutBanner callout={card.callout} />
        </div>
      )}
    </div>
  );
}
