/**
 * Design tokens transcribed 1:1 from DESIGN.md and the Flutter theme layer
 * (lib/core/theme/). Do NOT hardcode colors/sizes elsewhere — reference these.
 *
 * Brand rule: cream canvas everywhere, exactly one saturated yellow CTA per
 * fold, flat hairline-bordered cards (no shadows).
 */

export const colors = {
  // Brand / primary (the only saturated color in the system).
  primary: '#f7a501',
  primaryPressed: '#dd9001',
  primaryActive: '#b17816',
  onPrimary: '#23251d',

  // Text.
  ink: '#23251d',
  body: '#4d4f46',
  charcoal: '#33342d',
  mute: '#6c6e63',
  ash: '#9b9c92',
  stone: '#b6b7af',

  // Surfaces.
  canvas: '#eeefe9',
  surfaceSoft: '#e5e7e0',
  surfaceCard: '#ffffff',
  surfaceDoc: '#fcfcfa',
  surfaceDark: '#23251d',
  onDark: '#ffffff',

  // Hairlines (borders / dividers — used instead of shadows).
  hairline: '#bfc1b7',
  hairlineSoft: '#dcdfd2',

  // Semantic / links.
  linkBlue: '#1d4ed8',
  linkTeal: '#1078a3',

  // Callout banner accents (doc-content only): tip/info, success, warning, note.
  accentBlue: '#2c84e0',
  accentBlueSoft: '#dceaf6',
  accentRed: '#cd4239',
  accentRedSoft: '#f7d6d3',
  accentGreen: '#2c8c66',
  accentGreenSoft: '#d9eddf',
  accentPurple: '#7c44a6',
  accentPurpleSoft: '#e7d8ee',

  // Code-block syntax tints (muted, on dark olive).
  codeKeyword: '#8ab4f8',
  codeString: '#9bd5a6',
  codeNumber: '#c9a8e9',
} as const;

/** Spacing scale (px) from DESIGN.md. */
export const space = {
  xxs: 2,
  xs: 4,
  sm: 8,
  md: 12,
  lg: 16,
  xl: 24,
  xxl: 32,
  section: 80,
} as const;

/** Border-radius scale (px) from DESIGN.md. */
export const radii = {
  none: 0,
  xs: 2,
  sm: 4,
  md: 6,
  lg: 8,
  full: 9999,
} as const;

export const fonts = {
  sans: "'IBM Plex Sans', system-ui, -apple-system, sans-serif",
  mono: "'JetBrains Mono', ui-monospace, 'SF Mono', monospace",
} as const;

import type { CSSProperties } from 'react';

/**
 * Typography presets from DESIGN.md / app_typography.dart, as React style
 * objects (size in px, line-height unitless, default color baked in).
 */
export const type = {
  displayXl: { fontSize: 36, fontWeight: 700, lineHeight: 1.5, color: colors.ink },
  displayLg: {
    fontSize: 24,
    fontWeight: 800,
    lineHeight: 1.33,
    letterSpacing: '-0.6px',
    color: colors.ink,
  },
  headingLg: {
    fontSize: 21,
    fontWeight: 700,
    lineHeight: 1.4,
    letterSpacing: '-0.5px',
    color: colors.ink,
  },
  headingMd: { fontSize: 20, fontWeight: 700, lineHeight: 1.4, color: colors.ink },
  headingSm: { fontSize: 18, fontWeight: 700, lineHeight: 1.5, color: colors.ink },
  bodyMd: { fontSize: 16, fontWeight: 400, lineHeight: 1.5, color: colors.body },
  bodyStrong: { fontSize: 16, fontWeight: 600, lineHeight: 1.5, color: colors.ink },
  bodySm: { fontSize: 15, fontWeight: 400, lineHeight: 1.71, color: colors.body },
  bodySmStrong: { fontSize: 15, fontWeight: 600, lineHeight: 1.71, color: colors.ink },
  bodyXs: { fontSize: 14, fontWeight: 500, lineHeight: 1.43, color: colors.body },
  captionMd: { fontSize: 14, fontWeight: 700, lineHeight: 1.71, color: colors.body },
  captionSm: { fontSize: 13, fontWeight: 500, lineHeight: 1.5, color: colors.mute },
  captionXs: { fontSize: 11, fontWeight: 600, lineHeight: 1.2, color: colors.mute },
  utilityXs: {
    fontSize: 12,
    fontWeight: 700,
    lineHeight: 1.33,
    letterSpacing: '0.4px',
    textTransform: 'uppercase',
    color: colors.body,
  },
  buttonMd: { fontSize: 14, fontWeight: 700, lineHeight: 1.5, color: colors.onPrimary },
  buttonSm: { fontSize: 13, fontWeight: 500, lineHeight: 1, color: colors.body },
} satisfies Record<string, CSSProperties>;

export function mono(size = 14, color: string = colors.onDark): CSSProperties {
  return { fontFamily: fonts.mono, fontSize: size, fontWeight: 400, lineHeight: 1.43, color };
}
