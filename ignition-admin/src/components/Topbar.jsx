import { useEffect, useRef, useState } from 'react'
import { useLocation, useNavigate } from 'react-router-dom'
import { ChevronDown, Menu } from 'lucide-react'
import toast from 'react-hot-toast'
import { useAuth } from '../context/AuthContext.jsx'
import ProfileModal from './modals/ProfileModal.jsx'
import ConfirmDialog from './modals/ConfirmDialog.jsx'

const pageTitles = {
  '/dashboard': 'Dashboard',
  '/branches': 'Branches',
  '/users': 'Users',
  '/staff': 'Staff',
  '/bookings': 'Bookings',
  '/settings': 'Settings',
}

export default function Topbar({ onOpenNav = () => {} }) {
  const { user, logout } = useAuth()
  const navigate = useNavigate()
  const location = useLocation()
  const [open, setOpen] = useState(false)
  const [profileOpen, setProfileOpen] = useState(false)
  const [confirmLogout, setConfirmLogout] = useState(false)
  const menuRef = useRef(null)

  useEffect(() => {
    const close = (e) => {
      if (menuRef.current && !menuRef.current.contains(e.target)) setOpen(false)
    }
    document.addEventListener('mousedown', close)
    return () => document.removeEventListener('mousedown', close)
  }, [])

  const handleLogout = () => {
    setConfirmLogout(false)
    logout()
    toast.success('Signed out')
    navigate('/login', { replace: true })
  }

  return (
    <>
      <header className="sticky top-0 z-30 flex h-14 shrink-0 items-center justify-between gap-3 border-b border-(--line) bg-white px-4 sm:px-6">
        <button
          type="button"
          className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl text-(--ink) md:hidden"
          onClick={onOpenNav}
          aria-label="Open navigation menu"
        >
          <Menu className="h-5 w-5" strokeWidth={1.75} />
        </button>

        <p className="truncate text-sm font-semibold text-(--ink)">{pageTitles[location.pathname] ?? 'Ignition'}</p>

        <div className="relative ml-auto" ref={menuRef}>
          <button
            type="button"
            className="flex max-w-full items-center gap-2 rounded-xl px-2 py-2 text-sm font-semibold text-(--ink)"
            onClick={() => setOpen((v) => !v)}
            aria-expanded={open}
            aria-haspopup="true"
          >
            <span className="max-w-[12rem] truncate">{user?.name ?? 'Admin'}</span>
            <ChevronDown className={`h-4 w-4 shrink-0 text-(--text-muted) transition-transform ${open ? 'rotate-180' : ''}`} strokeWidth={1.75} />
          </button>
          {open ? (
            <div className="absolute right-0 top-full z-40 mt-1 w-44 overflow-hidden rounded-xl border border-(--line) bg-white py-1" role="menu">
              <button
                type="button"
                className="flex w-full items-center px-3 py-2.5 text-left text-sm text-(--text-primary) hover:bg-(--bg-main)"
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
                className="flex w-full items-center px-3 py-2.5 text-left text-sm text-(--error) hover:bg-(--bg-main)"
                role="menuitem"
                onClick={() => {
                  setOpen(false)
                  setConfirmLogout(true)
                }}
              >
                Log out
              </button>
            </div>
          ) : null}
        </div>
      </header>
      {profileOpen && user ? <ProfileModal user={user} onClose={() => setProfileOpen(false)} /> : null}
      <ConfirmDialog
        open={confirmLogout}
        title="Log out"
        message="Sign out of the admin account?"
        confirmLabel="Log out"
        danger
        onCancel={() => setConfirmLogout(false)}
        onConfirm={handleLogout}
      />
    </>
  )
}
