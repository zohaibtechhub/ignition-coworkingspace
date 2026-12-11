import { createContext, useContext, useEffect, useMemo, useState } from 'react'
import { useAuth } from './AuthContext.jsx'

function uid() {
  return crypto.randomUUID()
}

const DataContext = createContext(null)
const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:4000'
const STAFF_API_KEY = import.meta.env.VITE_STAFF_API_KEY || ''

const withStaffHeaders = (headers = {}, staffId) => ({
  ...headers,
  ...(STAFF_API_KEY ? { 'x-staff-key': STAFF_API_KEY } : {}),
  ...(staffId ? { 'x-staff-id': String(staffId) } : {}),
})

export function DataProvider({ children }) {
  const { user } = useAuth()
  const staffId = user?.id ?? null
  const [branches, setBranches] = useState([])
  const [users, setUsers] = useState([])
  const [managers, setManagers] = useState([])
  const [bookings, setBookings] = useState([])
  const [systemSettings, setSystemSettings] = useState({
    maxBookingHours: 4,
    maxBookingsPerUserMonth: 3,
    defaultOpensAt: '09:00',
    defaultClosesAt: '18:00',
    workingDays: {
      mon: true,
      tue: true,
      wed: true,
      thu: true,
      fri: true,
      sat: false,
      sun: false,
    },
  })

  const fetchBranches = async (page = 1, limit = 100) => {
    const res = await fetch(`${API_BASE_URL}/api/branches?page=${page}&limit=${limit}`, {
      headers: withStaffHeaders(),
    })
    if (!res.ok) throw new Error('Failed to fetch branches')
    const json = await res.json()
    const items = json?.data?.items ?? []
    setBranches(items)
  }

  const addBranch = async (data) => {
    const res = await fetch(`${API_BASE_URL}/api/branches`, {
      method: 'POST',
      headers: withStaffHeaders({ 'Content-Type': 'application/json' }),
      body: JSON.stringify(data),
    })
    if (!res.ok) {
      const payload = await res.json().catch(() => ({}))
      throw new Error(payload?.error?.message || 'Failed to add branch')
    }
    const json = await res.json()
    setBranches((prev) => [json.data, ...prev])
    return json.data
  }

  const updateBranch = async (id, data) => {
    const res = await fetch(`${API_BASE_URL}/api/branches/${id}`, {
      method: 'PATCH',
      headers: withStaffHeaders({ 'Content-Type': 'application/json' }),
      body: JSON.stringify(data),
    })
    if (!res.ok) {
      const payload = await res.json().catch(() => ({}))
      throw new Error(payload?.error?.message || 'Failed to update branch')
    }
    const json = await res.json()
    const updated = json.data
    setBranches((prev) => prev.map((b) => (b.id === id ? updated : b)))
    return updated
  }

  const removeBranch = async (id) => {
    const res = await fetch(`${API_BASE_URL}/api/branches/${id}`, {
      method: 'DELETE',
      headers: withStaffHeaders({ 'Content-Type': 'application/json' }),
    })
    if (!res.ok) {
      const payload = await res.json().catch(() => ({}))
      throw new Error(payload?.error?.message || 'Failed to remove branch')
    }
    setBranches((prev) => prev.filter((b) => b.id !== id))
    return true
  }

  const fetchUsers = async (page = 1, limit = 100) => {
    const res = await fetch(`${API_BASE_URL}/api/users?page=${page}&limit=${limit}`, {
      headers: withStaffHeaders(),
    })
    if (!res.ok) throw new Error('Failed to fetch users')
    const json = await res.json()
    const items = json?.data?.items ?? []
    setUsers(items)
  }

  const addUser = async (data) => {
    const res = await fetch(`${API_BASE_URL}/api/users`, {
      method: 'POST',
      headers: withStaffHeaders({ 'Content-Type': 'application/json' }),
      body: JSON.stringify(data),
    })
    if (!res.ok) {
      const payload = await res.json().catch(() => ({}))
      throw new Error(payload?.error?.message || 'Failed to add user')
    }
    const json = await res.json()
    setUsers((prev) => [json.data, ...prev])
    return json.data
  }

  const updateUser = async (id, data) => {
    const res = await fetch(`${API_BASE_URL}/api/users/${id}`, {
      method: 'PATCH',
      headers: withStaffHeaders({ 'Content-Type': 'application/json' }),
      body: JSON.stringify(data),
    })
    if (!res.ok) {
      const payload = await res.json().catch(() => ({}))
      throw new Error(payload?.error?.message || 'Failed to update user')
    }
    const json = await res.json()
    const updated = json.data
    setUsers((prev) => prev.map((u) => (u.id === id ? updated : u)))
    return updated
  }

  const changeUserPassword = async (id, password) => {
    const res = await fetch(`${API_BASE_URL}/api/users/${id}/password`, {
      method: 'PATCH',
      headers: withStaffHeaders({ 'Content-Type': 'application/json' }),
      body: JSON.stringify({ password }),
    })
    if (!res.ok) {
      const payload = await res.json().catch(() => ({}))
      throw new Error(payload?.error?.message || 'Failed to change user password')
    }
    return true
  }

  const toggleUserBlock = async (id) => {
    const res = await fetch(`${API_BASE_URL}/api/users/${id}/toggle-block`, {
      method: 'PATCH',
      headers: withStaffHeaders({ 'Content-Type': 'application/json' }),
    })
    if (!res.ok) {
      const payload = await res.json().catch(() => ({}))
      throw new Error(payload?.error?.message || 'Failed to update user status')
    }
    const json = await res.json()
    const updated = json.data
    setUsers((prev) => prev.map((u) => (u.id === id ? updated : u)))
    return updated
  }

  const removeUser = async (id) => {
    const res = await fetch(`${API_BASE_URL}/api/users/${id}`, {
      method: 'DELETE',
      headers: withStaffHeaders({ 'Content-Type': 'application/json' }),
    })
    if (!res.ok) {
      const payload = await res.json().catch(() => ({}))
      throw new Error(payload?.error?.message || 'Failed to remove user')
    }
    setUsers((prev) => prev.filter((u) => u.id !== id))
    return true
  }

  const fetchManagers = async (page = 1, limit = 100) => {
    const res = await fetch(`${API_BASE_URL}/api/staff?page=${page}&limit=${limit}`, {
      headers: withStaffHeaders(),
    })
    if (!res.ok) throw new Error('Failed to fetch staff list')
    const json = await res.json()
    const items = json?.data?.items ?? []
    setManagers(items)
  }

  useEffect(() => {
    fetchBranches().catch(() => {
      setBranches([])
    })
    fetchUsers().catch(() => {
      setUsers([])
    })
    fetchManagers().catch(() => {
      // Keep UI usable even if backend is not running.
      setManagers([])
    })
    fetchSystemSettings().catch(() => {})
  }, [])

  useEffect(() => {
    fetchBookings().catch(() => {
      setBookings([])
    })
  }, [staffId])

  const addManager = async (data) => {
    const res = await fetch(`${API_BASE_URL}/api/staff`, {
      method: 'POST',
      headers: withStaffHeaders({ 'Content-Type': 'application/json' }),
      body: JSON.stringify(data),
    })

    if (!res.ok) {
      const payload = await res.json().catch(() => ({}))
      throw new Error(payload?.error?.message || 'Failed to add staff')
    }

    const json = await res.json()
    setManagers((prev) => [json.data, ...prev])
    return json.data
  }

  const updateManager = async (id, data) => {
    const res = await fetch(`${API_BASE_URL}/api/staff/${id}`, {
      method: 'PATCH',
      headers: withStaffHeaders({ 'Content-Type': 'application/json' }),
      body: JSON.stringify(data),
    })

    if (!res.ok) {
      const payload = await res.json().catch(() => ({}))
      throw new Error(payload?.error?.message || 'Failed to update staff')
    }

    const json = await res.json()
    const updated = json.data
    setManagers((prev) => prev.map((m) => (m.id === id ? updated : m)))
    return updated
  }

  const changeManagerPassword = async (id, password) => {
    const res = await fetch(`${API_BASE_URL}/api/staff/${id}/password`, {
      method: 'PATCH',
      headers: withStaffHeaders({ 'Content-Type': 'application/json' }),
      body: JSON.stringify({ password }),
    })
    if (!res.ok) {
      const payload = await res.json().catch(() => ({}))
      throw new Error(payload?.error?.message || 'Failed to change staff password')
    }
    return true
  }

  const toggleManager = async (id) => {
    const res = await fetch(`${API_BASE_URL}/api/staff/${id}/toggle-status`, {
      method: 'PATCH',
      headers: withStaffHeaders({ 'Content-Type': 'application/json' }),
    })
    if (!res.ok) {
      const payload = await res.json().catch(() => ({}))
      throw new Error(payload?.error?.message || 'Failed to update staff status')
    }

    const json = await res.json()
    const updated = json.data
    setManagers((prev) => prev.map((m) => (m.id === id ? updated : m)))
    return updated
  }

  const removeManager = async (id) => {
    const res = await fetch(`${API_BASE_URL}/api/staff/${id}`, {
      method: 'DELETE',
      headers: withStaffHeaders({ 'Content-Type': 'application/json' }),
    })
    if (!res.ok) {
      const payload = await res.json().catch(() => ({}))
      throw new Error(payload?.error?.message || 'Failed to remove staff')
    }

    setManagers((prev) => prev.filter((m) => m.id !== id))
    return true
  }

  const fetchSystemSettings = async () => {
    const res = await fetch(`${API_BASE_URL}/api/system-settings`, {
      headers: withStaffHeaders(),
    })
    if (!res.ok) throw new Error('Failed to fetch system settings')
    const json = await res.json()
    const data = json?.data
    if (!data) return null

    const normalized = {
      maxBookingHours: Number(data.maxBookingHours ?? 4),
      maxBookingsPerUserMonth: Number(data.maxBookingsPerUserMonth ?? 3),
      extraBookingPrice: Number(data.extraBookingPrice ?? data.extra_booking_price ?? 100),
      defaultOpensAt: String(data.defaultOpensAt ?? '09:00'),
      defaultClosesAt: String(data.defaultClosesAt ?? '18:00'),
      workingDays: {
        mon: Boolean(data?.workingDays?.mon ?? true),
        tue: Boolean(data?.workingDays?.tue ?? true),
        wed: Boolean(data?.workingDays?.wed ?? true),
        thu: Boolean(data?.workingDays?.thu ?? true),
        fri: Boolean(data?.workingDays?.fri ?? true),
        sat: Boolean(data?.workingDays?.sat ?? false),
        sun: Boolean(data?.workingDays?.sun ?? false),
      },
    }
    setSystemSettings(normalized)
    return normalized
  }

  const saveSystemSettings = async (payload) => {
    const res = await fetch(`${API_BASE_URL}/api/system-settings`, {
      method: 'PUT',
      headers: withStaffHeaders({ 'Content-Type': 'application/json' }),
      body: JSON.stringify(payload),
    })
    if (!res.ok) {
      const body = await res.json().catch(() => ({}))
      throw new Error(body?.error?.message || 'Failed to save system settings')
    }

    const json = await res.json()
    const data = json?.data
    const normalized = {
      maxBookingHours: Number(data.maxBookingHours ?? 4),
      maxBookingsPerUserMonth: Number(data.maxBookingsPerUserMonth ?? 3),
      extraBookingPrice: Number(data.extraBookingPrice ?? data.extra_booking_price ?? 100),
      defaultOpensAt: String(data.defaultOpensAt ?? '09:00'),
      defaultClosesAt: String(data.defaultClosesAt ?? '18:00'),
      workingDays: {
        mon: Boolean(data?.workingDays?.mon ?? true),
        tue: Boolean(data?.workingDays?.tue ?? true),
        wed: Boolean(data?.workingDays?.wed ?? true),
        thu: Boolean(data?.workingDays?.thu ?? true),
        fri: Boolean(data?.workingDays?.fri ?? true),
        sat: Boolean(data?.workingDays?.sat ?? false),
        sun: Boolean(data?.workingDays?.sun ?? false),
      },
    }
    setSystemSettings(normalized)
    return normalized
  }

  const fetchBookings = async (page = 1, limit = 100) => {
    const res = await fetch(`${API_BASE_URL}/api/bookings?page=${page}&limit=${limit}`, {
      headers: withStaffHeaders({}, staffId),
    })
    if (!res.ok) throw new Error('Failed to fetch bookings')
    const json = await res.json()
    const items = json?.data?.items ?? []
    setBookings(items)
  }

  const setBookingStatus = async (id, status) => {
    const res = await fetch(`${API_BASE_URL}/api/bookings/${id}/status`, {
      method: 'PATCH',
      headers: withStaffHeaders({ 'Content-Type': 'application/json' }, staffId),
      body: JSON.stringify({ status }),
    })
    if (!res.ok) {
      const payload = await res.json().catch(() => ({}))
      throw new Error(payload?.error?.message || 'Failed to update booking status')
    }
    setBookings((prev) => prev.map((b) => (b.id === id ? { ...b, status } : b)))
  }

  const addBooking = async (data) => {
    const res = await fetch(`${API_BASE_URL}/api/bookings`, {
      method: 'POST',
      headers: withStaffHeaders({ 'Content-Type': 'application/json' }, staffId),
      body: JSON.stringify(data),
    })
    if (!res.ok) {
      const payload = await res.json().catch(() => ({}))
      throw new Error(payload?.error?.message || 'Failed to add booking')
    }
    const json = await res.json()
    setBookings((prev) => [json.data, ...prev])
    return json.data
  }

  const value = useMemo(
    () => ({
      branches,
      users,
      managers,
      bookings,
      systemSettings,
      addBranch,
      updateBranch,
      removeBranch,
      fetchBranches,
      addUser,
      updateUser,
      changeUserPassword,
      toggleUserBlock,
      removeUser,
      fetchUsers,
      addManager,
      updateManager,
      changeManagerPassword,
      toggleManager,
      removeManager,
      fetchManagers,
      fetchSystemSettings,
      saveSystemSettings,
      fetchBookings,
      setBookingStatus,
      addBooking,
    }),
    [branches, users, managers, bookings, systemSettings],
  )

  return <DataContext.Provider value={value}>{children}</DataContext.Provider>
}

export function useData() {
  const ctx = useContext(DataContext)
  if (!ctx) throw new Error('useData must be used within DataProvider')
  return ctx
}
