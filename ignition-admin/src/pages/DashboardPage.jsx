import { Link } from 'react-router-dom'
import { useData } from '../context/DataContext.jsx'
import PageHeader from '../components/PageHeader.jsx'

function StatCard({ label, value, hint }) {
  return (
    <div className="card min-w-0">
      <p className="text-xs font-semibold tracking-[0.12em] text-(--primary-gold) uppercase">{label}</p>
      <p className="mt-2 text-3xl font-extrabold tracking-tight text-(--ink)">{value}</p>
      <p className="mt-1 text-sm text-(--text-secondary)">{hint}</p>
    </div>
  )
}

function statusClass(status) {
  if (status === 'approved') return 'badge badge-success'
  if (status === 'rejected' || status === 'cancelled') return 'badge badge-error'
  return 'badge badge-warning'
}

export default function DashboardPage() {
  const { branches, users, bookings } = useData()
  const activeBookings = bookings.filter((b) => b.status === 'pending' || b.status === 'approved').length
  const pending = bookings.filter((b) => b.status === 'pending' || b.status === 'requested_more').length
  const recent = bookings.slice(0, 6)

  return (
    <div className="min-w-0">
      <PageHeader title="Dashboard" description="Branches, members, and bookings at a glance." />

      <div className="mt-6 grid min-w-0 grid-cols-1 gap-3 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard label="Branches" value={branches.length} hint="Locations you manage" />
        <StatCard label="Users" value={users.length} hint="Member accounts" />
        <StatCard label="Active" value={activeBookings} hint="Pending or approved" />
        <StatCard label="Waiting" value={pending} hint="Need a decision" />
      </div>

      <section className="card mt-6 overflow-hidden p-0">
        <div className="flex items-center justify-between gap-3 px-4 py-3">
          <h2 className="text-sm font-semibold text-(--ink)">Latest bookings</h2>
          <Link to="/bookings" className="text-sm font-semibold text-(--ink) no-underline">
            View all
          </Link>
        </div>
        {recent.length === 0 ? (
          <p className="px-4 pb-6 text-sm text-(--text-muted)">No bookings yet.</p>
        ) : (
          <table className="data-table">
            <thead>
              <tr>
                <th>Member</th>
                <th className="hidden sm:table-cell">When</th>
                <th className="hidden md:table-cell">Branch</th>
                <th>Status</th>
              </tr>
            </thead>
            <tbody>
              {recent.map((booking) => (
                <tr key={booking.id}>
                  <td className="cell-strong">{booking.userName}</td>
                  <td className="hidden sm:table-cell">{booking.timeRange}</td>
                  <td className="hidden md:table-cell">{booking.branchName}</td>
                  <td>
                    <span className={statusClass(booking.status)}>{booking.status}</span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </section>
    </div>
  )
}
