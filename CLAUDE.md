# CLAUDE.md

Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.

---

## UI / Design System (MANDATORY for any visual work)

**`DESIGN.md` (repo root) is the single source of truth for all UI.** Before building or
editing any screen, widget, or style, consult `DESIGN.md` — it defines the full
PostHog-style system (warm cream canvas, single yellow CTA, IBM Plex Sans, flat
hairline-bordered cards, pastel callout banners, hedgehog-mascot decoration).

Rules:
- **Never hardcode** colors, font sizes, spacing, or radii. Use the Dart token layer in
  `dsa_guru_app/lib/core/theme/` (`AppColors`, `AppType`, `AppSpacing`, `AppRadii`,
  `AppTheme`), which transcribes `DESIGN.md` 1:1. If a token is missing, add it there.
- **Cream canvas everywhere** (`AppColors.canvas` `#eeefe9`) — never pure white as the page
  background.
- **One saturated yellow CTA per fold** (`AppColors.primary` `#f7a501`); secondary actions use
  the soft surface. Don't add a second loud color.
- **No drop shadows.** Cards sit flat on cream with a 1px `AppColors.hairline` border only.
- **Code blocks** use the dark olive surface (`AppColors.surfaceDark`) with mono text.
- **Callout banner pastels** (blue/green/red/purple) belong to lesson/doc content only — not
  marketing chrome.
- Uppercase is reserved for eyebrows/utility labels only.

When `DESIGN.md` and these notes conflict, `DESIGN.md` wins — update the token layer to match.
