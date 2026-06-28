/**
 * Dark olive-charcoal code island. Renders a CodeSnippet with lightweight JS/TS
 * syntax tinting using muted accents, ported from code_block.dart.
 */
import { Fragment } from 'react';

import type { CodeSnippet } from '../api/types';
import { colors, mono, radii, space } from '../theme/tokens';

const KEYWORDS = new Set([
  'const', 'let', 'var', 'function', 'return', 'if', 'else', 'while', 'for',
  'of', 'in', 'new', 'true', 'false', 'null', 'undefined', 'number', 'string',
  'boolean', 'void', 'import', 'export', 'class', 'this', 'Math',
]);

const TOKEN =
  /(\/\/[^\n]*)|('[^']*'|"[^"]*"|`[^`]*`)|(\b\d+\b)|([A-Za-z_$][A-Za-z0-9_$]*)|([\s\S])/g;

function highlight(code: string) {
  const out: { text: string; color: string }[] = [];
  let m: RegExpExecArray | null;
  TOKEN.lastIndex = 0;
  while ((m = TOKEN.exec(code)) !== null) {
    if (m[1]) out.push({ text: m[1], color: colors.ash });
    else if (m[2]) out.push({ text: m[2], color: colors.codeString });
    else if (m[3]) out.push({ text: m[3], color: colors.codeNumber });
    else if (m[4])
      out.push({ text: m[4], color: KEYWORDS.has(m[4]) ? colors.codeKeyword : colors.onDark });
    else out.push({ text: m[5], color: colors.onDark });
  }
  return out;
}

export function CodeBlock({ snippet }: { snippet: CodeSnippet }) {
  const spans = highlight(snippet.content);
  return (
    <div style={{ background: colors.surfaceDark, borderRadius: radii.md, width: '100%' }}>
      <div style={{ padding: `${space.sm}px ${space.lg}px 0`, ...mono(11, colors.stone) }}>
        {snippet.language}
      </div>
      <pre
        style={{
          margin: 0,
          padding: `${space.sm}px ${space.lg}px ${space.lg}px`,
          overflowX: 'auto',
          ...mono(14, colors.onDark),
        }}
      >
        {spans.map((s, i) => (
          <Fragment key={i}>
            <span style={{ color: s.color }}>{s.text}</span>
          </Fragment>
        ))}
      </pre>
    </div>
  );
}
