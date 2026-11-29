import { useEffect, useState } from 'react'
import logo from '../assets/logo.svg'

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
    <section className="rounded-2xl border bg-surface px-6 py-10 sm:px-10 sm:py-12">
      <div className="flex items-center gap-4">
        <img src={logo} alt="" className="h-12 w-12 sm:h-14 sm:w-14" />
        <h1
          aria-label="Null Mode"
          className="text-chrome text-3xl font-extrabold tracking-[0.28em] sm:text-4xl"
        >
          NULL MODE
        </h1>
      </div>

      <p className="mt-8 max-w-xl text-lg leading-relaxed text-foreground">
        A strict website blocker for macOS.
      </p>
      <p className="mt-2 max-w-xl text-[15px] leading-relaxed text-muted">
        Pick the sites, set a timer, lock it in. Once a lockdown starts there is no pause and no
        override — until the timer runs out.
      </p>

      <div className="mt-8 flex flex-wrap items-center gap-3">
        <a
          href={release.downloadUrl}
          target="_blank"
          rel="noreferrer"
          className="inline-flex items-center gap-2 rounded-[10px] border border-white/35 bg-chrome px-6 py-3 text-sm font-semibold text-background transition-opacity hover:opacity-90"
        >
          Download for macOS
        </a>
        <div className="inline-flex items-center gap-2 rounded-[10px] border px-3 py-3 text-xs text-muted">
          <span className="inline-block h-1.5 w-1.5 rounded-full bg-steel" />
          {release.loading ? 'Checking latest release…' : `Latest: ${release.version}`}
        </div>
      </div>

      <div className="mt-6 flex flex-wrap gap-x-5 gap-y-2 text-xs text-steel">
        <span>macOS 13+</span>
        <span>Native SwiftUI</span>
        <span>Zero telemetry</span>
      </div>
    </section>
  )
}
