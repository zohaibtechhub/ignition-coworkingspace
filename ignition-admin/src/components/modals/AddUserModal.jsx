import { useState } from 'react'
import Modal from '../Modal.jsx'

export default function AddUserModal({ onClose, onSave, branches, initial = null }) {
  const isEdit = Boolean(initial?.id)
  const [name, setName] = useState(() => initial?.name ?? '')
  const [email, setEmail] = useState(() => initial?.email ?? '')
  const [password, setPassword] = useState('')
  const [branchId, setBranchId] = useState(() => initial?.branchId ?? branches[0]?.id ?? '')

  const handleSubmit = async (e) => {
    e.preventDefault()
    if (!name.trim() || !email.trim() || (!isEdit && !password.trim())) return
    await onSave?.({
      id: initial?.id ?? null,
      name: name.trim(),
      email: email.trim(),
      ...(isEdit ? {} : { password: password.trim() }),
      branchId: branchId || null,
    })
    onClose()
  }

  return (
    <Modal
      title={isEdit ? 'Edit user' : 'Add user'}
      onClose={onClose}
      footer={
        <>
          <button type="button" className="btn btn-secondary" onClick={onClose}>
            Cancel
          </button>
          <button type="submit" form="add-user-form" className="btn btn-primary">
            Save
          </button>
        </>
      }
    >
      <form id="add-user-form" className="flex flex-col gap-4" onSubmit={handleSubmit}>
        <div>
          <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="user-name">
            Name
          </label>
          <input
            id="user-name"
            className="form-control"
            value={name}
            onChange={(e) => setName(e.target.value)}
            placeholder="Full name"
            required
          />
        </div>
        <div>
          <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="user-email">
            Email
          </label>
          <input
            id="user-email"
            className="form-control"
            type="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            placeholder="email@example.com"
            required
          />
        </div>
        {!isEdit ? (
          <div>
            <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="user-password">
              Password
            </label>
            <input
              id="user-password"
              className="form-control"
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="Create a password"
              autoComplete="new-password"
              required
              minLength={6}
            />
          </div>
        ) : null}
        <div>
          <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="user-branch">
            Branch
          </label>
          <select
            id="user-branch"
            className="form-control"
            value={branchId}
            onChange={(e) => setBranchId(e.target.value)}
            disabled={branches.length === 0}
          >
            {branches.length === 0 ? (
              <option value="">No branches yet</option>
            ) : (
              branches.map((b) => (
                <option key={b.id} value={b.id}>
                  {b.name}
                </option>
              ))
            )}
          </select>
        </div>
      </form>
    </Modal>
  )
}
