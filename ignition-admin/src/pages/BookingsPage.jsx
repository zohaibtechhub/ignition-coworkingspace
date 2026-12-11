import { useMemo, useState } from 'react'
import toast from 'react-hot-toast'
import { useAuth } from '../context/AuthContext.jsx'
import { useData } from '../context/DataContext.jsx'
import AddBookingModal from '../components/modals/AddBookingModal.jsx'
import BookingDetailModal from '../components/modals/BookingDetailModal.jsx'
import ConfirmDialog from '../components/modals/ConfirmDialog.jsx'
import PageHeader from '../components/PageHeader.jsx'
import RowMenu from '../components/RowMenu.jsx'

function statusBadgeClass(status) {
  if (status === 'approved') return 'badge badge-success'
  if (status === 'requested_more') return 'badge badge-info'
  if (status === 'rejected' || status === 'cancelled') return 'badge badge-error'
  return 'badge badge-warning'
}

function formatStatusLabel(status) {
  if (status === 'requested_more') return 'Requested More'
  return status ? status.charAt(0).toUpperCase() + status.slice(1) : ''
}

export default function BookingsPage() {
  const { user } = useAuth()
  const { bookings, branches, users, setBookingStatus, addBooking } = useData()
  const branchScoped = user?.role === 'manager' || user?.role === 'office_boy'
  const ownBranches = useMemo(() => {
    if (!branchScoped) return branches
    return branches.filter((b) => String(b.id) === String(user?.branchId ?? ''))
  }, [branchScoped, branches, user?.branchId])
  const [branchFilter, setBranchFilter] = useState('all')
  const [statusFilter, setStatusFilter] = useState('all')
  const [detail, setDetail] = useState(null)
  const [cancelId, setCancelId] = useState(null)
  const [addOpen, setAddOpen] = useState(false)

  const branchNames = useMemo(() => {
    const fromBookings = [...new Set(bookings.map((b) => b.branchName).filter(Boolean))]
    const fromBranches = (branchScoped ? ownBranches : branches).map((b) => b.name)
    return [...new Set([...fromBookings, ...fromBranches])]
  }, [bookings, branches, branchScoped, ownBranches])

  const filtered = useMemo(() => {
    return bookings.filter((b) => {
      if (branchFilter !== 'all' && b.branchName !== branchFilter) return false
      if (statusFilter !== 'all' && b.status !== statusFilter) return false
      return true
    })
  }, [bookings, branchFilter, statusFilter])

  const openAddBooking = () => {
    if ((branchScoped ? ownBranches : branches).length === 0) {
      toast.error(branchScoped ? 'Your account has no branch assigned.' : 'Add a branch before creating bookings.')
      return
    }
    setAddOpen(true)
  }

  const empty = <p className="py-10 text-center text-sm text-(--text-muted)">No bookings match filters.</p>

  return (
    <div>
      <PageHeader title="Bookings" description="Requests from members, including extra bookings.">
        <button type="button" className="btn btn-primary shrink-0" onClick={openAddBooking}>
          Add booking
        </button>
      </PageHeader>

      <div className="mt-6 flex flex-col gap-3 sm:flex-row sm:flex-wrap">
        {branchScoped ? null : (
        <select
          id="filter-branch"
          aria-label="Branch"
          className="form-control w-full sm:!w-auto sm:min-w-[12rem]"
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
        )}
        <select
          id="filter-status"
          aria-label="Status"
          className="form-control w-full sm:!w-auto sm:min-w-[12rem]"
          value={statusFilter}
          onChange={(e) => setStatusFilter(e.target.value)}
        >
          <option value="all">All statuses</option>
          <option value="pending">Pending</option>
          <option value="requested_more">Requested more</option>
          <option value="approved">Approved</option>
          <option value="rejected">Rejected</option>
          <option value="cancelled">Cancelled</option>
        </select>
      </div>

      <div className="mt-6 md:hidden">
        {filtered.length === 0 ? (
          empty
        ) : (
          <ul className="flex flex-col gap-3">
            {filtered.map((b) => (
              <li key={b.id}>
                <article className="card p-4">
                  <div className="flex items-start justify-between gap-3">
                    <div className="min-w-0">
                      <p className="truncate font-semibold text-(--ink)">{b.userName}</p>
                      <p className="truncate text-sm text-(--text-secondary)">{b.timeRange}</p>
                    </div>
                    <RowMenu
                      items={[
                        { label: 'Open', onClick: () => setDetail(b) },
                        ...(b.status !== 'cancelled'
                          ? [{ label: 'Cancel', danger: true, onClick: () => setCancelId(b.id) }]
                          : []),
                      ]}
                    />
                  </div>
                  <div className="mt-3 flex flex-wrap items-center gap-2">
                    <span className="text-sm text-(--text-secondary)">{b.branchName}</span>
                    <span className={statusBadgeClass(b.status)}>{formatStatusLabel(b.status)}</span>
                    {b.isExtraBooking ? <span className="badge badge-info">Extra · PKR {b.price}</span> : null}
                  </div>
                </article>
              </li>
            ))}
          </ul>
        )}
      </div>

      <div className="card mt-6 hidden overflow-hidden p-0 md:block md:overflow-x-auto">
        <table className="data-table min-w-[48rem]">
          <thead>
            <tr>
              <th>User</th>
              <th>Time</th>
              <th>Branch</th>
              <th>Type</th>
              <th>Status</th>
              <th className="text-right">Actions</th>
            </tr>
          </thead>
          <tbody>
            {filtered.length === 0 ? (
              <tr>
                <td colSpan={6} className="px-4 py-8 text-center text-(--text-muted)">
                  No bookings match filters.
                </td>
              </tr>
            ) : (
              filtered.map((b) => (
                <tr key={b.id}>
                  <td className="cell-strong">
                    <div>{b.userName}</div>
                    <div className="text-xs font-normal text-(--text-muted)">{b.userEmail ?? '—'}</div>
                  </td>
                  <td>{b.timeRange}</td>
                  <td>{b.branchName}</td>
                  <td>{b.isExtraBooking ? <span className="badge badge-info">Extra · PKR {b.price}</span> : 'Standard'}</td>
                  <td>
                    <span className={statusBadgeClass(b.status)}>{formatStatusLabel(b.status)}</span>
                  </td>
                  <td className="text-right">
                    <RowMenu
                      items={[
                        { label: 'Open', onClick: () => setDetail(b) },
                        ...(b.status !== 'cancelled'
                          ? [{ label: 'Cancel', danger: true, onClick: () => setCancelId(b.id) }]
                          : []),
                      ]}
                    />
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
          branches={branchScoped ? ownBranches : branches}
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
        danger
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