import { Features } from './components/Features'
import { Hero } from './components/Hero'
import { InstallSteps } from './components/InstallSteps'
import { useMetalLight } from './hooks/useMetalLight'

function App() {
  useMetalLight()
  return (
    <div className="relative min-h-screen overflow-x-hidden">
      <main className="mx-auto flex w-full max-w-3xl flex-col gap-6 px-5 pb-20 pt-10 sm:px-8 sm:pt-14">
        <Hero />
        <Features />
        <InstallSteps />
        <Footer />
      </main>
    </div>
  )
}

function Footer() {
  return (
    <footer className="pt-4 text-center text-xs text-steel">
      © {new Date().getFullYear()} Null Mode · No pause. No override. The timer is the only way out.
    </footer>
  )
}

export default App
