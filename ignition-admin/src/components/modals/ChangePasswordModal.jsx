import { useState } from 'react'
import Modal from '../Modal.jsx'

export default function ChangePasswordModal({ title = 'Change password', subjectName, onClose, onSave }) {
  const [password, setPassword] = useState('')
  const [confirm, setConfirm] = useState('')
  const [error, setError] = useState('')
  const [saving, setSaving] = useState(false)

  const handleSubmit = async (e) => {
    e.preventDefault()
    setError('')

    const next = password.trim()
    if (next.length < 6) {
      setError('Password must be at least 6 characters')
      return
    }
    if (next !== confirm.trim()) {
      setError('Passwords do not match')
      return
    }

    setSaving(true)
    try {
      const ok = await onSave?.(next)
      if (ok !== false) onClose()
    } catch (err) {
      setError(err?.message || 'Failed to change password')
    } finally {
      setSaving(false)
    }
  }

  return (
    <Modal
      title={title}
      onClose={onClose}
      footer={
        <>
          <button type="button" className="btn btn-secondary" onClick={onClose} disabled={saving}>
            Cancel
          </button>
          <button type="submit" form="change-password-form" className="btn btn-primary" disabled={saving}>
            {saving ? 'Saving…' : 'Update password'}
          </button>
        </>
      }
    >
      <form id="change-password-form" className="flex flex-col gap-4" onSubmit={handleSubmit}>
        {subjectName ? (
          <p className="text-sm text-(--text-secondary)">
            Set a new password for <span className="font-medium text-(--text-primary)">{subjectName}</span>.
          </p>
        ) : null}
        <div>
          <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="change-password">
            New password
          </label>
          <input
            id="change-password"
            className="form-control"
            type="password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            placeholder="At least 6 characters"
            autoComplete="new-password"
            required
            minLength={6}
          />
        </div>
        <div>
          <label className="mb-2 block text-sm font-medium text-(--text-primary)" htmlFor="change-password-confirm">
            Confirm password
          </label>
          <input
            id="change-password-confirm"
            className="form-control"
            type="password"
            value={confirm}
            onChange={(e) => setConfirm(e.target.value)}
            placeholder="Re-enter password"
            autoComplete="new-password"
            required
            minLength={6}
          />
        </div>
        {error ? <p className="text-sm text-(--error)">{error}</p> : null}
      </form>
    </Modal>
  )
}
