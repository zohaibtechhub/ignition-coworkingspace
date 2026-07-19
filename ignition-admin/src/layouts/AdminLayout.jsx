import { useCallback, useState } from 'react'
import { Outlet } from 'react-router-dom'
import Sidebar from '../components/Sidebar.jsx'
import Topbar from '../components/Topbar.jsx'

export default function AdminLayout() {
  const [mobileNavOpen, setMobileNavOpen] = useState(false)
  const closeMobile = useCallback(() => setMobileNavOpen(false), [])
  const openMobile = useCallback(() => setMobileNavOpen(true), [])

  return (
    <div className="flex min-h-dvh bg-(--bg-main)">
      {mobileNavOpen ? (
        <button
          type="button"
          className="fixed inset-0 z-40 cursor-default bg-slate-900/45 backdrop-blur-[2px] md:hidden"
          aria-label="Close navigation menu"
          onClick={closeMobile}
        />
      ) : null}

      <Sidebar mobileOpen={mobileNavOpen} onMobileClose={closeMobile} />

      <div className="flex min-w-0 flex-1 flex-col">
        <Topbar onOpenNav={openMobile} />
        <main className="flex-1 overflow-auto p-4 sm:p-6">
          <Outlet />
        </main>
      </div>
    </div>
  )
}
