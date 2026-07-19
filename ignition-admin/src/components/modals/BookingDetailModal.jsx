import Modal from '../Modal.jsx'

export default function BookingDetailModal({ booking, onClose, onApprove, onReject }) {
  if (!booking) return null

  const { userName, userEmail, room, timeRange, branchName, status } = booking

  return (
    <Modal
      title="Booking detail"
      onClose={onClose}
      footer={
        status === 'pending' ? (
          <>
            <button type="button" className="btn btn-secondary" onClick={onClose}>
              Close
            </button>
            <button type="button" className="btn btn-secondary" onClick={() => onReject?.(booking)}>
              Reject
            </button>
            <button type="button" className="btn btn-primary" onClick={() => onApprove?.(booking)}>
              Approve
            </button>
          </>
        ) : (
          <button type="button" className="btn btn-secondary" onClick={onClose}>
            Close
          </button>
        )
      }
    >
      <dl className="flex flex-col gap-3 text-sm">
        <div>
          <dt className="text-muted text-xs uppercase tracking-wide">User</dt>
          <dd className="font-medium text-(--text-primary)">{userName}</dd>
        </div>
        {userEmail ? (
          <div>
            <dt className="text-muted text-xs uppercase tracking-wide">Email</dt>
            <dd className="font-medium text-(--text-primary)">{userEmail}</dd>
          </div>
        ) : null}
        <div>
          <dt className="text-muted text-xs uppercase tracking-wide">Room</dt>
          <dd className="font-medium text-(--text-primary)">{room}</dd>
        </div>
        <div>
          <dt className="text-muted text-xs uppercase tracking-wide">Time</dt>
          <dd className="font-medium text-(--text-primary)">{timeRange}</dd>
        </div>
        {branchName ? (
          <div>
            <dt className="text-muted text-xs uppercase tracking-wide">Branch</dt>
            <dd className="font-medium text-(--text-primary)">{branchName}</dd>
          </div>
        ) : null}
        <div>
          <dt className="text-muted text-xs uppercase tracking-wide">Status</dt>
          <dd>
            <span
              className={
                status === 'approved'
                  ? 'badge badge-success'
                  : status === 'rejected'
                    ? 'badge badge-error'
                    : status === 'cancelled'
                      ? 'badge badge-error'
                      : 'badge badge-warning'
              }
            >
              {status}
            </span>
          </dd>
        </div>
      </dl>
    </Modal>
  )
}
