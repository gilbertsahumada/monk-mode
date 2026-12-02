/** @type {import('tailwindcss').Config} */
// Null Mode tokens — shared 1:1 with the macOS and iPhone apps.
export default {
  darkMode: ['class'],
  content: ['./index.html', './src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      colors: {
        background: 'var(--background)',
        surface: 'var(--surface)',
        'surface-raised': 'var(--surface-raised)',
        tile: 'var(--tile)',
        border: 'var(--border)',
        'border-strong': 'var(--border-strong)',
        foreground: 'var(--foreground)',
        muted: 'var(--text-secondary)',
        steel: 'var(--text-tertiary)',
        silver: 'var(--silver)',
        mist: 'var(--mist)',
        ink: 'var(--ink)',
        danger: 'var(--danger)',
      },
      fontFamily: {
        sans: [
          '-apple-system',
          'BlinkMacSystemFont',
          '"SF Pro Text"',
          '"Helvetica Neue"',
          'Inter',
          'Arial',
          'sans-serif',
        ],
        mono: ['"JetBrains Mono"', 'ui-monospace', 'Menlo', 'monospace'],
      },
    },
  },
  plugins: [],
}
