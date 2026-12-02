import { SectionTitle } from './Features'

const OWNER = 'gilbertsahumada'
const REPO = 'monk-mode'

const STEPS = [
  {
    command: 'open NullMode.dmg',
    note: 'Drag NullMode.app into Applications.',
  },
  {
    command: 'xattr -cr /Applications/NullMode.app',
    note: 'Strip the quarantine flag (ad-hoc signed build). One time only.',
  },
  {
    command: 'open -a NullMode',
    note: 'Pick targets, set a duration, execute the lockdown.',
  },
]

const LINKS = [
  { label: 'Source', href: `https://github.com/${OWNER}/${REPO}` },
  { label: 'Releases', href: `https://github.com/${OWNER}/${REPO}/releases` },
  { label: 'Troubleshooting', href: `https://github.com/${OWNER}/${REPO}/blob/main/TROUBLESHOOTING.md` },
]

export function InstallSteps() {
  return (
    <section className="rounded-3xl border bg-surface/80 px-6 py-8 sm:px-10">
      <SectionTitle>Install</SectionTitle>

      <ol className="mt-6 space-y-4">
        {STEPS.map((s, i) => (
          <li key={s.command} className="flex gap-4">
            <span className="mt-0.5 flex h-6 w-6 shrink-0 items-center justify-center titanium-soft rounded-full text-[11px] font-bold">
              {i + 1}
            </span>
            <div className="min-w-0">
              <code className="block overflow-x-auto rounded-xl border border-border-strong bg-background px-3 py-2 font-mono text-xs text-foreground sm:text-[13px]">
                {s.command}
              </code>
              <p className="mt-1.5 text-[13px] leading-relaxed text-muted">{s.note}</p>
            </div>
          </li>
        ))}
      </ol>

      <div className="mt-8 flex flex-wrap gap-5 border-t pt-5 text-sm">
        {LINKS.map((l) => (
          <a
            key={l.label}
            className="text-muted transition-colors hover:text-foreground"
            href={l.href}
            target="_blank"
            rel="noreferrer"
          >
            {l.label} ↗
          </a>
        ))}
      </div>
    </section>
  )
}
