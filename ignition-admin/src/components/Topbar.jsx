import { useEffect, useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { ChevronDown, Menu, UserRound } from 'lucide-react'
import toast from 'react-hot-toast'
import { useAuth } from '../context/AuthContext.jsx'
import ProfileModal from './modals/ProfileModal.jsx'

export default function Topbar({ onOpenNav = () => {} }) {
  const { user, logout } = useAuth()
  const navigate = useNavigate()
  const [open, setOpen] = useState(false)
  const [profileOpen, setProfileOpen] = useState(false)
  const menuRef = useRef(null)

  useEffect(() => {
    const close = (e) => {
      if (menuRef.current && !menuRef.current.contains(e.target)) setOpen(false)
    }
    document.addEventListener('mousedown', close)
    return () => document.removeEventListener('mousedown', close)
  }, [])

  const handleLogout = () => {
    setOpen(false)
    logout()
    toast.success('Signed out')
    navigate('/login', { replace: true })
  }

  return (
    <>
      <header className="sticky top-0 z-30 flex h-14 shrink-0 items-center justify-between gap-4 border-b border-slate-200/90 bg-white/95 px-4 backdrop-blur-sm sm:h-[3.75rem] sm:px-6">
        <button
          type="button"
          className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-slate-200/80 bg-white text-(--text-primary) shadow-sm transition-colors hover:border-slate-300 hover:bg-(--bg-muted) md:hidden"
          onClick={onOpenNav}
          aria-label="Open navigation menu"
        >
          <Menu className="h-5 w-5" strokeWidth={1.75} />
        </button>

        <div className="flex-1" aria-hidden />

        <div className="relative flex flex-1 justify-end md:flex-initial" ref={menuRef}>
          <button
            type="button"
            className="flex max-w-full items-center gap-2 rounded-xl border border-slate-200/80 bg-white py-2 pl-3 pr-2 text-sm font-medium text-(--text-primary) shadow-sm transition-colors hover:border-slate-300 hover:bg-(--bg-muted)"
            onClick={() => setOpen((v) => !v)}
            aria-expanded={open}
            aria-haspopup="true"
          >
            <UserRound className="h-4 w-4 shrink-0 text-(--text-muted)" strokeWidth={1.75} />
            <span className="max-w-[10rem] truncate">{user?.name ?? 'Admin'}</span>
            <ChevronDown className={`h-4 w-4 shrink-0 text-(--text-muted) transition-transform ${open ? 'rotate-180' : ''}`} strokeWidth={1.75} />
          </button>
          {open ? (
            <div
              className="absolute right-0 top-full z-40 mt-2 w-48 rounded-xl border border-slate-200/90 bg-white py-1 shadow-lg"
              role="menu"
            >
              <button
                type="button"
                className="flex w-full items-center px-4 py-2.5 text-left text-sm text-(--text-primary) transition-colors hover:bg-(--bg-muted)"
                role="menuitem"
                onClick={() => {
                  setOpen(false)
                  setProfileOpen(true)
                }}
              >
                View profile
              </button>
              <button
                type="button"
                className="flex w-full items-center px-4 py-2.5 text-left text-sm text-(--text-primary) transition-colors hover:bg-(--bg-muted)"
                role="menuitem"
                onClick={handleLogout}
              >
                Logout
              </button>
            </div>
          ) : null}
        </div>
      </header>
      {profileOpen && user ? <ProfileModal user={user} onClose={() => setProfileOpen(false)} /> : null}
    </>
  )
}
