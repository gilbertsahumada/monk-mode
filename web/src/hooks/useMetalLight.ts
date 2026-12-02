import { useEffect } from 'react'

/**
 * Moves the metal highlights with the pointer, like the native apps do
 * (gyroscope on iPhone, pointer on Mac). Writes CSS custom properties on
 * :root that `.brushed-disc` reads. The disc also drifts slowly on its own.
 */
export function useMetalLight() {
  useEffect(() => {
    const root = document.documentElement
    const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches
    let tx = 0
    let ty = 0
    let raf = 0
    const start = performance.now()

    const onMove = (e: PointerEvent) => {
      tx = Math.max(-1, Math.min(1, (e.clientX / window.innerWidth) * 2 - 1)) * 0.6
      ty = Math.max(-1, Math.min(1, (e.clientY / window.innerHeight) * 2 - 1)) * 0.6
    }

    const tick = (now: number) => {
      const drift = reduced ? 0 : (((now - start) / 1000) % 60) * 6
      root.style.setProperty('--disc-angle', `${210 + tx * 90 + ty * 45 + drift}deg`)
      root.style.setProperty('--hx', `${(0.32 + tx * 0.25) * 100}%`)
      root.style.setProperty('--hy', `${(0.24 + ty * 0.2) * 100}%`)
      raf = requestAnimationFrame(tick)
    }

    window.addEventListener('pointermove', onMove, { passive: true })
    raf = requestAnimationFrame(tick)
    return () => {
      window.removeEventListener('pointermove', onMove)
      cancelAnimationFrame(raf)
    }
  }, [])
}
