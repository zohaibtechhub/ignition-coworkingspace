import { useState } from 'react'
import Modal from '../Modal.jsx'

function startingBranchId(initial, branches) {
  const saved = initial?.branchId
  if (saved != null && String(saved).trim() !== '') return String(saved)
  if ((initial?.role ?? 'manager') === 'super_admin') return ''
  return branches[0]?.id != null ? String(branches[0].id) : ''
}

export default function AddManagerModal({ onClose, onSave, branches, initial = null }) {
  const isEdit = Boolean(initial?.id)
  const [name, setName] = useState(() => initial?.name ?? '')
  const [email, setEmail] = useState(() => initial?.email ?? '')
  const [password, setPassword] = useState('')
  const [role, setRole] = useState(() => initial?.role ?? 'manager')
  const [branchId, setBranchId] = useState(() => startingBranchId(initial, branches))

  const handleSubmit = async (e) => {
    e.preventDefault()
    if (!name.trim() || !email.trim() || (!isEdit && !password.trim())) return
    if (role !== 'super_admin' && !branchId) return
    const ok = await onSave?.({
      id: initial?.id ?? null,
      name: name.trim(),
      email: email.trim(),
      ...(isEdit ? {} : { password: password.trim() }),
      role,
      branchId: branchId || null,
    })
    if (ok !== false) onClose()
  }

  return (
    <Modal
      title={isEdit ? 'Edit staff' : 'Add staff'}
      onClose={onClose}
      footer={
        <>
          <button type="button" className="btn btn-secondary" onClick={onClose}>
            Cancel
          </button>
          <button type="submit" form="add-manager-form" className="btn btn-primary">
            Save
          </button>
        </>
      }
    >
      <form id="add-manager-form" className="flex flex-col gap-4" onSubmit={handleSubmit}>
        <div>
          <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="mgr-name">
            Name
          </label>
          <input
            id="mgr-name"
            className="form-control"
            value={name}
            onChange={(e) => setName(e.target.value)}
            placeholder="Manager name"
            required
          />
        </div>
        <div>
          <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="mgr-email">
            Email
          </label>
          <input
            id="mgr-email"
            className="form-control"
            type="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            placeholder="manager@example.com"
            required
          />
        </div>
        {!isEdit ? (
          <div>
            <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="mgr-password">
              Password
            </label>
            <input
              id="mgr-password"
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
          <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="mgr-role">
            Role
          </label>
          <select id="mgr-role" className="form-control" value={role} onChange={(e) => {
            const next = e.target.value
            setRole(next)
            if (next !== 'super_admin' && !branchId && branches[0]) setBranchId(String(branches[0].id))
          }}>
            <option value="manager">Manager</option>
            <option value="super_admin">Super Admin</option>
            <option value="office_boy">Office Boy</option>
          </select>
        </div>
        <div>
          <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="mgr-branch">
            Branch
          </label>
          <select
            id="mgr-branch"
            className="form-control"
            value={branchId}
            onChange={(e) => setBranchId(e.target.value)}
            disabled={branches.length === 0 && !branchId}
            required={role !== 'super_admin'}
          >
            {role === 'super_admin' ? <option value="">All branches</option> : null}
            {branchId && !branches.some((b) => String(b.id) === String(branchId)) ? (
              <option value={branchId}>{initial?.branchName || 'Assigned branch'}</option>
            ) : null}
            {branches.length === 0 ? (
              <option value="">No branches yet</option>
            ) : (
              branches.map((b) => (
                <option key={b.id} value={String(b.id)}>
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
