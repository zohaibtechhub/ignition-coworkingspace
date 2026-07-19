import { useState } from 'react'
import { Navigate, useNavigate } from 'react-router-dom'
import toast from 'react-hot-toast'
import { useAuth } from '../context/AuthContext.jsx'
import logo from '../assets/logo.png'

const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:4000'
const STAFF_API_KEY = import.meta.env.VITE_STAFF_API_KEY || ''

export default function LoginPage() {
  const { user, login } = useAuth()
  const navigate = useNavigate()
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [submitting, setSubmitting] = useState(false)

  if (user) return <Navigate to="/dashboard" replace />

  const handleSubmit = async (e) => {
    e.preventDefault()
    if (!String(email).trim() || !String(password).trim()) {
      toast.error('Enter email and password.')
      return
    }

    if (!STAFF_API_KEY) {
      toast.error('Staff key is missing. Set VITE_STAFF_API_KEY.')
      return
    }

    setSubmitting(true)
    try {
      const response = await fetch(`${API_BASE_URL}/api/staff/login`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'x-staff-key': STAFF_API_KEY,
        },
        body: JSON.stringify({
          email: String(email).trim(),
          password: String(password),
        }),
      })

      const payload = await response.json().catch(() => ({}))
      if (!response.ok) {
        throw new Error(payload?.error?.message || 'Login failed')
      }

      const ok = login(payload?.data)
      if (!ok) {
        throw new Error('Invalid login response')
      }

      toast.success('Welcome back')
      navigate('/dashboard', { replace: true })
    } catch (error) {
      toast.error(error.message || 'Unable to login')
    } finally {
      setSubmitting(false)
    }
  }

  return (
    <div className="flex min-h-dvh flex-col items-center justify-center bg-(--bg-main) px-6 py-12">
      <div className="w-full max-w-sm">
        <div className="mb-10 flex justify-center">
          <img src={logo} alt="Ignition" className="h-auto w-full max-w-[220px] object-contain" />
        </div>
        <form className="card flex flex-col gap-5 shadow-md" onSubmit={handleSubmit}>
          <div>
            <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="login-email">
              Email / Username
            </label>
            <input
              id="login-email"
              className="form-control"
              autoComplete="username"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="you@company.com"
            />
          </div>
          <div>
            <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="login-password">
              Password
            </label>
            <input
              id="login-password"
              className="form-control"
              type="password"
              autoComplete="current-password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="••••••••"
            />
          </div>
          <button type="submit" className="btn btn-primary w-full" disabled={submitting}>
            {submitting ? 'Logging in...' : 'Login'}
          </button>
        </form>
      </div>
    </div>
  )
}
