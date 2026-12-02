import { useEffect, useState } from 'react'

const DEMO_SECONDS = 25 * 60

function format(s: number) {
  const m = Math.floor(s / 60)
  const x = s % 60
  return `${String(m).padStart(2, '0')}:${String(x).padStart(2, '0')}`
}

/** Brushed steel disc with an engraved demo countdown and a chrome progress ring. */
export function MetalDial({ size = 260 }: { size?: number }) {
  const [left, setLeft] = useState(DEMO_SECONDS - 17)

  useEffect(() => {
    const id = window.setInterval(() => setLeft((s) => (s <= 1 ? DEMO_SECONDS : s - 1)), 1000)
    return () => window.clearInterval(id)
  }, [])

  const pct = Math.round((left / DEMO_SECONDS) * 1000) / 10
  const ring = `conic-gradient(from 0deg, #F8FAFC 0%, #AEB7C6 ${pct * 0.5}%, #F1F4F9 ${pct}%, #1A1D21 ${pct}%, #1A1D21 100%)`
  const disc = size - 36

  return (
    <div
      className="relative flex items-center justify-center rounded-full"
      style={{ width: size, height: size, background: ring }}
      aria-hidden
    >
      <div className="absolute rounded-full bg-background" style={{ inset: 8 }} />
      <div
        className="brushed-disc relative flex flex-col items-center justify-center"
        style={{ width: disc, height: disc }}
      >
        <span className="engraved text-[10px] font-bold tracking-[0.24em]">REMAINING</span>
        <span className="engraved font-display mt-1 text-[44px] font-bold leading-none tabular-nums">
          {format(left)}
        </span>
        <span className="engraved mt-2 text-xs font-semibold">no pause · no override</span>
      </div>
    </div>
  )
}
