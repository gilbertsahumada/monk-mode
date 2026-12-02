import { useEffect, useState } from 'react'
import { MetalDial } from './MetalDial'

const OWNER = 'gilbertsahumada'
const REPO = 'monk-mode'
const API_URL = `https://api.github.com/repos/${OWNER}/${REPO}/releases/latest`
const FALLBACK_VERSION = 'v1.0.0'
const FALLBACK_DMG = `https://github.com/${OWNER}/${REPO}/releases/latest`

type ReleaseState = {
  version: string
  downloadUrl: string
  loading: boolean
}

export function Hero() {
  const [release, setRelease] = useState<ReleaseState>({
    version: FALLBACK_VERSION,
    downloadUrl: FALLBACK_DMG,
    loading: true,
  })

  useEffect(() => {
    const run = async () => {
      try {
        const res = await fetch(API_URL)
        if (!res.ok) throw new Error('release lookup failed')
        const data = await res.json()
        const dmg = (data.assets as Array<{ name: string; browser_download_url: string }>).find((a) =>
          a.name.endsWith('.dmg'),
        )
        setRelease({
          version: data.tag_name ?? FALLBACK_VERSION,
          downloadUrl: dmg?.browser_download_url ?? FALLBACK_DMG,
          loading: false,
        })
      } catch {
        setRelease({
          version: FALLBACK_VERSION,
          downloadUrl: FALLBACK_DMG,
          loading: false,
        })
      }
    }
    void run()
  }, [])

  return (
    <section className="rounded-3xl border bg-surface/80 px-6 py-8 sm:px-10 sm:py-10">
      <div className="flex items-center justify-between">
        <span aria-label="Null Mode" className="chrome-text font-display text-[15px] font-bold tracking-[0.22em]">
          NULL MODE
        </span>
        <span className="inline-flex h-7 items-center rounded-full border border-border-strong px-3 text-[10px] font-extrabold tracking-[0.15em] text-muted">
          macOS 13+
        </span>
      </div>

      <div className="mt-10 grid items-center gap-10 sm:grid-cols-[1fr_auto]">
        <div>
          <p className="text-sm text-muted">Strict website blocker for macOS</p>
          <h1 className="font-display mt-2 text-3xl font-semibold leading-tight text-foreground sm:text-[34px]">
            Everything can wait.
          </h1>
          <p className="mt-4 max-w-md text-[15px] leading-relaxed text-muted">
            Pick the sites, set a timer, hold to lock it in. Once a lockdown starts there is no pause and no
            override — until the timer runs out.
          </p>
        </div>
        <div className="flex justify-center">
          <MetalDial size={240} />
        </div>
      </div>

      <div className="mt-10 flex flex-col gap-3 sm:flex-row sm:items-center">
        <a
          href={release.downloadUrl}
          target="_blank"
          rel="noreferrer"
          className="titanium inline-flex h-14 items-center justify-center px-8 text-[15px] font-bold transition-transform active:scale-[0.98] sm:min-w-[260px]"
        >
          <span className="sheen" aria-hidden />
          <span className="relative">Download for macOS</span>
        </a>
        <div className="inline-flex h-14 items-center justify-center gap-2 rounded-full border border-border-strong px-5 text-xs text-muted">
          <span className="inline-block h-1.5 w-1.5 rounded-full bg-foreground shadow-[0_0_8px_#F0F2F4]" />
          {release.loading ? 'Checking latest release…' : `Latest: ${release.version}`}
        </div>
      </div>

      <div className="mt-6 flex flex-wrap gap-x-5 gap-y-2 text-xs text-steel">
        <span>Native SwiftUI</span>
        <span>Zero telemetry</span>
        <span>Open source</span>
      </div>
    </section>
  )
}
