import { useData } from '../context/DataContext.jsx'

export default function DashboardPage() {
  const { branches, users, bookings } = useData()
  const activeBookings = bookings.filter((b) => b.status === 'pending' || b.status === 'approved').length

  return (
    <div className="min-w-0">
      <h1 className="text-2xl">Dashboard</h1>

      <div className="mt-6 grid min-w-0 grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <div className="card min-w-0">
          <p className="text-xs font-medium uppercase tracking-wide text-muted">Total branches</p>
          <p className="mt-2 text-3xl font-semibold text-(--text-primary)">{branches.length}</p>
        </div>
        <div className="card min-w-0">
          <p className="text-xs font-medium uppercase tracking-wide text-muted">Total users</p>
          <p className="mt-2 text-3xl font-semibold text-(--text-primary)">{users.length}</p>
        </div>
        <div className="card min-w-0">
          <p className="text-xs font-medium uppercase tracking-wide text-muted">Active bookings</p>
          <p className="mt-2 text-3xl font-semibold text-(--text-primary)">{activeBookings}</p>
        </div>
      </div>
    </div>
  )
}
