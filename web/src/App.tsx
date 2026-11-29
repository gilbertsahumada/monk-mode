import { Features } from './components/Features'
import { Hero } from './components/Hero'
import { InstallSteps } from './components/InstallSteps'

function App() {
  return (
    <div className="relative min-h-screen overflow-x-hidden bg-background">
      <main className="mx-auto flex w-full max-w-3xl flex-col gap-6 px-5 pb-20 pt-12 sm:px-8 sm:pt-16">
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
