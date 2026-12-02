# Null Mode — landing page

Static landing for the Null Mode macOS app. Vite + React + Tailwind. "Chrome
millionaire" theme — graphite black with a single silver gradient — matching
the native macOS and iPhone apps.

## Dev

```bash
yarn
yarn dev
```

## Build

```bash
yarn build
```

Output lands in `dist/` and gets deployed as the GitHub Pages target for
`https://gilbertsahumada.github.io/monk-mode/` (the `base` in `vite.config.ts`
follows the repository name).

## Structure

- `src/App.tsx` — layout shell and footer
- `src/components/Hero.tsx` — chrome ∅ logo + `NULL MODE` wordmark, download
  button, GitHub release fetch with version fallback
- `src/components/Features.tsx` — feature grid
- `src/components/InstallSteps.tsx` — 3-step install

## Theming

CSS variables live in `src/index.css` and use the same tokens as the native
apps: `background` #08090B, `surface` #111315, `border` #2B2E32, `foreground`
#F0F2F4, `muted` #A0A5AB, `silver` #BEC5CC, `steel` #77818C, `danger` #F4514F.

The 7-stop chrome gradient (`bg-chrome` / `.text-chrome`) is reserved for the
key element only: the primary download button and the logo/wordmark.
Everything else stays black with 1px borders. JetBrains Mono is used only for
commands.
