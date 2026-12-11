import Modal from '../Modal.jsx'

export default function ConfirmDialog({
  open,
  title = 'Are you sure?',
  message,
  confirmLabel = 'Confirm',
  danger = false,
  onConfirm,
  onCancel,
}) {
  if (!open) return null

  return (
    <Modal
      title={title}
      onClose={onCancel}
      footer={
        <>
          <button type="button" className="btn btn-secondary w-full" onClick={onCancel}>
            Cancel
          </button>
          <button type="button" className={`btn w-full ${danger ? 'btn-danger' : 'btn-primary'}`} onClick={onConfirm}>
            {confirmLabel}
          </button>
        </>
      }
    >
      {message ? <p className="text-sm leading-relaxed text-(--text-secondary)">{message}</p> : null}
    </Modal>
  )
}
