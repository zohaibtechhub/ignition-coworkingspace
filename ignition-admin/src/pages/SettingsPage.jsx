import { useEffect, useState } from 'react'
import toast from 'react-hot-toast'
import PageHeader from '../components/PageHeader.jsx'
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
  const [extraBookingPrice, setExtraBookingPrice] = useState('100')
  const [defaultOpen, setDefaultOpen] = useState('09:00')
  const [defaultClose, setDefaultClose] = useState('18:00')
  const [workingDays, setWorkingDays] = useState(() => ({ ...defaultWorkingDays }))
  const [saving, setSaving] = useState(false)

  useEffect(() => {
    if (!systemSettings) return;

    setMaxHours(String(systemSettings.maxBookingHours ?? systemSettings.max_booking_hours ?? 4))
    setMaxBookingsPerMonth(String(systemSettings.maxBookingsPerUserMonth ?? systemSettings.max_bookings_per_user_month ?? 3))
    
    // Explicitly check for both camelCase and snake_case properties and avoid nullish coalescing pitfalls
    const priceVal = systemSettings.extraBookingPrice ?? systemSettings.extra_booking_price ?? 0;
   console.log("Setting extraBookingPrice to:", priceVal);
    setExtraBookingPrice(String(priceVal));

    setDefaultOpen(String(systemSettings.defaultOpensAt ?? systemSettings.default_opens_at ?? '09:00'))
    setDefaultClose(String(systemSettings.defaultClosesAt ?? systemSettings.default_closes_at ?? '18:00'))
    setWorkingDays({ ...defaultWorkingDays, ...(systemSettings.workingDays ?? {}) })
  }, [systemSettings])

  const toggleDay = (key) => {
    setWorkingDays((prev) => ({ ...prev, [key]: !prev[key] }))
  }

  return (
    <div>
      <PageHeader title="Settings" description="Limits and hours that apply to every branch." />

      <form
        className="card mt-6 max-w-xl"
        onSubmit={async (e) => {
          e.preventDefault()
          setSaving(true)
          try {
            await saveSystemSettings({
              maxBookingHours: Number(maxHours),
              maxBookingsPerUserMonth: Number(maxBookingsPerMonth),
              extraBookingPrice: Number(extraBookingPrice),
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
            <input
              id="max-hours"
              className="form-control"
              type="number"
              min={1}
              max={24}
              value={maxHours}
              onChange={(e) => setMaxHours(e.target.value)}
            />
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
            <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="extra-price">
              Price per extra booking (PKR)
            </label>
            <input
              id="extra-price"
              className="form-control"
              type="number"
              step="0.01"
              min={0}
              placeholder="0.00"
              value={extraBookingPrice}
              onChange={(e) => setExtraBookingPrice(e.target.value)}
            />
            <p className="mt-1 text-xs text-(--text-secondary)">
              Applied automatically when a user exceeds their monthly booking limit.
            </p>
          </div>

          <div>
            <p className="mb-3 text-sm font-medium text-(--text-primary)">Default working days</p>
            <div className="flex flex-wrap gap-2">
              {DAYS.map(({ key, label }) => (
                <button
                  key={key}
                  type="button"
                  onClick={() => toggleDay(key)}
                  className={
                    'rounded-full border px-3 py-1.5 text-sm font-semibold ' +
                    (workingDays[key]
                      ? 'border-(--ink) bg-(--ink) text-white'
                      : 'border-(--line) bg-white text-(--text-secondary)')
                  }
                >
                  {label}
                </button>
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