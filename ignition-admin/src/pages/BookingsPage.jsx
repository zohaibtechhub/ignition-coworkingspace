import { useMemo, useState } from 'react'
import toast from 'react-hot-toast'
import { useData } from '../context/DataContext.jsx'
import AddBookingModal from '../components/modals/AddBookingModal.jsx'
import BookingDetailModal from '../components/modals/BookingDetailModal.jsx'
import ConfirmDialog from '../components/modals/ConfirmDialog.jsx'
import { MobileField } from '../components/MobileField.jsx'

function statusBadgeClass(status) {
  if (status === 'approved') return 'badge badge-success'
  if (status === 'rejected' || status === 'cancelled') return 'badge badge-error'
  return 'badge badge-warning'
}

export default function BookingsPage() {
  const { bookings, branches, users, setBookingStatus, addBooking } = useData()
  const [branchFilter, setBranchFilter] = useState('all')
  const [statusFilter, setStatusFilter] = useState('all')
  const [detail, setDetail] = useState(null)
  const [cancelId, setCancelId] = useState(null)
  const [addOpen, setAddOpen] = useState(false)

  const branchNames = useMemo(() => {
    const fromBookings = [...new Set(bookings.map((b) => b.branchName).filter(Boolean))]
    const fromBranches = branches.map((b) => b.name)
    return [...new Set([...fromBookings, ...fromBranches])]
  }, [bookings, branches])

  const filtered = useMemo(() => {
    return bookings.filter((b) => {
      if (branchFilter !== 'all' && b.branchName !== branchFilter) return false
      if (statusFilter !== 'all' && b.status !== statusFilter) return false
      return true
    })
  }, [bookings, branchFilter, statusFilter])

  const openAddBooking = () => {
    if (branches.length === 0) {
      toast.error('Add a branch before creating bookings.')
      return
    }
    setAddOpen(true)
  }

  const empty = <p className="py-10 text-center text-sm text-(--text-muted)">No bookings match filters.</p>

  return (
    <div>
      <div className="flex flex-wrap items-end justify-between gap-4">
        <div>
          <h1 className="text-2xl">Bookings</h1>
        </div>
        <button type="button" className="btn btn-primary shrink-0" onClick={openAddBooking}>
          Add booking
        </button>
      </div>

      <div className="mt-6 flex flex-col gap-4 sm:flex-row sm:flex-wrap sm:items-end">
        <div className="min-w-0 flex-1 sm:min-w-[12rem] sm:flex-initial">
          <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="filter-branch">
            Branch
          </label>
          <select
            id="filter-branch"
            className="form-control w-full sm:!w-auto sm:min-w-[10rem]"
            value={branchFilter}
            onChange={(e) => setBranchFilter(e.target.value)}
          >
            <option value="all">All branches</option>
            {branchNames.map((name) => (
              <option key={name} value={name}>
                {name}
              </option>
            ))}
          </select>
        </div>
        <div className="min-w-0 flex-1 sm:min-w-[12rem] sm:flex-initial">
          <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="filter-status">
            Status
          </label>
          <select
            id="filter-status"
            className="form-control w-full sm:!w-auto sm:min-w-[10rem]"
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value)}
          >
            <option value="all">All statuses</option>
            <option value="pending">Pending</option>
            <option value="approved">Approved</option>
            <option value="rejected">Rejected</option>
            <option value="cancelled">Cancelled</option>
          </select>
        </div>
      </div>

      <div className="mt-6 md:hidden">
        {filtered.length === 0 ? (
          empty
        ) : (
          <ul className="flex flex-col gap-3">
            {filtered.map((b) => (
              <li key={b.id}>
                <article className="card rounded-2xl p-4 shadow-sm">
                  <div className="flex flex-col gap-3">
                    <MobileField label="User">{b.userName}</MobileField>
                    <MobileField label="Email">{b.userEmail ?? '—'}</MobileField>
                    <MobileField label="Room">{b.room}</MobileField>
                    <MobileField label="Time">{b.timeRange}</MobileField>
                    <MobileField label="Branch">{b.branchName}</MobileField>
                    <MobileField label="Status">
                      <span className={statusBadgeClass(b.status)}>{b.status}</span>
                    </MobileField>
                  </div>
                  <div className="mt-4 flex flex-wrap gap-2 border-t border-slate-100 pt-4">
                    <button type="button" className="btn btn-secondary px-3 py-2 text-xs" onClick={() => setDetail(b)}>
                      Open
                    </button>
                    {b.status !== 'cancelled' ? (
                      <button type="button" className="btn btn-secondary px-3 py-2 text-xs" onClick={() => setCancelId(b.id)}>
                        Cancel
                      </button>
                    ) : null}
                  </div>
                </article>
              </li>
            ))}
          </ul>
        )}
      </div>

      <div className="card mt-6 hidden overflow-hidden p-0 md:block md:overflow-x-auto">
        <table className="w-full min-w-[44rem] border-collapse text-left text-sm">
          <thead>
            <tr className="border-b border-[#E5E7EB] bg-(--bg-muted)">
              <th className="px-4 py-3 font-medium">User</th>
              <th className="px-4 py-3 font-medium">Email</th>
              <th className="px-4 py-3 font-medium">Room</th>
              <th className="px-4 py-3 font-medium">Time</th>
              <th className="px-4 py-3 font-medium">Branch</th>
              <th className="px-4 py-3 font-medium">Status</th>
              <th className="px-4 py-3 font-medium text-right">Actions</th>
            </tr>
          </thead>
          <tbody>
            {filtered.length === 0 ? (
              <tr>
                <td colSpan={7} className="px-4 py-8 text-center text-(--text-muted)">
                  No bookings match filters.
                </td>
              </tr>
            ) : (
              filtered.map((b) => (
                <tr key={b.id} className="border-b border-[#E5E7EB] last:border-0">
                  <td className="px-4 py-3 font-medium text-(--text-primary)">{b.userName}</td>
                  <td className="px-4 py-3 text-(--text-secondary)">{b.userEmail ?? '—'}</td>
                  <td className="px-4 py-3 text-(--text-secondary)">{b.room}</td>
                  <td className="px-4 py-3 text-(--text-secondary)">{b.timeRange}</td>
                  <td className="px-4 py-3 text-(--text-secondary)">{b.branchName}</td>
                  <td className="px-4 py-3">
                    <span className={statusBadgeClass(b.status)}>{b.status}</span>
                  </td>
                  <td className="px-4 py-3 text-right">
                    <button type="button" className="btn btn-secondary px-3 py-1.5 text-xs" onClick={() => setDetail(b)}>
                      Open
                    </button>
                    {b.status !== 'cancelled' ? (
                      <button type="button" className="btn btn-secondary ml-2 px-3 py-1.5 text-xs" onClick={() => setCancelId(b.id)}>
                        Cancel
                      </button>
                    ) : null}
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>

      {addOpen ? (
        <AddBookingModal
          onClose={() => setAddOpen(false)}
          onSave={async (data) => {
            await addBooking(data)
            toast.success('Booking added')
          }}
          branches={branches}
          users={users}
        />
      ) : null}

      {detail ? (
        <BookingDetailModal
          booking={detail}
          onClose={() => setDetail(null)}
          onApprove={async (row) => {
            await setBookingStatus(row.id, 'approved')
            setDetail(null)
            toast.success('Booking approved')
          }}
          onReject={async (row) => {
            await setBookingStatus(row.id, 'rejected')
            setDetail(null)
            toast.success('Booking rejected')
          }}
        />
      ) : null}

      <ConfirmDialog
        open={Boolean(cancelId)}
        title="Cancel booking?"
        message="This will free the slot for other members."
        confirmLabel="Cancel booking"
        onCancel={() => setCancelId(null)}
        onConfirm={async () => {
          if (cancelId) {
            await setBookingStatus(cancelId, 'cancelled')
            toast.success('Booking cancelled')
          }
          setCancelId(null)
        }}
      />
    </div>
  )
}
