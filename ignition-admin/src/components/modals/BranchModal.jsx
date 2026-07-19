import { useState } from 'react'
import Modal from '../Modal.jsx'

export default function BranchModal({ onClose, onSave, initial = null }) {
  const isEdit = Boolean(initial?.id)
  const [name, setName] = useState(() => initial?.name ?? '')

  const handleSubmit = (e) => {
    e.preventDefault()
    if (!name.trim()) return
    const payload = { name: name.trim() }
    if (isEdit) onSave?.({ id: initial.id, ...payload })
    else onSave?.(payload)
    onClose()
  }

  return (
    <Modal
      title={isEdit ? 'Edit branch' : 'Add branch'}
      onClose={onClose}
      footer={
        <>
          <button type="button" className="btn btn-secondary" onClick={onClose}>
            Cancel
          </button>
          <button type="submit" form="branch-form" className="btn btn-primary">
            Save
          </button>
        </>
      }
    >
      <form id="branch-form" className="flex flex-col gap-4" onSubmit={handleSubmit}>
        <div>
          <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="branch-name">
            Branch name
          </label>
          <input
            id="branch-name"
            className="form-control"
            value={name}
            onChange={(e) => setName(e.target.value)}
            placeholder="e.g. Downtown"
            required
          />
        </div>
      </form>
    </Modal>
  )
}
