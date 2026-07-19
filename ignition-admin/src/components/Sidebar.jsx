import { useEffect, useRef } from 'react'
import { NavLink, useLocation, useNavigate } from 'react-router-dom'
import { Building2, CalendarDays, LayoutDashboard, LogOut, Settings, UserCog, Users, X } from 'lucide-react'
import toast from 'react-hot-toast'
import { useAuth } from '../context/AuthContext.jsx'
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
  const visibleNavItems = user?.role === 'manager' ? navItems.filter((item) => item.to !== '/staff' && item.to !== '/settings') : navItems

  useEffect(() => {
    if (skipCloseOnMount.current) {
      skipCloseOnMount.current = false
      return
    }
    onMobileClose?.()
  }, [location.pathname, onMobileClose])

  const handleLogout = () => {
    onMobileClose?.()
    logout()
    toast.success('Signed out')
    navigate('/login', { replace: true })
  }

  const navBody = (
    <>
      <div className="flex h-16 shrink-0 items-center justify-between border-b border-slate-200/90 px-4 md:h-[4.25rem] md:px-5">
        <NavLink
          to="/dashboard"
          className="flex min-w-0 shrink items-center py-1 no-underline"
          onClick={onMobileClose}
        >
          <img src={logo} alt="Ignition" className="h-8 w-auto max-w-[10.5rem] object-contain object-left md:h-9" />
        </NavLink>
        <button
          type="button"
          className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg text-(--text-secondary) transition-colors hover:bg-(--bg-muted) md:hidden"
          onClick={onMobileClose}
          aria-label="Close menu"
        >
          <X className="h-5 w-5" strokeWidth={1.75} />
        </button>
      </div>

      <nav className="flex flex-1 flex-col gap-0.5 overflow-y-auto p-3 md:p-4" aria-label="Main navigation">
        {visibleNavItems.map(({ to, label, Icon }) => (
          <NavLink
            key={to}
            to={to}
            className={({ isActive }) =>
              [
                'group flex items-center gap-3 rounded-xl border-l-[3px] py-2.5 pl-[13px] pr-3 text-sm font-medium no-underline transition-colors duration-200',
                isActive
                  ? 'border-l-[var(--primary-blue)] bg-[color-mix(in_srgb,var(--primary-blue)_9%,transparent)] text-[var(--primary-blue)]'
                  : 'border-l-transparent text-(--text-secondary) hover:border-l-slate-200 hover:bg-(--bg-muted) hover:text-(--text-primary)',
              ].join(' ')
            }
          >
            <Icon className="h-5 w-5 shrink-0 opacity-90" strokeWidth={1.75} />
            <span className="truncate">{label}</span>
          </NavLink>
        ))}
      </nav>

      <div className="shrink-0 border-t border-slate-200/90 p-3 md:p-4">
        <button
          type="button"
          className="flex w-full items-center gap-3 rounded-xl border border-transparent px-3 py-2.5 text-left text-sm font-medium text-(--text-secondary) transition-colors hover:border-slate-200 hover:bg-(--bg-muted) hover:text-(--text-primary)"
          onClick={handleLogout}
        >
          <LogOut className="h-5 w-5 shrink-0" strokeWidth={1.75} />
          Logout
        </button>
      </div>
    </>
  )

  return (
    <aside
      className={[
        'fixed inset-y-0 left-0 z-50 flex w-[min(17.5rem,calc(100vw-3rem))] max-w-[280px] flex-col bg-white shadow-[4px_0_24px_rgba(15,23,42,0.08)] transition-transform duration-300 ease-out',
        'max-md:border-r max-md:border-slate-200/80',
        mobileOpen ? 'max-md:translate-x-0' : 'max-md:-translate-x-full',
        'md:static md:z-0 md:w-60 md:max-w-none md:translate-x-0 md:shrink-0 md:shadow-none md:shadow-[inset_-1px_0_0_rgba(15,23,42,0.06)]',
      ].join(' ')}
    >
      {navBody}
    </aside>
  )
}
