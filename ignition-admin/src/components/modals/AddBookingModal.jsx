import { useEffect, useMemo, useState } from 'react'
import toast from 'react-hot-toast'
import Modal from '../Modal.jsx'

const GUEST_VALUE = '__guest__'

function formatBookingTimeRange(dateStr, start, end) {
  const d = new Date(`${dateStr}T12:00:00`)
  const datePart = d.toLocaleDateString(undefined, {
    weekday: 'short',
    month: 'short',
    day: 'numeric',
    year: 'numeric',
  })
  return `${datePart} · ${start}–${end}`
}

const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:4000'
const STAFF_API_KEY = import.meta.env.VITE_STAFF_API_KEY || ''

export default function AddBookingModal({ onClose, onSave, branches, users }) {
  const [userId, setUserId] = useState('')
  const [guestName, setGuestName] = useState('')
  const [userEmail, setUserEmail] = useState('')
  const [bookingDate, setBookingDate] = useState(() => new Date().toISOString().slice(0, 10))
  const [branchId, setBranchId] = useState(() => branches[0]?.id ?? '')
  const [slots, setSlots] = useState([])
  const [selectedSlot, setSelectedSlot] = useState(null)
  const [loadingSlots, setLoadingSlots] = useState(false)

  const selectableUsers = useMemo(() => users.filter((u) => !u.blocked), [users])

  const handleUserChange = (e) => {
    const v = e.target.value
    setUserId(v)
    if (v && v !== GUEST_VALUE) {
      const u = users.find((x) => x.id === v)
      setUserEmail(u?.email ?? '')
      setGuestName('')
      if (u?.branchId && branches.some((b) => b.id === u.branchId)) {
        setBranchId(u.branchId)
      }
    } else {
      setUserEmail('')
      if (v === GUEST_VALUE) {
        setGuestName('')
      }
    }
  }

  useEffect(() => {
    const fetchSlots = async () => {
      if (!branchId || !bookingDate) {
        setSlots([])
        return
      }
      setLoadingSlots(true)
      try {
        const res = await fetch(`${API_BASE_URL}/api/bookings/slots?branchId=${branchId}&date=${bookingDate}`, {
          headers: {
            ...(STAFF_API_KEY ? { 'x-staff-key': STAFF_API_KEY } : {}),
          },
        })
        if (!res.ok) throw new Error('Failed to fetch slots')
        const json = await res.json()
        const items = json?.data?.items ?? []
        setSlots(items)
        setSelectedSlot((prev) => {
          if (!prev) return null
          return items.find((it) => it.startTime === prev.startTime && it.status === 'available') ?? null
        })
      } catch (error) {
        setSlots([])
        toast.error(error.message || 'Unable to load slots')
      } finally {
        setLoadingSlots(false)
      }
    }
    fetchSlots()
  }, [branchId, bookingDate])

  const handleSubmit = (e) => {
    e.preventDefault()

    let resolvedName
    if (userId === GUEST_VALUE) {
      resolvedName = guestName.trim()
      if (!resolvedName) {
        toast.error('Enter a name for the guest.')
        return
      }
    } else if (userId) {
      const u = users.find((x) => x.id === userId)
      resolvedName = u?.name?.trim() ?? ''
      if (!resolvedName) {
        toast.error('Select a user.')
        return
      }
    } else {
      toast.error('Select a user from the list, or choose Guest.')
      return
    }

    if (!bookingDate || !selectedSlot) {
      toast.error('Pick an available slot.')
      return
    }

    const branch = branches.find((b) => b.id === branchId)
    const timeRange = formatBookingTimeRange(bookingDate, selectedSlot.startTime, selectedSlot.endTime)

    onSave?.({
      userId: userId && userId !== GUEST_VALUE ? userId : null,
      visitorName: userId === GUEST_VALUE ? resolvedName : null,
      visitorEmail: userId === GUEST_VALUE ? userEmail.trim() || undefined : undefined,
      userName: resolvedName,
      userEmail: userEmail.trim() || undefined,
      bookingDate,
      startTime: selectedSlot.startTime,
      endTime: selectedSlot.endTime,
      branchId,
      timeRange,
      branchName: branch?.name ?? '—',
    })
    onClose()
  }

  const isGuest = userId === GUEST_VALUE

  return (
    <Modal
      title="Add booking"
      onClose={onClose}
      footer={
        <>
          <button type="button" className="btn btn-secondary" onClick={onClose}>
            Cancel
          </button>
          <button type="submit" form="add-booking-form" className="btn btn-primary">
            Save
          </button>
        </>
      }
    >
      <form id="add-booking-form" className="flex flex-col gap-4" onSubmit={handleSubmit}>
        <div>
          <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="bk-user">
            User
          </label>
          <select id="bk-user" className="form-control" value={userId} onChange={handleUserChange} required>
            <option value="">Select user…</option>
            {selectableUsers.map((u) => (
              <option key={u.id} value={u.id}>
                {u.name} ({u.email})
              </option>
            ))}
            <option value={GUEST_VALUE}>Guest (not in list)</option>
          </select>
        </div>

        {isGuest ? (
          <div>
            <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="bk-guest-name">
              Guest name
            </label>
            <input
              id="bk-guest-name"
              className="form-control"
              value={guestName}
              onChange={(e) => setGuestName(e.target.value)}
              placeholder="Full name"
              required={isGuest}
            />
          </div>
        ) : null}

        <div>
          <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="bk-user-email">
            Email
          </label>
          <input
            id="bk-user-email"
            className="form-control"
            type="email"
            value={userEmail}
            onChange={(e) => setUserEmail(e.target.value)}
            placeholder="user@example.com"
          />
        </div>

        <div>
          <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="bk-date">
            Date
          </label>
          <input
            id="bk-date"
            className="form-control max-w-full sm:max-w-xs"
            type="date"
            value={bookingDate}
            onChange={(e) => setBookingDate(e.target.value)}
            required
          />
        </div>

        <div>
          <p className="mb-2 text-sm font-medium text-(--text-primary)">Available slots</p>
          {loadingSlots ? <p className="text-sm text-(--text-muted)">Loading slots…</p> : null}
          <div className="grid grid-cols-2 gap-2 sm:grid-cols-3">
            {slots.map((slot) => {
              const isSelected = selectedSlot?.startTime === slot.startTime
              const isAvailable = slot.status === 'available'
              const label =
                slot.status === 'available' ? 'Available' : slot.status === 'pending' ? 'Pending' : 'Booked'
              return (
                <button
                  key={slot.startTime}
                  type="button"
                  disabled={!isAvailable}
                  onClick={() => setSelectedSlot(slot)}
                  className={[
                    'rounded-lg border px-3 py-2 text-left text-xs',
                    isSelected ? 'border-(--primary-blue) ring-1 ring-(--primary-blue)' : '',
                    slot.status === 'available' ? 'border-emerald-300 bg-emerald-50 text-emerald-700' : '',
                    slot.status === 'pending' ? 'border-amber-300 bg-amber-50 text-amber-700' : '',
                    slot.status === 'booked' ? 'border-rose-300 bg-rose-50 text-rose-700' : '',
                    !isAvailable ? 'cursor-not-allowed opacity-70' : '',
                  ].join(' ')}
                >
                  <div className="font-semibold">{slot.label}</div>
                  <div>{label}</div>
                </button>
              )
            })}
          </div>
        </div>

        <div>
          <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="bk-branch">
            Branch
          </label>
          <select
            id="bk-branch"
            className="form-control"
            value={branchId}
            onChange={(e) => setBranchId(e.target.value)}
            disabled={branches.length === 0}
          >
            {branches.length === 0 ? (
              <option value="">No branches yet — add one first</option>
            ) : (
              branches.map((b) => (
                <option key={b.id} value={b.id}>
                  {b.name}
                </option>
              ))
            )}
          </select>
        </div>
      </form>
    </Modal>
  )
}
