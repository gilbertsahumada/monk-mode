const FEATURES = [
  {
    title: 'No abort',
    description:
      'A lockdown cannot be stopped once it starts. No override flags, no sudo escape. The timer decides.',
  },
  {
    title: 'Two layers of blocking',
    description:
      '/etc/hosts plus the macOS pf firewall. DNS-over-HTTPS providers are blocked so browsers cannot route around it.',
  },
  {
    title: 'Native and lightweight',
    description:
      'Pure SwiftUI. No Electron, no network calls. Runs in ~30 MB and re-enforces every 60 seconds.',
  },
  {
    title: 'Self-healing',
    description:
      'A second launchd job fires at expiry as a backup, and the app ships a recovery path for stale state.',
  },
]

export function Features() {
  return (
    <section className="rounded-3xl border bg-surface/80 px-6 py-8 sm:px-10">
      <SectionTitle>Features</SectionTitle>

      <div className="mt-6 grid gap-3 sm:grid-cols-2">
        {FEATURES.map((f) => (
          <article
            key={f.title}
            className="rounded-2xl border border-border-strong bg-surface p-5 transition-colors hover:border-silver/50"
          >
            <h3 className="text-sm font-semibold text-foreground">{f.title}</h3>
            <p className="mt-2 text-[13px] leading-relaxed text-muted">{f.description}</p>
          </article>
        ))}
      </div>
    </section>
  )
}

export function SectionTitle({ children }: { children: string }) {
  return (
    <h2 className="flex items-center gap-3 text-[11px] font-semibold uppercase tracking-[0.18em] text-steel">
      <span>{children}</span>
      <span className="flex-1 border-t" />
    </h2>
  )
}
