import Modal from '../Modal.jsx'

export default function ProfileModal({ user, onClose }) {
  return (
    <Modal title="Profile" onClose={onClose}>
      <dl className="flex flex-col gap-3 text-sm">
        <div>
          <dt className="text-muted text-xs uppercase tracking-wide">Name</dt>
          <dd className="font-medium text-(--text-primary)">{user.name}</dd>
        </div>
        <div>
          <dt className="text-muted text-xs uppercase tracking-wide">Email</dt>
          <dd className="font-medium text-(--text-primary)">{user.email}</dd>
        </div>
      </dl>
    </Modal>
  )
}
