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
  const [showPassword, setShowPassword] = useState(false)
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
    <div className="flex min-h-dvh items-center justify-center bg-(--bg-main) px-6 py-12">
      <div className="w-full max-w-sm">
        <img src={logo} alt="Ignition" className="mx-auto mb-8 h-16 w-auto object-contain" />
        <h1 className="text-center text-[2rem] leading-tight font-extrabold tracking-tight text-(--ink)">Welcome back</h1>
        <p className="mt-2 mb-8 text-center text-sm text-(--text-secondary)">Sign in to manage branches, members, and bookings.</p>
        <form className="flex flex-col gap-4" onSubmit={handleSubmit}>
          <div>
            <label className="mb-1.5 block text-sm font-medium text-(--text-secondary)" htmlFor="login-email">
              Email
            </label>
            <input
              id="login-email"
              className="form-control"
              autoComplete="username"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="you@email.com"
            />
          </div>
          <div>
            <label className="mb-1.5 block text-sm font-medium text-(--text-secondary)" htmlFor="login-password">
              Password
            </label>
            <div className="relative">
              <input
                id="login-password"
                className="form-control pr-16"
                type={showPassword ? 'text' : 'password'}
                autoComplete="current-password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="Your password"
              />
              <button
                type="button"
                className="absolute top-1/2 right-3 -translate-y-1/2 text-xs font-semibold text-(--text-secondary)"
                onClick={() => setShowPassword((value) => !value)}
              >
                {showPassword ? 'Hide' : 'Show'}
              </button>
            </div>
          </div>
          <button type="submit" className="btn btn-primary mt-2 h-12 w-full" disabled={submitting}>
            {submitting ? 'Signing in...' : 'Sign in'}
          </button>
        </form>
      </div>
    </div>
  )
}
