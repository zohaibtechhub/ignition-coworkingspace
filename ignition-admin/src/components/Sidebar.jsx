import { useEffect, useRef, useState } from 'react'
import { NavLink, useLocation, useNavigate } from 'react-router-dom'
import { Building2, CalendarDays, LayoutDashboard, LogOut, Settings, UserCog, Users, X } from 'lucide-react'
import toast from 'react-hot-toast'
import { useAuth } from '../context/AuthContext.jsx'
import ConfirmDialog from './modals/ConfirmDialog.jsx'
import logo from '../assets/logo.png'

const navItems = [
  { to: '/dashboard', label: 'Dashboard', Icon: LayoutDashboard },
  { to: '/branches', label: 'Branches', Icon: Building2 },
  { to: '/users', label: 'Users', Icon: Users },
  { to: '/staff', label: 'Staff', Icon: UserCog },
  { to: '/bookings', label: 'Bookings', Icon: CalendarDays },
  { to: '/settings', label: 'Settings', Icon: Settings },
]

export default function Sidebar({ mobileOpen, onMobileClose }) {
  const navigate = useNavigate()
  const location = useLocation()
  const { user, logout } = useAuth()
  const skipCloseOnMount = useRef(true)
  const [confirmLogout, setConfirmLogout] = useState(false)
  const visibleNavItems = user?.role === 'manager' ? navItems.filter((item) => item.to !== '/staff' && item.to !== '/settings') : navItems

  useEffect(() => {
    if (skipCloseOnMount.current) {
      skipCloseOnMount.current = false
      return
    }
    onMobileClose?.()
  }, [location.pathname, onMobileClose])

  const handleLogout = () => {
    setConfirmLogout(false)
    onMobileClose?.()
    logout()
    toast.success('Signed out')
    navigate('/login', { replace: true })
  }

  const navBody = (
    <>
      <div className="flex items-start justify-between gap-3 px-4 pb-4 pt-5">
        <div className="min-w-0">
          <img src={logo} alt="Ignition" className="h-8 w-auto max-w-[9.5rem] object-contain object-left" />
          <p className="mt-4 truncate text-sm font-semibold text-(--text-primary)">{user?.name ?? 'Admin'}</p>
          <p className="truncate text-xs text-(--text-secondary)">{user?.email}</p>
        </div>
        <button
          type="button"
          className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg text-(--text-secondary) hover:bg-(--bg-muted) md:hidden"
          onClick={onMobileClose}
          aria-label="Close menu"
        >
          <X className="h-5 w-5" strokeWidth={1.75} />
        </button>
      </div>

      <nav className="flex flex-1 flex-col gap-1 overflow-y-auto px-3" aria-label="Main navigation">
        {visibleNavItems.map(({ to, label, Icon }) => (
          <NavLink
            key={to}
            to={to}
            className={({ isActive }) =>
              [
                'flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm no-underline transition-colors',
                isActive
                  ? 'bg-(--bg-main) font-semibold text-(--ink) shadow-[inset_3px_0_0_var(--primary-gold)]'
                  : 'font-medium text-(--text-secondary) hover:bg-(--bg-main) hover:text-(--text-primary)',
              ].join(' ')
            }
          >
            <Icon className="h-[18px] w-[18px] shrink-0" strokeWidth={1.75} />
            <span className="truncate">{label}</span>
          </NavLink>
        ))}
      </nav>

      <div className="shrink-0 border-t border-(--line) p-3">
        <button
          type="button"
          className="flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-left text-sm font-medium text-(--error) transition-colors hover:bg-white"
          onClick={() => setConfirmLogout(true)}
        >
          <LogOut className="h-[18px] w-[18px] shrink-0" strokeWidth={1.75} />
          Log out
        </button>
      </div>
    </>
  )

  return (
    <>
      <aside
        className={[
          'fixed inset-y-0 left-0 z-50 flex w-[min(18rem,calc(100vw-3rem))] max-w-[280px] flex-col border-r border-(--line) bg-white transition-transform duration-300 ease-out',
          mobileOpen ? 'max-md:translate-x-0' : 'max-md:-translate-x-full',
          'md:static md:z-0 md:w-60 md:max-w-none md:translate-x-0 md:shrink-0',
        ].join(' ')}
      >
        {navBody}
      </aside>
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
