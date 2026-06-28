/** Consistent loading/error wrapper for a react-query result on cream canvas. */
import type { UseQueryResult } from '@tanstack/react-query';
import type { ReactNode } from 'react';

import { colors, space, type } from '../theme/tokens';
import { Icon } from './Icon';

export function AsyncView<T>({
  query,
  children,
}: {
  query: UseQueryResult<T>;
  children: (data: T) => ReactNode;
}) {
  if (query.isPending) {
    return (
      <div style={{ display: 'flex', justifyContent: 'center', padding: space.xxl }}>
        <div className="dsa-spinner" />
      </div>
    );
  }
  if (query.isError) {
    return (
      <div style={{ padding: space.xl, textAlign: 'center' }}>
        <Icon name="cloud-off" size={40} color={colors.ash} />
        <div style={{ ...type.headingSm, marginTop: space.md }}>Couldn't load content</div>
        <div style={{ ...type.bodySm, marginTop: space.xs }}>
          {(query.error as Error)?.message}
        </div>
      </div>
    );
  }
  return <>{children(query.data as T)}</>;
}
