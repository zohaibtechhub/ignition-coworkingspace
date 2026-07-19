import { useEffect, useState } from 'react'
import toast from 'react-hot-toast'
import { useData } from '../context/DataContext.jsx'

const DAYS = [
  { key: 'mon', label: 'Mon' },
  { key: 'tue', label: 'Tue' },
  { key: 'wed', label: 'Wed' },
  { key: 'thu', label: 'Thu' },
  { key: 'fri', label: 'Fri' },
  { key: 'sat', label: 'Sat' },
  { key: 'sun', label: 'Sun' },
]

const defaultWorkingDays = {
  mon: true,
  tue: true,
  wed: true,
  thu: true,
  fri: true,
  sat: false,
  sun: false,
}

export default function SettingsPage() {
  const { systemSettings, saveSystemSettings } = useData()
  const [maxHours, setMaxHours] = useState('4')
  const [maxBookingsPerMonth, setMaxBookingsPerMonth] = useState('3')
  const [defaultOpen, setDefaultOpen] = useState('09:00')
  const [defaultClose, setDefaultClose] = useState('18:00')
  const [workingDays, setWorkingDays] = useState(() => ({ ...defaultWorkingDays }))
  const [saving, setSaving] = useState(false)

  useEffect(() => {
    setMaxHours(String(systemSettings?.maxBookingHours ?? 4))
    setMaxBookingsPerMonth(String(systemSettings?.maxBookingsPerUserMonth ?? 3))
    setDefaultOpen(String(systemSettings?.defaultOpensAt ?? '09:00'))
    setDefaultClose(String(systemSettings?.defaultClosesAt ?? '18:00'))
    setWorkingDays({ ...defaultWorkingDays, ...(systemSettings?.workingDays ?? {}) })
  }, [systemSettings])

  const toggleDay = (key) => {
    setWorkingDays((prev) => ({ ...prev, [key]: !prev[key] }))
  }

  return (
    <div>
      <h1 className="text-2xl">Settings</h1>

      <form
        className="card mt-6 max-w-lg"
        onSubmit={async (e) => {
          e.preventDefault()
          setSaving(true)
          try {
            await saveSystemSettings({
              maxBookingHours: Number(maxHours),
              maxBookingsPerUserMonth: Number(maxBookingsPerMonth),
              defaultOpensAt: defaultOpen,
              defaultClosesAt: defaultClose,
              workingDays,
            })
            toast.success('Rules saved')
          } catch (error) {
            toast.error(error.message || 'Failed to save rules')
          } finally {
            setSaving(false)
          }
        }}
      >
        <div className="flex flex-col gap-6">
          <div>
            <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="max-hours">
              Max booking hours
            </label>
            <input id="max-hours" className="form-control" type="number" min={1} max={24} value={maxHours} onChange={(e) => setMaxHours(e.target.value)} />
          </div>

          <div>
            <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="max-per-month">
              Max bookings per user per month
            </label>
            <input
              id="max-per-month"
              className="form-control"
              type="number"
              min={1}
              max={999}
              value={maxBookingsPerMonth}
              onChange={(e) => setMaxBookingsPerMonth(e.target.value)}
            />
          </div>

          <div>
            <p className="mb-3 text-sm font-medium text-(--text-primary)">Default working days</p>
            <div className="flex flex-wrap gap-4">
              {DAYS.map(({ key, label }) => (
                <label
                  key={key}
                  className={
                    'flex cursor-pointer items-center gap-2 rounded-lg border px-3 py-2 text-sm font-medium transition-colors hover:border-slate-300 ' +
                    (workingDays[key]
                      ? 'border-[var(--primary-blue)] bg-[color-mix(in_srgb,var(--primary-blue)_10%,transparent)] text-(--text-primary)'
                      : 'border-slate-200/90 bg-(--bg-muted) text-(--text-primary)')
                  }
                >
                  <input
                    type="checkbox"
                    className="h-4 w-4 rounded border-slate-300 accent-[var(--primary-blue)]"
                    checked={workingDays[key]}
                    onChange={() => toggleDay(key)}
                  />
                  {label}
                </label>
              ))}
            </div>
          </div>

          <div>
            <p className="mb-2 text-sm font-medium text-(--text-primary)">Default branch timing</p>
            <div className="flex flex-wrap gap-3">
              <div className="min-w-[8rem] flex-1">
                <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="open">
                  Opens
                </label>
                <input id="open" className="form-control" type="time" value={defaultOpen} onChange={(e) => setDefaultOpen(e.target.value)} />
              </div>
              <div className="min-w-[8rem] flex-1">
                <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="close">
                  Closes
                </label>
                <input id="close" className="form-control" type="time" value={defaultClose} onChange={(e) => setDefaultClose(e.target.value)} />
              </div>
            </div>
          </div>

          <button type="submit" className="btn btn-primary w-fit" disabled={saving}>
            {saving ? 'Saving...' : 'Save rules'}
          </button>
        </div>
      </form>
    </div>
  )
}
