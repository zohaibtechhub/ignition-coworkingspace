import { createContext, useContext, useEffect, useMemo, useState } from 'react'

const AuthContext = createContext(null)
const AUTH_STORAGE_KEY = 'ignition_admin_user'

function readStoredUser() {
  try {
    const raw = localStorage.getItem(AUTH_STORAGE_KEY)
    if (!raw) return null
    const parsed = JSON.parse(raw)
    if (!parsed || typeof parsed !== 'object') return null
    if (!String(parsed.email ?? '').trim()) return null
    return parsed
  } catch {
    return null
  }
}

export function AuthProvider({ children }) {
  const [user, setUser] = useState(() => readStoredUser())

  useEffect(() => {
    if (!user) {
      localStorage.removeItem(AUTH_STORAGE_KEY)
      return
    }
    localStorage.setItem(AUTH_STORAGE_KEY, JSON.stringify(user))
  }, [user])

  const login = (staffUser) => {
    if (!staffUser || typeof staffUser !== 'object') return false

    const email = String(staffUser.email ?? '').trim()
    if (!email) return false

    setUser({
      id: staffUser.id ?? null,
      email,
      name: String(staffUser.name ?? 'Staff'),
      role: String(staffUser.role ?? 'manager'),
      branchId: staffUser.branchId ?? null,
    })
    return true
  }

  const logout = () => setUser(null)

  const value = useMemo(() => ({ user, login, logout }), [user])

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>
}

export function useAuth() {
  const ctx = useContext(AuthContext)
  if (!ctx) throw new Error('useAuth must be used within AuthProvider')
  return ctx
}
