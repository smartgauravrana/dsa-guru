/** Browse the problem bank by pattern. Each collection is a Topic with no
 * lessons, so tapping it reuses the topic → problem flow. */
import { useNavigate } from 'react-router-dom';

import type { TopicSummary } from '../api/types';
import { useBank } from '../api/content';
import { AppCard } from '../components/AppCard';
import { AsyncView } from '../components/AsyncView';
import { Icon } from '../components/Icon';
import { Chip } from '../components/Pills';
import { SectionEyebrow } from '../components/Text';
import { TopBar } from '../components/TopBar';
import { colors, space, type } from '../theme/tokens';

export function Bank() {
  const nav = useNavigate();
  const bank = useBank();

  return (
    <div>
      <TopBar />
      <AsyncView query={bank}>
        {(b) => (
          <div style={{ padding: `0 ${space.xl}px ${space.xl}px` }}>
            <div style={type.displayLg}>Practice by Pattern</div>
            <div style={{ ...type.bodyMd, marginTop: space.xs }}>
              Drill interview-grade problems grouped by the pattern that cracks them. Each solve feeds your review deck.
            </div>
            {b.tracks.map((track) => (
              <div key={track.id} style={{ marginTop: space.lg }}>
                <SectionEyebrow>{track.title}</SectionEyebrow>
                <div style={{ display: 'flex', flexDirection: 'column', gap: space.sm, marginTop: space.sm }}>
                  {track.topics.map((collection) => (
                    <CollectionCard key={collection.id} collection={collection} onOpen={() => nav(`/topic/${collection.id}`)} />
                  ))}
                </div>
              </div>
            ))}
          </div>
        )}
      </AsyncView>
    </div>
  );
}

function CollectionCard({ collection, onOpen }: { collection: TopicSummary; onOpen: () => void }) {
  return (
    <AppCard onClick={onOpen} padding={space.lg}>
      <div style={{ display: 'flex', alignItems: 'center', gap: space.md }}>
        <div style={{ flex: 1 }}>
          <div style={type.headingSm}>{collection.title}</div>
          <div style={{ ...type.bodySm, marginTop: space.xxs }}>{collection.blurb}</div>
          <div style={{ display: 'flex', alignItems: 'center', gap: space.xs, marginTop: space.sm, flexWrap: 'wrap' }}>
            <Chip label={`${collection.problemCount} problems`} />
            {collection.patterns.slice(0, 1).map((p) => (
              <Chip key={p} label={p.replace(/-/g, ' ')} />
            ))}
          </div>
        </div>
        <Icon name="chevron-right" size={22} color={colors.mute} />
      </div>
    </AppCard>
  );
}
